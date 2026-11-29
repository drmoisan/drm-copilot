#Requires -Version 7.0
Set-StrictMode -Version Latest

<#
.SYNOPSIS
    Data-driven test of ledger entry 0016 against the LK key table and the LI index-row table of issue #1244.
.DESCRIPTION
    The LK and LI tables are read from the committed data file data/runtime-tier-ledger.json. The entry,
    the README, and the files its revert blocks name are read in place at their repository paths through
    $PSScriptRoot, with no git call; LI cases run over in-memory README text. The suite writes nothing.
#>

BeforeDiscovery {
    $document = Get-Content -Raw -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath 'data/runtime-tier-ledger.json') | ConvertFrom-Json -AsHashtable
    $script:LkCases = @($document['lk'] | ForEach-Object { @{ CaseId = $_['id']; Row = $_ } })
    $script:LiCases = @($document['li'] | ForEach-Object { @{ CaseId = $_['id']; Row = $_ } })
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).ProviderPath
    $script:Document = Get-Content -Raw -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath 'data/runtime-tier-ledger.json') | ConvertFrom-Json -AsHashtable

    function Read-RtlText {
        <#
        .SYNOPSIS
            Returns the LF text of a repository file; a docs/features/templates/ key is read from .dev/templates/.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([Parameter(Mandatory = $true)][string] $Path)

        $readPath = $Path
        if ($Path.StartsWith('docs/features/templates/', [System.StringComparison]::Ordinal)) { $readPath = '.dev/templates/' + $Path.Substring('docs/features/templates/'.Length) }
        return (Get-Content -Raw -LiteralPath (Join-Path -Path $script:RepoRoot -ChildPath $readPath)).Replace("`r`n", "`n")
    }

    function Get-RtlSection {
        <#
        .SYNOPSIS
            Returns the body of a level-two section of a Markdown text, or $null when it is absent; fences are skipped.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([Parameter(Mandatory = $true)][string] $Text, [Parameter(Mandatory = $true)][string] $Heading)

        $body = $null
        $fence = 0
        foreach ($line in $Text.Split("`n")) {
            $match = [regex]::Match($line, '^(`{3,})')
            if ($match.Success -and ($fence -eq 0 -or $match.Groups[1].Length -ge $fence)) { $fence = if ($fence -eq 0) { $match.Groups[1].Length } else { 0 } }
            elseif ($fence -eq 0 -and $line -cmatch '^##[ \t]') {
                if ($null -ne $body) { break }
                if ($line.TrimEnd() -ceq "## $Heading") { $body = [System.Collections.Generic.List[string]]::new(); continue }
            }
            if ($null -ne $body) { $body.Add($line) }
        }
        if ($null -eq $body) { return $null }
        return ($body -join "`n")
    }

    function Get-RtlBlock {
        <#
        .SYNOPSIS
            Returns the revert blocks of the entry in file order, each with its path and Current text.
        #>
        [CmdletBinding()]
        [OutputType([object[]])]
        param([Parameter(Mandatory = $true)][string] $Text)

        $blocks = [System.Collections.Generic.List[object]]::new()
        $current = $null
        $fence = 0
        $label = ''
        $body = $null
        foreach ($line in $Text.Split("`n")) {
            $match = [regex]::Match($line, '^(`{3,})(\S*)\s*$')
            if ($fence -eq 0 -and $match.Success) { $fence = $match.Groups[1].Length; $label = $match.Groups[2].Value; $body = [System.Collections.Generic.List[string]]::new(); continue }
            if ($fence -gt 0 -and $match.Success -and $match.Groups[2].Value -ceq '' -and $match.Groups[1].Length -ge $fence) {
                if ($null -ne $current -and $label -ceq 'Current') { $current.Current = $body -join "`n" }
                $fence = 0; continue
            }
            if ($fence -gt 0) { $body.Add($line); continue }
            if ($line -cmatch '^### Revert Block:[ \t]*(?<path>\S.*?)[ \t]*$') { $current = [pscustomobject]@{ Path = $Matches['path']; Current = $null }; $blocks.Add($current) }
        }
        return , $blocks.ToArray()
    }

    function Get-RtlIndexRow {
        <#
        .SYNOPSIS
            Returns the data rows of the README index table, in order.
        #>
        [CmdletBinding()]
        [OutputType([object[]])]
        param([Parameter(Mandatory = $true)][string] $Text)

        return , [string[]]@($Text.Split("`n") | Where-Object { $_ -cmatch '^\| \[\d{4}\]\(' })
    }

    function Add-RtlIndexRow {
        <#
        .SYNOPSIS
            Applies rule LI: inserts a row after the row with the next lower number, keeping every other line.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([Parameter(Mandatory = $true)][string] $Text, [Parameter(Mandatory = $true)][string] $Row)

        $number = [int]([regex]::Match($Row, '^\| \[(\d{4})\]').Groups[1].Value)
        $lines = [System.Collections.Generic.List[string]]::new([string[]]$Text.Split("`n"))
        if ($lines.Contains($Row)) { return $Text }
        $insertAt = -1
        for ($index = 0; $index -lt $lines.Count; $index++) {
            $match = [regex]::Match($lines[$index], '^\| \[(\d{4})\]\(')
            if ($match.Success -and [int]$match.Groups[1].Value -lt $number) { $insertAt = $index + 1 }
        }
        $lines.Insert($insertAt, $Row)
        return ($lines -join "`n")
    }

    $script:EntryText = Read-RtlText -Path $script:Document['entry']
    $script:Blocks = Get-RtlBlock -Text (Get-RtlSection -Text $script:EntryText -Heading 'Prior Text')
}

