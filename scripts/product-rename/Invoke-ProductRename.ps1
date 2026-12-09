<#
.SYNOPSIS
    Deterministic product rename tool: report (dry run) or perform (apply) the rename of one surface.

.DESCRIPTION
    Entry script of the product rename tool (issue #1250, epic #1249). It reads the tracked path
    list, classifies every path into one surface, applies the exclusion rules, resolves each
    .dev/active folder from its issue.md binding line and its issue state (read-only
    `gh issue view <N> --json state`), and either reports or performs the content rewrites and
    `git mv` path renames of the selected surface. The logic lives in ProductRename.Mapping.psm1,
    ProductRename.Surface.psm1, and ProductRename.Report.psm1; this script is wiring only.

.PARAMETER Surface
    One invocable surface name. Required with -Apply and -ReferenceScope.
.PARAMETER DryRun
    Report only (the default mode). Performs every read, writes no file, runs no git mv.
.PARAMETER Apply
    Perform the rewrites and renames. Honors -WhatIf and -Confirm.
.PARAMETER ReferenceScope
    Apply only the selected surface's reference_rewrites pairs.
.PARAMETER ReportPath
    A repository-relative path with / separators; the report is written there instead of to the
    success output stream.
.PARAMETER Repository
    <owner>/<name>; appended to each issue lookup as --repo.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string] $Surface = '',
    [switch] $DryRun,
    [switch] $Apply,
    [switch] $ReferenceScope,
    [string] $ReportPath = '',
    [string] $Repository = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.Mapping.psm1') -ErrorAction Stop
Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.Surface.psm1') -ErrorAction Stop
Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.Report.psm1') -ErrorAction Stop

function Get-ProductRenameRepositoryRoot {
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
        Run git in the repository root; the only git call site of the tool.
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
        $output = & $GitCommand -C (Get-ProductRenameRepositoryRoot) @GitArgs 2>$null
        $exitCode = Get-Variable -Name LASTEXITCODE -ValueOnly -ErrorAction SilentlyContinue
    } finally {
        [Console]::OutputEncoding = $previous
    }
    return [pscustomobject]@{ ExitCode = [int]$exitCode; Output = (@($output) -join "`n") }
}

function Invoke-GhExe {
    <#
    .SYNOPSIS
        Run gh in the repository root; the only gh call site of the tool (issue view only).
    .PARAMETER GhArgs
        The gh arguments.
    .PARAMETER GhCommand
        Command to run; defaults to gh. Unit tests pass a local command double.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][string[]] $GhArgs,
        [string] $GhCommand = 'gh'
    )

    Push-Location -LiteralPath (Get-ProductRenameRepositoryRoot)
    try {
        $output = & $GhCommand @GhArgs 2>$null
        $exitCode = Get-Variable -Name LASTEXITCODE -ValueOnly -ErrorAction SilentlyContinue
    } finally {
        Pop-Location
    }
    return [pscustomobject]@{ ExitCode = [int]$exitCode; Output = (@($output) -join "`n") }
}

function New-ProductRenameDefaultStore {
    <#
    .SYNOPSIS
        Return the default byte store: repository-relative paths resolved against a root.
    .PARAMETER Root
        The repository root.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Builds the store object only; its WriteBytes caller applies ShouldProcess.')]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', 'Root', Justification = 'Root is captured by the store closures.')]
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([string] $Root = (Get-ProductRenameRepositoryRoot))

    return @{
        ReadBytes       = {
            param([string] $Path)
            $full = Join-Path -Path $Root -ChildPath $Path
            if (-not [System.IO.File]::Exists($full)) { return $null }
            return , [System.IO.File]::ReadAllBytes($full)
        }.GetNewClosure()
        WriteBytes      = { param([string] $Path, [byte[]] $Bytes) [System.IO.File]::WriteAllBytes((Join-Path -Path $Root -ChildPath $Path), $Bytes) }.GetNewClosure()
        EnsureDirectory = { param([string] $Path) $null = [System.IO.Directory]::CreateDirectory((Join-Path -Path $Root -ChildPath $Path)) }.GetNewClosure()
    }
}

