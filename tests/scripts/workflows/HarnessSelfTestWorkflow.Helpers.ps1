Set-StrictMode -Version Latest

# Pure line-oriented extractors over an in-memory workflow line array (issue #1247), and the two-direction
# completeness function of the workflow contract tests. No function reads a file.

function Get-HstwBlock {
    <#
    .SYNOPSIS
        Returns the lines of the block that starts at the first line equal to a header, ending before the
        next non-blank line indented at most as far as the header.
    .OUTPUTS
        [object[]] The block lines without the header; empty when the header is absent.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][AllowEmptyCollection()][string[]] $Line,
        [Parameter(Mandatory = $true)][string] $Header
    )

    $start = [Array]::IndexOf($Line, $Header)
    if ($start -lt 0) { return , @() }
    $indent = $Header.Length - $Header.TrimStart().Length
    $block = [System.Collections.Generic.List[string]]::new()
    for ($index = $start + 1; $index -lt $Line.Count; $index++) {
        $text = $Line[$index]
        if ($text.Trim().Length -gt 0 -and ($text.Length - $text.TrimStart().Length) -le $indent) { break }
        $block.Add($text)
    }
    return , $block.ToArray()
}

function Get-HstwKeyMap {
    <#
    .SYNOPSIS
        Returns the keys of a block at one indent, in order, each with its inline value (empty for a nested key).
    .OUTPUTS
        [System.Collections.Specialized.OrderedDictionary] Key to trimmed inline value.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][AllowEmptyCollection()][string[]] $Block,
        [Parameter(Mandatory = $true)][int] $Indent
    )

    $map = [ordered]@{}
    $pattern = '^ {' + $Indent + '}(?<key>[A-Za-z0-9_-]+):(?<value>.*)$'
    foreach ($text in $Block) {
        if ($text -cmatch $pattern) { $map[$Matches['key']] = $Matches['value'].Trim() }
    }
    return $map
}

function Get-HstwJob {
    <#
    .SYNOPSIS
        Returns the block of one job under the top-level jobs key.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][AllowEmptyCollection()][string[]] $Line,
        [Parameter(Mandatory = $true)][string] $Job
    )

    return , (Get-HstwBlock -Line (Get-HstwBlock -Line $Line -Header 'jobs:') -Header "  ${Job}:")
}

function Get-HstwStep {
    <#
    .SYNOPSIS
        Returns the steps of a job block, each with its name and its lines.
    .OUTPUTS
        [pscustomobject] Name and Line per step, in order.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][AllowEmptyString()][AllowEmptyCollection()][string[]] $JobBlock)

    $current = $null
    foreach ($text in $JobBlock) {
        if ($text -cmatch '^ {6}- name:\s*(?<name>.+?)\s*$') {
            if ($null -ne $current) { [pscustomobject]@{ Name = $current.Name; Line = $current.Line.ToArray() } }
            $current = @{ Name = $Matches['name']; Line = [System.Collections.Generic.List[string]]::new() }
            $current.Line.Add('        name: ' + $Matches['name'])
        } elseif ($null -ne $current) {
            $current.Line.Add($text)
        }
    }
    if ($null -ne $current) { [pscustomobject]@{ Name = $current.Name; Line = $current.Line.ToArray() } }
}

function Get-HstwRunLine {
    <#
    .SYNOPSIS
        Returns the non-blank lines of a step's literal run block, trimmed.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param([Parameter(Mandatory = $true)][AllowEmptyString()][AllowEmptyCollection()][string[]] $StepLine)

    return , [string[]] @((Get-HstwBlock -Line $StepLine -Header '        run: |') | Where-Object { $_.Trim().Length -gt 0 } | ForEach-Object { $_.Trim() })
}

function Compare-HstwScope {
    <#
    .SYNOPSIS
        Returns the items present beyond the expected set (Extra) and the expected items that are absent (Removed).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Actual,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Expected
    )

    return [pscustomobject]@{
        Extra   = [string[]] @($Actual | Where-Object { $_ -cnotin $Expected })
        Removed = [string[]] @($Expected | Where-Object { $_ -cnotin $Actual })
    }
}

function Get-HstwSelfTestScope {
    <#
    .SYNOPSIS
        Returns the table W scope items of _harness-self-test.yml: triggers, inputs, permissions, job ids,
        the governed keys of each job, and the step names of jobs select and verify.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param([Parameter(Mandatory = $true)][AllowEmptyString()][AllowEmptyCollection()][string[]] $Line)

    $items = [System.Collections.Generic.List[string]]::new()
    $on = Get-HstwBlock -Line $Line -Header 'on:'
    foreach ($trigger in (Get-HstwKeyMap -Block $on -Indent 2).Keys) { $items.Add("trigger:$trigger") }
    foreach ($inputName in (Get-HstwKeyMap -Block (Get-HstwBlock -Line $on -Header "    inputs:") -Indent 6).Keys) { $items.Add("input:$inputName") }
    foreach ($entry in (Get-HstwKeyMap -Block (Get-HstwBlock -Line $Line -Header 'permissions:') -Indent 2).Keys) { $items.Add("permission:$entry") }
    $jobs = Get-HstwBlock -Line $Line -Header 'jobs:'
    foreach ($job in (Get-HstwKeyMap -Block $jobs -Indent 2).Keys) {
        $items.Add("job:$job")
        $keys = Get-HstwKeyMap -Block (Get-HstwJob -Line $Line -Job $job) -Indent 4
        foreach ($key in @($keys.Keys | Where-Object { $_ -cin @('needs', 'if', 'outputs', 'uses', 'with', 'permissions', 'name', 'secrets') })) { $items.Add("job:${job}:$key") }
        if ($job -cin @('select', 'verify')) {
            foreach ($step in @(Get-HstwStep -JobBlock (Get-HstwJob -Line $Line -Job $job))) { $items.Add("step:${job}:$($step.Name)") }
        }
    }
    return , $items.ToArray()
}