Describe 'Ledger entry 0016 key table (LK)' {
    It 'RTL-LK-CASE <CaseId> records the Blocks cell under its key' -ForEach $script:LkCases {
        # Arrange
        $key = $Row['key']

        # Act
        $underKey = if ($null -eq $key) { 0 } else { @($script:Blocks | Where-Object { $_.Path -ceq $key }).Count }

        # Assert
        $underKey | Should -Be $Row['blocks'] -Because "$CaseId records $($Row['blocks']) blocks under '$key'"
        if ($null -eq $key) {
            foreach ($path in @($Row['paths'] | ForEach-Object { $_['path'] })) {
                @($script:Blocks | Where-Object { $_.Path -ceq $path }).Count | Should -Be 0 -Because "$CaseId takes no block under $path"
            }
        }
    }

    It 'RTL-LK-IDS-PINNED holds exactly LK-01 to LK-53' -ForEach @(@{ Ids = @($script:LkCases | ForEach-Object { $_.CaseId }) }) {
        $Ids | Should -Be @(1..53 | ForEach-Object { 'LK-{0:D2}' -f $_ })
    }

    It 'RTL-BLOCK-ORDER orders the blocks by class, LK row, and file position' {
        # Arrange
        $rowOf = @{}
        $order = 0
        foreach ($row in $script:Document['lk']) { $order++; if ($null -ne $row['key']) { $rowOf[$row['key']] = @{ Order = $order; Recorded = $row['recorded'] } } }

        # Act
        $sequence = @($script:Blocks | ForEach-Object { $rowOf[$_.Path] })

        # Assert
        @($sequence | Where-Object { $null -eq $_ }).Count | Should -Be 0 -Because 'every block key is an LK key'
        $firstAfter = [Array]::FindIndex([object[]]$sequence, [Predicate[object]] { param($item) $item.Recorded -ceq 'after' })
        $firstAfter | Should -BeGreaterThan 0
        for ($index = $firstAfter; $index -lt $sequence.Count; $index++) { $sequence[$index].Recorded | Should -BeExactly 'after' -Because 'after-generation blocks follow every before-generation block' }
        for ($index = 1; $index -lt $sequence.Count; $index++) {
            if ($sequence[$index].Recorded -ceq $sequence[$index - 1].Recorded) { $sequence[$index].Order | Should -BeGreaterOrEqual $sequence[$index - 1].Order -Because 'each class is in LK order' }
        }
        foreach ($group in @($script:Blocks | Group-Object -Property Path -CaseSensitive)) {
            $live = Read-RtlText -Path $group.Name
            $lastEnd = -1
            foreach ($block in $group.Group) {
                $start = $live.IndexOf($block.Current, [System.StringComparison]::Ordinal)
                $start | Should -BeGreaterThan $lastEnd -Because "the blocks of $($group.Name) are in top-to-bottom order and do not overlap"
                $live.IndexOf($block.Current, $start + 1, [System.StringComparison]::Ordinal) | Should -Be -1 -Because "each Current of $($group.Name) occurs once"
                $lastEnd = $start + $block.Current.Length - 1
            }
        }
    }

    It 'RTL-FILES-CHANGED lists the expanded LK paths in order with their kind markers' {
        # Arrange
        $expected = @(foreach ($row in $script:Document['lk']) { if ($row['id'] -cne 'LK-10') { foreach ($item in $row['paths']) { "- ``$($item['path'])``, $($item['kind'])" } } })

        # Act
        $actual = @((Get-RtlSection -Text $script:EntryText -Heading 'Files Changed').Split("`n") | Where-Object { $_.StartsWith('- `', [System.StringComparison]::Ordinal) })

        # Assert
        $expected.Count | Should -Be 101
        $actual | Should -Be $expected
    }

    It 'RTL-NO-STORED-PATCH records prior text only' {
        Get-RtlSection -Text $script:EntryText -Heading 'Stored Patch' | Should -BeNullOrEmpty
        Get-RtlSection -Text $script:EntryText -Heading 'Prior Text' | Should -Not -BeNullOrEmpty
        Test-Path -LiteralPath (Join-Path -Path $script:RepoRoot -ChildPath '.dev/engineering/process-reductions/patches/0016-runtime-tiered-test-cadence.patch') | Should -BeFalse
    }

    It 'RTL-NO-LATER-LANDING has no later-landing heading' {
        @($script:EntryText.Split("`n") | Where-Object { $_ -cmatch '^### Later Landing:' }).Count | Should -Be 0
    }
}

