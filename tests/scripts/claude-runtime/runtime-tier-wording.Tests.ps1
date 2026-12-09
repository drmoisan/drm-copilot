#Requires -Version 7.0
Set-StrictMode -Version Latest

<#
.SYNOPSIS
    Contract test of the runtime-tier wording of issue #1244 on every surface of its wording table.
.DESCRIPTION
    The wording table (surfaces, WT token rows, WP positional and negative rows) is read from the
    committed data file data/runtime-tier-wording.json. Each WT case finds its token in its scope after
    whitespace normalization with an ordinal comparison; a heading scope that occurs more than once must
    hold the token in every occurrence, and a .toml surface uses whole-file scope. Files are read in
    place; the suite writes nothing.
#>

BeforeDiscovery {
    $document = Get-Content -Raw -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath 'data/runtime-tier-wording.json') | ConvertFrom-Json -AsHashtable
    $groups = $document['groups']

    <#
    .SYNOPSIS
        Returns the surface IDs a Surfaces cell names.
    .OUTPUTS
        [string[]] The surface IDs; a group expands into its members.
    #>
    function Get-RtwMember {
        [CmdletBinding()]
        [OutputType([string[]])]
        param([Parameter(Mandatory = $true)][string] $Cell)

        if ($groups.Contains($Cell)) { return [string[]]@($groups[$Cell]) }
        if ($Cell -ceq 'SWEEP') { return [string[]]@($document['sweepSurfaces']) }
        if ($Cell -ceq 'FROZEN') { return [string[]]@($document['frozenSurfaces'] | ForEach-Object { $_['id'] }) }
        return [string[]]@($Cell)
    }

    $script:WtCases = foreach ($row in $document['wt']) {
        $isGroup = $groups.Contains($row['surfaces'])
        foreach ($surfaceId in (Get-RtwMember -Cell $row['surfaces'])) {
            @{ CaseId = $(if ($isGroup) { "$($row['id'])@$surfaceId" } else { $row['id'] }); Row = $row; SurfaceId = $surfaceId }
        }
    }
    $script:WpCases = foreach ($row in $document['wp']) {
        foreach ($surfaceId in (Get-RtwMember -Cell $row['surfaces'])) {
            @{ CaseId = "$($row['id'])@$surfaceId"; Row = $row; SurfaceId = $surfaceId }
        }
    }
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).ProviderPath
    $script:Document = Get-Content -Raw -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath 'data/runtime-tier-wording.json') | ConvertFrom-Json -AsHashtable
    $script:SurfacePath = @{}
    foreach ($surface in $script:Document['surfaces']) { $script:SurfacePath[$surface['id']] = $surface['path'] }
    foreach ($surface in $script:Document['frozenSurfaces']) { $script:SurfacePath[$surface['id']] = $surface['path'] }
    $script:TextCache = @{}

    function Get-RtwLine {
        <#
        .SYNOPSIS
            Returns the LF-split lines of a repository file, read once.
        #>
        [CmdletBinding()]
        [OutputType([object[]])]
        param([Parameter(Mandatory = $true)][string] $Path)

        if (-not $script:TextCache.ContainsKey($Path)) {
            $script:TextCache[$Path] = [string[]]((Get-Content -Raw -LiteralPath (Join-Path -Path $script:RepoRoot -ChildPath $Path)).Replace("`r`n", "`n").Split("`n"))
        }
        return , $script:TextCache[$Path]
    }

    function ConvertTo-RtwNormalized {
        <#
        .SYNOPSIS
            Collapses each run of whitespace to one space.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text)

        return ($Text -replace '\s+', ' ')
    }

    function Get-RtwHeadingLevel {
        <#
        .SYNOPSIS
            Returns the heading level of each line (0 for a non-heading or a line inside a code fence).
        #>
        [CmdletBinding()]
        [OutputType([object[]])]
        param([Parameter(Mandatory = $true)][AllowEmptyString()][string[]] $Line)

        $inFence = $false
        $levels = [int[]]::new($Line.Count)
        for ($index = 0; $index -lt $Line.Count; $index++) {
            if ($Line[$index] -match '^\s{0,3}(```|~~~)') { $inFence = -not $inFence; continue }
            if (-not $inFence -and $Line[$index] -match '^(#{1,6})[ \t]') { $levels[$index] = $Matches[1].Length }
        }
        return , $levels
    }

    function Get-RtwHeadingRange {
        <#
        .SYNOPSIS
            Returns one @(start, end) index pair per occurrence of a heading, ending before the next heading of the same or a higher level.
        #>
        [CmdletBinding()]
        [OutputType([object[]])]
        param([Parameter(Mandatory = $true)][AllowEmptyString()][string[]] $Line, [Parameter(Mandatory = $true)][string] $Heading)

        $levels = Get-RtwHeadingLevel -Line $Line
        $ranges = [System.Collections.Generic.List[object]]::new()
        for ($index = 0; $index -lt $Line.Count; $index++) {
            if ($levels[$index] -gt 0 -and $Line[$index].TrimEnd() -ceq $Heading) {
                $end = $Line.Count - 1
                for ($next = $index + 1; $next -lt $Line.Count; $next++) {
                    if ($levels[$next] -gt 0 -and $levels[$next] -le $levels[$index]) { $end = $next - 1; break }
                }
                $ranges.Add(@($index, $end))
            }
        }
        return , $ranges.ToArray()
    }

    function Get-RtwParagraphRange {
        <#
        .SYNOPSIS
            Returns one @(start, end) pair per paragraph that begins with a label, ending before the next blank line.
        #>
        [CmdletBinding()]
        [OutputType([object[]])]
        param([Parameter(Mandatory = $true)][AllowEmptyString()][string[]] $Line, [Parameter(Mandatory = $true)][string] $Label)

        $ranges = [System.Collections.Generic.List[object]]::new()
        for ($index = 0; $index -lt $Line.Count; $index++) {
            if ($Line[$index].StartsWith($Label, [System.StringComparison]::Ordinal)) {
                $end = $index
                while ($end + 1 -lt $Line.Count -and $Line[$end + 1].Trim().Length -gt 0) { $end++ }
                $ranges.Add(@($index, $end))
            }
        }
        return , $ranges.ToArray()
    }

    function Get-RtwStepName {
        <#
        .SYNOPSIS
            Returns the step names of a workflow job in order, each with its line range.
        #>
        [CmdletBinding()]
        [OutputType([object[]])]
        param([Parameter(Mandatory = $true)][AllowEmptyString()][string[]] $Line, [Parameter(Mandatory = $true)][string] $Job)

        $start = [Array]::IndexOf($Line, "  ${Job}:")
        if ($start -lt 0) { return , @() }
        $end = $Line.Count - 1
        for ($next = $start + 1; $next -lt $Line.Count; $next++) { if ($Line[$next] -match '^  [A-Za-z0-9_-]+:\s*$') { $end = $next - 1; break } }
        $steps = [System.Collections.Generic.List[object]]::new()
        for ($index = $start; $index -le $end; $index++) {
            if ($Line[$index] -match '^\s+- name:\s*(?<name>.+?)\s*$') { $steps.Add(@{ Name = $Matches['name']; Start = $index; End = $end }) }
        }
        for ($index = 0; $index -lt $steps.Count - 1; $index++) { $steps[$index].End = $steps[$index + 1].Start - 1 }
        return , $steps.ToArray()
    }

    function Get-RtwScopeText {
        <#
        .SYNOPSIS
            Returns the normalized text of each occurrence of a WT row's scope on one surface.
        #>
        [CmdletBinding()]
        [OutputType([object[]])]
        param([Parameter(Mandatory = $true)][hashtable] $Row, [Parameter(Mandatory = $true)][string] $Path)

        $line = Get-RtwLine -Path $Path
        $scope = $Row['scope']
        if ($Path.EndsWith('.toml', [System.StringComparison]::Ordinal) -or $scope['type'] -ceq 'file') { return , [string[]]@(ConvertTo-RtwNormalized -Text ($line -join "`n")) }
        $ranges = [System.Collections.Generic.List[object]]::new()
        if ($scope['type'] -ceq 'heading') { foreach ($range in (Get-RtwHeadingRange -Line $line -Heading $scope['heading'])) { $ranges.Add($range) } }
        elseif ($scope['type'] -ceq 'paragraph') { foreach ($range in (Get-RtwParagraphRange -Line $line -Label $scope['label'])) { $ranges.Add($range) } }
        else { foreach ($step in (Get-RtwStepName -Line $line -Job $scope['job'])) { if ($step.Name -ceq $scope['step']) { $ranges.Add(@($step.Start, $step.End)) } } }
        return , [string[]]@(foreach ($range in $ranges) { ConvertTo-RtwNormalized -Text ($line[$range[0]..$range[1]] -join "`n") })
    }
}

