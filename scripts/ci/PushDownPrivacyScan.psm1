#Requires -Version 7.0
<#
.SYNOPSIS
    Privacy scanner for the push-down payload (issue #1270).

.DESCRIPTION
    Pure functions that apply the patterns of config/push-down-privacy-patterns.json to text and
    enumerate the files under the push-down payload roots. A finding names the relative path and the
    pattern id only; it never carries the matched text, so a finding can be written to evidence and
    CI output without repeating a personal value.

    PD1 to PD4 are regular expressions. PD4 matches are allowed when the local part or the domain
    contains noreply (allow rule "noreply"). PD5 reports the git user name: the name and the text are
    both passed through ConvertTo-PushDownPrivacyComparableText (explicit trim set, Unicode NFC
    skipped for text that holds an unpaired surrogate, U+FFFE, or a code point of the pinned skip
    set push-down-privacy-nfc-skip.json, and per-code-point lowering with U+0130 mapped to U+0069,
    A to Z lowered arithmetically, and every other code point mapped through the pinned data file
    push-down-privacy-lowercase.json), and PD5 is reported when the normalized name is non-empty
    and the normalized text contains it by ordinal comparison (issue #1272). The TypeScript guard
    normalizePrivacyComparableText applies the same normalization and reads the same data files,
    so both guards report the same PD5 result on every runtime whose normalization data is at the
    baseline Unicode version of the skip set or later.

    Both data files are read at import from the extension source tree relative to this module, so
    the module runs only in this repository.
#>

Set-StrictMode -Version Latest

# Code points stripped from both ends by ConvertTo-PushDownPrivacyComparableText (issue #1272). The
# set is explicit so that neither String.Trim() nor the JavaScript trim decides it.
$script:PrivacyTrimCodePoint = [System.Collections.Generic.HashSet[int]]::new([int[]]@(
        0x0009, 0x000A, 0x000B, 0x000C, 0x000D, 0x0020, 0x0085, 0x00A0, 0x1680,
        0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007, 0x2008, 0x2009, 0x200A,
        0x2028, 0x2029, 0x202F, 0x205F, 0x3000, 0xFEFF
    ))

function Test-PushDownPrivacyNfcSkipped {
    <#
    .SYNOPSIS
        Return true when NFC is skipped for the text: it holds an unpaired surrogate, U+FFFE, or a
        code point of the pinned skip set push-down-privacy-nfc-skip.json.
    .DESCRIPTION
        String.Normalize throws for text that holds U+FFFE or an unpaired surrogate, while the
        JavaScript normalize does not, and the normalization data of runtimes differs for the code
        points of the skip set (code points unassigned in Unicode 17.0, and code points newer than
        its baseline Unicode version whose decomposition, composition, or combining class could
        differ), so both guards skip NFC for such text (issue #1272). A supplementary code point is
        read through ConvertToUtf32 and looked up in the ranges by binary search.
    .PARAMETER Text
        The text to inspect.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $Text
    )

    $range = $script:PrivacyNfcSkipRange
    $index = 0
    while ($index -lt $Text.Length) {
        if ([char]::IsSurrogatePair($Text, $index)) {
            $value = [char]::ConvertToUtf32($Text[$index], $Text[$index + 1])
            $index += 2
        } elseif ([char]::IsSurrogate($Text[$index]) -or [int]$Text[$index] -eq 0xFFFE) {
            return $true
        } else {
            $value = [int]$Text[$index]
            $index++
        }
        $low = 0
        $high = $range.Length - 1
        while ($low -le $high) {
            $middle = [int](($low + $high) -shr 1)
            if ($value -lt $range[$middle][0]) {
                $high = $middle - 1
            } elseif ($value -gt $range[$middle][1]) {
                $low = $middle + 1
            } else {
                return $true
            }
        }
    }
    return $false
}

function ConvertFrom-PushDownPrivacyNfcSkipData {
    <#
    .SYNOPSIS
        Parse the text of push-down-privacy-nfc-skip.json into code point ranges (issue #1272).
    .DESCRIPTION
        Applies the checks of parsePrivacyNfcSkipData in the TypeScript module
        push-down-privacy-nfc-skip.ts and throws on a violation: schema_version 1; a non-empty
        description, unicode_version, generator, and age_source; a major.minor
        baseline_unicode_version; an age_source_sha256 of 64 lowercase hexadecimal digits; and a
        non-empty ranges array of XXXX-YYYY strings of 4 to 6 uppercase hexadecimal digits, each
        with its start not above its end, its end not above U+10FFFF, no surrogate, and every range
        ascending and merged.
    .PARAMETER Text
        The JSON text of the data file.
    .OUTPUTS
        An array of two-element integer arrays (start, end), ascending.
    #>
    [CmdletBinding()]
    [OutputType([int[][]], [object[]])]
    param(
        [Parameter(Mandatory)][string] $Text
    )

    $prefix = 'push-down privacy NFC skip data:'
    $document = $Text | ConvertFrom-Json -AsHashtable -ErrorAction Stop
    if ($document -isnot [System.Collections.IDictionary]) {
        throw "$prefix the document is not an object."
    }
    $schema = $document['schema_version']
    if (-not ($schema -is [long] -or $schema -is [int] -or $schema -is [double] -or $schema -is [decimal]) -or $schema -ne 1) {
        throw "$prefix schema_version must be 1."
    }
    foreach ($name in @('description', 'unicode_version', 'generator', 'age_source')) {
        if ($document[$name] -isnot [string] -or $document[$name].Length -eq 0) {
            throw "$prefix $name must be non-empty."
        }
    }
    if ($document['baseline_unicode_version'] -isnot [string] -or $document['baseline_unicode_version'] -cnotmatch '^[0-9]+\.[0-9]+\z') {
        throw "$prefix baseline_unicode_version must be a major.minor version."
    }
    if ($document['age_source_sha256'] -isnot [string] -or $document['age_source_sha256'] -cnotmatch '^[0-9a-f]{64}\z') {
        throw "$prefix age_source_sha256 must be 64 lowercase hexadecimal digits."
    }
    $ranges = $document['ranges']
    if ($ranges -isnot [System.Collections.IList] -or $ranges.Count -eq 0) {
        throw "$prefix ranges must be a non-empty array."
    }
    $pattern = [regex]::new('^([0-9A-F]{4,6})-([0-9A-F]{4,6})\z', [System.Text.RegularExpressions.RegexOptions]::CultureInvariant)
    $result = [System.Collections.Generic.List[int[]]]::new()
    $previousEnd = -2
    foreach ($entry in $ranges) {
        $match = if ($entry -is [string]) { $pattern.Match($entry) } else { $null }
        if ($null -eq $match -or -not $match.Success) {
            throw "$prefix a range is not two code points of 4 to 6 uppercase hexadecimal digits."
        }
        $start = [System.Convert]::ToInt32($match.Groups[1].Value, 16)
        $end = [System.Convert]::ToInt32($match.Groups[2].Value, 16)
        if ($start -gt $end) { throw "$prefix a range start is above its end." }
        if ($end -gt 0x10FFFF) { throw "$prefix a range end is above U+10FFFF." }
        if ($start -le 0xDFFF -and $end -ge 0xD800) { throw "$prefix a range touches the surrogates." }
        if ($start -le $previousEnd + 1) { throw "$prefix the ranges are not ascending and merged." }
        $result.Add([int[]]@($start, $end))
        $previousEnd = $end
    }
    return , $result.ToArray()
}

function ConvertFrom-PushDownPrivacyLowercaseData {
    <#
    .SYNOPSIS
        Parse the text of push-down-privacy-lowercase.json into a code-point dictionary (issue #1272).
    .DESCRIPTION
        Applies the checks of parsePrivacyLowercaseData in the TypeScript module
        push-down-privacy-lowercase.ts and throws on a violation: schema_version 1, a non-empty
        unicode_version and generator, a non-empty mappings object, keys and values of 4 to 6
        uppercase hexadecimal digits that are code points other than surrogates, keys above U+007F,
        and no value equal to its key.
    .PARAMETER Text
        The JSON text of the data file.
    .OUTPUTS
        A dictionary from source code point to lowercase code point.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Generic.Dictionary[int, int]], [object[]])]
    param(
        [Parameter(Mandatory)][string] $Text
    )

    $prefix = 'push-down privacy lowercase data:'
    $document = $Text | ConvertFrom-Json -AsHashtable -ErrorAction Stop
    if ($document -isnot [System.Collections.IDictionary]) {
        throw "$prefix the document is not an object."
    }
    $schema = $document['schema_version']
    if (-not ($schema -is [long] -or $schema -is [int] -or $schema -is [double] -or $schema -is [decimal]) -or $schema -ne 1) {
        throw "$prefix schema_version must be 1."
    }
    foreach ($name in @('unicode_version', 'generator')) {
        if ($document[$name] -isnot [string] -or $document[$name].Length -eq 0) {
            throw "$prefix $name must be non-empty."
        }
    }
    $mappings = $document['mappings']
    if ($mappings -isnot [System.Collections.IDictionary] -or $mappings.Count -eq 0) {
        throw "$prefix mappings must be a non-empty object."
    }
    $result = [System.Collections.Generic.Dictionary[int, int]]::new()
    foreach ($key in @($mappings.Keys)) {
        $codePoint = @{}
        foreach ($role in @('key', 'value')) {
            $text = if ($role -eq 'key') { $key } else { $mappings[$key] }
            if ($text -isnot [string] -or $text -cnotmatch '^[0-9A-F]{4,6}\z') {
                throw "$prefix a mapping $role is not 4 to 6 uppercase hexadecimal digits."
            }
            $number = [System.Convert]::ToInt32($text, 16)
            if ($number -gt 0x10FFFF) {
                throw "$prefix a mapping $role is above U+10FFFF."
            }
            if ($number -ge 0xD800 -and $number -le 0xDFFF) {
                throw "$prefix a mapping $role is a surrogate."
            }
            $codePoint[$role] = $number
        }
        if ($codePoint['key'] -le 0x7F) {
            throw "$prefix a mapping key is at or below U+007F."
        }
        if ($codePoint['value'] -eq $codePoint['key']) {
            throw "$prefix a mapping value equals its key."
        }
        $result[$codePoint['key']] = $codePoint['value']
    }
    return , $result
}

# The pinned lowercase data of the PD5 normalization (issue #1272), read once at import. The file
# lives in the extension source tree beside the TypeScript guard that imports it.
$script:PrivacyLowercaseMap = ConvertFrom-PushDownPrivacyLowercaseData -Text (Get-Content -Raw -LiteralPath (
        Join-Path $PSScriptRoot '../../extensions/drm-harness/src/lib/push-down/push-down-privacy-lowercase.json'))

# The pinned NFC skip set of the PD5 normalization (issue #1272), read once at import from the same
# folder. Test-PushDownPrivacyNfcSkipped searches these ranges.
$script:PrivacyNfcSkipRange = ConvertFrom-PushDownPrivacyNfcSkipData -Text (Get-Content -Raw -LiteralPath (
        Join-Path $PSScriptRoot '../../extensions/drm-harness/src/lib/push-down/push-down-privacy-nfc-skip.json'))

function ConvertTo-PushDownPrivacyComparableText {
    <#
    .SYNOPSIS
        Normalize a text for the PD5 git-user-name comparison (issue #1272).
    .DESCRIPTION
        Applies three steps, identical to normalizePrivacyComparableText in the TypeScript guard:
        (1) strip leading and trailing code points of the explicit trim set; (2) Unicode NFC,
        skipped when Test-PushDownPrivacyNfcSkipped is true: the text holds an unpaired surrogate,
        U+FFFE, or a code point of the pinned skip set push-down-privacy-nfc-skip.json (code points
        unassigned in Unicode 17.0, and code points newer than its baseline Unicode version whose
        decomposition, composition, or combining class could differ); (3) per-code-point lowering
        that reads no runtime case data: U+0130 maps to U+0069, A to Z map to a to z, every other
        code point maps through the pinned Unicode 17.0 data file push-down-privacy-lowercase.json
        and is kept when the file does not list it, and unpaired surrogates pass through. No full
        case folding is applied: U+00DF is not expanded, U+0131 stays distinct from i, and
        internal whitespace is not collapsed. Cost is linear in the text length.
    .PARAMETER Text
        The text to normalize.
    .OUTPUTS
        The normalized text.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $Text
    )

    $start = 0
    $end = $Text.Length
    while ($start -lt $end -and $script:PrivacyTrimCodePoint.Contains([int]$Text[$start])) { $start++ }
    while ($end -gt $start -and $script:PrivacyTrimCodePoint.Contains([int]$Text[$end - 1])) { $end-- }
    $trimmed = $Text.Substring($start, $end - $start)

    $composed = $trimmed
    if (-not (Test-PushDownPrivacyNfcSkipped -Text $trimmed)) {
        $composed = $trimmed.Normalize([System.Text.NormalizationForm]::FormC)
    }

    $builder = [System.Text.StringBuilder]::new($composed.Length)
    $index = 0
    while ($index -lt $composed.Length) {
        if ([char]::IsSurrogatePair($composed, $index)) {
            $value = [char]::ConvertToUtf32($composed[$index], $composed[$index + 1])
            $index += 2
        } elseif ([char]::IsSurrogate($composed[$index])) {
            [void]$builder.Append($composed[$index])
            $index++
            continue
        } else {
            $value = [int]$composed[$index]
            $index++
        }
        if ($value -eq 0x0130) {
            $value = 0x0069
        } elseif ($value -ge 0x0041 -and $value -le 0x005A) {
            $value += 0x0020
        } elseif ($script:PrivacyLowercaseMap.ContainsKey($value)) {
            $value = $script:PrivacyLowercaseMap[$value]
        }
        [void]$builder.Append([char]::ConvertFromUtf32($value))
    }
    return $builder.ToString()
}

function ConvertFrom-PushDownPrivacyPatternText {
    <#
    .SYNOPSIS
        Parse the text of config/push-down-privacy-patterns.json into pattern objects.
    .PARAMETER Text
        The JSON text of the pattern file.
    .OUTPUTS
        One object per pattern with Id, Kind, Regex (null for PD5), and AllowNoreply.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject[]], [object[]])]
    param(
        [Parameter(Mandatory)][string] $Text
    )

    $document = $Text | ConvertFrom-Json -AsHashtable -ErrorAction Stop
    if ($document['schema_version'] -ne 1) {
        throw 'push-down privacy patterns: schema_version must be 1.'
    }
    $allowed = @{}
    foreach ($rule in @($document['allow'])) {
        if ($rule['rule'] -ne 'noreply') {
            throw "push-down privacy patterns: unknown allow rule for pattern '$($rule['pattern_id'])'."
        }
        $allowed[[string]$rule['pattern_id']] = $true
    }
    $patterns = [System.Collections.Generic.List[pscustomobject]]::new()
    foreach ($entry in @($document['patterns'])) {
        $id = [string]$entry['id']
        $kind = [string]$entry['kind']
        $regex = $null
        if ($kind -eq 'regex') {
            $options = [System.Text.RegularExpressions.RegexOptions]::CultureInvariant
            if ([string]$entry['flags'] -match 'i') {
                $options = $options -bor [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
            }
            $regex = [regex]::new([string]$entry['source'], $options)
        } elseif ($kind -ne 'git-user-name') {
            throw "push-down privacy patterns: pattern '$id' has unknown kind."
        }
        $patterns.Add([pscustomobject]@{
                Id           = $id
                Kind         = $kind
                Regex        = $regex
                AllowNoreply = $allowed.ContainsKey($id)
            })
    }
    return , $patterns.ToArray()
}

