<#
.SYNOPSIS
    Entry script of the harness self-test (issue #1247): stem selection, artifact verification, and the
    packaged workflow comparison.

.DESCRIPTION
    -Mode Select runs in job select of .github/workflows/_harness-self-test.yml and writes one
    '<stem>=true' or '<stem>=false' line per stem to GITHUB_OUTPUT. For a pull_request event with a base
    SHA it diffs the merge base of that SHA and HEAD; every other case selects every stem.
    -Mode VerifyArtifacts runs in job verify over ${{ toJSON(needs) }} and the downloaded artifacts.
    -Mode VerifyPackage runs on the ubuntu-latest extension-tests leg and compares the packaged harness
    workflows of the VSIX with their sources. The decisions are made by scripts/ci/HarnessSelfTest.psm1;
    this script holds the I/O, each piece behind a seam the tests replace. A mode exits 1 when it has a
    finding and 0 otherwise. The entry point runs only when the script is executed; when it is
    dot-sourced, the guard at the end skips it.
#>
[CmdletBinding()]
param(
    [ValidateSet('Select', 'VerifyArtifacts', 'VerifyPackage')][string] $Mode = 'Select',
    [string] $EventName = $env:GITHUB_EVENT_NAME,
    [string] $EventPath = $env:GITHUB_EVENT_PATH,
    [switch] $SelectAll,
    [string] $NeedsJson = '',
    [string] $ArtifactRoot = 'artifacts/harness-self-test',
    [string] $VsixPath = 'artifacts/vsix/ci-check.vsix'
)
Set-StrictMode -Version Latest
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'HarnessSelfTest.psm1') -Force
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

function Invoke-GitExe {
    <#
    .SYNOPSIS
        Runs git with the given arguments; returns the exit code and the output lines.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][string[]] $GitArgs)

    $lines = @(& git @GitArgs 2>&1 | ForEach-Object { "$_" })
    return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Lines = [string[]] $lines }
}

function Get-HarnessSelfTestVariable {
    <#
    .SYNOPSIS
        Returns one process environment variable; the environment boundary of the output writer.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][string] $Name)

    return [Environment]::GetEnvironmentVariable($Name)
}

function Write-HarnessSelfTestOutput {
    <#
    .SYNOPSIS
        Appends one step-output line to the file GITHUB_OUTPUT names, or shows it when that variable is blank.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string] $Line)

    $path = Get-HarnessSelfTestVariable -Name 'GITHUB_OUTPUT'
    if ([string]::IsNullOrWhiteSpace($path)) { Write-Information -MessageData $Line -InformationAction Continue; return }
    Add-Content -LiteralPath $path -Value $Line
}

function ConvertFrom-HarnessSelfTestZipArchive {
    <#
    .SYNOPSIS
        Returns entry name to bytes for the archive entries under extension/resources/ci-workflows/workflows/.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory = $true)][System.IO.Compression.ZipArchive] $Archive)

    $entries = @{}
    foreach ($entry in @($Archive.Entries | Where-Object { $_.FullName.StartsWith('extension/resources/ci-workflows/workflows/') -and -not $_.FullName.EndsWith('/') })) {
        $memory = [System.IO.MemoryStream]::new()
        $stream = $entry.Open()
        try { $stream.CopyTo($memory) } finally { $stream.Dispose() }
        $entries[$entry.FullName] = $memory.ToArray()
    }
    return $entries
}

function Read-HarnessSelfTestZipEntry {
    <#
    .SYNOPSIS
        Opens the VSIX at a path and returns its harness workflow entries.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory = $true)][string] $Path)

    $zip = [System.IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $Path -ErrorAction Stop).ProviderPath)
    try { return ConvertFrom-HarnessSelfTestZipArchive -Archive $zip } finally { $zip.Dispose() }
}

function Invoke-HarnessSelfTestSelect {
    <#
    .SYNOPSIS
        Writes one '<stem>=true|false' line per stem and returns 0.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [AllowEmptyString()][string] $EventName = '',
        [AllowEmptyString()][string] $EventPath = '',
        [switch] $SelectAll,
        [scriptblock] $OutputWriter = { param([string] $Line) Write-HarnessSelfTestOutput -Line $Line }
    )

    $context = Get-HarnessSelfTestEventContext -EventName $EventName -EventPath $EventPath
    $changed = $null
    if ($EventName -ceq 'pull_request' -and -not $SelectAll.IsPresent -and $null -ne $context.BaseSha) {
        $diff = Invoke-GitExe -GitArgs @('diff', '--name-only', '--no-renames', "$($context.BaseSha)...HEAD")
        if ($diff.ExitCode -eq 0) { $changed = [string[]] @($diff.Lines | Where-Object { $_.Trim().Length -gt 0 }) }
    }
    $selection = Get-HarnessSelfTestSelection -EventName $EventName -SelectAll:$SelectAll -ChangedPath $changed
    foreach ($stem in $selection.Keys) { & $OutputWriter ("{0}={1}" -f $stem, $selection[$stem].ToString().ToLowerInvariant()) }
    return 0
}

