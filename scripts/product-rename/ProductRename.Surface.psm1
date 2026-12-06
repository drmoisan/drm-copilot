<#
.SYNOPSIS
    Surface table, claim and collision, exclusions, .dev/active resolution, move units, and
    marker validation of the product rename tool.

.DESCRIPTION
    Pure module of the product rename tool (issue #1250). It loads and validates
    scripts/product-rename/rename-surfaces.json (rules S1 to S6), classifies tracked paths into
    exactly one surface, decides the exclusion rules X1 to X8 and G1, resolves each .dev/active
    folder from its issue.md binding line (X-8), computes path-rename move units, and validates
    marker files. No function reads a file, runs a process, or reads the clock.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.Mapping.psm1') -ErrorAction Stop

$script:SurfaceName = [string[]]@('tool', 'runbook', 'extension', 'harness', 'python', 'push-down', 'release', 'residual')
$script:MarkerSurface = [string[]]@('extension', 'harness', 'python', 'push-down', 'release', 'residual')
$script:D1aGlob = [string[]]@('.dev/completed/**', '.dev/archive/**', '.dev/potential/promoted/**')
$script:MarkerKey = [string[]]@('schema_version', 'surface', 'exclude')

function Get-ProductRenameSurfaceName {
    <#
    .SYNOPSIS
        Return the eight surface names, or (-MarkerAllowed) the six names that may carry a marker.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param([switch] $MarkerAllowed)

    if ($MarkerAllowed) { return [string[]]$script:MarkerSurface.Clone() }
    return [string[]]$script:SurfaceName.Clone()
}

function Get-SurfaceInvalidError {
    param([string] $Rule, [string] $Detail)
    return (New-ProductRenameError -Code 'PRODUCT_RENAME_SURFACES_INVALID' -Detail "${Rule}: $Detail")
}

function Get-SurfaceProperty {
    # Read an optional JSON property under strict mode; a missing property yields $Default.
    param([object] $Object, [string] $Name, [object] $Default = $null)
    if ($Object.PSObject.Properties.Name -ccontains $Name) { return , $Object.$Name }
    return , $Default
}

function ConvertTo-SurfaceStringArray {
    # Validate a JSON value as an array of strings; $null when it is not one.
    param([object] $Value, [switch] $AllowEmpty)
    if ($Value -isnot [System.Array]) { return $null }
    $items = @($Value)
    if (-not $AllowEmpty -and $items.Count -eq 0) { return $null }
    foreach ($item in $items) { if ($item -isnot [string]) { return $null } }
    return , [string[]]$items
}

function Assert-SurfaceGlob {
    param([string[]] $Glob, [string] $Where)
    foreach ($single in $Glob) {
        if (-not (Test-ProductRenameGlobShape -Glob $single)) { throw (Get-SurfaceInvalidError -Rule 'S3' -Detail "glob '$single' in $Where is empty, holds '\', or is absolute") }
    }
}

function ConvertFrom-SurfaceRow {
    # Validate one surface object and return its normalized form (rules S1 to S4, S6).
    param([object] $Raw, [pscustomobject] $Mapping)

    if ($Raw -isnot [System.Management.Automation.PSCustomObject] -or (Get-SurfaceProperty -Object $Raw -Name 'name') -isnot [string]) { throw (Get-SurfaceInvalidError -Rule 'S1' -Detail 'a surface is not an object with a string name') }
    $name = [string]$Raw.name
    $lists = @{}
    foreach ($key in @('include', 'exclude', 'directory_renames')) {
        $list = ConvertTo-SurfaceStringArray -Value (Get-SurfaceProperty -Object $Raw -Name $key -Default @()) -AllowEmpty
        if ($null -eq $list) { throw (Get-SurfaceInvalidError -Rule 'S3' -Detail "$key of '$name' is not an array of strings") }
        Assert-SurfaceGlob -Glob $list -Where "$key of '$name'"
        $lists[$key] = $list
    }
    $pairs = [System.Collections.Generic.List[object]]::new()
    $rawPairs = Get-SurfaceProperty -Object $Raw -Name 'reference_rewrites' -Default @()
    foreach ($pair in $rawPairs) {
        if ($pair -isnot [System.Management.Automation.PSCustomObject] -or (Get-SurfaceProperty -Object $pair -Name 'from') -isnot [string] -or (Get-SurfaceProperty -Object $pair -Name 'to') -isnot [string]) { throw (Get-SurfaceInvalidError -Rule 'S4' -Detail "a reference_rewrites pair of '$name' is not an object with string from and to") }
        $expected = ConvertTo-ProductRenameMappedString -Value $pair.from -TokenSet $Mapping.BaseTokenSet
        if ($pair.from.Length -eq 0 -or $expected -cne $pair.to -or $expected -ceq $pair.from) { throw (Get-SurfaceInvalidError -Rule 'S4' -Detail "pair '$($pair.from)' of '$name' does not map to '$($pair.to)'") }
        $pairs.Add([pscustomobject]@{ From = [string]$pair.from; To = [string]$pair.to })
    }
    $follow = Get-SurfaceProperty -Object $Raw -Name 'reference_follow_through'
    if ($follow -isnot [bool]) { throw (Get-SurfaceInvalidError -Rule 'S6' -Detail "reference_follow_through of '$name' is missing or not boolean") }
    if ($follow -and ($lists['directory_renames'].Count -eq 0 -or $pairs.Count -eq 0)) { throw (Get-SurfaceInvalidError -Rule 'S6' -Detail "reference_follow_through is true on '$name' without directory_renames and reference_rewrites") }
    return [pscustomobject]@{
        Name                   = $name
        OwnerChild             = [string](Get-SurfaceProperty -Object $Raw -Name 'owner_child' -Default '')
        Invocable              = (Get-SurfaceProperty -Object $Raw -Name 'invocable') -eq $true
        Fallback               = (Get-SurfaceProperty -Object $Raw -Name 'fallback') -eq $true
        Include                = $lists['include']
        Exclude                = $lists['exclude']
        DirectoryRenames       = $lists['directory_renames']
        ReferenceFollowThrough = [bool]$follow
        ReferenceRewrites      = $pairs.ToArray()
        IncludeMatcher         = New-ProductRenameGlobMatcher -Glob $lists['include']
        ExcludeMatcher         = New-ProductRenameGlobMatcher -Glob $lists['exclude']
    }
}

function Assert-SurfaceSet {
    # Rules S1 and S2 over the surface list.
    param([object[]] $Surfaces)

    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($surface in $Surfaces) {
        if ($script:SurfaceName -cnotcontains $surface.Name) { throw (Get-SurfaceInvalidError -Rule 'S1' -Detail "unknown surface '$($surface.Name)'") }
        if (-not $seen.Add($surface.Name)) { throw (Get-SurfaceInvalidError -Rule 'S1' -Detail "duplicate surface '$($surface.Name)'") }
    }
    foreach ($name in $script:SurfaceName) {
        if (-not $seen.Contains($name)) { throw (Get-SurfaceInvalidError -Rule 'S1' -Detail "missing surface '$name'") }
    }
    $fallback = @($Surfaces | Where-Object { $_.Fallback })
    if ($fallback.Count -ne 1 -or $fallback[0].Name -cne 'residual') { throw (Get-SurfaceInvalidError -Rule 'S2' -Detail 'exactly one surface, residual, must have fallback true') }
    foreach ($surface in @($Surfaces | Where-Object { $_.Name -ceq 'tool' -or $_.Name -ceq 'runbook' })) {
        if ($surface.Invocable) { throw (Get-SurfaceInvalidError -Rule 'S2' -Detail "'$($surface.Name)' must not be invocable") }
    }
}

function ConvertTo-SurfaceOverride {
    # Rule S5 for folder_issue_overrides: values are positive integers or the string exclude.
    param([object] $Raw)

    $overrides = [System.Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
    if ($null -eq $Raw) { return , $overrides }
    if ($Raw -isnot [System.Management.Automation.PSCustomObject]) { throw (Get-SurfaceInvalidError -Rule 'S5' -Detail 'folder_issue_overrides is not an object') }
    foreach ($property in $Raw.PSObject.Properties) {
        $value = $property.Value
        $isNumber = ($value -is [int] -or $value -is [long]) -and $value -gt 0
        $isExclude = $value -is [string] -and $value -ceq 'exclude'
        if (-not ($isNumber -or $isExclude)) { throw (Get-SurfaceInvalidError -Rule 'S5' -Detail "override '$($property.Name)' is not a positive integer or 'exclude'") }
        $overrides[$property.Name] = $value
    }
    return , $overrides
}

function ConvertFrom-ProductRenameSurfaceJson {
    <#
    .SYNOPSIS
        Load and validate rename-surfaces.json text (rules S1 to S6) against the loaded mapping
        (rule S4); return the surfaces, the top-level lists, and compiled matchers.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $JsonText,
        [Parameter(Mandatory = $true)][pscustomobject] $Mapping
    )

    try {
        $raw = ConvertFrom-Json -InputObject $JsonText -ErrorAction Stop
    } catch {
        throw (Get-SurfaceInvalidError -Rule 'JSON' -Detail $_.Exception.Message)
    }
    if ($raw -isnot [System.Management.Automation.PSCustomObject]) { throw (Get-SurfaceInvalidError -Rule 'JSON' -Detail 'the file is not a JSON object') }
    $schema = Get-SurfaceProperty -Object $raw -Name 'schema_version'
    if (-not ($schema -is [int] -or $schema -is [long]) -or $schema -ne 1) { throw (Get-SurfaceInvalidError -Rule 'S1' -Detail 'schema_version is not 1') }
    $rawSurfaces = Get-SurfaceProperty -Object $raw -Name 'surfaces'
    if ($rawSurfaces -isnot [System.Array]) { throw (Get-SurfaceInvalidError -Rule 'S1' -Detail 'surfaces is not an array') }
    $mappingView = [pscustomobject]@{ BaseTokenSet = New-ProductRenameTokenSet -Entries @($Mapping.Entries | Where-Object { (Get-ProductRenameBaseForm) -ccontains $_.From }) }
    $surfaces = @(foreach ($item in $rawSurfaces) { ConvertFrom-SurfaceRow -Raw $item -Mapping $mappingView })
    Assert-SurfaceSet -Surfaces $surfaces

    $lists = @{}
    foreach ($key in @('epic_child_slugs', 'lock_files', 'permanent_exclusions')) {
        $list = ConvertTo-SurfaceStringArray -Value (Get-SurfaceProperty -Object $raw -Name $key)
        if ($null -eq $list) { throw (Get-SurfaceInvalidError -Rule 'S5' -Detail "$key is not a non-empty array of strings") }
        foreach ($item in $list) { if ($item.Length -eq 0) { throw (Get-SurfaceInvalidError -Rule 'S5' -Detail "$key holds an empty string") } }
        $lists[$key] = $list
    }
    Assert-SurfaceGlob -Glob $lists['lock_files'] -Where 'lock_files'
    Assert-SurfaceGlob -Glob $lists['permanent_exclusions'] -Where 'permanent_exclusions'
    $overrides = ConvertTo-SurfaceOverride -Raw (Get-SurfaceProperty -Object $raw -Name 'folder_issue_overrides')
    $runbook = Get-SurfaceProperty -Object $raw -Name 'runbook_path'
    if ($runbook -isnot [string] -or $lists['permanent_exclusions'] -cnotcontains $runbook) { throw (Get-SurfaceInvalidError -Rule 'S6' -Detail 'permanent_exclusions does not contain the runbook_path value') }
    $rawAdvisories = Get-SurfaceProperty -Object $raw -Name 'hash_coupled_advisories' -Default @()
    $advisories = @(foreach ($item in $rawAdvisories) {
            if ($item -isnot [System.Management.Automation.PSCustomObject] -or (Get-SurfaceProperty -Object $item -Name 'path') -isnot [string]) { throw (Get-SurfaceInvalidError -Rule 'S3' -Detail 'a hash_coupled_advisories entry has no string path') }
            Assert-SurfaceGlob -Glob @($item.path) -Where 'hash_coupled_advisories'
            [pscustomobject]@{ Path = [string]$item.path; Owner = [string](Get-SurfaceProperty -Object $item -Name 'owner' -Default ''); Note = [string](Get-SurfaceProperty -Object $item -Name 'note' -Default '') }
        })
    $areas = ConvertTo-SurfaceStringArray -Value (Get-SurfaceProperty -Object $raw -Name 'dev_areas_outside_d1a' -Default @()) -AllowEmpty
    if ($null -eq $areas) { throw (Get-SurfaceInvalidError -Rule 'S5' -Detail 'dev_areas_outside_d1a is not an array of strings') }

    $slugAlternation = @($lists['epic_child_slugs'] | ForEach-Object { [regex]::Escape($_) }) -join '|'
    return [pscustomobject]@{
        SchemaVersion         = 1
        Surfaces              = $surfaces
        LockFiles             = $lists['lock_files']
        PermanentExclusions   = $lists['permanent_exclusions']
        EpicChildSlugs        = $lists['epic_child_slugs']
        RunbookPath           = [string]$runbook
        FolderIssueOverrides  = $overrides
        HashCoupledAdvisories = $advisories
        DevAreasOutsideD1a    = $areas
        D1aMatcher            = New-ProductRenameGlobMatcher -Glob $script:D1aGlob
        PermanentMatcher      = New-ProductRenameGlobMatcher -Glob $lists['permanent_exclusions']
        LockMatcher           = New-ProductRenameGlobMatcher -Glob $lists['lock_files']
        EpicFolderRegex       = [regex]::new('\A(?:' + $slugAlternation + ')\z')
        EpicActiveRegex       = [regex]::new('\A\.dev/active/[0-9]+-(?:' + $slugAlternation + ')/')
        EpicPotentialRegex    = [regex]::new('\A\.dev/potential/[^/]*-(?:' + $slugAlternation + ')\.md\z')
    }
}

function Get-ProductRenameSurfaceRow {
    <#
    .SYNOPSIS
        Return the loaded surface object with a given name, or $null.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][string] $Name
    )

    foreach ($surface in $Config.Surfaces) { if ($surface.Name -ceq $Name) { return $surface } }
    return $null
}

