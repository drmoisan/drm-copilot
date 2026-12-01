#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Labeled epic fast-mode units in every copy of the skills, the rule, the brief, and the template (issue #1246).

.DESCRIPTION
    For each labeled unit in every copy (the .claude and .agents sources, the generated copies, and
    their bundle copies) the suite extracts the unit text from its section, joins its line breaks
    into single spaces, and asserts the ordinal tokens of that unit. A unit starts at a line (or a
    list item) that begins with its label and ends at the next blank line, list item, heading, or
    harness-section marker. Every unit lies outside every `Child CI opt-out` unit. Repository files
    are read in place; the negative rows run on in-memory text. No file is written and no process
    is started.
#>

BeforeDiscovery {
    $claude = '.claude'
    $claudeBundle = 'extensions/drm-copilot/resources/claude-customizations/.claude'
    $agents = '.agents'
    $agentsBundle = 'extensions/drm-copilot/resources/codex-and-agents-customizations/.agents'
    $skill = 'Fast mode (issue #1246):'
    $brief = 'Fast mode (#1246):'
    $manifestTokens = @('fast_mode', 'malformed manifest', 'synthetic Blocking finding', 'child_ci: "integration_only"', 'per_child')
    $checkpointTokens = @('fast_mode_source', 'direct_merge', 'head_sha')
    $procedureTokens = @('merge --no-ff --no-edit', 'second parent', 'none (fast mode direct merge)')
    $conflictTokens = @('git merge --abort', 'merge_conflict')
    $earlyTokens = @('worktree_removed', 'does not run')
    $runTokens = @('--fast', 'fast_mode_source: "argument"', '--no-fast', 'usage stop', 'resume', 'Fast mode: true.')
    $planTokens = @('--fast', 'first or the last', 'fast_mode: true', 'child_ci: integration_only')
    $orchestrateTokens = @('review_mode: "concurrent"', 'step8_status: "not-applicable"', 'git push -u origin', 'does not merge', 'merge_status: "worktree_created"', 'pr_number: null', 'merge_commit_sha: null', 'refs/remotes/origin/')
    $briefTokens = @('Fast mode (#1246):', 'enforce-epic-merge-gate-direct.ps1', 'EPIC_FAST_MERGE_NOT_VERIFIED', 'fast-mode-skill-contract.Tests.ps1')
    $briefSections = @('## Hook Execution Context', '## CI Shape and Required Checks', '## MCP Surfaces Run the Installed Extension', '## Contract Tests That Pin Mirrored Files')

    $rows = [System.Collections.Generic.List[hashtable]]::new()
    foreach ($root in @($claude, $claudeBundle)) {
        $rows.Add(@{ Unit = 'epic-orchestrate manifest'; Path = "$root/skills/epic-orchestrate/SKILL.md"; Sections = @('## Epic Dependency Manifest'); Label = $skill; Tokens = $manifestTokens })
        $rows.Add(@{ Unit = 'epic-orchestrate checkpoint'; Path = "$root/skills/epic-orchestrate/SKILL.md"; Sections = @('## Epic-Level Checkpoint'); Label = $skill; Tokens = $checkpointTokens })
        $rows.Add(@{ Unit = 'epic-orchestrate procedure'; Path = "$root/skills/epic-orchestrate/SKILL.md"; Sections = @('## Merge-on-Green Kickoff Parameter'); Label = $skill; Tokens = $procedureTokens })
        $rows.Add(@{ Unit = 'epic-orchestrate conflict'; Path = "$root/skills/epic-orchestrate/SKILL.md"; Sections = @('## Merge-Conflict Handling (Fan-In)'); Label = $skill; Tokens = $conflictTokens })
        $rows.Add(@{ Unit = 'epic-orchestrate early-start'; Path = "$root/skills/epic-orchestrate/SKILL.md"; Sections = @('## Early Dependent Starts (early_start)'); Label = $skill; Tokens = $earlyTokens })
        $rows.Add(@{ Unit = 'epic-run'; Path = "$root/skills/epic-run/SKILL.md"; Sections = @('## Procedure'); Label = $skill; Tokens = $runTokens })
        $rows.Add(@{ Unit = 'epic-plan'; Path = "$root/skills/epic-plan/SKILL.md"; Sections = @('## Decomposition and Wave Design'); Label = $skill; Tokens = $planTokens })
        $rows.Add(@{ Unit = 'orchestrate'; Path = "$root/skills/orchestrate/SKILL.md"; Sections = @("## Step S9 $([char]0x2014) CI Green Gate", '## PR Creation Gate'); Label = $skill; Tokens = $orchestrateTokens })
        $rows.Add(@{ Unit = 'brief'; Path = "$root/skills/execution-environment/SKILL.md"; Sections = $briefSections; Label = $brief; Tokens = $briefTokens })
    }
    foreach ($root in @($agents, $agentsBundle)) {
        $rows.Add(@{ Unit = 'epic-orchestrate manifest'; Path = "$root/skills/epic-orchestrate/SKILL.md"; Sections = @('## Manifest Contract'); Label = $skill; Tokens = $manifestTokens })
        $rows.Add(@{ Unit = 'epic-orchestrate checkpoint'; Path = "$root/skills/epic-orchestrate/SKILL.md"; Sections = @('## Status Projection and Checkpoint'); Label = $skill; Tokens = $checkpointTokens })
        $rows.Add(@{ Unit = 'epic-orchestrate procedure'; Path = "$root/skills/epic-orchestrate/SKILL.md"; Sections = @('## Fan-In and Conflict Handling'); Label = $skill; Tokens = $procedureTokens })
        $rows.Add(@{ Unit = 'epic-orchestrate conflict'; Path = "$root/skills/epic-orchestrate/SKILL.md"; Sections = @('## Fan-In and Conflict Handling'); Label = $skill; Tokens = $conflictTokens })
        $rows.Add(@{ Unit = 'epic-orchestrate early-start'; Path = "$root/skills/epic-orchestrate/SKILL.md"; Sections = @('## Early Dependent Starts (early_start)'); Label = $skill; Tokens = $earlyTokens })
        $rows.Add(@{ Unit = 'epic-run'; Path = "$root/skills/epic-run/SKILL.md"; Sections = @('## Procedure'); Label = $skill; Tokens = $runTokens })
        $rows.Add(@{ Unit = 'epic-plan'; Path = "$root/skills/epic-plan/SKILL.md"; Sections = @('## Decomposition and Wave Design'); Label = $skill; Tokens = $planTokens })
        $rows.Add(@{ Unit = 'orchestrate'; Path = "$root/skills/orchestrate/SKILL.md"; Sections = @('## CI Green Gate', '## PR Creation Gate'); Label = $skill; Tokens = $orchestrateTokens })
        $rows.Add(@{ Unit = 'brief'; Path = "$root/skills/execution-environment/SKILL.md"; Sections = $briefSections; Label = $brief; Tokens = $briefTokens })
    }
    $script:UnitRows = @($rows)
    $script:RuleRows = @(
        @{ Path = 'scripts/harness-generation/sources/rules/orchestrator-state.md' }
        @{ Path = '.claude/rules/orchestrator-state.md' }
        @{ Path = 'extensions/drm-copilot/resources/claude-customizations/.claude/rules/orchestrator-state.md' }
    )
    $script:TemplateRows = @(
        @{ Path = '.dev/templates/epic/epic.md' }
        @{ Path = 'extensions/drm-copilot/resources/feature-templates/epic/epic.md' }
    )
    $script:HintRows = @(
        @{ Path = '.claude/skills/epic-run/SKILL.md'; Hint = 'argument-hint: "[epic-slug] [--fast]"' }
        @{ Path = 'extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-run/SKILL.md'; Hint = 'argument-hint: "[epic-slug] [--fast]"' }
        @{ Path = '.claude/skills/epic-plan/SKILL.md'; Hint = 'argument-hint: "[--fast] [epic objective or epic-manifest-path]"' }
        @{ Path = 'extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-plan/SKILL.md'; Hint = 'argument-hint: "[--fast] [epic objective or epic-manifest-path]"' }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path

    function Get-FastModeRepoText {
        # Read one repository file as LF text.
        param([Parameter(Mandatory)][string] $RelativePath)
        return ([System.IO.File]::ReadAllText((Join-Path $script:RepoRoot $RelativePath))).Replace("`r`n", "`n")
    }

    function Get-FastModeSectionLine {
        # Return the lines of the level-two section that opens with Heading, without the heading.
        param([Parameter(Mandatory)][string] $Text, [Parameter(Mandatory)][string] $Heading)
        $lines = $Text.Split("`n")
        $start = [array]::IndexOf($lines, $Heading)
        if ($start -lt 0) { return [string[]]@() }
        $body = [System.Collections.Generic.List[string]]::new()
        for ($i = $start + 1; $i -lt $lines.Count; $i++) {
            if ($lines[$i].StartsWith('## ', [System.StringComparison]::Ordinal) -or $lines[$i].StartsWith('<!-- harness-section', [System.StringComparison]::Ordinal)) { break }
            $body.Add($lines[$i])
        }
        return [string[]]$body.ToArray()
    }

    function Get-FastModeUnitText {
        # Join every labeled unit of the given sections into one space-separated string.
        param([Parameter(Mandatory)][string] $Text, [Parameter(Mandatory)][string[]] $Sections, [Parameter(Mandatory)][string] $Label)
        $units = [System.Collections.Generic.List[string]]::new()
        foreach ($heading in $Sections) {
            $collecting = $false
            foreach ($line in (Get-FastModeSectionLine -Text $Text -Heading $heading)) {
                $trimmed = $line.Trim()
                $item = if ($trimmed.StartsWith('- ', [System.StringComparison]::Ordinal)) { $trimmed.Substring(2) } else { $trimmed }
                if ($item.StartsWith($Label, [System.StringComparison]::Ordinal)) { $collecting = $true; $units.Add($item); continue }
                if (-not $collecting) { continue }
                if ($trimmed.Length -eq 0 -or $trimmed.StartsWith('- ', [System.StringComparison]::Ordinal) -or $trimmed.StartsWith('#', [System.StringComparison]::Ordinal) -or $trimmed -match '^\d+\.\s') { $collecting = $false; continue }
                $units[$units.Count - 1] = $units[$units.Count - 1] + ' ' + $trimmed
            }
        }
        return ($units -join ' ')
    }
}

Describe 'epic fast-mode labeled units (issue #1246)' {
    It 'FMC-UNIT <Unit> in <Path> carries every token' -ForEach $script:UnitRows {
        # Arrange
        $text = Get-FastModeRepoText -RelativePath $Path

        # Act
        $unit = Get-FastModeUnitText -Text $text -Sections $Sections -Label $Label
        $missing = @($Tokens | Where-Object { -not $unit.Contains($_, [System.StringComparison]::Ordinal) })

        # Assert
        $unit | Should -Not -BeNullOrEmpty -Because "$Path holds a '$Label' unit in $($Sections -join ', ')"
        $missing | Should -BeNullOrEmpty -Because "the $Unit unit of $Path names every asserted token"
        $unit.Contains('Child CI opt-out', [System.StringComparison]::Ordinal) | Should -BeFalse -Because 'a fast-mode unit lies outside every Child CI opt-out unit'
    }

    It 'FMC-RULE <Path> carries the epic fast mode section' -ForEach $script:RuleRows {
        # Arrange
        $text = Get-FastModeRepoText -RelativePath $Path

        # Act
        $section = (Get-FastModeSectionLine -Text $text -Heading '## Epic fast mode (issue #1246)') -join ' '
        $tokens = @('EPIC_FAST_MERGE_NOT_VERIFIED', 'Checkpoint completion validation failed: fast_mode requires child_ci integration_only.', 'policy-level control')

        # Assert
        $text.Contains("`n## Epic fast mode (issue #1246)`n", [System.StringComparison]::Ordinal) | Should -BeTrue
        @($tokens | Where-Object { -not $section.Contains($_, [System.StringComparison]::Ordinal) }) | Should -BeNullOrEmpty
    }

    It 'FMC-TEMPLATE <Path> carries the commented fast_mode line' -ForEach $script:TemplateRows {
        (Get-FastModeRepoText -RelativePath $Path).Split("`n") | Should -Contain '# fast_mode: true'
    }

    It 'FMC-HINT <Path> carries the fast argument hint' -ForEach $script:HintRows {
        (Get-FastModeRepoText -RelativePath $Path).Split("`n") | Should -Contain $Hint
    }

    It 'FMC-NEGATIVE-UNIT-REMOVED finds no unit when the labeled paragraph is removed from in-memory text' {
        # Arrange
        $with = "## Procedure`n`nFast mode (issue #1246): use --fast with resume.`n`n## Scope`n"
        $without = "## Procedure`n`nOther text.`n`n## Scope`n"

        # Act and Assert
        (Get-FastModeUnitText -Text $with -Sections @('## Procedure') -Label 'Fast mode (issue #1246):') | Should -Not -BeNullOrEmpty
        (Get-FastModeUnitText -Text $without -Sections @('## Procedure') -Label 'Fast mode (issue #1246):') | Should -BeNullOrEmpty
    }

    It 'FMC-NEGATIVE-TOKEN-REMOVED reports a token removed from an in-memory unit' {
        # Arrange
        $text = "## Procedure`n`nFast mode (issue #1246): use --fast and stop on a`nusage stop.`n`n## Scope`n"
        $unit = Get-FastModeUnitText -Text $text.Replace('usage stop', 'halt') -Sections @('## Procedure') -Label 'Fast mode (issue #1246):'

        # Act
        $missing = @(@('--fast', 'usage stop') | Where-Object { -not $unit.Contains($_, [System.StringComparison]::Ordinal) })

        # Assert
        $missing | Should -Be @('usage stop')
        (Get-FastModeUnitText -Text $text -Sections @('## Procedure') -Label 'Fast mode (issue #1246):') | Should -BeLike '*on a usage stop.*'
    }
}