function Assert-ProductRenameParameter {
    <#
    .SYNOPSIS
        Validate the parameter combination, surface name, report path, and repository shape.
    #>
    [CmdletBinding()]
    param(
        [AllowEmptyString()][string] $Surface,
        [bool] $DryRun,
        [bool] $Apply,
        [bool] $ReferenceScope,
        [AllowEmptyString()][string] $ReportPath,
        [AllowEmptyString()][string] $Repository
    )

    if ($DryRun -and $Apply) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_USAGE_INVALID' -Detail '-DryRun and -Apply are mutually exclusive') }
    if ($Apply -and $Surface.Length -eq 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_USAGE_INVALID' -Detail '-Apply requires -Surface') }
    if ($ReferenceScope -and $Surface.Length -eq 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_USAGE_INVALID' -Detail '-ReferenceScope requires -Surface') }
    if ($Repository.Length -gt 0 -and $Repository -cnotmatch '\A[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+\z') { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_USAGE_INVALID' -Detail "-Repository '$Repository' is not <owner>/<name>") }
    if ($Surface.Length -gt 0) {
        if ($Surface -ceq 'tool' -or $Surface -ceq 'runbook') { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_SURFACE_NOT_INVOCABLE' -Detail "surface '$Surface' is permanently excluded") }
        if ((Get-ProductRenameSurfaceName) -cnotcontains $Surface) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_SURFACE_UNKNOWN' -Detail "'$Surface' is not a surface name") }
    }
    if ($ReportPath.Length -gt 0) {
        $unsafe = $ReportPath.StartsWith('/', [System.StringComparison]::Ordinal) -or $ReportPath.Contains('\') -or $ReportPath -cmatch '\A[A-Za-z]:' -or (@($ReportPath.Split('/')) -ccontains '..')
        if ($unsafe) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_REPORT_PATH_INVALID' -Detail "'$ReportPath' is not a safe repository-relative path") }
    }
}

function Get-ProductRenameGitList {
    <#
    .SYNOPSIS
        Read the tracked path list and modes through Invoke-GitExe.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    $list = Invoke-GitExe -GitArgs @('ls-files', '-z')
    if ($list.ExitCode -ne 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_GIT_FAILED' -Detail "git ls-files -z exited $($list.ExitCode)") }
    $stage = Invoke-GitExe -GitArgs @('ls-files', '-s', '-z')
    if ($stage.ExitCode -ne 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_GIT_FAILED' -Detail "git ls-files -s -z exited $($stage.ExitCode)") }
    return [pscustomobject]@{
        Path = [string[]](ConvertFrom-ProductRenameTrackedList -Output $list.Output)
        Mode = ConvertFrom-ProductRenameTrackedList -Output $stage.Output -Stage
    }
}

function Resolve-ProductRenameFolder {
    <#
    .SYNOPSIS
        Resolve every .dev/active folder (### .dev/active Resolution), one lookup per issue.
    #>
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Path,
        [Parameter(Mandatory = $true)][hashtable] $Store,
        [AllowEmptyString()][string] $Repository
    )

    $bindings = @(foreach ($folder in (Get-ProductRenameActiveFolder -Path $Path)) {
            Get-ProductRenameFolderBinding -Config $Config -Folder $folder -IssueBytes (& $Store.ReadBytes ".dev/active/$folder/issue.md")
        })
    $states = @{}
    foreach ($issue in (Get-ProductRenameLookupIssue -Binding $bindings)) {
        $ghArgs = @('issue', 'view', [string]$issue, '--json', 'state')
        if ($Repository.Length -gt 0) { $ghArgs += @('--repo', $Repository) }
        $result = Invoke-GhExe -GhArgs $ghArgs
        $states[[long]$issue] = ConvertFrom-ProductRenameLookupResult -ExitCode $result.ExitCode -Output $result.Output
    }
    return , @(foreach ($binding in $bindings) { Complete-ProductRenameFolderBinding -Config $Config -Binding $binding -LookupState $states })
}

function Read-ProductRenameText {
    <#
    .SYNOPSIS
        Read and decode one tracked file, recording a skip reason; $null when it is not text.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][string] $Path,
        [Parameter(Mandatory = $true)][hashtable] $Context
    )

    if ($Context.Cache.ContainsKey($Path)) { return $Context.Cache[$Path] }
    $mode = '100644'
    if ($Context.Mode.ContainsKey($Path)) { $mode = $Context.Mode[$Path] }
    $decision = $null
    if ($mode -ceq '120000') {
        $decision = Get-ProductRenameTextDecision -Bytes ([byte[]]@()) -Mode $mode
    } else {
        $bytes = & $Context.Store.ReadBytes $Path
        if ($null -ne $bytes) {
            $decision = Get-ProductRenameTextDecision -Bytes $bytes
            $decision | Add-Member -NotePropertyName Bytes -NotePropertyValue $bytes
        }
    }
    if ($null -ne $decision -and $decision.Status -cne 'TEXT') { $Context.Skipped[$Path] = $decision.Status }
    if ($null -ne $decision -and $decision.Status -cne 'TEXT') { $decision = $null }
    $Context.Cache[$Path] = $decision
    return $decision
}

function Add-ProductRenameEdit {
    <#
    .SYNOPSIS
        Rewrite one file with a token set and record its report rows and pending write.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string] $Path,
        [Parameter(Mandatory = $true)][string] $Owner,
        [Parameter(Mandatory = $true)][pscustomobject] $TokenSet,
        [Parameter(Mandatory = $true)][hashtable] $Context,
        [switch] $Reference
    )

    $text = Read-ProductRenameText -Path $Path -Context $Context
    if ($null -eq $text) { return }
    $rewrite = Invoke-ProductRenameRewrite -Text $text.Text -Path $Path -TokenSet $TokenSet -Spans $Context.Mapping.Spans
    if (-not $rewrite.Changed) { return }
    $bytes = ConvertTo-ProductRenameFileByte -Text $rewrite.Text -HasBom:$text.HasBom
    if ([System.Linq.Enumerable]::SequenceEqual([byte[]]$bytes, [byte[]]$text.Bytes)) { return }
    $Context.Writes[$Path] = $bytes
    if ($Reference) {
        foreach ($from in $rewrite.Counts.Keys) { $Context.Cross.Add([pscustomobject]@{ Path = $Path; Owner = $Owner; Reference = $from; Occurrences = $rewrite.Counts[$from] }) }
    } else {
        $Context.Files.Add([pscustomobject]@{ Path = $Path; Surface = $Owner; Detail = $rewrite.Counts })
    }
}

function Invoke-ProductRenameApply {
    <#
    .SYNOPSIS
        Write the changed files and run the planned moves deepest-first (apply steps 4 and 5).
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory = $true)][hashtable] $Context,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]] $Unit
    )

    $paths = [System.Collections.Generic.List[string]]::new([string[]]@($Context.Writes.Keys))
    $paths.Sort([StringComparer]::Ordinal)
    foreach ($path in $paths) {
        if (-not $PSCmdlet.ShouldProcess($path, 'Rewrite old-name tokens')) { continue }
        try { & $Context.Store.WriteBytes $path $Context.Writes[$path] } catch { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_WRITE_FAILED' -Detail "${path}: $($_.Exception.Message)") }
    }
    $applied = [System.Collections.Generic.List[string]]::new()
    foreach ($planned in @($Unit | Where-Object { $_.Status -ceq 'planned' })) {
        if (-not $PSCmdlet.ShouldProcess($planned.Old, "git mv to $($planned.New)")) { continue }
        $slash = $planned.New.LastIndexOf('/')
        if ($slash -gt 0) {
            try { & $Context.Store.EnsureDirectory $planned.New.Substring(0, $slash) } catch { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_WRITE_FAILED' -Detail "$($planned.New.Substring(0, $slash)): $($_.Exception.Message)") }
        }
        $move = Invoke-GitExe -GitArgs @('mv', '--', $planned.Old, $planned.New)
        if ($move.ExitCode -ne 0) {
            $lines = [string[]](@("PRODUCT_RENAME_MOVE_FAILED: $($planned.Old) -> $($planned.New)") + @($applied | ForEach-Object { "applied: $_" }))
            throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MOVE_FAILED' -Detail "$($planned.Old) -> $($planned.New)" -Line $lines)
        }
        $applied.Add("$($planned.Old) -> $($planned.New)")
        $planned.Status = 'applied'
    }
}

function Invoke-ProductRenameRun {
    <#
    .SYNOPSIS
        Run the apply sequence and return the report text (throws named errors).
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [AllowEmptyString()][string] $Surface,
        [bool] $Apply,
        [bool] $ReferenceScope,
        [AllowEmptyString()][string] $ReportPath,
        [AllowEmptyString()][string] $Repository,
        [Parameter(Mandatory = $true)][hashtable] $Store
    )

    $data = Import-ProductRenameData -MappingBytes (& $Store.ReadBytes 'scripts/product-rename/rename-mapping.json') -SurfaceBytes (& $Store.ReadBytes 'scripts/product-rename/rename-surfaces.json')
    $config = $data.Config
    $git = Get-ProductRenameGitList
    $map = Get-ProductRenameSurfaceMap -Config $config -Path $git.Path
    if ($map.Collision.Count -gt 0) {
        throw (New-ProductRenameError -Code 'PRODUCT_RENAME_SURFACE_COLLISION' -Detail $map.Collision[0] -Line ([string[]]@($map.Collision | ForEach-Object { "PRODUCT_RENAME_SURFACE_COLLISION: $_" })))
    }
    if ($Apply) {
        $status = Invoke-GitExe -GitArgs @('status', '--porcelain=v1', '-z')
        if ($status.ExitCode -ne 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_GIT_FAILED' -Detail "git status exited $($status.ExitCode)") }
        if ($status.Output.Trim([char]0, [char]10, [char]13, ' ').Length -gt 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_TREE_DIRTY' -Detail 'the working tree has uncommitted changes') }
    }
    $folders = Resolve-ProductRenameFolder -Config $config -Path $git.Path -Store $Store -Repository $Repository
    $decision = @{}
    foreach ($folder in $folders) { $decision[$folder.Folder] = $folder.Decision }

    $selected = @($config.Surfaces | Where-Object { $_.Invocable } | ForEach-Object { $_.Name })
    $row = $null
    if ($Surface.Length -gt 0) { $selected = @($Surface); $row = Get-ProductRenameSurfaceRow -Config $config -Name $Surface }
    $context = @{
        Store = $Store; Mode = $git.Mode; Mapping = $data.Mapping; Cache = @{}; Skipped = @{}; Writes = @{}
        Files = [System.Collections.Generic.List[object]]::new(); Cross = [System.Collections.Generic.List[object]]::new()
    }
    $pairSet = $null
    if ($null -ne $row -and ($ReferenceScope -or $row.ReferenceFollowThrough)) { $pairSet = New-ProductRenameTokenSet -Entries $row.ReferenceRewrites }
    $owned = [System.Collections.Generic.List[string]]::new()
    foreach ($path in $git.Path) {
        if ($path -ceq $ReportPath) { continue }
        $owner = $map.Surface[$path]
        if ($null -ne (Get-ProductRenameExclusionRule -Config $config -Path $path -FolderDecision $decision -Surface $owner)) { continue }
        if ($ReferenceScope) {
            Add-ProductRenameEdit -Path $path -Owner $owner -TokenSet $pairSet -Context $context -Reference
        } elseif ($selected -ccontains $owner) {
            $owned.Add($path)
            Add-ProductRenameEdit -Path $path -Owner $owner -TokenSet $data.Mapping.TokenSet -Context $context
        } elseif ($null -ne $pairSet) {
            Add-ProductRenameEdit -Path $path -Owner $owner -TokenSet $pairSet -Context $context -Reference
        }
    }
    $units = @()
    if (-not $ReferenceScope) {
        $unitSurface = '*'
        if ($Surface.Length -gt 0) { $unitSurface = $Surface }
        $units = Get-ProductRenameMoveUnit -Config $config -Path $owned.ToArray() -Surface $unitSurface -TokenSet $data.Mapping.TokenSet -FolderDecision $decision
    }
    if ($Apply) { Invoke-ProductRenameApply -Context $context -Unit $units }

    $areas = @(foreach ($area in $config.DevAreasOutsideD1a) {
            $count = 0
            foreach ($path in $git.Path) {
                if (-not $path.StartsWith($area, [System.StringComparison]::Ordinal)) { continue }
                if ($null -ne (Get-ProductRenameExclusionRule -Config $config -Path $path -FolderDecision $decision -Surface $map.Surface[$path])) { continue }
                $text = Read-ProductRenameText -Path $path -Context $context
                if ($null -ne $text -and (Find-ProductRenameOccurrence -Text $text.Text -Path $path -TokenSet $data.Mapping.TokenSet -Spans $data.Mapping.Spans).Count -gt 0) { $count++ }
            }
            [pscustomobject]@{ Area = $area; Count = $count }
        })
    $report = @{
        Mode = $(if ($Apply) { 'apply' } else { 'dry-run' }); Surface = $(if ($Surface.Length -gt 0) { $Surface } else { 'all' })
        Scope = $(if ($ReferenceScope) { 'reference' } else { 'full-mapping' }); MappingVersion = $data.Mapping.MappingVersion
        Files = $context.Files.ToArray(); PathRenames = $units; Folders = $folders; CrossSurface = $context.Cross.ToArray()
        Skipped = @(foreach ($key in $context.Skipped.Keys) { [pscustomobject]@{ Path = $key; Reason = $context.Skipped[$key] } })
        Advisories = $config.HashCoupledAdvisories; DevAreas = $areas
    }
    return (Format-ProductRenameReport -Report $report)
}

function Invoke-ProductRename {
    <#
    .SYNOPSIS
        Run the tool and return its exit code and report; named errors go to -ErrorWriter.
    .PARAMETER Store
        The byte store { ReadBytes, WriteBytes, EnsureDirectory }; the default store when omitted.
    .PARAMETER ErrorWriter
        The error stream writer; the process standard error when omitted.
    .OUTPUTS
        PSCustomObject with ExitCode and Report ($null when -ReportPath is given or on error).
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([pscustomobject])]
    param(
        [string] $Surface = '',
        [switch] $DryRun,
        [switch] $Apply,
        [switch] $ReferenceScope,
        [string] $ReportPath = '',
        [string] $Repository = '',
        [hashtable] $Store = $null,
        [System.IO.TextWriter] $ErrorWriter = [Console]::Error
    )

    if ($null -eq $Store) { $Store = New-ProductRenameDefaultStore }
    try {
        Assert-ProductRenameParameter -Surface $Surface -DryRun $DryRun.IsPresent -Apply $Apply.IsPresent -ReferenceScope $ReferenceScope.IsPresent -ReportPath $ReportPath -Repository $Repository
        $text = Invoke-ProductRenameRun -Surface $Surface -Apply $Apply.IsPresent -ReferenceScope $ReferenceScope.IsPresent -ReportPath $ReportPath -Repository $Repository -Store $Store
        if ($ReportPath.Length -eq 0) { return [pscustomobject]@{ ExitCode = 0; Report = $text } }
        try { & $Store.WriteBytes $ReportPath ([System.Text.UTF8Encoding]::new($false).GetBytes($text)) } catch { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_WRITE_FAILED' -Detail "${ReportPath}: $($_.Exception.Message)") }
        return [pscustomobject]@{ ExitCode = 0; Report = $null }
    } catch {
        return [pscustomobject]@{ ExitCode = (Write-ProductRenameNamedError -ErrorRecord $_ -Writer $ErrorWriter); Report = $null }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    $outcome = Invoke-ProductRename @PSBoundParameters
    if ($null -ne $outcome.Report) { [Console]::Out.Write($outcome.Report) }
    exit $outcome.ExitCode
}