Describe 'Runtime-tier wording tokens (WT)' {
    It 'RTW-WT-CASE <CaseId> finds the token in every occurrence of its scope' -ForEach $script:WtCases {
        # Arrange
        $path = $script:SurfacePath[$SurfaceId]
        $token = ConvertTo-RtwNormalized -Text $Row['token']

        # Act
        $scopes = Get-RtwScopeText -Row $Row -Path $path

        # Assert
        $scopes.Count | Should -BeGreaterThan 0 -Because "the scope of $CaseId exists in $path"
        foreach ($scope in $scopes) {
            $scope.Contains($token, [System.StringComparison]::Ordinal) | Should -BeTrue -Because "$CaseId requires '$($Row['token'])' in $path"
        }
    }

    It 'RTW-WT-IDS-PINNED holds the 362 expanded WT case IDs' -ForEach @(@{ Ids = @($script:WtCases | ForEach-Object { $_.CaseId }) }) {
        # Arrange: each row range and the group it expands over, in row order.
        $groups = $script:Document['groups']
        $plan = @(@(1, 32, 'GA'), @(33, 38, 'GB'), @(39, 46, 'GC'), @(47, 48, 'GD'), @(49, 50, 'GEF'), @(51, 53, 'GG'), @(54, 56, 'GH'), @(57, 67, 'GI'), @(68, 68, 'GJ'), @(69, 71, 'GK'), @(72, 89, ''), @(90, 90, 'GA'))
        $expected = [System.Collections.Generic.List[string]]::new()
        foreach ($part in $plan) {
            foreach ($number in $part[0]..$part[1]) {
                $id = 'WT-{0:D2}' -f $number
                if ($part[2] -ceq '') { $expected.Add($id) } else { foreach ($member in $groups[$part[2]]) { $expected.Add("$id@$member") } }
            }
        }

        # Assert
        $expected.Count | Should -Be 362
        $Ids | Should -Be $expected.ToArray()
        foreach ($id in 'WT-60@SI1', 'WT-60@SI2', 'WT-09@SA1', 'WT-09@SA4', 'WT-32@SA1', 'WT-32@SA4', 'WT-90@SA1', 'WT-90@SA4') { $Ids | Should -Contain $id }
    }
}