function Test-PushDownPrivacyNoreplyAddress {
    <#
    .SYNOPSIS
        Return true when the local part or the domain of an address contains noreply.
    .PARAMETER Address
        The matched address text.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][string] $Address
    )

    return $Address.IndexOf('noreply', [System.StringComparison]::OrdinalIgnoreCase) -ge 0
}

function Find-PushDownPrivacyFinding {
    <#
    .SYNOPSIS
        Apply the privacy patterns to one text and return one finding per matching pattern.
    .PARAMETER Text
        The text to scan.
    .PARAMETER RelativePath
        The repository-relative path recorded on each finding.
    .PARAMETER GitUserName
        The git user name for PD5; a value that normalizes to an empty string skips PD5. The name
        and the text are compared after ConvertTo-PushDownPrivacyComparableText.
    .PARAMETER Pattern
        Pattern objects from ConvertFrom-PushDownPrivacyPatternText.
    .OUTPUTS
        Objects with RelativePath and PatternId only, in pattern order.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject[]], [object[]])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $Text,
        [Parameter(Mandatory)][string] $RelativePath,
        [AllowNull()][AllowEmptyString()][string] $GitUserName,
        [Parameter(Mandatory)][object[]] $Pattern
    )

    $findings = [System.Collections.Generic.List[pscustomobject]]::new()
    foreach ($entry in $Pattern) {
        $found = $false
        if ($entry.Kind -eq 'regex') {
            foreach ($match in $entry.Regex.Matches($Text)) {
                if (-not ($entry.AllowNoreply -and (Test-PushDownPrivacyNoreplyAddress -Address $match.Value))) {
                    $found = $true
                    break
                }
            }
        } elseif ($entry.Kind -eq 'git-user-name') {
            $name = if ($null -eq $GitUserName) { '' } else { ConvertTo-PushDownPrivacyComparableText -Text $GitUserName }
            $found = $name.Length -gt 0 -and
            (ConvertTo-PushDownPrivacyComparableText -Text $Text).IndexOf($name, [System.StringComparison]::Ordinal) -ge 0
        }
        if ($found) {
            $findings.Add([pscustomobject]@{ RelativePath = $RelativePath; PatternId = $entry.Id })
        }
    }
    return , $findings.ToArray()
}

