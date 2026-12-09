<#
.SYNOPSIS
    Report rendering and guard output lines of the product rename tool.

.DESCRIPTION
    Pure module of the product rename tool (issue #1250). Format-ProductRenameReport renders the
    nine sections of ### Report Format (Markdown, LF endings, one trailing newline, rows sorted
    ordinally by first column, None. for an empty section). Format-ProductRenameGuardOutput
    renders guard finding lines and the summary line. Neither reads a file or the clock, so two
    calls with the same input give the same text.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.Mapping.psm1') -ErrorAction Stop

function Get-ReportRowValue {
    # Read a row property, or an empty collection when the input lacks it.
    param([object] $Source, [string] $Name)
    if ($null -eq $Source) { return , @() }
    if ($Source -is [System.Collections.IDictionary]) {
        if ($Source.Contains($Name) -and $null -ne $Source[$Name]) { return , @($Source[$Name]) }
        return , @()
    }
    if ($Source.PSObject.Properties.Name -ccontains $Name -and $null -ne $Source.$Name) { return , @($Source.$Name) }
    return , @()
}

function ConvertTo-ReportCell {
    # A table cell: a backslash and a pipe are written as HTML entities, so the report holds no
    # backslash and a pipe cannot split a cell.
    param([AllowNull()][object] $Value)
    return ([string]$Value).Replace('\', '&#92;').Replace('|', '&#124;')
}

function Get-SortedReportRow {
    # Sort row arrays ordinally by first column, then by the later columns.
    param([object[]] $Row)
    $list = [System.Collections.Generic.List[object]]::new()
    foreach ($single in $Row) { $list.Add([string[]]$single) }
    $list.Sort([System.Comparison[object]] {
            param($left, $right)
            for ($index = 0; $index -lt [System.Math]::Min($left.Count, $right.Count); $index++) {
                $order = [string]::CompareOrdinal($left[$index], $right[$index])
                if ($order -ne 0) { return $order }
            }
            return $left.Count.CompareTo($right.Count)
        })
    return , $list.ToArray()
}

function Add-ReportTable {
    # Append a heading and a table, or the line None. when there are no rows.
    param([System.Collections.Generic.List[string]] $Line, [string] $Heading, [string[]] $Column, [object[]] $Row)
    $Line.Add($Heading)
    $Line.Add('')
    if ($Row.Count -eq 0) {
        $Line.Add('None.')
    } else {
        $Line.Add('| ' + ($Column -join ' | ') + ' |')
        $Line.Add('| ' + ((@($Column | ForEach-Object { '---' })) -join ' | ') + ' |')
        foreach ($single in (Get-SortedReportRow -Row $Row)) {
            $Line.Add('| ' + ((@($single | ForEach-Object { ConvertTo-ReportCell -Value $_ })) -join ' | ') + ' |')
        }
    }
    $Line.Add('')
}

function Format-ProductRenameReport {
    <#
    .SYNOPSIS
        Render the product rename Markdown report.
    .PARAMETER Report
        Object or hashtable with Mode (dry-run or apply), Surface (a name or all), Scope
        (full-mapping or reference), MappingVersion, Files (Path, Surface, Detail: ordered
        from-to-count pairs), PathRenames (Old, New, Unit, Status), Folders (Folder, Issue,
        State, Decision, Reason), Skipped (Path, Reason), CrossSurface (Path, Owner, Reference,
        Occurrences), Advisories (Path, Owner, Note), and DevAreas (Area, Count).
    .OUTPUTS
        System.String. LF line endings and exactly one trailing newline.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][object] $Report)

    $files = Get-ReportRowValue -Source $Report -Name 'Files'
    $renames = Get-ReportRowValue -Source $Report -Name 'PathRenames'
    $folders = Get-ReportRowValue -Source $Report -Name 'Folders'
    $skipped = Get-ReportRowValue -Source $Report -Name 'Skipped'
    $cross = Get-ReportRowValue -Source $Report -Name 'CrossSurface'
    $advisories = Get-ReportRowValue -Source $Report -Name 'Advisories'
    $areas = Get-ReportRowValue -Source $Report -Name 'DevAreas'

    $fileRows = [System.Collections.Generic.List[object]]::new()
    $occurrences = 0
    foreach ($file in $files) {
        $parts = [System.Collections.Generic.List[string]]::new()
        $count = 0
        foreach ($key in $file.Detail.Keys) {
            $parts.Add("``$key`` x$($file.Detail[$key])")
            $count += [int]$file.Detail[$key]
        }
        $occurrences += $count
        $fileRows.Add([string[]]@($file.Path, $file.Surface, [string]$count, ($parts -join '; ')))
    }
    $renameRows = @(foreach ($rename in $renames) { , [string[]]@($rename.Old, $rename.New, $rename.Unit, $rename.Status) })
    $folderRows = @(foreach ($folder in $folders) {
            $issue = '-'
            if ($null -ne $folder.Issue) { $issue = "#$($folder.Issue)" }
            , [string[]]@($folder.Folder, $issue, $folder.State, $folder.Decision, $folder.Reason)
        })
    $applied = @($renames | Where-Object { -not ([string]$_.Status).StartsWith('deferred-to-owner:', [System.StringComparison]::Ordinal) }).Count
    $included = @($folders | Where-Object { $_.Decision -ceq 'include' }).Count

    $line = [System.Collections.Generic.List[string]]::new()
    $line.Add('# Product Rename Report')
    $line.Add('')
    $line.Add("- Mode: $(Get-ReportRowValue -Source $Report -Name 'Mode')")
    $line.Add("- Surface: $(Get-ReportRowValue -Source $Report -Name 'Surface')")
    $line.Add("- Scope: $(Get-ReportRowValue -Source $Report -Name 'Scope')")
    $line.Add("- Mapping version: $(Get-ReportRowValue -Source $Report -Name 'MappingVersion')")
    $line.Add('')
    $line.Add('## Summary')
    $line.Add('')
    $line.Add('| Metric | Value |')
    $line.Add('| --- | --- |')
    $line.Add("| Files changed | $($fileRows.Count) |")
    $line.Add("| Occurrences | $occurrences |")
    $line.Add("| Path renames | $applied |")
    $line.Add("| .dev/active folders included | $included |")
    $line.Add("| .dev/active folders excluded | $($folders.Count - $included) |")
    $line.Add("| Skipped files | $($skipped.Count) |")
    $line.Add('')
    Add-ReportTable -Line $line -Heading '## Files' -Column @('Path', 'Surface', 'Occurrences', 'Detail') -Row $fileRows.ToArray()
    Add-ReportTable -Line $line -Heading '## Path Renames' -Column @('Old', 'New', 'Unit', 'Status') -Row $renameRows
    Add-ReportTable -Line $line -Heading '## .dev/active Folders' -Column @('Folder', 'Issue', 'State', 'Decision', 'Reason') -Row $folderRows
    Add-ReportTable -Line $line -Heading '## Skipped Files' -Column @('Path', 'Reason') -Row @(foreach ($item in $skipped) { , [string[]]@($item.Path, $item.Reason) })
    Add-ReportTable -Line $line -Heading '## Cross-Surface References' -Column @('Path', 'Owner Surface', 'Reference', 'Occurrences') -Row @(foreach ($item in $cross) { , [string[]]@($item.Path, $item.Owner, "``$($item.Reference)``", [string]$item.Occurrences) })
    Add-ReportTable -Line $line -Heading '## Hash-Coupled Advisories' -Column @('Path Glob', 'Owner Surface', 'Note') -Row @(foreach ($item in $advisories) { , [string[]]@($item.Path, $item.Owner, $item.Note) })
    Add-ReportTable -Line $line -Heading '## .dev Areas Outside D1a' -Column @('Area', 'Files With Tokens') -Row @(foreach ($item in $areas) { , [string[]]@($item.Area, [string]$item.Count) })
    while ($line.Count -gt 0 -and $line[$line.Count - 1].Length -eq 0) { $line.RemoveAt($line.Count - 1) }
    return ($line -join "`n") + "`n"
}