Describe 'Runtime-tier positional and negative rows (WP)' {
    It 'RTW-WP-CASE <CaseId> holds its positional or negative assertion' -ForEach $script:WpCases {
        # Arrange
        $path = $script:SurfacePath[$SurfaceId]
        $line = Get-RtwLine -Path $path

        # Act and Assert
        switch ($Row['check']) {
            'paragraph-order' {
                $section = Get-RtwHeadingRange -Line $line -Heading $Row['section']
                $section.Count | Should -Be 1 -Because "$path has one '$($Row['section'])'"
                $start = $section[0][0]; $end = $section[0][1]
                $find = { param($label) for ($i = $start; $i -le $end; $i++) { if ($line[$i].StartsWith($label, [System.StringComparison]::Ordinal)) { return $i } }; return -1 }
                $after = & $find $Row['after']; $own = & $find $Row['label']; $before = & $find $Row['before']
                $after | Should -BeGreaterThan -1
                $own | Should -BeGreaterThan $after -Because 'the paragraph starts after the preceding paragraph'
                $before | Should -BeGreaterThan $own -Because 'the paragraph starts before the following paragraph'
            }
            'heading-inside' {
                $section = Get-RtwHeadingRange -Line $line -Heading $Row['section']
                $own = [Array]::IndexOf($line, $Row['heading'])
                $limit = [Array]::IndexOf($line, $Row['before'])
                $section.Count | Should -Be 1
                $own | Should -BeGreaterThan $section[0][0]
                $own | Should -BeLessOrEqual $section[0][1]
                $limit | Should -BeGreaterThan $own
            }
            'step-after' {
                $names = @(Get-RtwStepName -Line $line -Job $Row['job'] | ForEach-Object { $_.Name })
                $index = [Array]::IndexOf($names, $Row['step'])
                $index | Should -BeGreaterThan 0
                $names[$index - 1] | Should -BeExactly $Row['after']
            }
            'last-subheading' {
                $section = Get-RtwHeadingRange -Line $line -Heading $Row['section']
                $levels = Get-RtwHeadingLevel -Line $line
                $section.Count | Should -Be 1
                $last = @($section[0][0]..$section[0][1] | Where-Object { $levels[$_] -eq 3 })[-1]
                $line[$last].TrimEnd() | Should -BeExactly $Row['heading']
            }
            'last-paragraph-before' {
                $heading = [Array]::IndexOf($line, $Row['heading'])
                $heading | Should -BeGreaterThan 0
                $end = $heading - 1
                while ($end -ge 0 -and $line[$end].Trim().Length -eq 0) { $end-- }
                $start = $end
                while ($start -gt 0 -and $line[$start - 1].Trim().Length -gt 0) { $start-- }
                $line[$start].StartsWith($Row['label'], [System.StringComparison]::Ordinal) | Should -BeTrue -Because "the last paragraph before '$($Row['heading'])' in $path begins with the label"
            }
            'forbidden-in-scopes' {
                $rows = @($script:Document['wt'] | Where-Object { [int]$_['id'].Substring(3) -le 76 })
                $groups = $script:Document['groups']
                $applies = @($rows | Where-Object { ($groups.Contains($_['surfaces']) -and @($groups[$_['surfaces']]) -contains $SurfaceId) -or $_['surfaces'] -ceq $SurfaceId })
                $applies.Count | Should -BeGreaterThan 0 -Because "$SurfaceId carries at least one WT row"
                $text = (@($applies | ForEach-Object { Get-RtwScopeText -Row $_ -Path $path }) -join ' ')
                foreach ($token in $Row['tokens']) { $text.Contains($token, [System.StringComparison]::Ordinal) | Should -BeFalse -Because "rule SF-8 forbids '$token' on $SurfaceId" }
            }
            'frozen-absent' {
                $text = ConvertTo-RtwNormalized -Text ($line -join "`n")
                foreach ($tokenRow in @($script:Document['wt'] | Where-Object { $number = [int]$_['id'].Substring(3); $number -ge 57 -and $number -le 67 })) {
                    $text.Contains((ConvertTo-RtwNormalized -Text $tokenRow['token']), [System.StringComparison]::Ordinal) | Should -BeFalse -Because "rule SF-6 keeps $($tokenRow['id']) out of $path"
                }
            }
            default { throw "Unknown WP check '$($Row['check'])'." }
        }
    }

    It 'RTW-WP-IDS-PINNED holds the 83 expanded WP case IDs' -ForEach @(@{ Ids = @($script:WpCases | ForEach-Object { $_.CaseId }) }) {
        # Arrange
        $groups = $script:Document['groups']
        $sweep = @($script:Document['surfaces'] | ForEach-Object { $_['id'] } | Where-Object { $_ -notin @('SM1', 'SM2') })
        $expected = [System.Collections.Generic.List[string]]::new()
        foreach ($member in $groups['GI']) { $expected.Add("WP-01@$member") }
        foreach ($member in $groups['GI']) { $expected.Add("WP-02@$member") }
        $expected.Add('WP-03@SL1')
        foreach ($member in $groups['GA']) { $expected.Add("WP-04@$member") }
        foreach ($member in $groups['GK']) { $expected.Add("WP-05@$member") }
        foreach ($member in $sweep) { $expected.Add("WP-06@$member") }
        $expected.Add('WP-07@epic-orchestrate-skill')
        $expected.Add('WP-07@epic-orchestrator-agent')

        # Assert
        $sweep.Count | Should -Be 66
        $expected.Count | Should -Be 83
        $Ids | Should -Be $expected.ToArray()
    }
}