function Get-ProductRenameClaimingSurface {
    <#
    .SYNOPSIS
        Return the non-fallback surfaces that claim a path, in table order.
    .DESCRIPTION
        A surface claims a path that matches one of its include globs and none of its exclude
        globs. An empty result means the fallback surface, residual, claims the path.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Path
    )

    return [string[]](Get-SurfaceClaim -Row $Config.Surfaces -Path $Path).ToArray()
}

function Get-SurfaceClaim {
    # The claim rule over the non-fallback rows, in table order; a simple function because the
    # surface map calls it once per tracked path.
    param([object[]] $Row, [string] $Path)
    $claims = [System.Collections.Generic.List[string]]::new()
    foreach ($single in $Row) {
        if ($single.Fallback -or $null -eq $single.IncludeMatcher) { continue }
        if ($single.IncludeMatcher.IsMatch($Path) -and ($null -eq $single.ExcludeMatcher -or -not $single.ExcludeMatcher.IsMatch($Path))) { $claims.Add($single.Name) }
    }
    return , $claims
}

function Get-ProductRenamePathSurface {
    <#
    .SYNOPSIS
        Return the one surface that claims a path: the first claim, or residual.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Path
    )

    $claims = @(Get-ProductRenameClaimingSurface -Config $Config -Path $Path)
    if ($claims.Count -eq 0) { return 'residual' }
    return $claims[0]
}

