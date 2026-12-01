Set-StrictMode -Version Latest

# Decision logic of the harness self-test (issue #1247).
#
# .github/workflows/_harness-self-test.yml calls each destination harness workflow against a fixture
# under tests/fixtures/harness-ci/. scripts/ci/Invoke-HarnessSelfTest.ps1 wires these functions to the
# runner: the stem selection of job select, the artifact verification of job verify, and the packaged
# workflow comparison of the extension tests. Every function works on in-memory values; the only reads
# go through the seams Read-HarnessSelfTestEventPayload and the reader script blocks a caller passes.

# The normative self-test table of the #1247 spec, one row per self-test job.
$script:HarnessSelfTestRows = @(
    @{ Job = 'dotnet-modern'; Stem = 'dotnet'; Workflow = '.github/workflows/harness-dotnet.yml'; FixtureFolder = 'tests/fixtures/harness-ci/dotnet-modern'; ArtifactName = 'dotnet-coverage'; ContractOutput = 'artifacts/csharp/coverage.xml'; ArtifactEntry = 'coverage.xml'; RequiresCounters = $true }
    @{ Job = 'dotnet-legacy'; Stem = 'dotnet'; Workflow = '.github/workflows/harness-dotnet.yml'; FixtureFolder = 'tests/fixtures/harness-ci/dotnet-legacy'; ArtifactName = 'dotnet-coverage-legacy'; ContractOutput = 'artifacts/csharp/coverage.xml'; ArtifactEntry = 'coverage.xml'; RequiresCounters = $true }
    @{ Job = 'python'; Stem = 'python'; Workflow = '.github/workflows/harness-python.yml'; FixtureFolder = 'tests/fixtures/harness-ci/python'; ArtifactName = 'python-coverage-self-test'; ContractOutput = 'artifacts/python/coverage.json'; ArtifactEntry = 'coverage.json'; RequiresCounters = $false }
    @{ Job = 'typescript'; Stem = 'typescript'; Workflow = '.github/workflows/harness-typescript.yml'; FixtureFolder = 'tests/fixtures/harness-ci/typescript'; ArtifactName = 'typescript-coverage'; ContractOutput = 'coverage/lcov.info'; ArtifactEntry = 'lcov.info'; RequiresCounters = $false }
    @{ Job = 'powershell-reference'; Stem = 'powershell'; Workflow = '.github/workflows/harness-powershell.yml'; FixtureFolder = 'tests/fixtures/harness-ci/powershell'; ArtifactName = 'powershell-coverage'; ContractOutput = 'artifacts/pester/powershell-coverage.xml'; ArtifactEntry = 'powershell-coverage.xml'; RequiresCounters = $false }
    @{ Job = 'powershell-copy'; Stem = 'powershell'; Workflow = '.github/workflows/harness-powershell.yml'; FixtureFolder = 'tests/fixtures/harness-ci/powershell'; ArtifactName = 'powershell-coverage-copy'; ContractOutput = 'artifacts/pester/powershell-coverage.xml'; ArtifactEntry = 'powershell-coverage.xml'; RequiresCounters = $false }
)

# The stems, in output order.
$script:HarnessSelfTestStems = [string[]] @('dotnet', 'powershell', 'python', 'typescript')

# The self-test files whose change selects every stem.
$script:HarnessSelfTestOwnFiles = [string[]] @('.github/workflows/_harness-self-test.yml', 'scripts/ci/HarnessSelfTest.psm1', 'scripts/ci/Invoke-HarnessSelfTest.ps1')

function Get-HarnessSelfTestMatrix {
    <#
    .SYNOPSIS
        Returns the six rows of the normative self-test table, as new objects.
    .OUTPUTS
        [pscustomobject] One row per self-test job: Job, Stem, Workflow, FixtureFolder, ArtifactName,
        ContractOutput, ArtifactEntry, RequiresCounters.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    foreach ($row in $script:HarnessSelfTestRows) {
        [pscustomobject]@{
            Job = $row.Job; Stem = $row.Stem; Workflow = $row.Workflow; FixtureFolder = $row.FixtureFolder
            ArtifactName = $row.ArtifactName; ContractOutput = $row.ContractOutput; ArtifactEntry = $row.ArtifactEntry
            RequiresCounters = $row.RequiresCounters
        }
    }
}

function Read-HarnessSelfTestEventPayload {
    <#
    .SYNOPSIS
        Returns the text of the event payload file (the I/O seam of Get-HarnessSelfTestEventContext).
    .PARAMETER Path
        Path of the payload file that GITHUB_EVENT_PATH names.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][string] $Path)

    return [string](Get-Content -Raw -LiteralPath $Path -ErrorAction Stop)
}