Describe 'Runtime-tier wording surfaces' {
    It 'RTW-SURFACES-PINNED holds the 68 surface IDs and paths' {
        # Arrange: the surface table of the wording table, ID and path.
        $b1 = 'extensions/drm-harness/resources/claude-customizations/'
        $b2 = 'extensions/drm-harness/resources/codex-and-agents-customizations/'
        $b3 = 'extensions/drm-harness/resources/feature-templates/'
        $profiles = @('c1', 'c2', 'c3', 'c3-elevated', 'c4')
        $expected = [ordered]@{
            SA1 = '.claude/skills/atomic-plan-contract/SKILL.md'; SA2 = '.agents/skills/atomic-plan-contract/SKILL.md'; SA3 = "$($b1).claude/skills/atomic-plan-contract/SKILL.md"; SA4 = "$($b2).agents/skills/atomic-plan-contract/SKILL.md"
            SB1 = '.agents/skills/execution-environment/SKILL.md'; SB2 = '.claude/skills/execution-environment/SKILL.md'; SB3 = "$($b1).claude/skills/execution-environment/SKILL.md"; SB4 = "$($b2).agents/skills/execution-environment/SKILL.md"
            SC1 = '.agents/skills/test-execution-policy/SKILL.md'; SC2 = '.claude/skills/test-execution-policy/SKILL.md'; SC3 = "$($b1).claude/skills/test-execution-policy/SKILL.md"; SC4 = "$($b2).agents/skills/test-execution-policy/SKILL.md"
            SD1 = '.agents/skills/evidence-and-timestamp-conventions/SKILL.md'; SD2 = '.claude/skills/evidence-and-timestamp-conventions/SKILL.md'; SD3 = "$($b1).claude/skills/evidence-and-timestamp-conventions/SKILL.md"; SD4 = "$($b2).agents/skills/evidence-and-timestamp-conventions/SKILL.md"
            SE1 = 'scripts/harness-generation/sources/rules/general-code-change.md'; SE2 = '.claude/rules/general-code-change.md'; SE3 = '.agents/skills/general-code-change/SKILL.md'; SE4 = "$($b1).claude/rules/general-code-change.md"; SE5 = "$($b2).agents/skills/general-code-change/SKILL.md"
            SF1 = 'AGENTS.md'; SF2 = "$($b2)AGENTS.md"
        }
        foreach ($family in @(@('G', 'atomic-executor'), @('H', 'atomic-planner'))) {
            $letter = $family[0]; $name = $family[1]
            $expected["S$($letter)01"] = "scripts/harness-generation/sources/agents/$name.md"
            $expected["S$($letter)02"] = ".claude/agents/$name.md"
            $expected["S$($letter)03"] = "$($b1).claude/agents/$name.md"
            $expected["S$($letter)04"] = ".codex/agents/$name.toml"
            $expected["S$($letter)05"] = "$($b2).codex/agents/$name.toml"
            for ($index = 0; $index -lt 5; $index++) {
                $expected[('S{0}{1:D2}' -f $letter, ($index + 6))] = ".codex/agents/$name-$($profiles[$index]).toml"
                $expected[('S{0}{1:D2}' -f $letter, ($index + 11))] = "$($b2).codex/agents/$name-$($profiles[$index]).toml"
            }
        }
        $expected['SI1'] = '.claude/skills/orchestrate/SKILL.md'; $expected['SI2'] = "$($b1).claude/skills/orchestrate/SKILL.md"
        $expected['SJ1'] = '.claude/skills/feature-review-workflow/SKILL.md'; $expected['SJ2'] = '.agents/skills/feature-review-workflow/SKILL.md'
        $expected['SJ3'] = "$($b1).claude/skills/feature-review-workflow/SKILL.md"; $expected['SJ4'] = "$($b2).agents/skills/feature-review-workflow/SKILL.md"
        $kinds = @('bug', 'feature', 'refactor')
        for ($index = 0; $index -lt 3; $index++) {
            $expected["SK$($index + 1)"] = ".dev/templates/$($kinds[$index])/plan.yyyy-MM-ddTHH-mm.md"
            $expected["SK$($index + 4)"] = "$b3$($kinds[$index])/plan.yyyy-MM-ddTHH-mm.md"
        }
        $expected['SL1'] = '.github/workflows/_quality-checks.yml'
        $expected['SM1'] = '.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md'
        $expected['SM2'] = '.dev/engineering/process-reductions/README.md'

        # Act
        $actual = [ordered]@{}
        foreach ($surface in $script:Document['surfaces']) { $actual[$surface['id']] = $surface['path'] }

        # Assert
        $expected.Count | Should -Be 68
        @($actual.Keys) | Should -Be @($expected.Keys | Sort-Object { $_ }) -Because 'the data file lists the surfaces in table order'
        foreach ($id in $expected.Keys) {
            $actual[$id] | Should -BeExactly $expected[$id] -Because "$id names its table path"
            Test-Path -LiteralPath (Join-Path -Path $script:RepoRoot -ChildPath $expected[$id]) -PathType Leaf | Should -BeTrue -Because "$($expected[$id]) exists"
        }
    }
}