function Get-ProductRenameCollision {
    <#
    .SYNOPSIS
        Return one line '<path>: <surface>, <surface>[, ...]' per path two or more surfaces claim.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Path
    )

    return [string[]](Get-ProductRenameSurfaceMap -Config $Config -Path $Path).Collision
}

function Get-ProductRenameSurfaceMap {
    <#
    .SYNOPSIS
        Classify every path in one pass: Surface (path to surface; the first claim on a collision)
        and Collision (lines sorted by path, surfaces in ordinal order).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Path
    )

    $map = [System.Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
    $lines = [System.Collections.Generic.List[string]]::new()
    foreach ($single in $Path) {
        $claims = Get-SurfaceClaim -Row $Config.Surfaces -Path $single
        if ($claims.Count -eq 0) {
            $map[$single] = 'residual'
            continue
        }
        $map[$single] = $claims[0]
        if ($claims.Count -gt 1) {
            $sorted = [System.Collections.Generic.List[string]]::new($claims)
            $sorted.Sort([StringComparer]::Ordinal)
            $lines.Add("${single}: $($sorted -join ', ')")
        }
    }
    $lines.Sort([StringComparer]::Ordinal)
    return [pscustomobject]@{ Surface = $map; Collision = [string[]]$lines.ToArray() }
}

