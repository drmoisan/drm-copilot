<#
.SYNOPSIS
    Mapping table, protected spans, token rewrite, and byte decisions of the product rename tool.

.DESCRIPTION
    Pure module of the product rename tool (issue #1250). It loads and validates
    scripts/product-rename/rename-mapping.json (rules M1 to M7), masks protected spans with
    their paths and line_contains qualifiers, finds and rewrites old-name tokens (ordinal,
    case-sensitive, longest match first), and decides how a file's bytes are handled
    (BINARY, UNSUPPORTED_ENCODING, NOT_UTF8, SYMLINK, or decoded text with an optional UTF-8
    BOM). Every function is pure: no filesystem, process, network, or clock access. Bytes come
    in and go out as arrays; the entry scripts own all I/O.

    Glob matching uses the vocabulary of .claude/lib/blast-radius/BlastRadiusGlob.psm1
    (Test-GlobMatch). The bulk matcher New-ProductRenameGlobMatcher builds one alternation from
    the same per-glob translation that Test-GlobMatch compiles, so its verdicts are identical.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:BlastRadiusGlobModule = Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '../../.claude/lib/blast-radius/BlastRadiusGlob.psm1') -PassThru -ErrorAction Stop

# The eight base spellings of the old name (rule M1). Every mapping `from` contains one of them.
$script:ProductRenameBaseForm = [string[]]@('drm-copilot', 'drm_copilot', 'drmCopilot', 'DrmCopilot', 'drmcopilot', 'DRM_COPILOT', 'DRM-COPILOT', 'DRM Copilot')

$script:ProductRenameSpanKey = [string[]]@('kind', 'value', 'paths', 'line_contains')

function New-ProductRenameError {
    <#
    .SYNOPSIS
        Build the exception that carries one named error line.
    .PARAMETER Code
        The named error code, for example PRODUCT_RENAME_MAPPING_INVALID.
    .PARAMETER Detail
        The detail text after the code.
    .PARAMETER Line
        Optional complete error lines that replace the single '<CODE>: <detail>' line, for a
        named error that reports several lines (collisions, applied moves).
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory builder that changes no state.')]
    [CmdletBinding()]
    [OutputType([System.Management.Automation.ErrorRecord])]
    param(
        [Parameter(Mandatory = $true)][string] $Code,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Detail,
        [string[]] $Line = @()
    )

    $exception = [System.InvalidOperationException]::new("${Code}: $Detail")
    $exception.Data['ProductRenameCode'] = $Code
    $lines = $Line
    if ($lines.Count -eq 0) { $lines = [string[]]@("${Code}: $Detail") }
    $exception.Data['ProductRenameLines'] = $lines
    return [System.Management.Automation.ErrorRecord]::new($exception, $Code, [System.Management.Automation.ErrorCategory]::InvalidData, $null)
}

function Get-ProductRenameBaseForm {
    <#
    .SYNOPSIS
        Return the eight base spellings of the old name (rule M1).
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param()

    return [string[]]$script:ProductRenameBaseForm.Clone()
}

function Test-ProductRenameGlobShape {
    <#
    .SYNOPSIS
        Report whether a glob satisfies rule S3: non-empty, `/` separators, not absolute.
    .PARAMETER Glob
        The glob to check.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory = $true)][AllowEmptyString()][AllowNull()][object] $Glob)

    if ($Glob -isnot [string] -or $Glob.Length -eq 0) { return $false }
    if ($Glob.Contains('\')) { return $false }
    if ($Glob.StartsWith('/', [System.StringComparison]::Ordinal)) { return $false }
    if ($Glob -cmatch '^[A-Za-z]:') { return $false }
    return $true
}

function New-ProductRenameGlobMatcher {
    <#
    .SYNOPSIS
        Compile a set of globs into one whole-string regex with Test-GlobMatch semantics.
    .DESCRIPTION
        Each glob is translated by the BlastRadiusGlob module's own translator, the one
        Test-GlobMatch compiles, and the translations are joined as an anchored alternation, so a
        path matches the result exactly when Test-GlobMatch matches it against one of the globs.
        An empty set yields $null, which matches nothing.
    .PARAMETER Glob
        The globs to compile.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory builder that changes no state.')]
    [CmdletBinding()]
    [OutputType([regex])]
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Glob)

    if ($Glob.Count -eq 0) { return $null }
    $parts = & $script:BlastRadiusGlobModule {
        param([string[]] $Patterns)
        foreach ($pattern in $Patterns) { '(?:' + (ConvertTo-GlobRegexText -Pattern $pattern) + ')' }
    } $Glob
    return [regex]::new('\A(?:' + (@($parts) -join '|') + ')\z', [System.Text.RegularExpressions.RegexOptions]::CultureInvariant)
}

