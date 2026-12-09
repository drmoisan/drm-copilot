<#
.SYNOPSIS
    Product rename guard: fail on any old-name token in a surface that has a marker file.

.DESCRIPTION
    Entry script of the product rename guard (issue #1250, epic #1249). Enforcement is selected only
    by marker files under scripts/product-rename/enforced/: <surface>.json enforces one surface and
    full.json enforces every tracked path. The scan set drops the permanent exclusions (X1, X3 to X7),
    every .dev/** path (G1), and the marker exclude globs (X8); protected spans are masked. The guard
    makes no gh call and no network call. Exit 0 when no token is found, 1 on findings, and the named
    error exit codes otherwise. The logic lives in the three ProductRename modules; this script is
    wiring only.
#>
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.Mapping.psm1') -ErrorAction Stop
Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.Surface.psm1') -ErrorAction Stop
Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.Report.psm1') -ErrorAction Stop

function Get-ProductRenameGuardRoot {
    <#
    .SYNOPSIS
        Return the repository root, two levels above this script.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param()

    return [System.IO.Path]::GetFullPath((Join-Path -Path $PSScriptRoot -ChildPath '../..'))
}

function Invoke-GitExe {
    <#
    .SYNOPSIS
        Run git in the repository root; the only git call site of the guard.
    .PARAMETER GitArgs
        The git arguments.
    .PARAMETER GitCommand
        Command to run; defaults to git. Unit tests pass a local command double.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][string[]] $GitArgs,
        [string] $GitCommand = 'git'
    )

    # git writes UTF-8; decode it as UTF-8 whatever the console code page is, then restore it.
    $previous = [Console]::OutputEncoding
    try {
        [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
        $output = & $GitCommand -C (Get-ProductRenameGuardRoot) @GitArgs 2>$null
        $exitCode = Get-Variable -Name LASTEXITCODE -ValueOnly -ErrorAction SilentlyContinue
    } finally {
        [Console]::OutputEncoding = $previous
    }
    return [pscustomobject]@{ ExitCode = [int]$exitCode; Output = (@($output) -join "`n") }
}

function Get-ProductRenameGuardStore {
    <#
    .SYNOPSIS
        Return the default read-only byte store over the repository root.
    .PARAMETER Root
        The repository root.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', 'Root', Justification = 'Root is captured by the store closure.')]
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([string] $Root = (Get-ProductRenameGuardRoot))

    return @{
        ReadBytes = {
            param([string] $Path)
            $full = Join-Path -Path $Root -ChildPath $Path
            if (-not [System.IO.File]::Exists($full)) { return $null }
            return , [System.IO.File]::ReadAllBytes($full)
        }.GetNewClosure()
    }
}

function Invoke-ProductRenameGuardScan {
    <#
    .SYNOPSIS
        Load the data, the tracked list, and the markers, scan the enforced paths, and return the
        output lines (throws named errors).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][hashtable] $Store)

    $data = Import-ProductRenameData -MappingBytes (& $Store.ReadBytes 'scripts/product-rename/rename-mapping.json') -SurfaceBytes (& $Store.ReadBytes 'scripts/product-rename/rename-surfaces.json')
    $list = Invoke-GitExe -GitArgs @('ls-files', '-z')
    if ($list.ExitCode -ne 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_GIT_FAILED' -Detail "git ls-files -z exited $($list.ExitCode)") }
    $stage = Invoke-GitExe -GitArgs @('ls-files', '-s', '-z')
    if ($stage.ExitCode -ne 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_GIT_FAILED' -Detail "git ls-files -s -z exited $($stage.ExitCode)") }
    $tracked = [string[]](ConvertFrom-ProductRenameTrackedList -Output $list.Output)
    $modes = ConvertFrom-ProductRenameTrackedList -Output $stage.Output -Stage
    $map = Get-ProductRenameSurfaceMap -Config $data.Config -Path $tracked
    if ($map.Collision.Count -gt 0) {
        throw (New-ProductRenameError -Code 'PRODUCT_RENAME_SURFACE_COLLISION' -Detail $map.Collision[0] -Line ([string[]]@($map.Collision | ForEach-Object { "PRODUCT_RENAME_SURFACE_COLLISION: $_" })))
    }

    $enforced = [System.Collections.Generic.List[string]]::new()
    $exclude = [System.Collections.Generic.List[string]]::new()
    $full = $false
    foreach ($path in $tracked) {
        if (-not $path.StartsWith('scripts/product-rename/enforced/', [System.StringComparison]::Ordinal)) { continue }
        $bytes = & $Store.ReadBytes $path
        if ($null -eq $bytes) { $bytes = [byte[]]@() }
        $marker = Test-ProductRenameMarker -Config $data.Config -MarkerPath $path -Bytes $bytes -TrackedPath $tracked
        if ($null -eq $marker) { continue }
        if ($marker.IsFull) { $full = $true } else { $enforced.Add($marker.Surface) }
        foreach ($glob in $marker.Exclude) { $exclude.Add($glob) }
    }
    $excludeMatcher = New-ProductRenameGlobMatcher -Glob $exclude.ToArray()

    $findings = [System.Collections.Generic.List[object]]::new()
    foreach ($path in $tracked) {
        $surface = $map.Surface[$path]
        if (-not ($full -or $enforced.Contains($surface))) { continue }
        if ($null -ne (Get-ProductRenameExclusionRule -Config $data.Config -Path $path -Mode Guard -MarkerExcludeMatcher $excludeMatcher -Surface $surface)) { continue }
        $mode = '100644'
        if ($modes.ContainsKey($path)) { $mode = $modes[$path] }
        $bytes = [byte[]]@()
        if ($mode -cne '120000') { $bytes = & $Store.ReadBytes $path }
        if ($null -eq $bytes) { continue }
        $decision = Get-ProductRenameTextDecision -Bytes $bytes -Mode $mode
        if ($decision.Status -cne 'TEXT') { continue }
        foreach ($finding in (Get-ProductRenameGuardFinding -Text $decision.Text -Path $path -Surface $surface -Mapping $data.Mapping)) { $findings.Add($finding) }
    }
    return [pscustomobject]@{
        Findings = $findings.Count
        Lines    = Format-ProductRenameGuardOutput -Finding $findings.ToArray() -Enforced $enforced.ToArray() -Full:$full
    }
}

function Invoke-ProductRenameGuard {
    <#
    .SYNOPSIS
        Run the guard: write the finding and summary lines, write named errors, return the exit code.
    .PARAMETER Store
        The byte store { ReadBytes }; the default store when omitted.
    .PARAMETER OutputWriter
        The success output writer; the process standard output when omitted.
    .PARAMETER ErrorWriter
        The error stream writer; the process standard error when omitted.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [hashtable] $Store = $null,
        [System.IO.TextWriter] $OutputWriter = [Console]::Out,
        [System.IO.TextWriter] $ErrorWriter = [Console]::Error
    )

    if ($null -eq $Store) { $Store = Get-ProductRenameGuardStore }
    try {
        $scan = Invoke-ProductRenameGuardScan -Store $Store
    } catch {
        return (Write-ProductRenameNamedError -ErrorRecord $_ -Writer $ErrorWriter)
    }
    foreach ($line in $scan.Lines) { $OutputWriter.WriteLine($line) }
    if ($scan.Findings -gt 0) { return 1 }
    return 0
}

if ($MyInvocation.InvocationName -ne '.') {
    exit (Invoke-ProductRenameGuard)
}
