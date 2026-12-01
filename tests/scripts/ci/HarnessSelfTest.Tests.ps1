#Requires -Version 7.0
Set-StrictMode -Version Latest

<#
.SYNOPSIS
    Data-driven tests of scripts/ci/HarnessSelfTest.psm1 (issue #1247): tables S and C.
.DESCRIPTION
    Each normative table of the #1247 spec is written literally; each table carries a completeness check in
    both directions with an in-memory negative case. The payload reader is mocked in the module scope, so
    no test reads or writes a file.
#>

BeforeDiscovery {
    $all = @('dotnet', 'powershell', 'python', 'typescript')
    # Table S: Id, Event, SelectAll, path class, changed paths ($null = not computable), selected stems.
    $script:TableS = @(
        @{ Id = 'S01'; Event = 'pull_request'; SelectAll = $false; Class = 'harness-dotnet'; Paths = @('.github/workflows/harness-dotnet.yml'); Expected = @('dotnet') }
        @{ Id = 'S02'; Event = 'pull_request'; SelectAll = $false; Class = 'fixture-dotnet-modern'; Paths = @('tests/fixtures/harness-ci/dotnet-modern/src/HarnessFixture/Greeting.cs'); Expected = @('dotnet') }
        @{ Id = 'S03'; Event = 'pull_request'; SelectAll = $false; Class = 'fixture-dotnet-legacy'; Paths = @('tests/fixtures/harness-ci/dotnet-legacy/HarnessFixture.sln'); Expected = @('dotnet') }
        @{ Id = 'S04'; Event = 'pull_request'; SelectAll = $false; Class = 'harness-powershell'; Paths = @('.github/workflows/harness-powershell.yml'); Expected = @('powershell') }
        @{ Id = 'S05'; Event = 'pull_request'; SelectAll = $false; Class = 'fixture-powershell'; Paths = @('tests/fixtures/harness-ci/powershell/scripts/HarnessFixture.psm1'); Expected = @('powershell') }
        @{ Id = 'S06'; Event = 'pull_request'; SelectAll = $false; Class = 'harness-python'; Paths = @('.github/workflows/harness-python.yml'); Expected = @('python') }
        @{ Id = 'S07'; Event = 'pull_request'; SelectAll = $false; Class = 'fixture-python'; Paths = @('tests/fixtures/harness-ci/python/pyproject.toml'); Expected = @('python') }
        @{ Id = 'S08'; Event = 'pull_request'; SelectAll = $false; Class = 'harness-typescript'; Paths = @('.github/workflows/harness-typescript.yml'); Expected = @('typescript') }
        @{ Id = 'S09'; Event = 'pull_request'; SelectAll = $false; Class = 'fixture-typescript'; Paths = @('tests/fixtures/harness-ci/typescript/package.json'); Expected = @('typescript') }
        @{ Id = 'S10'; Event = 'pull_request'; SelectAll = $false; Class = 'self-test-workflow'; Paths = @('.github/workflows/_harness-self-test.yml'); Expected = $all }
        @{ Id = 'S11'; Event = 'pull_request'; SelectAll = $false; Class = 'self-test-module'; Paths = @('scripts/ci/HarnessSelfTest.psm1'); Expected = $all }
        @{ Id = 'S12'; Event = 'pull_request'; SelectAll = $false; Class = 'self-test-entry'; Paths = @('scripts/ci/Invoke-HarnessSelfTest.ps1'); Expected = $all }
        @{ Id = 'S13'; Event = 'pull_request'; SelectAll = $false; Class = 'unrelated'; Paths = @('README.md'); Expected = @() }
        @{ Id = 'S14'; Event = 'pull_request'; SelectAll = $false; Class = 'empty'; Paths = @(); Expected = @() }
        @{ Id = 'S15'; Event = 'pull_request'; SelectAll = $true; Class = 'unrelated'; Paths = @('README.md'); Expected = $all }
        @{ Id = 'S16'; Event = 'pull_request'; SelectAll = $false; Class = 'not-computable'; Paths = $null; Expected = $all }
        @{ Id = 'S17'; Event = 'push'; SelectAll = $false; Class = 'not-computable'; Paths = $null; Expected = $all }
        @{ Id = 'S18'; Event = 'push'; SelectAll = $true; Class = 'not-computable'; Paths = $null; Expected = $all }
        @{ Id = 'S19'; Event = 'merge_group'; SelectAll = $false; Class = 'not-computable'; Paths = $null; Expected = $all }
        @{ Id = 'S20'; Event = 'merge_group'; SelectAll = $true; Class = 'not-computable'; Paths = $null; Expected = $all }
        @{ Id = 'S21'; Event = 'workflow_dispatch'; SelectAll = $false; Class = 'not-computable'; Paths = $null; Expected = $all }
        @{ Id = 'S22'; Event = 'workflow_dispatch'; SelectAll = $true; Class = 'not-computable'; Paths = $null; Expected = $all }
        @{ Id = 'S23'; Event = 'schedule'; SelectAll = $false; Class = 'not-computable'; Paths = $null; Expected = $all }
        @{ Id = 'S24'; Event = 'schedule'; SelectAll = $true; Class = 'not-computable'; Paths = $null; Expected = $all }
    )
    # Table C: Id, Event, payload state, reader return or throw, expected base SHA, reader called.
    $script:TableC = @(
        @{ Id = 'C01'; Event = 'pull_request'; State = 'base-sha'; Path = 'event.json'; Payload = '{"pull_request":{"base":{"sha":"0123456789abcdef0123456789abcdef01234567"}}}'; Throws = $false; ExpectedBaseSha = '0123456789abcdef0123456789abcdef01234567'; ReaderCalled = $true }
        @{ Id = 'C02'; Event = 'pull_request'; State = 'no-base-sha'; Path = 'event.json'; Payload = '{"pull_request":{"head":{"sha":"abc"}}}'; Throws = $false; ExpectedBaseSha = $null; ReaderCalled = $true }
        @{ Id = 'C03'; Event = 'pull_request'; State = 'blank-path'; Path = ' '; Payload = '{}'; Throws = $false; ExpectedBaseSha = $null; ReaderCalled = $false }
        @{ Id = 'C04'; Event = 'pull_request'; State = 'reader-throws'; Path = 'event.json'; Payload = ''; Throws = $true; ExpectedBaseSha = $null; ReaderCalled = $true }
        @{ Id = 'C05'; Event = 'pull_request'; State = 'invalid-json'; Path = 'event.json'; Payload = '{not json'; Throws = $false; ExpectedBaseSha = $null; ReaderCalled = $true }
        @{ Id = 'C06-push'; Event = 'push'; State = 'any'; Path = 'event.json'; Payload = '{"pull_request":{"base":{"sha":"abc"}}}'; Throws = $false; ExpectedBaseSha = $null; ReaderCalled = $false }
        @{ Id = 'C06-merge_group'; Event = 'merge_group'; State = 'any'; Path = 'event.json'; Payload = '{}'; Throws = $false; ExpectedBaseSha = $null; ReaderCalled = $false }
        @{ Id = 'C06-workflow_dispatch'; Event = 'workflow_dispatch'; State = 'any'; Path = 'event.json'; Payload = '{}'; Throws = $false; ExpectedBaseSha = $null; ReaderCalled = $false }
        @{ Id = 'C06-schedule'; Event = 'schedule'; State = 'any'; Path = 'event.json'; Payload = '{}'; Throws = $false; ExpectedBaseSha = $null; ReaderCalled = $false }
    )
    foreach ($row in $script:TableS) { $row['ExpectedStems'] = if ($row.Expected.Count -eq 0) { 'none' } else { $row.Expected -join ',' } }
    # Table O: Id, select result, stem state of the evaluated job, its job result, artifact state, expected result.
    $script:TableO = @(
        @{ Id = 'O01'; Select = 'success'; Job = 'dotnet-modern'; Stem = 'true'; Result = 'success'; Artifact = 'present'; ExpectedResult = 'no finding' }
        @{ Id = 'O02'; Select = 'success'; Job = 'python'; Stem = 'true'; Result = 'failure'; Artifact = 'not-read'; ExpectedResult = 'finding' }
        @{ Id = 'O03'; Select = 'success'; Job = 'python'; Stem = 'true'; Result = 'cancelled'; Artifact = 'not-read'; ExpectedResult = 'finding' }
        @{ Id = 'O04'; Select = 'success'; Job = 'python'; Stem = 'true'; Result = 'skipped'; Artifact = 'not-read'; ExpectedResult = 'finding' }
        @{ Id = 'O05'; Select = 'success'; Job = 'python'; Stem = 'false'; Result = 'skipped'; Artifact = 'not-read'; ExpectedResult = 'no finding' }
        @{ Id = 'O06'; Select = 'success'; Job = 'python'; Stem = 'false'; Result = 'success'; Artifact = 'not-read'; ExpectedResult = 'finding' }
        @{ Id = 'O07'; Select = 'success'; Job = 'python'; Stem = 'false'; Result = 'failure'; Artifact = 'not-read'; ExpectedResult = 'finding' }
        @{ Id = 'O08'; Select = 'success'; Job = 'python'; Stem = 'false'; Result = 'cancelled'; Artifact = 'not-read'; ExpectedResult = 'finding' }
        @{ Id = 'O09'; Select = 'success'; Job = 'python'; Stem = 'true'; Result = 'success'; Artifact = 'folder-absent'; ExpectedResult = 'finding' }
        @{ Id = 'O10'; Select = 'success'; Job = 'python'; Stem = 'true'; Result = 'success'; Artifact = 'entry-missing'; ExpectedResult = 'finding' }
        @{ Id = 'O11'; Select = 'success'; Job = 'dotnet-modern'; Stem = 'true'; Result = 'success'; Artifact = 'no-line'; ExpectedResult = 'finding' }
        @{ Id = 'O12'; Select = 'success'; Job = 'dotnet-modern'; Stem = 'true'; Result = 'success'; Artifact = 'no-branch'; ExpectedResult = 'finding' }
        @{ Id = 'O13-failure'; Select = 'failure'; Job = 'python'; Stem = 'true'; Result = 'success'; Artifact = 'not-read'; ExpectedResult = 'finding' }
        @{ Id = 'O13-cancelled'; Select = 'cancelled'; Job = 'python'; Stem = 'true'; Result = 'success'; Artifact = 'not-read'; ExpectedResult = 'finding' }
        @{ Id = 'O13-skipped'; Select = 'skipped'; Job = 'python'; Stem = 'true'; Result = 'success'; Artifact = 'not-read'; ExpectedResult = 'finding' }
        @{ Id = 'O14'; Select = 'success'; Job = 'python'; Stem = 'maybe'; Result = 'success'; Artifact = 'not-read'; ExpectedResult = 'finding' }
        @{ Id = 'O15'; Select = 'success'; Job = 'python'; Stem = 'true'; Result = 'absent'; Artifact = 'not-read'; ExpectedResult = 'finding' }
    )
    # Table P: Id, VSIX state, expected result.
    $script:TableP = @(
        @{ Id = 'P01'; State = 'equal'; ExpectedResult = 'no finding' }
        @{ Id = 'P02'; State = 'differs'; ExpectedResult = 'finding' }
        @{ Id = 'P03'; State = 'missing'; ExpectedResult = 'finding' }
        @{ Id = 'P04'; State = 'extra'; ExpectedResult = 'finding' }
        @{ Id = 'P05'; State = 'reader-throws'; ExpectedResult = 'finding' }
    )
}

BeforeAll {
    $repositoryRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).ProviderPath
    Import-Module (Join-Path -Path $repositoryRoot -ChildPath 'scripts/ci/HarnessSelfTest.psm1') -Force

    function Compare-HstScope {
        <#
        .SYNOPSIS
            Returns the keys a table covers beyond its required scope (Extra) and the required keys it lacks (Removed).
        #>
        [CmdletBinding()]
        [OutputType([pscustomobject])]
        param([Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Covered, [Parameter(Mandatory = $true)][string[]] $Required)

        return [pscustomobject]@{
            Extra   = [string[]] @($Covered | Where-Object { $_ -cnotin $Required } | Sort-Object -Unique)
            Removed = [string[]] @($Required | Where-Object { $_ -cnotin $Covered } | Sort-Object -Unique)
        }
    }

    # The required scope of table S: every path class on pull_request without select-all, the unrelated
    # class with select-all, and a not-computable diff for every other event in both select-all states.
    $classes = @('harness-dotnet', 'fixture-dotnet-modern', 'fixture-dotnet-legacy', 'harness-powershell', 'fixture-powershell', 'harness-python', 'fixture-python', 'harness-typescript', 'fixture-typescript', 'self-test-workflow', 'self-test-module', 'self-test-entry', 'unrelated', 'empty', 'not-computable')
    $script:RequiredS = [string[]] @(
        foreach ($class in $classes) { "pull_request|False|$class" }
        'pull_request|True|unrelated'
        foreach ($eventName in 'push', 'merge_group', 'workflow_dispatch', 'schedule') { foreach ($flag in 'False', 'True') { "$eventName|$flag|not-computable" } }
    )
    $script:RequiredC = [string[]] @('pull_request|base-sha', 'pull_request|no-base-sha', 'pull_request|blank-path', 'pull_request|reader-throws', 'pull_request|invalid-json', 'push|any', 'merge_group|any', 'workflow_dispatch|any', 'schedule|any')
    # Table O scope: every pair of stem state and job result in O01 to O08. Table P scope: each outcome class.
    $script:RequiredO = [string[]] @(foreach ($state in 'true', 'false') { foreach ($result in 'success', 'failure', 'cancelled', 'skipped') { "$state|$result" } })
    $script:RequiredP = [string[]] @('equal', 'differs', 'missing', 'extra', 'reader-throws')
    $script:Counters = '<report><counter type="LINE" missed="0" covered="3"/><counter type="BRANCH" missed="0" covered="2"/></report>'

    function Get-HstNeed {
        <#
        .SYNOPSIS
            Returns a needs dictionary in which every self-test job is selected and succeeded, with one row's changes applied.
        #>
        [CmdletBinding()]
        [OutputType([hashtable])]
        param([Parameter(Mandatory = $true)][hashtable] $Row)

        $stems = @{ dotnet = 'true'; powershell = 'true'; python = 'true'; typescript = 'true' }
        $stem = @(Get-HarnessSelfTestMatrix | Where-Object { $_.Job -ceq $Row.Job })[0].Stem
        $stems[$stem] = $Row.Stem
        $needs = @{ select = @{ result = $Row.Select; outputs = $stems } }
        foreach ($matrixRow in @(Get-HarnessSelfTestMatrix)) {
            $needs[$matrixRow.Job] = @{ result = $(if ($matrixRow.Stem -ceq $stem -and $Row.Stem -ceq 'false') { 'skipped' } else { 'success' }); outputs = @{} }
        }
        if ($Row.Result -ceq 'absent') { $needs.Remove($Row.Job) } else { $needs[$Row.Job] = @{ result = $Row.Result; outputs = @{} } }
        return $needs
    }

    function Get-HstArtifactStore {
        <#
        .SYNOPSIS
            Returns artifact name to entry dictionary for every self-test artifact, with one row's artifact state applied.
        #>
        [CmdletBinding()]
        [OutputType([hashtable])]
        param([Parameter(Mandatory = $true)][hashtable] $Row)

        $store = @{}
        foreach ($matrixRow in @(Get-HarnessSelfTestMatrix)) { $store[$matrixRow.ArtifactName] = @{ $matrixRow.ArtifactEntry = $script:Counters } }
        $artifact = @(Get-HarnessSelfTestMatrix | Where-Object { $_.Job -ceq $Row.Job })[0].ArtifactName
        switch ($Row.Artifact) {
            'folder-absent' { $store.Remove($artifact) }
            'entry-missing' { $store[$artifact] = @{} }
            'no-line' { $store[$artifact] = @{ 'coverage.xml' = '<report><counter type="BRANCH" missed="0" covered="2"/></report>' } }
            'no-branch' { $store[$artifact] = @{ 'coverage.xml' = '<report><counter type="LINE" missed="0" covered="3"/></report>' } }
        }
        return $store
    }
}

AfterAll {
    Remove-Module -Name HarnessSelfTest -ErrorAction SilentlyContinue
}

Describe 'Get-HarnessSelfTestMatrix' {
    It 'returns the six rows of the normative self-test table' {
        $rows = @(Get-HarnessSelfTestMatrix)

        @($rows | ForEach-Object { $_.Job }) | Should -Be @('dotnet-modern', 'dotnet-legacy', 'python', 'typescript', 'powershell-reference', 'powershell-copy')
        @($rows | ForEach-Object { $_.ArtifactName }) | Should -Be @('dotnet-coverage', 'dotnet-coverage-legacy', 'python-coverage-self-test', 'typescript-coverage', 'powershell-coverage', 'powershell-coverage-copy')
        @($rows | ForEach-Object { $_.ArtifactEntry }) | Should -Be @('coverage.xml', 'coverage.xml', 'coverage.json', 'lcov.info', 'powershell-coverage.xml', 'powershell-coverage.xml')
        @($rows | Where-Object { $_.RequiresCounters } | ForEach-Object { $_.Job }) | Should -Be @('dotnet-modern', 'dotnet-legacy')
    }
}

Describe 'Get-HarnessSelfTestSelection (table S)' {
    It 'selects <ExpectedStems> for row <Id>' -ForEach $script:TableS {
        # Act
        $selection = Get-HarnessSelfTestSelection -EventName $Event -SelectAll:$SelectAll -ChangedPath $Paths

        # Assert
        @($selection.Keys) | Should -Be @('dotnet', 'powershell', 'python', 'typescript')
        (@($selection.Keys | Where-Object { $selection[$_] }) -join ',') | Should -BeExactly (@($Expected) -join ',')
    }

    It 'covers every event, select-all state, and path class of table S and no other' -ForEach @(@{ Rows = $script:TableS }) {
        $result = Compare-HstScope -Covered @($Rows | ForEach-Object { "$($_.Event)|$($_.SelectAll)|$($_.Class)" }) -Required $script:RequiredS
        $result.Extra | Should -BeNullOrEmpty
        $result.Removed | Should -BeNullOrEmpty
    }

    It 'reports an extra and a removed row for an in-memory table S' -ForEach @(@{ Rows = $script:TableS }) {
        $covered = @($Rows | Where-Object { $_.Id -cne 'S14' } | ForEach-Object { "$($_.Event)|$($_.SelectAll)|$($_.Class)" }) + @('pull_request|True|empty')
        $result = Compare-HstScope -Covered $covered -Required $script:RequiredS
        $result.Extra | Should -Be @('pull_request|True|empty')
        $result.Removed | Should -Be @('pull_request|False|empty')
    }

    It 'treats a backslash path like its forward-slash form' {
        $selection = Get-HarnessSelfTestSelection -EventName 'pull_request' -ChangedPath @('tests\fixtures\harness-ci\python\tests\check_greeting.py')

        $selection['python'] | Should -BeTrue
        $selection['dotnet'] | Should -BeFalse
    }
}

Describe 'Get-HarnessSelfTestEventContext (table C)' {
    It 'event context row <Id> returns <ExpectedBaseSha>' -ForEach $script:TableC {
        # Arrange
        $payload = $Payload
        $throws = $Throws
        Mock -ModuleName HarnessSelfTest Read-HarnessSelfTestEventPayload { if ($throws) { throw 'payload unreadable' }; return $payload }

        # Act
        $context = Get-HarnessSelfTestEventContext -EventName $Event -EventPath $Path

        # Assert
        $context.EventName | Should -BeExactly $Event
        $context.BaseSha | Should -Be $ExpectedBaseSha
        Should -Invoke -ModuleName HarnessSelfTest Read-HarnessSelfTestEventPayload -Times $(if ($ReaderCalled) { 1 } else { 0 }) -Exactly
    }

    It 'covers every payload state of table C and no other' -ForEach @(@{ Rows = $script:TableC }) {
        $result = Compare-HstScope -Covered @($Rows | ForEach-Object { "$($_.Event)|$($_.State)" }) -Required $script:RequiredC
        $result.Extra | Should -BeNullOrEmpty
        $result.Removed | Should -BeNullOrEmpty
    }

    It 'reports an extra and a removed row for an in-memory table C' -ForEach @(@{ Rows = $script:TableC }) {
        $covered = @($Rows | Where-Object { $_.Id -cne 'C05' } | ForEach-Object { "$($_.Event)|$($_.State)" }) + @('push|base-sha')
        $result = Compare-HstScope -Covered $covered -Required $script:RequiredC
        $result.Extra | Should -Be @('push|base-sha')
        $result.Removed | Should -Be @('pull_request|invalid-json')
    }

    It 'a payload whose root is not an object gives a null base SHA' {
        Mock -ModuleName HarnessSelfTest Read-HarnessSelfTestEventPayload { return '[1, 2]' }

        (Get-HarnessSelfTestEventContext -EventName 'pull_request' -EventPath 'event.json').BaseSha | Should -BeNullOrEmpty
    }
}

Describe 'Test-HarnessSelfTestArtifact (table O)' {
    It 'verifier row <Id> reports <ExpectedResult>' -ForEach $script:TableO {
        # Arrange
        $store = Get-HstArtifactStore -Row $_
        $needs = Get-HstNeed -Row $_
        $folder = { param($name) $store.ContainsKey($name) }.GetNewClosure()
        $reader = { param($name, $entry) $store[$name][$entry] }.GetNewClosure()

        # Act
        $findings = @(Test-HarnessSelfTestArtifact -Needs $needs -TestArtifactFolder $folder -ReadArtifactEntry $reader)

        # Assert
        if ($ExpectedResult -ceq 'no finding') {
            $findings | Should -BeNullOrEmpty
        } else {
            $findings.Count | Should -Be 1 -Because ($findings -join '; ')
            $name = if ($Id -like 'O13-*') { 'select' } elseif ($Artifact -notin @('present', 'not-read')) { @(Get-HarnessSelfTestMatrix | Where-Object { $_.Job -ceq $Job })[0].ArtifactName } else { $Job }
            $findings[0] | Should -BeLike "${name}:*"
        }
    }

    It 'covers every pair of stem state and job result in O01 to O08 and no other' -ForEach @(@{ Rows = $script:TableO }) {
        $covered = @($Rows | Where-Object { $_.Id -match '^O0[1-8]$' } | ForEach-Object { "$($_.Stem)|$($_.Result)" })
        $result = Compare-HstScope -Covered $covered -Required $script:RequiredO
        $result.Extra | Should -BeNullOrEmpty
        $result.Removed | Should -BeNullOrEmpty
    }

    It 'reports an extra and a removed pair for an in-memory table O' -ForEach @(@{ Rows = $script:TableO }) {
        $covered = @($Rows | Where-Object { $_.Id -match '^O0[1-8]$' -and $_.Id -cne 'O07' } | ForEach-Object { "$($_.Stem)|$($_.Result)" }) + @('true|neutral')
        $result = Compare-HstScope -Covered $covered -Required $script:RequiredO
        $result.Extra | Should -Be @('true|neutral')
        $result.Removed | Should -Be @('false|failure')
    }

    It 'reports a select job absent from the needs' {
        $findings = @(Test-HarnessSelfTestArtifact -Needs @{} -TestArtifactFolder { $true } -ReadArtifactEntry { '' })

        $findings.Count | Should -Be 1
        $findings[0] | Should -BeLike 'select:*'
    }
}

Describe 'Compare-HarnessPackagedWorkflow (table P)' {
    It 'package comparison row <Id> reports <ExpectedResult>' -ForEach $script:TableP {
        # Arrange: one distinct byte array per source, with CRLF and non-ASCII bytes.
        $prefix = 'extension/resources/ci-workflows/workflows/'
        $sources = @{}
        $entries = @{}
        $index = 0
        foreach ($stem in 'dotnet', 'powershell', 'python', 'typescript') {
            $bytes = [byte[]] @(0x6e, 0x0d, 0x0a, 0xc3, 0xa9, $index)
            $sources[".github/workflows/harness-$stem.yml"] = $bytes
            $entries["${prefix}harness-$stem.yml"] = [byte[]] $bytes.Clone()
            $index++
        }
        switch ($State) {
            'differs' { $entries["${prefix}harness-python.yml"] = [byte[]] @(0x6e, 0x0a) }
            'missing' { $entries.Remove("${prefix}harness-typescript.yml") }
            'extra' { $entries["${prefix}harness-other.yml"] = [byte[]] @(0x6e) }
        }
        $throws = $State -ceq 'reader-throws'
        $zipReader = { param($path) if ($throws) { throw "cannot open $path" }; return $entries }.GetNewClosure()
        $sourceReader = { param($path) return $sources[$path] }.GetNewClosure()

        # Act
        $findings = @(Compare-HarnessPackagedWorkflow -VsixPath 'artifacts/vsix/ci-check.vsix' -ReadZipEntry $zipReader -ReadSource $sourceReader)

        # Assert
        $expectedName = switch ($State) { 'differs' { "${prefix}harness-python.yml" } 'missing' { "${prefix}harness-typescript.yml" } 'extra' { "${prefix}harness-other.yml" } 'reader-throws' { 'artifacts/vsix/ci-check.vsix' } default { $null } }
        if ($null -eq $expectedName) {
            $findings | Should -BeNullOrEmpty
        } else {
            $findings.Count | Should -Be 1 -Because ($findings -join '; ')
            $findings[0] | Should -BeLike "${expectedName}:*"
        }
    }

    It 'covers every outcome class of table P and no other' -ForEach @(@{ Rows = $script:TableP }) {
        $result = Compare-HstScope -Covered @($Rows | ForEach-Object { $_.State }) -Required $script:RequiredP
        $result.Extra | Should -BeNullOrEmpty
        $result.Removed | Should -BeNullOrEmpty
    }

    It 'reports an extra and a removed class for an in-memory table P' -ForEach @(@{ Rows = $script:TableP }) {
        $covered = @($Rows | Where-Object { $_.Id -cne 'P04' } | ForEach-Object { $_.State }) + @('truncated')
        $result = Compare-HstScope -Covered $covered -Required $script:RequiredP
        $result.Extra | Should -Be @('truncated')
        $result.Removed | Should -Be @('extra')
    }
}

Describe 'Read-HarnessSelfTestEventPayload' {
    It 'throws for a missing payload file' {
        { Read-HarnessSelfTestEventPayload -Path (Join-Path -Path $PSScriptRoot -ChildPath 'no-such-payload.json') } | Should -Throw
    }
}