function Test-ProductRenameGlobMatcher {
    <#
    .SYNOPSIS
        Report whether a compiled glob matcher matches a path; a $null matcher matches nothing.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [AllowNull()][regex] $Matcher,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Path
    )

    if ($null -eq $Matcher) { return $false }
    return $Matcher.IsMatch($Path)
}

function New-ProductRenameTokenSet {
    <#
    .SYNOPSIS
        Build the token matcher for a set of from/to pairs.
    .DESCRIPTION
        The pairs are sorted by `from` length descending, then ordinally, and joined into one
        ordinal alternation. .NET tries alternatives in order at the leftmost position, so each
        match is the longest `from` that starts there, and scanning continues after it: the
        rewrite algorithm of the spec. The input order does not change the result.
    .PARAMETER Entries
        Objects with From and To properties.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory builder that changes no state.')]
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]] $Entries)

    $order = [System.Collections.Generic.List[string]]::new()
    $target = [System.Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
    foreach ($entry in $Entries) {
        if (-not $target.ContainsKey([string]$entry.From)) {
            $order.Add([string]$entry.From)
            $target[[string]$entry.From] = [string]$entry.To
        }
    }
    $sorted = [System.Collections.Generic.List[string]]::new($order)
    $sorted.Sort([System.Comparison[string]] {
            param([string] $left, [string] $right)
            if ($left.Length -ne $right.Length) { return $right.Length.CompareTo($left.Length) }
            return [string]::CompareOrdinal($left, $right)
        })
    $regex = $null
    if ($sorted.Count -gt 0) {
        $alternation = @($sorted | ForEach-Object { [regex]::Escape($_) }) -join '|'
        $regex = [regex]::new($alternation, [System.Text.RegularExpressions.RegexOptions]::CultureInvariant)
    }
    return [pscustomobject]@{
        Order  = [string[]]$order.ToArray()
        Target = $target
        Regex  = $regex
    }
}

function ConvertTo-ProductRenameMappedString {
    <#
    .SYNOPSIS
        Apply a token set to a string with no protected span (paths, M2, S4).
    .PARAMETER Value
        The string to rewrite.
    .PARAMETER TokenSet
        A token set from New-ProductRenameTokenSet.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Value,
        [Parameter(Mandatory = $true)][pscustomobject] $TokenSet
    )

    if ($null -eq $TokenSet.Regex) { return $Value }
    $targets = $TokenSet.Target
    return $TokenSet.Regex.Replace($Value, [System.Text.RegularExpressions.MatchEvaluator] { param($match) $targets[$match.Value] })
}

function Test-ProductRenameSpanPath {
    <#
    .SYNOPSIS
        Report whether a protected span applies in a file path (its `paths` qualifier).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Span,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Path
    )

    if ($null -eq $Span.Paths) { return $true }
    foreach ($glob in $Span.Paths) {
        if (Test-GlobMatch -Pattern $glob -Candidate $Path) { return $true }
    }
    return $false
}