function Get-HarnessSelfTestEventContext {
    <#
    .SYNOPSIS
        Returns the event name and, for a pull_request event, the base SHA of its payload.
    .DESCRIPTION
        The payload is read only for a pull_request event with a non-blank path. A missing base SHA,
        an unreadable payload, and invalid JSON all give a null BaseSha, which selects every stem.
    .PARAMETER EventName
        The GITHUB_EVENT_NAME value.
    .PARAMETER EventPath
        The GITHUB_EVENT_PATH value.
    .OUTPUTS
        [pscustomobject] EventName and BaseSha ($null when unknown).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $EventName,
        [AllowNull()][AllowEmptyString()][string] $EventPath
    )

    $baseSha = $null
    if ($EventName -ceq 'pull_request' -and -not [string]::IsNullOrWhiteSpace($EventPath)) {
        try {
            $payload = ConvertFrom-Json -InputObject (Read-HarnessSelfTestEventPayload -Path $EventPath) -AsHashtable -ErrorAction Stop
            $pullRequest = if ($payload -is [System.Collections.IDictionary]) { $payload['pull_request'] } else { $null }
            $base = if ($pullRequest -is [System.Collections.IDictionary]) { $pullRequest['base'] } else { $null }
            $sha = if ($base -is [System.Collections.IDictionary]) { $base['sha'] } else { $null }
            if ($sha -is [string] -and -not [string]::IsNullOrWhiteSpace($sha)) { $baseSha = $sha }
        } catch {
            Write-Verbose "Event payload not readable: $($_.Exception.Message)"
            $baseSha = $null
        }
    }
    return [pscustomobject]@{ EventName = $EventName; BaseSha = $baseSha }
}