function Get-ProductRenameActiveFolderName {
    # The folder segment of a path directly under .dev/active/, or $null.
    param([string] $Path)
    if (-not $Path.StartsWith('.dev/active/', [System.StringComparison]::Ordinal)) { return $null }
    $rest = $Path.Substring(12)
    $slash = $rest.IndexOf('/')
    if ($slash -le 0) { return $null }
    return $rest.Substring(0, $slash)
}

function Get-ProductRenameExclusionRule {
    <#
    .SYNOPSIS
        Return the exclusion rule that removes a path, or $null.
    .DESCRIPTION
        Tool mode applies X1, X3, X4, X2, X5, and X6 (X7 is the in-file span mask). Guard mode
        applies X1, X3, X4, X5, X6, X8 (marker exclude globs), and G1 (every .dev/** path),
        and never consults X2. A .dev/active folder with no recorded decision is excluded by
        X2 (fail closed).
    .PARAMETER FolderDecision
        Tool mode: folder name to decision (include or exclude).
    .PARAMETER MarkerExcludeMatcher
        Guard mode: compiled marker exclude globs.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Path,
        [ValidateSet('Tool', 'Guard')][string] $Mode = 'Tool',
        [System.Collections.IDictionary] $FolderDecision = @{},
        [AllowNull()][regex] $MarkerExcludeMatcher = $null,
        [AllowEmptyString()][string] $Surface = ''
    )

    if ($Config.D1aMatcher.IsMatch($Path)) { return 'X1' }
    if ($Config.PermanentMatcher.IsMatch($Path)) { return 'X3' }
    if ($Config.EpicActiveRegex.IsMatch($Path) -or $Config.EpicPotentialRegex.IsMatch($Path)) { return 'X4' }
    if ($Mode -ceq 'Tool') {
        $folder = Get-ProductRenameActiveFolderName -Path $Path
        if ($null -ne $folder -and -not ($FolderDecision.Contains($folder) -and $FolderDecision[$folder] -ceq 'include')) { return 'X2' }
    }
    $owner = $Surface
    if ($owner.Length -eq 0) { $owner = Get-ProductRenamePathSurface -Config $Config -Path $Path }
    if ($owner -ceq 'tool' -or $owner -ceq 'runbook') { return 'X5' }
    if ($Config.LockMatcher.IsMatch($Path)) { return 'X6' }
    if ($Mode -ceq 'Guard') {
        if (Test-ProductRenameGlobMatcher -Matcher $MarkerExcludeMatcher -Path $Path) { return 'X8' }
        if ($Path.StartsWith('.dev/', [System.StringComparison]::Ordinal)) { return 'G1' }
    }
    return $null
}

function Get-ProductRenameActiveFolder {
    <#
    .SYNOPSIS
        Return the distinct directories directly under .dev/active/ that hold a tracked path,
        in ordinal order.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Path)

    $folders = [System.Collections.Generic.SortedSet[string]]::new([StringComparer]::Ordinal)
    foreach ($single in $Path) {
        $folder = Get-ProductRenameActiveFolderName -Path $single
        if ($null -ne $folder) { [void]$folders.Add($folder) }
    }
    return [string[]]@($folders)
}

function Get-ProductRenameFolderBinding {
    <#
    .SYNOPSIS
        Resolve a .dev/active folder through steps 1 to 3 of ### .dev/active Resolution.
    .DESCRIPTION
        Step 1 is the folder_issue_overrides entry; step 2 reads the binding lines of issue.md
        (the folder name is never parsed); step 3 rejects two different bound numbers. A folder
        that needs a lookup has State PENDING and its Issue set. -IssueBytes is $null when
        .dev/active/<folder>/issue.md does not exist.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][string] $Folder,
        [AllowNull()][byte[]] $IssueBytes
    )

    $binding = [pscustomobject]@{ Folder = $Folder; Issue = $null; State = 'UNRESOLVED'; Decision = 'exclude'; Reason = 'unresolved' }
    if ($Config.FolderIssueOverrides.ContainsKey($Folder)) {
        $override = $Config.FolderIssueOverrides[$Folder]
        if ($override -is [string]) {
            $binding.Reason = 'override'
            return $binding
        }
        $binding.Issue = [long]$override
        $binding.State = 'PENDING'
        return $binding
    }
    if ($null -eq $IssueBytes) { return $binding }
    $decision = Get-ProductRenameTextDecision -Bytes $IssueBytes
    if ($decision.Status -cne 'TEXT') { return $binding }
    $numbers = [System.Collections.Generic.SortedSet[long]]::new()
    foreach ($line in $decision.Text.Split([char]10)) {
        $trimmed = $line.TrimEnd([char]13).TrimEnd(' ', [char]13)
        $match = [regex]::Match($trimmed, '\A(?:- )?Issue: #([1-9][0-9]*)\z')
        if ($match.Success) { [void]$numbers.Add([long]$match.Groups[1].Value) }
    }
    if ($numbers.Count -eq 0) { return $binding }
    if ($numbers.Count -gt 1) {
        $binding.State = 'MISMATCH'
        $binding.Reason = 'mismatch'
        return $binding
    }
    $binding.Issue = $numbers.Min
    $binding.State = 'PENDING'
    return $binding
}

function Get-ProductRenameLookupIssue {
    <#
    .SYNOPSIS
        Return each distinct issue number that needs a lookup, once, in ascending order.
    #>
    [CmdletBinding()]
    [OutputType([long[]])]
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]] $Binding)

    $issues = [System.Collections.Generic.SortedSet[long]]::new()
    foreach ($single in $Binding) {
        if ($single.State -ceq 'PENDING') { [void]$issues.Add([long]$single.Issue) }
    }
    return [long[]]@($issues)
}

function ConvertFrom-ProductRenameLookupResult {
    <#
    .SYNOPSIS
        Map a gh issue view result to OPEN, CLOSED, or LOOKUP_FAILED.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][int] $ExitCode,
        [AllowNull()][AllowEmptyString()][string] $Output
    )

    if ($ExitCode -ne 0 -or [string]::IsNullOrWhiteSpace($Output)) { return 'LOOKUP_FAILED' }
    try {
        $parsed = ConvertFrom-Json -InputObject $Output -ErrorAction Stop
    } catch {
        return 'LOOKUP_FAILED'
    }
    if ($parsed -isnot [System.Management.Automation.PSCustomObject] -or $parsed.PSObject.Properties.Name -cnotcontains 'state') { return 'LOOKUP_FAILED' }
    if ($parsed.state -ceq 'OPEN' -or $parsed.state -ceq 'CLOSED') { return [string]$parsed.state }
    return 'LOOKUP_FAILED'
}

function Complete-ProductRenameFolderBinding {
    <#
    .SYNOPSIS
        Apply steps 4 and 5: the looked-up state, then the epic-child rule.
    .PARAMETER LookupState
        Issue number to OPEN, CLOSED, or LOOKUP_FAILED.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][pscustomobject] $Binding,
        [Parameter(Mandatory = $true)][System.Collections.IDictionary] $LookupState
    )

    $result = [pscustomobject]@{ Folder = $Binding.Folder; Issue = $Binding.Issue; State = $Binding.State; Decision = $Binding.Decision; Reason = $Binding.Reason }
    if ($result.State -ceq 'PENDING') {
        $state = 'LOOKUP_FAILED'
        if ($LookupState.Contains([long]$result.Issue)) { $state = [string]$LookupState[[long]$result.Issue] }
        $result.State = $state
        switch ($state) {
            'OPEN' { $result.Decision = 'include'; $result.Reason = 'open' }
            'CLOSED' { $result.Decision = 'exclude'; $result.Reason = 'closed' }
            default { $result.Decision = 'exclude'; $result.Reason = 'lookup-failed' }
        }
    }
    $slug = [regex]::Match($result.Folder, '\A[0-9]+-(.+)\z')
    if ($slug.Success -and $Config.EpicFolderRegex.IsMatch($slug.Groups[1].Value)) {
        $result.Decision = 'exclude'
        $result.Reason = 'epic-child'
    }
    return $result
}

function Get-ProductRenameMoveUnit {
    <#
    .SYNOPSIS
        Compute the path-rename move units of a set of paths (### Path Renames).
    .DESCRIPTION
        Every path segment that holds a token gives a unit: the prefix ending at that segment,
        renamed in place to the mapped segment. A path with one token segment therefore has one
        unit ending at its shallowest token segment, whose target is the mapping applied to the
        source. A directory unit is planned only when the selected surface's directory_renames
        names it; one named by another surface, or by none, is deferred-to-owner:<surface>
        (residual for none, decision TG-D20). Units sort by segment count descending, then
        ordinally. -Surface '*' plans every named directory (dry run without -Surface); a path
        an exclusion rule removes (with -FolderDecision) gives no unit.
    #>
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Path,
        [Parameter(Mandatory = $true)][string] $Surface,
        [Parameter(Mandatory = $true)][pscustomobject] $TokenSet,
        [System.Collections.IDictionary] $FolderDecision = @{}
    )

    $owners = [System.Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
    foreach ($row in $Config.Surfaces) { foreach ($directory in $row.DirectoryRenames) { $owners[$directory] = $row.Name } }
    $units = [System.Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
    foreach ($single in $Path) {
        if ($null -eq $TokenSet.Regex -or -not $TokenSet.Regex.IsMatch($single)) { continue }
        if ($null -ne (Get-ProductRenameExclusionRule -Config $Config -Path $single -FolderDecision $FolderDecision)) { continue }
        $segments = $single.Split('/')
        for ($index = 0; $index -lt $segments.Count; $index++) {
            if (-not $TokenSet.Regex.IsMatch($segments[$index])) { continue }
            $old = ($segments[0..$index]) -join '/'
            if ($units.ContainsKey($old)) { continue }
            $parent = ''
            if ($index -gt 0) { $parent = (($segments[0..($index - 1)]) -join '/') + '/' }
            $isFile = $index -eq $segments.Count - 1
            $status = 'planned'
            if (-not $isFile) {
                $owner = 'residual'
                if ($owners.ContainsKey($old)) { $owner = $owners[$old] }
                if (-not ($owners.ContainsKey($old) -and ($Surface -ceq '*' -or $owner -ceq $Surface))) { $status = "deferred-to-owner:$owner" }
            }
            $units[$old] = [pscustomobject]@{
                Old          = $old
                New          = $parent + (ConvertTo-ProductRenameMappedString -Value $segments[$index] -TokenSet $TokenSet)
                Unit         = $(if ($isFile) { 'file' } else { 'directory' })
                Status       = $status
                SegmentCount = $index + 1
            }
        }
    }
    $list = [System.Collections.Generic.List[object]]::new($units.Values)
    $list.Sort([System.Comparison[object]] {
            param($left, $right)
            if ($left.SegmentCount -ne $right.SegmentCount) { return $right.SegmentCount.CompareTo($left.SegmentCount) }
            return [string]::CompareOrdinal($left.Old, $right.Old)
        })
    return , $list.ToArray()
}

function Get-MarkerInvalidError {
    param([string] $MarkerPath, [string] $Rule)
    return (New-ProductRenameError -Code 'PRODUCT_RENAME_MARKER_INVALID' -Detail "${MarkerPath}: $Rule")
}

function Test-ProductRenameMarker {
    <#
    .SYNOPSIS
        Validate one file under scripts/product-rename/enforced/ (### Marker Files).
    .DESCRIPTION
        Returns $null for .gitkeep, and otherwise an object with Surface, IsFull, and Exclude;
        a broken rule throws PRODUCT_RENAME_MARKER_INVALID: <marker path>: <rule>. -TrackedPath
        is the tracked path list that the exclude claim rule checks.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Config,
        [Parameter(Mandatory = $true)][string] $MarkerPath,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][byte[]] $Bytes,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $TrackedPath
    )

    $fileName = $MarkerPath.Substring($MarkerPath.LastIndexOf('/') + 1)
    if ($fileName -ceq '.gitkeep') { return $null }
    if (-not $fileName.EndsWith('.json', [System.StringComparison]::Ordinal)) { throw (Get-MarkerInvalidError -MarkerPath $MarkerPath -Rule 'not a .gitkeep or .json file') }
    $stem = $fileName.Substring(0, $fileName.Length - 5)
    if ($stem -cne 'full' -and $script:MarkerSurface -cnotcontains $stem) { throw (Get-MarkerInvalidError -MarkerPath $MarkerPath -Rule "stem '$stem' is not a marker-allowed surface") }
    $decision = Get-ProductRenameTextDecision -Bytes $Bytes
    $raw = $null
    if ($decision.Status -ceq 'TEXT') {
        try { $raw = ConvertFrom-Json -InputObject $decision.Text -ErrorAction Stop } catch { $raw = $null }
    }
    if ($raw -isnot [System.Management.Automation.PSCustomObject]) { throw (Get-MarkerInvalidError -MarkerPath $MarkerPath -Rule 'not valid JSON object') }
    foreach ($name in $raw.PSObject.Properties.Name) {
        if ($script:MarkerKey -cnotcontains $name) { throw (Get-MarkerInvalidError -MarkerPath $MarkerPath -Rule "unknown key '$name'") }
    }
    $schema = Get-SurfaceProperty -Object $raw -Name 'schema_version'
    if (-not ($schema -is [int] -or $schema -is [long]) -or $schema -ne 1) { throw (Get-MarkerInvalidError -MarkerPath $MarkerPath -Rule 'schema_version is not 1') }
    $surface = Get-SurfaceProperty -Object $raw -Name 'surface'
    if ($surface -isnot [string] -or $surface -cne $stem) { throw (Get-MarkerInvalidError -MarkerPath $MarkerPath -Rule 'surface differs from the file stem') }
    $exclude = [string[]]@()
    if ($raw.PSObject.Properties.Name -ccontains 'exclude') {
        if ($stem -ceq 'full') { throw (Get-MarkerInvalidError -MarkerPath $MarkerPath -Rule 'exclude is not permitted in full.json') }
        $exclude = ConvertTo-SurfaceStringArray -Value $raw.exclude -AllowEmpty
        if ($null -eq $exclude) { throw (Get-MarkerInvalidError -MarkerPath $MarkerPath -Rule 'exclude is not an array of strings') }
        foreach ($glob in $exclude) {
            $matcher = New-ProductRenameGlobMatcher -Glob @($glob)
            foreach ($tracked in $TrackedPath) {
                if ($matcher.IsMatch($tracked) -and (Get-ProductRenamePathSurface -Config $Config -Path $tracked) -cne $stem) { throw (Get-MarkerInvalidError -MarkerPath $MarkerPath -Rule "exclude glob '$glob' matches '$tracked' outside surface '$stem'") }
            }
        }
    }
    return [pscustomobject]@{ Surface = $stem; IsFull = $stem -ceq 'full'; Exclude = $exclude }
}

function ConvertFrom-ProductRenameTrackedList {
    <#
    .SYNOPSIS
        Split `git ls-files -z` output into paths, or (-Stage) `git ls-files -s -z` output into
        a path to mode dictionary.
    #>
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Output,
        [switch] $Stage
    )

    $records = @($Output.Split([char]0) | ForEach-Object { $_.TrimStart([char]10, [char]13) } | Where-Object { $_.Length -gt 0 })
    if (-not $Stage) { return , [string[]]$records }
    $modes = [System.Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
    foreach ($record in $records) {
        $tab = $record.IndexOf([char]9)
        if ($tab -lt 0) { continue }
        $modes[$record.Substring($tab + 1)] = $record.Substring(0, $record.IndexOf(' '))
    }
    return , $modes
}

function Import-ProductRenameData {
    <#
    .SYNOPSIS
        Load both data files from their bytes ($null when missing): the mapping (M1 to M6),
        then the surfaces (S1 to S6).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()][byte[]] $MappingBytes,
        [AllowNull()][byte[]] $SurfaceBytes
    )

    $mappingText = ''
    if ($null -ne $MappingBytes) { $mappingText = [string](Get-ProductRenameTextDecision -Bytes $MappingBytes).Text }
    $mapping = ConvertFrom-ProductRenameMappingJson -JsonText $mappingText
    $surfaceText = ''
    if ($null -ne $SurfaceBytes) { $surfaceText = [string](Get-ProductRenameTextDecision -Bytes $SurfaceBytes).Text }
    $config = ConvertFrom-ProductRenameSurfaceJson -JsonText $surfaceText -Mapping $mapping
    return [pscustomobject]@{ Mapping = $mapping; Config = $config }
}

Export-ModuleMember -Function `
    ConvertFrom-ProductRenameTrackedList, `
    Import-ProductRenameData, `
    Get-ProductRenameSurfaceName, `
    ConvertFrom-ProductRenameSurfaceJson, `
    Get-ProductRenameSurfaceRow, `
    Get-ProductRenameClaimingSurface, `
    Get-ProductRenamePathSurface, `
    Get-ProductRenameCollision, `
    Get-ProductRenameSurfaceMap, `
    Get-ProductRenameExclusionRule, `
    Get-ProductRenameActiveFolder, `
    Get-ProductRenameFolderBinding, `
    Get-ProductRenameLookupIssue, `
    ConvertFrom-ProductRenameLookupResult, `
    Complete-ProductRenameFolderBinding, `
    Get-ProductRenameMoveUnit, `
    Test-ProductRenameMarker