function Get-ProductRenameLineText {
    # The LF-delimited line holding a character index, with a CR before the LF removed.
    param([string] $Text, [int] $Index)

    $start = 0
    if ($Index -gt 0) { $start = $Text.LastIndexOf([char]10, $Index - 1) + 1 }
    $end = $Text.IndexOf([char]10, $Index)
    if ($end -lt 0) { $end = $Text.Length }
    $line = $Text.Substring($start, $end - $start)
    if ($line.EndsWith([string][char]13, [System.StringComparison]::Ordinal)) { $line = $line.Substring(0, $line.Length - 1) }
    return $line
}

function Get-ProductRenameMaskRange {
    <#
    .SYNOPSIS
        Return the character ranges a file's protected spans mask (rule X7).
    .DESCRIPTION
        Each applicable span masks every ordinal occurrence of its value. A `paths` qualifier
        limits the span to matching files; a `line_contains` qualifier limits it to occurrences
        on a line that contains the qualifier, compared ordinally ignoring case (TG-D13).
    .PARAMETER Text
        The decoded file text.
    .PARAMETER Path
        The repository-relative path of the file.
    .PARAMETER Spans
        The loaded protected spans.
    .OUTPUTS
        System.Object[]. Pairs of [start, end) indexes.
    #>
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Path,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]] $Spans
    )

    $ranges = [System.Collections.Generic.List[object]]::new()
    foreach ($span in $Spans) {
        if (-not (Test-ProductRenameSpanPath -Span $span -Path $Path)) { continue }
        $index = $Text.IndexOf([string]$span.Value, [System.StringComparison]::Ordinal)
        while ($index -ge 0) {
            $applies = $true
            if ($null -ne $span.LineContains) {
                $line = Get-ProductRenameLineText -Text $Text -Index $index
                $applies = $line.IndexOf([string]$span.LineContains, [System.StringComparison]::OrdinalIgnoreCase) -ge 0
            }
            if ($applies) { $ranges.Add([int[]]@($index, ($index + $span.Value.Length))) }
            $index = $Text.IndexOf([string]$span.Value, $index + 1, [System.StringComparison]::Ordinal)
        }
    }
    return , $ranges.ToArray()
}

function Find-ProductRenameOccurrence {
    <#
    .SYNOPSIS
        Find the token occurrences of a text that no protected span masks.
    .DESCRIPTION
        Tokens are matched longest first, left to right. A token that overlaps a masked range is
        left unchanged and is not returned.
    .PARAMETER Text
        The decoded file text.
    .PARAMETER Path
        The repository-relative path of the file.
    .PARAMETER TokenSet
        A token set from New-ProductRenameTokenSet.
    .PARAMETER Spans
        The loaded protected spans.
    .OUTPUTS
        System.Object[]. Objects with Index, Length, From, and To.
    #>
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Path,
        [Parameter(Mandatory = $true)][pscustomobject] $TokenSet,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]] $Spans
    )

    # Raw matches: the alternation is ordered longest first, so each is the longest token at its
    # position, left to right and non-overlapping.
    if ($null -eq $TokenSet.Regex -or $Text.Length -eq 0) { return , @() }
    $tokenMatches = $TokenSet.Regex.Matches($Text)
    if ($tokenMatches.Count -eq 0) { return , @() }
    $ranges = Get-ProductRenameMaskRange -Text $Text -Path $Path -Spans $Spans
    $found = [System.Collections.Generic.List[object]]::new()
    foreach ($match in $tokenMatches) {
        $end = $match.Index + $match.Length
        $masked = $false
        foreach ($range in $ranges) {
            if ($match.Index -lt $range[1] -and $range[0] -lt $end) { $masked = $true; break }
        }
        if (-not $masked) {
            $found.Add([pscustomobject]@{ Index = $match.Index; Length = $match.Length; From = $match.Value; To = $TokenSet.Target[$match.Value] })
        }
    }
    return , $found.ToArray()
}