function Format-ProductRenameGuardOutput {
    <#
    .SYNOPSIS
        Render guard finding lines, sorted by path, line, then column, and the summary line.
    .PARAMETER Finding
        Objects with Path, Line, Column, Token, and Surface.
    .PARAMETER Enforced
        The surfaces that have a marker (full excluded).
    .PARAMETER Full
        Whether full.json is present.
    .OUTPUTS
        System.String[]. Finding lines, then one summary line (always last).
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]] $Finding,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Enforced,
        [switch] $Full
    )

    $list = [System.Collections.Generic.List[object]]::new()
    foreach ($single in $Finding) { $list.Add($single) }
    $list.Sort([System.Comparison[object]] {
            param($left, $right)
            $order = [string]::CompareOrdinal($left.Path, $right.Path)
            if ($order -ne 0) { return $order }
            if ($left.Line -ne $right.Line) { return ([int]$left.Line).CompareTo([int]$right.Line) }
            return ([int]$left.Column).CompareTo([int]$right.Column)
        })
    $surfaces = [System.Collections.Generic.List[string]]::new()
    foreach ($single in $Enforced) { $surfaces.Add($single) }
    $surfaces.Sort([StringComparer]::Ordinal)
    $enforcedText = 'none'
    if ($surfaces.Count -gt 0) { $enforcedText = $surfaces -join ',' }
    $fullText = 'false'
    if ($Full) { $fullText = 'true' }

    $lines = [System.Collections.Generic.List[string]]::new()
    $files = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($single in $list) {
        $lines.Add("$($single.Path):$($single.Line):$($single.Column): $($single.Token) ($($single.Surface))")
        [void]$files.Add($single.Path)
    }
    if ($list.Count -eq 0) {
        $lines.Add("PRODUCT_RENAME_GUARD_PASS: enforced=$enforcedText; full=$fullText")
    } else {
        $lines.Add("PRODUCT_RENAME_GUARD_FINDINGS: $($list.Count) findings in $($files.Count) files; enforced=$enforcedText; full=$fullText")
    }
    return [string[]]$lines.ToArray()
}