function Invoke-HarnessSelfTestVerifyArtifact {
    <#
    .SYNOPSIS
        Reports each table O finding and returns 1 when there is one, 0 otherwise.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [AllowEmptyString()][string] $NeedsJson = '',
        [string] $ArtifactRoot = 'artifacts/harness-self-test',
        [scriptblock] $TestArtifactFolder,
        [scriptblock] $ReadArtifactEntry
    )

    $root = $ArtifactRoot
    if ($null -eq $TestArtifactFolder) { $TestArtifactFolder = { param($Name) Test-Path -LiteralPath (Join-Path -Path $root -ChildPath $Name) -PathType Container }.GetNewClosure() }
    if ($null -eq $ReadArtifactEntry) {
        $ReadArtifactEntry = { param($Name, $Entry) $path = Join-Path -Path (Join-Path -Path $root -ChildPath $Name) -ChildPath $Entry; if (Test-Path -LiteralPath $path -PathType Leaf) { Get-Content -Raw -LiteralPath $path } else { $null } }.GetNewClosure()
    }
    try {
        $needs = ConvertFrom-Json -InputObject $NeedsJson -AsHashtable -ErrorAction Stop
    } catch {
        Write-Information -MessageData "needs: the needs JSON could not be read: $($_.Exception.Message)" -InformationAction Continue
        return 1
    }
    $findings = @(Test-HarnessSelfTestArtifact -Needs $needs -TestArtifactFolder $TestArtifactFolder -ReadArtifactEntry $ReadArtifactEntry)
    foreach ($finding in $findings) { Write-Information -MessageData $finding -InformationAction Continue }
    return $(if ($findings.Count -gt 0) { 1 } else { 0 })
}

function Invoke-HarnessSelfTestVerifyPackage {
    <#
    .SYNOPSIS
        Reports each table P finding and returns 1 when there is one, 0 otherwise.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [string] $VsixPath = 'artifacts/vsix/ci-check.vsix',
        [scriptblock] $ReadZipEntry = { param($Path) Read-HarnessSelfTestZipEntry -Path $Path },
        [scriptblock] $ReadSource = { param($Path) [System.IO.File]::ReadAllBytes((Join-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../..') -ChildPath $Path)) }
    )

    $findings = @(Compare-HarnessPackagedWorkflow -VsixPath $VsixPath -ReadZipEntry $ReadZipEntry -ReadSource $ReadSource)
    foreach ($finding in $findings) { Write-Information -MessageData $finding -InformationAction Continue }
    return $(if ($findings.Count -gt 0) { 1 } else { 0 })
}

function Invoke-HarnessSelfTestEntry {
    <#
    .SYNOPSIS
        Runs one mode with the default seams and returns its exit code (0 or 1).
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory = $true)][ValidateSet('Select', 'VerifyArtifacts', 'VerifyPackage')][string] $Mode,
        [AllowEmptyString()][string] $EventName = '',
        [AllowEmptyString()][string] $EventPath = '',
        [switch] $SelectAll,
        [AllowEmptyString()][string] $NeedsJson = '',
        [string] $ArtifactRoot = 'artifacts/harness-self-test',
        [string] $VsixPath = 'artifacts/vsix/ci-check.vsix'
    )

    switch ($Mode) {
        'Select' { return (Invoke-HarnessSelfTestSelect -EventName $EventName -EventPath $EventPath -SelectAll:$SelectAll) }
        'VerifyArtifacts' { return (Invoke-HarnessSelfTestVerifyArtifact -NeedsJson $NeedsJson -ArtifactRoot $ArtifactRoot) }
        default { return (Invoke-HarnessSelfTestVerifyPackage -VsixPath $VsixPath) }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    if ((Invoke-HarnessSelfTestEntry -Mode $Mode -EventName $EventName -EventPath $EventPath -SelectAll:$SelectAll -NeedsJson $NeedsJson -ArtifactRoot $ArtifactRoot -VsixPath $VsixPath) -eq 0) { exit 0 }
    exit 1
}