function Invoke-ProductRenameRewrite {
    <#
    .SYNOPSIS
        Rewrite a text's unmasked token occurrences and count them per `from`.
    .PARAMETER Text
        The decoded file text.
    .PARAMETER Path
        The repository-relative path of the file.
    .PARAMETER TokenSet
        A token set from New-ProductRenameTokenSet.
    .PARAMETER Spans
        The loaded protected spans.
    .OUTPUTS
        PSCustomObject with Text, Changed, Total, and Counts (ordered: `from` to count, in the
        token set's input order, occurrences only; keys compare ordinally, so case variants are
        counted separately).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Path,
        [Parameter(Mandatory = $true)][pscustomobject] $TokenSet,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]] $Spans
    )

    $occurrences = Find-ProductRenameOccurrence -Text $Text -Path $Path -TokenSet $TokenSet -Spans $Spans
    $tally = [System.Collections.Generic.Dictionary[string, int]]::new([StringComparer]::Ordinal)
    $builder = [System.Text.StringBuilder]::new($Text.Length)
    $position = 0
    foreach ($occurrence in $occurrences) {
        [void]$builder.Append($Text, $position, $occurrence.Index - $position)
        [void]$builder.Append($occurrence.To)
        $position = $occurrence.Index + $occurrence.Length
        $current = 0
        [void]$tally.TryGetValue($occurrence.From, [ref]$current)
        $tally[$occurrence.From] = $current + 1
    }
    [void]$builder.Append($Text, $position, $Text.Length - $position)
    $counts = [System.Collections.Specialized.OrderedDictionary]::new([System.StringComparer]::Ordinal)
    foreach ($from in $TokenSet.Order) {
        if ($tally.ContainsKey($from)) { $counts[$from] = $tally[$from] }
    }
    return [pscustomobject]@{
        Text    = $builder.ToString()
        Changed = $occurrences.Count -gt 0
        Total   = $occurrences.Count
        Counts  = $counts
    }
}

function Get-ProductRenameTextDecision {
    <#
    .SYNOPSIS
        Decide how a file's bytes are handled (### Encoding and Bytes).
    .DESCRIPTION
        Mode 120000 is SYMLINK; a UTF-16 BOM is UNSUPPORTED_ENCODING (checked before the NUL
        rule, because UTF-16 text holds NUL bytes); a NUL in the first 8000 bytes is BINARY; a
        UTF-8 BOM is removed; a strict UTF-8 decode failure is NOT_UTF8; otherwise TEXT.
    .PARAMETER Bytes
        The file bytes.
    .PARAMETER Mode
        The git index mode of the file, for example 100644.
    .OUTPUTS
        PSCustomObject with Status, Text, and HasBom.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][byte[]] $Bytes,
        [string] $Mode = '100644'
    )

    $status = 'TEXT'
    $text = $null
    $hasBom = $false
    if ($Mode -ceq '120000') {
        $status = 'SYMLINK'
    } elseif ($Bytes.Length -ge 2 -and (($Bytes[0] -eq 0xFF -and $Bytes[1] -eq 0xFE) -or ($Bytes[0] -eq 0xFE -and $Bytes[1] -eq 0xFF))) {
        $status = 'UNSUPPORTED_ENCODING'
    } elseif ([System.Array]::IndexOf($Bytes, [byte]0, 0, [System.Math]::Min($Bytes.Length, 8000)) -ge 0) {
        $status = 'BINARY'
    } else {
        $offset = 0
        if ($Bytes.Length -ge 3 -and $Bytes[0] -eq 0xEF -and $Bytes[1] -eq 0xBB -and $Bytes[2] -eq 0xBF) {
            $hasBom = $true
            $offset = 3
        }
        try {
            $text = [System.Text.UTF8Encoding]::new($false, $true).GetString($Bytes, $offset, $Bytes.Length - $offset)
        } catch [System.Text.DecoderFallbackException] {
            $status = 'NOT_UTF8'
            $hasBom = $false
        }
    }
    return [pscustomobject]@{ Status = $status; Text = $text; HasBom = $hasBom }
}

