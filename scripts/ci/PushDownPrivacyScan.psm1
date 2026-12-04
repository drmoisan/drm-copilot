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
    both passed through ConvertTo-PushDownPrivacyComparableText (explicit trim set, Unicode NFC, and
    per-code-point lowering with U+0130 mapped to U+0069), and PD5 is reported when the normalized
    name is non-empty and the normalized text contains it by ordinal comparison (issue #1272). The
    TypeScript guard normalizePrivacyComparableText applies the same normalization, so both guards
    report the same PD5 result.
#>

Set-StrictMode -Version Latest

# Code points stripped from both ends by ConvertTo-PushDownPrivacyComparableText (issue #1272). The
# set is explicit so that neither String.Trim() nor the JavaScript trim decides it.
$script:PrivacyTrimCodePoint = [System.Collections.Generic.HashSet[int]]::new([int[]]@(
        0x0009, 0x000A, 0x000B, 0x000C, 0x000D, 0x0020, 0x0085, 0x00A0, 0x1680,
        0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007, 0x2008, 0x2009, 0x200A,
        0x2028, 0x2029, 0x202F, 0x205F, 0x3000, 0xFEFF
    ))

function Test-PushDownPrivacyUnpairedSurrogate {
    <#
    .SYNOPSIS
        Return true when the text holds a surrogate code unit that is not part of a valid pair.
    .PARAMETER Text
        The text to inspect.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $Text
    )

    $index = 0
    while ($index -lt $Text.Length) {
        if ([char]::IsSurrogatePair($Text, $index)) {
            $index += 2
            continue
        }
        if ([char]::IsSurrogate($Text[$index])) {
            return $true
        }
        $index++
    }
    return $false
}

function ConvertTo-PushDownPrivacyComparableText {
    <#
    .SYNOPSIS
        Normalize a text for the PD5 git-user-name comparison (issue #1272).
    .DESCRIPTION
        Applies three steps, identical to normalizePrivacyComparableText in the TypeScript guard:
        (1) strip leading and trailing code points of the explicit trim set; (2) Unicode NFC,
        skipped when the text holds an unpaired surrogate; (3) per-code-point lowering, where U+0130
        maps to U+0069, every other code point maps to its invariant lowercase, and unpaired
        surrogates pass through. No full case folding is applied: U+00DF is not expanded, U+0131
        stays distinct from i, and internal whitespace is not collapsed. Cost is linear in the
        text length.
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
    if (-not (Test-PushDownPrivacyUnpairedSurrogate -Text $trimmed)) {
        $composed = $trimmed.Normalize([System.Text.NormalizationForm]::FormC)
    }

    $builder = [System.Text.StringBuilder]::new($composed.Length)
    $index = 0
    while ($index -lt $composed.Length) {
        if ([char]::IsSurrogatePair($composed, $index)) {
            $rune = [System.Text.Rune]::new($composed[$index], $composed[$index + 1])
            $index += 2
        } elseif ([char]::IsSurrogate($composed[$index])) {
            [void]$builder.Append($composed[$index])
            $index++
            continue
        } else {
            $rune = [System.Text.Rune]::new($composed[$index])
            $index++
        }
        if ($rune.Value -eq 0x0130) {
            [void]$builder.Append('i')
        } else {
            [void]$builder.Append([System.Text.Rune]::ToLowerInvariant($rune).ToString())
        }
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

Export-ModuleMember -Function ConvertFrom-PushDownPrivacyPatternText, Test-PushDownPrivacyNoreplyAddress, ConvertTo-PushDownPrivacyComparableText, Find-PushDownPrivacyFinding, Get-PushDownPrivacyFileList