Describe 'Ledger index-row insertion (LI)' {
    It 'RTL-LI-CASE <CaseId> inserts the 0016 row in number order and changes no other row' -ForEach $script:LiCases {
        # Arrange
        $entryRow = $script:Document['row']
        $base = if ($null -ne $Row['theirs']) { $Row['theirs'] } else { $Row['before'] }

        # Act
        $result = Add-RtlIndexRow -Text $base -Row $entryRow
        $rows = Get-RtlIndexRow -Text $result

        # Assert
        $result | Should -BeExactly $Row['expected']
        @($rows | Where-Object { $_ -ceq $entryRow }).Count | Should -Be 1 -Because 'the 0016 row equals rule LG-7 and occurs once'
        $numbers = @($rows | ForEach-Object { [int]([regex]::Match($_, '^\| \[(\d{4})\]').Groups[1].Value) })
        $numbers | Should -Be @($numbers | Sort-Object) -Because 'rows stay in number order'
        foreach ($other in (Get-RtlIndexRow -Text $Row['before'])) { $rows | Should -Contain $other }
    }

    It 'RTL-LI-IDS-PINNED holds exactly LI-01 to LI-03' -ForEach @(@{ Ids = @($script:LiCases | ForEach-Object { $_.CaseId }) }) {
        $Ids | Should -Be @('LI-01', 'LI-02', 'LI-03')
    }

    It 'RTL-README-COMMITTED holds the 0016 row once, after the 0015 row, in number order' {
        # Arrange
        $rows = Get-RtlIndexRow -Text (Read-RtlText -Path $script:Document['readme'])
        $row = $script:Document['row']

        # Act
        $position = [Array]::IndexOf($rows, $row)
        $numbers = @($rows | ForEach-Object { [int]([regex]::Match($_, '^\| \[(\d{4})\]').Groups[1].Value) })

        # Assert
        @($rows | Where-Object { $_ -ceq $row }).Count | Should -Be 1
        $position | Should -BeGreaterThan 0
        $rows[$position - 1] | Should -BeLike '| `[0015`](0015-*'
        $numbers | Should -Be @($numbers | Sort-Object)
    }
}