function ConvertTo-ProductRenameFileByte {
    <#
    .SYNOPSIS
        Encode text as UTF-8 bytes, restoring a UTF-8 BOM when the source had one.
    .OUTPUTS
        System.Byte[], returned unenumerated.
    #>
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text,
        [switch] $HasBom
    )

    $body = [System.Text.UTF8Encoding]::new($false).GetBytes($Text)
    if (-not $HasBom) { return , $body }
    $result = [byte[]]::new($body.Length + 3)
    $result[0] = 0xEF; $result[1] = 0xBB; $result[2] = 0xBF
    [System.Array]::Copy($body, 0, $result, 3, $body.Length)
    return , $result
}

function Test-ProductRenameIntegerValue {
    # True for a JSON integer (Int32 or Int64), never for a boolean, double, or string.
    param([AllowNull()][object] $Value)
    return ($Value -is [int] -or $Value -is [long])
}

function Test-ProductRenameLineBreak {
    param([AllowNull()][string] $Value)
    return ($null -ne $Value -and ($Value.Contains([string][char]13) -or $Value.Contains([string][char]10)))
}

function ConvertFrom-ProductRenameSpanObject {
    # Validate one protected span (rule M6) and return its normalized form.
    param([object] $Raw, [string[]] $From, [int] $Position)

    if ($Raw -isnot [System.Management.Automation.PSCustomObject]) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M6: span $Position is not an object") }
    $names = @($Raw.PSObject.Properties.Name)
    foreach ($name in $names) {
        if ($script:ProductRenameSpanKey -cnotcontains $name) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M6: span $Position has unknown key '$name'") }
    }
    if ($names -cnotcontains 'kind' -or $Raw.kind -isnot [string] -or $Raw.kind -cne 'literal') { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M6: span $Position kind is not 'literal'") }
    if ($names -cnotcontains 'value' -or $Raw.value -isnot [string] -or $Raw.value.Length -eq 0 -or (Test-ProductRenameLineBreak -Value $Raw.value)) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M6: span $Position value is empty or holds a line break") }
    $holdsFrom = $false
    foreach ($single in $From) {
        if ($Raw.value.Contains($single)) { $holdsFrom = $true; break }
    }
    if (-not $holdsFrom) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M6: span $Position value '$($Raw.value)' holds no mapping from") }
    $paths = $null
    if ($names -ccontains 'paths') {
        $paths = @($Raw.paths)
        if ($Raw.paths -isnot [System.Array] -or $paths.Count -eq 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M6: span $Position paths is not a non-empty array") }
        foreach ($glob in $paths) {
            if (-not (Test-ProductRenameGlobShape -Glob $glob)) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M6: span $Position paths glob '$glob' breaks S3") }
        }
        $paths = [string[]]$paths
    }
    $lineContains = $null
    if ($names -ccontains 'line_contains') {
        if ($Raw.line_contains -isnot [string] -or $Raw.line_contains.Length -eq 0 -or (Test-ProductRenameLineBreak -Value $Raw.line_contains)) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M6: span $Position line_contains is empty or holds a line break") }
        $lineContains = [string]$Raw.line_contains
    }
    return [pscustomobject]@{ Value = [string]$Raw.value; Paths = $paths; LineContains = $lineContains }
}

function ConvertFrom-ProductRenameScopeMove {
    # Validate the optional top-level scope_moves list (rule M7) and return its moves (From, To).
    # Absent: no scope move is allowed. Each item is an object with string from and to, each a scope
    # prefix such as '@name/'; from values are unique and differ from their to.
    param([object] $Raw, [string[]] $Names)

    $moves = [System.Collections.Generic.List[object]]::new()
    if ($Names -cnotcontains 'scope_moves') { return , $moves.ToArray() }
    if ($Raw.scope_moves -isnot [System.Array]) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail 'M7: scope_moves is not an array') }
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $position = 0
    foreach ($item in $Raw.scope_moves) {
        $position++
        if ($item -isnot [System.Management.Automation.PSCustomObject]) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M7: scope move $position is not an object") }
        $itemNames = @($item.PSObject.Properties.Name)
        foreach ($key in @('from', 'to')) {
            if ($itemNames -cnotcontains $key -or $item.$key -isnot [string]) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M7: scope move $position $key is missing or not a string") }
            if ($item.$key -cnotmatch '\A@[a-z0-9][a-z0-9._-]*/\z') { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M7: scope move $position $key '$($item.$key)' is not a scope prefix") }
        }
        if (-not $seen.Add($item.from)) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M7: duplicate scope move from '$($item.from)'") }
        if ($item.from -ceq $item.to) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M7: scope move $position from equals its to '$($item.to)'") }
        $moves.Add([pscustomobject]@{ From = [string]$item.from; To = [string]$item.to })
    }
    return , $moves.ToArray()
}

function Assert-ProductRenameMappingEntry {
    # Rules M1, M5, M3, and M2 over the entry list, in that order. M2 applies a declared scope move
    # (rule M7) to the base-form rewrite when the rewrite starts with the move's from (ordinal).
    param([object[]] $Entries, [object[]] $ScopeMoves = @())

    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($entry in $Entries) {
        if ($entry.From.Length -eq 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail 'M1: an entry has an empty from') }
        if (-not $seen.Add($entry.From)) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M1: duplicate from '$($entry.From)'") }
        $base = @($script:ProductRenameBaseForm | Where-Object { $entry.From.Contains($_) })
        if ($base.Count -eq 0) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M1: from '$($entry.From)' holds no base form") }
    }
    for ($index = 0; $index -lt $Entries.Count; $index++) {
        $entry = $Entries[$index]
        if ((Test-ProductRenameLineBreak -Value $entry.From) -or (Test-ProductRenameLineBreak -Value $entry.To)) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M5: entry '$($entry.From)' holds CR or LF") }
        if ($index -gt 0) {
            $previous = $Entries[$index - 1].From
            $inOrder = ($previous.Length -gt $entry.From.Length) -or ($previous.Length -eq $entry.From.Length -and [string]::CompareOrdinal($previous, $entry.From) -lt 0)
            if (-not $inOrder) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M5: '$($entry.From)' is out of canonical order after '$previous'") }
        }
    }
    foreach ($entry in $Entries) {
        foreach ($other in $Entries) {
            if ($entry.To.Contains($other.From)) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M3: to '$($entry.To)' contains from '$($other.From)'") }
        }
    }
    $baseSet = New-ProductRenameTokenSet -Entries @($Entries | Where-Object { $script:ProductRenameBaseForm -ccontains $_.From })
    foreach ($entry in $Entries) {
        $expected = ConvertTo-ProductRenameMappedString -Value $entry.From -TokenSet $baseSet
        foreach ($move in $ScopeMoves) {
            if ($expected.StartsWith($move.From, [System.StringComparison]::Ordinal)) {
                $expected = $move.To + $expected.Substring($move.From.Length)
                break
            }
        }
        if ($expected -cne $entry.To) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M2: to '$($entry.To)' of '$($entry.From)' is not '$expected'") }
    }
}