function Get-HarnessSelfTestSelection {
    <#
    .SYNOPSIS
        Returns one boolean per stem: whether the self-test runs that stem's jobs.
    .DESCRIPTION
        Every stem is selected for an event other than pull_request, for SelectAll, for a null path
        list (the diff could not be computed), and when a self-test file changed. Otherwise a stem is
        selected when its harness workflow or one of its fixture folders changed.
    .PARAMETER EventName
        The event name.
    .PARAMETER SelectAll
        The select-all input.
    .PARAMETER ChangedPath
        Repository-relative changed paths, or $null when the diff could not be computed.
    .OUTPUTS
        [System.Collections.Specialized.OrderedDictionary] Stem to boolean, in stem order.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $EventName,
        [switch] $SelectAll,
        [AllowNull()][AllowEmptyCollection()][string[]] $ChangedPath
    )

    $selectEvery = $EventName -cne 'pull_request' -or $SelectAll.IsPresent -or $null -eq $ChangedPath
    $paths = if ($null -eq $ChangedPath) { [string[]] @() } else { [string[]] @($ChangedPath | ForEach-Object { $_.Replace('\', '/') }) }
    if (@($paths | Where-Object { $_ -cin $script:HarnessSelfTestOwnFiles }).Count -gt 0) { $selectEvery = $true }
    $selection = [ordered]@{}
    foreach ($stem in $script:HarnessSelfTestStems) {
        $rows = @($script:HarnessSelfTestRows | Where-Object { $_.Stem -ceq $stem })
        $workflow = $rows[0].Workflow
        $folders = @($rows | ForEach-Object { $_.FixtureFolder + '/' } | Sort-Object -Unique)
        $hit = @($paths | Where-Object { $path = $_; $path -ceq $workflow -or @($folders | Where-Object { $path.StartsWith($_, [System.StringComparison]::Ordinal) }).Count -gt 0 }).Count -gt 0
        $selection[$stem] = $selectEvery -or $hit
    }
    return $selection
}

function Test-HarnessSelfTestArtifact {
    <#
    .SYNOPSIS
        Returns one finding per self-test outcome that table O reports.
    .DESCRIPTION
        A select job that did not succeed gives one finding naming select and no per-job evaluation. For
        each self-test job: a stem output other than true or false, a job absent from the needs, a selected
        job that did not succeed, and an unselected job that was not skipped are findings; a selected job
        that succeeded must have its artifact folder and entry, and the .NET entries must hold LINE and
        BRANCH counters.
    .PARAMETER Needs
        The parsed toJSON(needs) object: job id to a dictionary with result and outputs.
    .PARAMETER TestArtifactFolder
        Script block taking an artifact name; returns whether its downloaded folder exists.
    .PARAMETER ReadArtifactEntry
        Script block taking an artifact name and an entry name; returns the entry text, or $null when missing.
    .OUTPUTS
        [string] One finding per reported outcome.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][AllowNull()][System.Collections.IDictionary] $Needs,
        [Parameter(Mandatory = $true)][scriptblock] $TestArtifactFolder,
        [Parameter(Mandatory = $true)][scriptblock] $ReadArtifactEntry
    )

    $select = if ($null -ne $Needs) { $Needs['select'] } else { $null }
    $selectResult = if ($select -is [System.Collections.IDictionary]) { [string]$select['result'] } else { '' }
    if ($selectResult -cne 'success') {
        "select: job result is '$selectResult'; no self-test job is evaluated."
        return
    }
    $outputs = if ($select['outputs'] -is [System.Collections.IDictionary]) { $select['outputs'] } else { @{} }
    foreach ($row in $script:HarnessSelfTestRows) {
        $stemValue = [string]$outputs[$row.Stem]
        if ($stemValue -cnotin @('true', 'false')) {
            "$($row.Job): stem output '$($row.Stem)' is '$stemValue', not true or false."
            continue
        }
        $job = $Needs[$row.Job]
        if ($job -isnot [System.Collections.IDictionary]) {
            "$($row.Job): job is absent from the needs."
            continue
        }
        $result = [string]$job['result']
        if ($stemValue -ceq 'false') {
            if ($result -cne 'skipped') { "$($row.Job): unselected job result is '$result' (wiring defect)." }
            continue
        }
        if ($result -cne 'success') {
            "$($row.Job): selected job result is '$result'."
            continue
        }
        if (-not (& $TestArtifactFolder $row.ArtifactName)) {
            "$($row.ArtifactName): artifact folder is absent."
            continue
        }
        $text = & $ReadArtifactEntry $row.ArtifactName $row.ArtifactEntry
        if ($null -eq $text) {
            "$($row.ArtifactName): entry $($row.ArtifactEntry) is missing."
            continue
        }
        if ($row.RequiresCounters) {
            foreach ($counter in 'LINE', 'BRANCH') {
                if ([string]$text -notmatch "<counter\s+type=`"$counter`"") { "$($row.ArtifactName): $($row.ArtifactEntry) has no $counter counter." }
            }
        }
    }
}

function Compare-HarnessPackagedWorkflow {
    <#
    .SYNOPSIS
        Returns one finding per packaged harness workflow that differs from, lacks, or adds to its source (table P).
    .PARAMETER VsixPath
        Path of the packaged VSIX.
    .PARAMETER ReadZipEntry
        Script block taking the VSIX path; returns a dictionary of entry name to bytes for the entries under
        extension/resources/ci-workflows/workflows/.
    .PARAMETER ReadSource
        Script block taking a repository-relative source path; returns its bytes.
    .OUTPUTS
        [string] One finding per difference.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][string] $VsixPath,
        [Parameter(Mandatory = $true)][scriptblock] $ReadZipEntry,
        [Parameter(Mandatory = $true)][scriptblock] $ReadSource
    )

    $prefix = 'extension/resources/ci-workflows/workflows/'
    try {
        $entries = & $ReadZipEntry $VsixPath
    } catch {
        "${VsixPath}: the VSIX could not be read: $($_.Exception.Message)"
        return
    }
    $expected = @($script:HarnessSelfTestRows | ForEach-Object { $_.Workflow } | Sort-Object -Unique)
    $expectedEntries = @($expected | ForEach-Object { $prefix + [System.IO.Path]::GetFileName($_) })
    foreach ($source in $expected) {
        $entry = $prefix + [System.IO.Path]::GetFileName($source)
        if (-not $entries.Contains($entry)) {
            "${entry}: the entry is missing from the VSIX."
            continue
        }
        $sourceBytes = [byte[]](& $ReadSource $source)
        $entryBytes = [byte[]]$entries[$entry]
        if (-not [System.Linq.Enumerable]::SequenceEqual($sourceBytes, $entryBytes)) { "${entry}: the entry differs from $source." }
    }
    foreach ($entry in @($entries.Keys | Sort-Object)) {
        if ($entry -cnotin $expectedEntries) { "${entry}: the entry is not a derived harness workflow." }
    }
}

Export-ModuleMember -Function @(
    'Get-HarnessSelfTestMatrix',
    'Read-HarnessSelfTestEventPayload',
    'Get-HarnessSelfTestEventContext',
    'Get-HarnessSelfTestSelection',
    'Test-HarnessSelfTestArtifact',
    'Compare-HarnessPackagedWorkflow'
)