function Get-ProductRenameGuardFinding {
    <#
    .SYNOPSIS
        Return the guard findings of one decoded file: path, 1-based line and column (in
        characters of the decoded line), the longest matching token, and the claiming surface.
    #>
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text,
        [Parameter(Mandatory = $true)][string] $Path,
        [Parameter(Mandatory = $true)][string] $Surface,
        [Parameter(Mandatory = $true)][pscustomobject] $Mapping
    )

    $occurrences = Find-ProductRenameOccurrence -Text $Text -Path $Path -TokenSet $Mapping.TokenSet -Spans $Mapping.Spans
    $findings = [System.Collections.Generic.List[object]]::new()
    $line = 1
    $lineStart = 0
    foreach ($occurrence in $occurrences) {
        $next = $Text.IndexOf([char]10, $lineStart)
        while ($next -ge 0 -and $next -lt $occurrence.Index) {
            $line++
            $lineStart = $next + 1
            $next = $Text.IndexOf([char]10, $lineStart)
        }
        $findings.Add([pscustomobject]@{ Path = $Path; Line = $line; Column = $occurrence.Index - $lineStart + 1; Token = $occurrence.From; Surface = $Surface })
    }
    return , $findings.ToArray()
}

function Get-ProductRenameExitCode {
    <#
    .SYNOPSIS
        Map a named error code to its exit code (### Exit Codes and Named Errors).
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param([Parameter(Mandatory = $true)][string] $Code)

    switch -CaseSensitive ($Code) {
        'PRODUCT_RENAME_GUARD_FINDINGS' { return 1 }
        'PRODUCT_RENAME_MAPPING_INVALID' { return 3 }
        'PRODUCT_RENAME_SURFACES_INVALID' { return 3 }
        'PRODUCT_RENAME_SURFACE_COLLISION' { return 4 }
        'PRODUCT_RENAME_TREE_DIRTY' { return 5 }
        'PRODUCT_RENAME_MOVE_FAILED' { return 6 }
        'PRODUCT_RENAME_WRITE_FAILED' { return 6 }
        'PRODUCT_RENAME_GIT_FAILED' { return 7 }
    }
    return 2
}

function Write-ProductRenameNamedError {
    <#
    .SYNOPSIS
        Write a named error's lines to a writer and return its exit code; rethrow any other error.
    .PARAMETER ErrorRecord
        The caught error.
    .PARAMETER Writer
        The error stream writer.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory = $true)][System.Management.Automation.ErrorRecord] $ErrorRecord,
        [Parameter(Mandatory = $true)][System.IO.TextWriter] $Writer
    )

    $data = $ErrorRecord.Exception.Data
    if (-not $data.Contains('ProductRenameCode')) { throw $ErrorRecord }
    foreach ($single in $data['ProductRenameLines']) { $Writer.WriteLine($single) }
    return (Get-ProductRenameExitCode -Code ([string]$data['ProductRenameCode']))
}

Export-ModuleMember -Function Format-ProductRenameReport, Format-ProductRenameGuardOutput, Get-ProductRenameGuardFinding, Get-ProductRenameExitCode, Write-ProductRenameNamedError
