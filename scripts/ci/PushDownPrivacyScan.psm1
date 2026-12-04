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
    contains noreply (allow rule "noreply"). PD5 is the case-insensitive literal of the trimmed git
    user name and is skipped when that value is empty or whitespace.
#>

Set-StrictMode -Version Latest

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
        The git user name for PD5; an empty or whitespace value skips PD5.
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
            $name = if ($null -eq $GitUserName) { '' } else { $GitUserName.Trim() }
            $found = $name.Length -gt 0 -and $Text.IndexOf($name, [System.StringComparison]::OrdinalIgnoreCase) -ge 0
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

Export-ModuleMember -Function ConvertFrom-PushDownPrivacyPatternText, Test-PushDownPrivacyNoreplyAddress, Find-PushDownPrivacyFinding, Get-PushDownPrivacyFileList