function ConvertFrom-ProductRenameMappingJson {
    <#
    .SYNOPSIS
        Load and validate rename-mapping.json text (rules M1 to M7).
    .DESCRIPTION
        Rules run in the order M4, M7, M1, M5, M3, M2, M6, and the first failure throws
        PRODUCT_RENAME_MAPPING_INVALID: <rule>: <detail>. Text that is not a JSON object fails
        with the rule label JSON. Rule M7 validates the optional top-level scope_moves list; M2
        then accepts a `to` whose scope is the declared move of its base-form rewrite. A mapping
        without scope_moves validates as before.
    .PARAMETER JsonText
        The file text.
    .OUTPUTS
        PSCustomObject with SchemaVersion, MappingVersion, Entries (From, To), Spans (Value,
        Paths, LineContains), ScopeMoves (From, To; empty when scope_moves is absent), and
        TokenSet.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string] $JsonText)

    try {
        $raw = ConvertFrom-Json -InputObject $JsonText -ErrorAction Stop
    } catch {
        throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "JSON: $($_.Exception.Message)")
    }
    if ($raw -isnot [System.Management.Automation.PSCustomObject]) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail 'JSON: the file is not a JSON object') }
    $names = @($raw.PSObject.Properties.Name)
    if ($names -cnotcontains 'schema_version' -or -not (Test-ProductRenameIntegerValue -Value $raw.schema_version) -or $raw.schema_version -ne 1) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail 'M4: schema_version is not 1') }
    if ($names -cnotcontains 'mapping_version' -or -not (Test-ProductRenameIntegerValue -Value $raw.mapping_version) -or $raw.mapping_version -lt 1) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail 'M4: mapping_version is not a positive integer') }
    $scopeMoves = ConvertFrom-ProductRenameScopeMove -Raw $raw -Names $names
    if ($names -cnotcontains 'entries' -or $raw.entries -isnot [System.Array]) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail 'M1: entries is not an array') }

    $entries = [System.Collections.Generic.List[object]]::new()
    foreach ($item in $raw.entries) {
        if ($item -isnot [System.Management.Automation.PSCustomObject] -or $item.PSObject.Properties.Name -cnotcontains 'from' -or $item.PSObject.Properties.Name -cnotcontains 'to' -or $item.from -isnot [string] -or $item.to -isnot [string]) {
            throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail 'M1: an entry is not an object with string from and to')
        }
        $entries.Add([pscustomobject]@{ From = [string]$item.from; To = [string]$item.to })
    }
    Assert-ProductRenameMappingEntry -Entries $entries.ToArray() -ScopeMoves $scopeMoves

    $from = [string[]]@($entries | ForEach-Object { $_.From })
    $spans = [System.Collections.Generic.List[object]]::new()
    $spanKeys = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $rawSpans = @()
    if ($names -ccontains 'protected_spans') {
        if ($raw.protected_spans -isnot [System.Array]) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail 'M6: protected_spans is not an array') }
        $rawSpans = @($raw.protected_spans)
    }
    for ($index = 0; $index -lt $rawSpans.Count; $index++) {
        $span = ConvertFrom-ProductRenameSpanObject -Raw $rawSpans[$index] -From $from -Position ($index + 1)
        $key = $span.Value + [char]0 + (@($span.Paths) -join [char]1) + [char]0 + $span.LineContains
        if (-not $spanKeys.Add($key)) { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MAPPING_INVALID' -Detail "M6: duplicate span '$($span.Value)'") }
        $spans.Add($span)
    }

    return [pscustomobject]@{
        SchemaVersion  = [int]$raw.schema_version
        MappingVersion = [long]$raw.mapping_version
        Entries        = $entries.ToArray()
        Spans          = $spans.ToArray()
        ScopeMoves     = $scopeMoves
        TokenSet       = New-ProductRenameTokenSet -Entries $entries.ToArray()
    }
}

Export-ModuleMember -Function `
    New-ProductRenameError, `
    Get-ProductRenameBaseForm, `
    Test-ProductRenameGlobShape, `
    New-ProductRenameGlobMatcher, `
    Test-ProductRenameGlobMatcher, `
    New-ProductRenameTokenSet, `
    ConvertTo-ProductRenameMappedString, `
    Test-ProductRenameSpanPath, `
    Get-ProductRenameMaskRange, `
    Find-ProductRenameOccurrence, `
    Invoke-ProductRenameRewrite, `
    Get-ProductRenameTextDecision, `
    ConvertTo-ProductRenameFileByte, `
    ConvertFrom-ProductRenameMappingJson