function Get-PushDownPrivacyFileList {
    <#
    .SYNOPSIS
        Enumerate every file under the payload roots, including dot-entries, as forward-slash paths.
    .PARAMETER Root
        The repository root.
    .PARAMETER RelativeRoot
        Repository-relative payload roots, written with forward slashes.
    .PARAMETER ListChildItem
        Seam that returns the child items of one directory, dot-entries included.
    .OUTPUTS
        Repository-relative forward-slash file paths, sorted ordinally.
    #>
    [CmdletBinding()]
    [OutputType([string[]], [object[]])]
    param(
        [Parameter(Mandatory)][string] $Root,
        [Parameter(Mandatory)][string[]] $RelativeRoot,
        [scriptblock] $ListChildItem = { param([string] $Path) Get-ChildItem -LiteralPath $Path -Force -ErrorAction Stop }
    )

    $found = [System.Collections.Generic.List[string]]::new()
    $pending = [System.Collections.Generic.Queue[string]]::new()
    foreach ($relative in $RelativeRoot) { $pending.Enqueue($relative.TrimEnd('/')) }
    while ($pending.Count -gt 0) {
        $directory = $pending.Dequeue()
        $children = @(& $ListChildItem (Join-Path $Root $directory))
        foreach ($item in $children) {
            $child = "$directory/$($item.Name)"
            if ($item.PSIsContainer) {
                $pending.Enqueue($child)
            } else {
                $found.Add($child)
            }
        }
    }
    $sorted = $found.ToArray()
    [System.Array]::Sort($sorted, [System.StringComparer]::Ordinal)
    return , $sorted
}

Export-ModuleMember -Function ConvertFrom-PushDownPrivacyPatternText, ConvertFrom-PushDownPrivacyLowercaseData, ConvertFrom-PushDownPrivacyNfcSkipData, Test-PushDownPrivacyNoreplyAddress, ConvertTo-PushDownPrivacyComparableText, Find-PushDownPrivacyFinding, Get-PushDownPrivacyFileList
