#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Contract guard for the agent memory commit-point text of the skills (issue #1273).

.DESCRIPTION
    Each row reads one copy of a skill, extracts the named section (from its heading to the next
    heading of the same or a higher level, ignoring headings inside fenced blocks), collapses every
    run of whitespace to one space, and requires every token of the row inside that section,
    compared ordinally with String.Contains. No row reads a whole file where a section is named.

    Reads committed text only. No test creates a file, starts a process, or reads a clock.
#>

BeforeDiscovery {
    $claudeBundle = 'extensions/drm-harness/resources/claude-customizations/'
    $codexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations/'
    $enDash = [string][char]0x2013

    $orchestrateClaude = '.claude/skills/orchestrate/SKILL.md'
    $orchestrateCodex = '.agents/skills/orchestrate/SKILL.md'
    $memorySection = '## Agent Memory Commit Points'
    $pointer = '`## Agent Memory Commit Points`'

    $orchestrateCopy = @(
        @{ Copy = 'claude'; File = $orchestrateClaude }
        @{ Copy = 'claude-bundle'; File = $claudeBundle + $orchestrateClaude }
        @{ Copy = 'codex'; File = $orchestrateCodex }
        @{ Copy = 'codex-bundle'; File = $codexBundle + $orchestrateCodex }
    )
    $orchestrateSpec = @(
        @{ Unit = 'AC-24-SEQUENCE'; Heading = $memorySection; Tokens = @('Invoke-AgentMemoryCommitCheck.ps1', 'git add -- <paths>', 'include them in the stage commit', 'Workers do not commit memory') }
        @{ Unit = 'AC-24-STAGES'; Heading = $memorySection; Tokens = @('Research, spec, plan, and preflight fixes', 'post-preflight preparation commit', 'runtime-tier evidence commit', 'pre-review commit', 'review-records commit', 'pre-R4 commit', 'stage-timing commit', 'Halt (any `blocked_reason`)', 'Commit before stopping') }
        @{ Unit = 'AC-25-CANDIDATE'; Heading = $memorySection; Tokens = @('a pre-R4 change set that holds only `.claude/agent-memory/` paths is not a remediation candidate', 'candidate_applied: false') }
        @{ Unit = 'AC-25-LOOP'; Heading = "## Remediation Loop (R1${enDash}R5)"; Tokens = @($pointer, 'holds only `.claude/agent-memory/` paths is not a remediation candidate') }
        @{ Unit = 'AC-28-TRUNK'; Heading = $memorySection; Tokens = @('never commits memory to `main`', '`documentationandmemories` consolidation branch') }
        @{ Unit = 'AC-29-MODES'; Heading = $memorySection; Tokens = @('"ignored, nothing to commit"', 'and continue', 'AGENT_MEMORY_PRIVACY_FINDING:', 'AGENT_MEMORY_PRIVACY_CONFIG_INVALID:', 'stage nothing for that commit point and halt') }
        @{ Unit = 'AC-24-PTR-TIMING'; Heading = '## Checkpoint Handling'; Tokens = @($pointer, 'stage-timing commit') }
        @{ Unit = 'AC-24-PTR-PREP'; Heading = '## Preparation Mode'; Tokens = @($pointer, 'preparation commit') }
        @{ Unit = 'AC-24-PTR-HALT'; Heading = '## Post-Review Outcome Evaluation'; Tokens = @($pointer, 'Every halt') }
        @{ Unit = 'AC-24-PTR-RECORDS'; Heading = '## Review Verdict Status (review/verdict)'; Tokens = @($pointer, 'review-records commit') }
    )
    $rows = [System.Collections.Generic.List[hashtable]]::new()
    foreach ($spec in $orchestrateSpec) {
        foreach ($copy in $orchestrateCopy) {
            $rows.Add(@{ Case = "$($spec.Unit) [$($copy.Copy)]"; File = $copy.File; Heading = $spec.Heading; Tokens = $spec.Tokens })
        }
    }
    # The pre-review commit and the execution-mode research commit have copy-specific sections.
    foreach ($copy in @(@{ Copy = 'claude'; File = $orchestrateClaude }, @{ Copy = 'claude-bundle'; File = $claudeBundle + $orchestrateClaude })) {
        $rows.Add(@{ Case = "AC-24-PTR-REVIEW [$($copy.Copy)]"; File = $copy.File; Heading = '## Pre-Feature-Review Commit'; Tokens = @($pointer, 'checked path list') })
        $rows.Add(@{ Case = "AC-24-PTR-TIER [$($copy.Copy)]"; File = $copy.File; Heading = '### Runtime Tier Before Planning (issue #1244)'; Tokens = @($pointer, 'runtime-tier evidence commit') })
    }
    foreach ($copy in @(@{ Copy = 'codex'; File = $orchestrateCodex }, @{ Copy = 'codex-bundle'; File = $codexBundle + $orchestrateCodex })) {
        $rows.Add(@{ Case = "AC-24-PTR-REVIEW [$($copy.Copy)]"; File = $copy.File; Heading = '## Pre-Review Commit'; Tokens = @($pointer, 'checked path list') })
    }

    # Epic coordinators (P5-T2): AC-26 and AC-29 on the memory paragraph, AC-30 on the index pass.
    $epicMemoryTokens = @('epic/<epic-slug>-integration', 'each fan-in commit', 'at halt or completion', 'never commits memory directly to the trunk', 'Invoke-AgentMemoryCommitCheck.ps1', 'git add -- <paths>', '"ignored, nothing to commit" and continues', 'stages nothing and halts')
    $indexTokens = @('mcp__drm-harness__resolve_additive_index_conflicts', '.claude/agent-memory/**/MEMORY.md', 'Note files are never passed to it', 'same-note conflict follows', 'Until the installed extension carries the tool')
    $commitFormTokens = @('bookkeeping_roots', '`.claude/agent-memory/`', 'declared bookkeeping roots')
    $planCodex = '.agents/skills/epic-plan/SKILL.md'
    $planClaude = '.claude/skills/epic-plan/SKILL.md'
    $epicCodex = '.agents/skills/epic-orchestrate/SKILL.md'
    $epicClaude = '.claude/skills/epic-orchestrate/SKILL.md'
    $epicSpec = @(
        @{ Unit = 'AC-26-PLAN-MEMORY'; Claude = @($planClaude, '## Fan-In to the Integration Branch'); Codex = @($planCodex, '## Fan-In'); Tokens = $epicMemoryTokens }
        @{ Unit = 'AC-30-PLAN-INDEX'; Claude = @($planClaude, '## Fan-In to the Integration Branch'); Codex = @($planCodex, '## Fan-In'); Tokens = $indexTokens }
        @{ Unit = 'PLAN-COMMIT-FORM'; Claude = @($planClaude, '### Integration Commit Form (issue #539)'); Codex = @($planCodex, '## Integration Commit Form'); Tokens = $commitFormTokens }
        @{ Unit = 'AC-26-EPIC-MEMORY'; Claude = @($epicClaude, '## Epic Integration Branch Lifecycle'); Codex = @($epicCodex, '## Fan-In and Conflict Handling'); Tokens = $epicMemoryTokens + @('each status-document or sync commit', 'after each child merge') }
        @{ Unit = 'AC-30-EPIC-INDEX'; Claude = @($epicClaude, '## Merge-Conflict Handling (Fan-In)'); Codex = @($epicCodex, '## Fan-In and Conflict Handling'); Tokens = $indexTokens }
    )
    foreach ($spec in $epicSpec) {
        foreach ($copy in @(
                @{ Copy = 'claude'; File = $spec.Claude[0]; Heading = $spec.Claude[1] }
                @{ Copy = 'claude-bundle'; File = $claudeBundle + $spec.Claude[0]; Heading = $spec.Claude[1] }
                @{ Copy = 'codex'; File = $spec.Codex[0]; Heading = $spec.Codex[1] }
                @{ Copy = 'codex-bundle'; File = $codexBundle + $spec.Codex[0]; Heading = $spec.Codex[1] }
            )) {
            $rows.Add(@{ Case = "$($spec.Unit) [$($copy.Copy)]"; File = $copy.File; Heading = $copy.Heading; Tokens = $spec.Tokens })
        }
    }

    # Parallel coordinators and cleanup (P5-T3): Claude copies and their bundles only (PC-5).
    $modeTokens = @('Invoke-AgentMemoryCommitCheck.ps1', '"ignored, nothing to commit" and continues', 'stages nothing and halts')
    $parallelPlan = '.claude/skills/parallel-plan/SKILL.md'
    $parallelOrchestrate = '.claude/skills/parallel-orchestrate/SKILL.md'
    $cleanup = '.claude/skills/cleanup-merged-worktrees/SKILL.md'
    $claudeSpec = @(
        @{ Unit = 'AC-27-PLAN-MANIFEST'; File = $parallelPlan; Heading = '## Manifest Authoring'; Tokens = $modeTokens + @('parallel/<slug>-plan', 'with the manifest commit and at each halt', 'never commits memory directly to the trunk') }
        @{ Unit = 'PLAN-COMMIT-FORM-PARALLEL'; File = $parallelPlan; Heading = '### Integration Commit Form (issue #539)'; Tokens = $commitFormTokens }
        @{ Unit = 'AC-27-ORCH-INVARIANT'; File = $parallelOrchestrate; Heading = '## Parallel Manifest Consumption'; Tokens = $modeTokens + @('The one other permitted tree is `.claude/agent-memory/`', 'parallel/<slug>-plan', 'at each halt and in Run Closing substep 3', 'never commits memory directly to the trunk') }
        @{ Unit = 'AC-27-RUN-CLOSING'; File = $parallelOrchestrate; Heading = '### Run Closing'; Tokens = $modeTokens + @('`.claude/agent-memory/` paths, the one other permitted tree', 'git add -- .claude/agent-memory/<agent>/<note>.md') }
        @{ Unit = 'AC-20-TRIAGE-HOME'; File = $cleanup; Heading = '## Dirty Worktree Triage Procedure'; Tokens = @('CLEANUP_WT_CONSOLIDATION_PATH', 'documentationandmemories', 'integration worktree', 'consolidation_worktree_path', 'clear_agent_memory_dirt', 'REFUSED-UNIQUE') }
        @{ Unit = 'AC-28-CLEANUP-TRUNK'; File = $cleanup; Heading = '## Dirty Worktree Triage Procedure'; Tokens = @('never commits memory to `main`', '`documentationandmemories` consolidation branch', 'notes in a removed child worktree are deleted with it') }
        @{ Unit = 'CLEANUP-RECORDS'; File = $cleanup; Heading = '## Report Line Contract'; Tokens = @('STAGED_TREE_IS_COMMIT | AGENT_MEMORY | UNIQUE', '`MEMORY_ONLY`, emitted when every status entry is `AGENT_MEMORY`') }
    )
    foreach ($spec in $claudeSpec) {
        foreach ($copy in @(@{ Copy = 'claude'; File = $spec.File }, @{ Copy = 'claude-bundle'; File = $claudeBundle + $spec.File })) {
            $rows.Add(@{ Case = "$($spec.Unit) [$($copy.Copy)]"; File = $copy.File; Heading = $spec.Heading; Tokens = $spec.Tokens })
        }
    }

    # Coordinator agents (P6-T1, AC-34): the commit duty and its target in each agent body.
    $dutyTokens = @('Agent memory commit duty (issue #1273)', 'Invoke-AgentMemoryCommitCheck.ps1', 'Workers do not commit memory', 'stages nothing and halts')
    $agentSpec = @(
        @{ Unit = 'AC-34-ORCHESTRATOR'; File = '.claude/agents/orchestrator.md'; Heading = '## Checkpoint Persistence'; Codex = @('.codex/agents/orchestrator.toml', '## Checkpoint Persistence'); Target = 'on the item branch' }
        @{ Unit = 'AC-34-EPIC-PLANNER'; File = '.claude/agents/epic-planner.md'; Heading = '## Checkpoint Persistence'; Codex = @('.codex/agents/epic-planner.toml', '## Checkpoint'); Target = 'on `epic/<epic-slug>-integration` with each fan-in commit' }
        @{ Unit = 'AC-34-EPIC-ORCHESTRATOR'; File = '.claude/agents/epic-orchestrator.md'; Heading = '## Checkpoint Persistence'; Codex = @('.codex/agents/epic-orchestrator.toml', '## Checkpoint and Status'); Target = 'on `epic/<epic-slug>-integration` with each status-document or sync commit' }
        @{ Unit = 'AC-34-PARALLEL-PLANNER'; File = '.claude/agents/parallel-planner.md'; Heading = '## Checkpoint Persistence'; Codex = $null; Target = 'on `parallel/<slug>-plan` with the manifest commit' }
        @{ Unit = 'AC-34-PARALLEL-ORCHESTRATOR'; File = '.claude/agents/parallel-orchestrator.md'; Heading = '## Checkpoint Persistence'; Codex = $null; Target = 'on `parallel/<slug>-plan` at each halt and in Run Closing substep 3' }
    )
    foreach ($spec in $agentSpec) {
        $copies = [System.Collections.Generic.List[hashtable]]::new()
        $copies.Add(@{ Copy = 'claude'; File = $spec.File; Heading = $spec.Heading })
        $copies.Add(@{ Copy = 'claude-bundle'; File = $claudeBundle + $spec.File; Heading = $spec.Heading })
        if ($null -ne $spec.Codex) {
            $copies.Add(@{ Copy = 'codex'; File = $spec.Codex[0]; Heading = $spec.Codex[1] })
            $copies.Add(@{ Copy = 'codex-bundle'; File = $codexBundle + $spec.Codex[0]; Heading = $spec.Codex[1] })
        }
        foreach ($copy in $copies) {
            $rows.Add(@{ Case = "$($spec.Unit) [$($copy.Copy)]"; File = $copy.File; Heading = $copy.Heading; Tokens = $dutyTokens + @($spec.Target) })
        }
    }

    # Standing rule (P6-T2, AC-36): the owner rule in every rendered target and its bundle copy.
    $ruleTokens = @('committed together with the work that produced them', 'committed periodically', 'never left uncommitted at the end of a stage', 'Invoke-AgentMemoryCommitCheck.ps1', '`documentationandmemories` consolidation branch')
    foreach ($copy in @(
            @{ Copy = 'claude-rule'; File = '.claude/rules/agent-memory.md' }
            @{ Copy = 'claude-rule-bundle'; File = $claudeBundle + '.claude/rules/agent-memory.md' }
            @{ Copy = 'codex-skill'; File = '.agents/skills/agent-memory/SKILL.md' }
            @{ Copy = 'codex-skill-bundle'; File = $codexBundle + '.agents/skills/agent-memory/SKILL.md' }
            @{ Copy = 'copilot-instruction'; File = '.github/instructions/agent-memory.instructions.md' }
            @{ Copy = 'copilot-instruction-bundle'; File = 'extensions/drm-harness/resources/customizations/.github/instructions/agent-memory.instructions.md' }
        )) {
        $rows.Add(@{ Case = "AC-36-RULE [$($copy.Copy)]"; File = $copy.File; Heading = '# Agent Memory'; Tokens = $ruleTokens })
    }

    # Execution-environment brief (P6-T3, AC-38): the four byte-identical copies carry the bullets.
    $briefTokens = @('-AdditionalTree', 'Get-OrchestrationBookkeepingDeclaredRoot', 'validate-agent-memory-committed.ps1', 'AGENT_MEMORY_UNCOMMITTED:', 'AGENT_MEMORY_CHECK_UNAVAILABLE:', 'Invoke-AgentMemoryCommitCheck.ps1', 'AGENT_MEMORY_PRIVACY_CONFIG_INVALID:', 'AGENT_MEMORY_PRIVACY_FINDING:', 'Memory records rule (#1273)', 'Codex has no stop-hook twin')
    foreach ($copy in @(
            @{ Copy = 'codex-source'; File = '.agents/skills/execution-environment/SKILL.md' }
            @{ Copy = 'claude'; File = '.claude/skills/execution-environment/SKILL.md' }
            @{ Copy = 'claude-bundle'; File = $claudeBundle + '.claude/skills/execution-environment/SKILL.md' }
            @{ Copy = 'codex-bundle'; File = $codexBundle + '.agents/skills/execution-environment/SKILL.md' }
        )) {
        $rows.Add(@{ Case = "AC-38-BRIEF-HOOKS [$($copy.Copy)]"; File = $copy.File; Heading = '## Hook Execution Context'; Tokens = $briefTokens })
        $rows.Add(@{ Case = "AC-38-BRIEF-CONTRACTS [$($copy.Copy)]"; File = $copy.File; Heading = '## Contract Tests That Pin Mirrored Files'; Tokens = @('agent-memory-skill-contract.Tests.ps1') })
    }
    $script:Row = $rows.ToArray()
    $script:CaseCount = @(@{ Cases = @($script:Row.Case) })
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path

    function Get-AmcText {
        <#
        .SYNOPSIS
            Return the LF-normalized text of one repository file.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([Parameter(Mandatory)][string] $RelativePath)

        return ([System.IO.File]::ReadAllText((Join-Path $script:RepoRoot $RelativePath))).Replace("`r`n", "`n")
    }

    function Get-AmcSection {
        <#
        .SYNOPSIS
            Return the whitespace-collapsed text of the section that starts with the exact heading.
        .DESCRIPTION
            The section runs from the line after the heading to the next heading of the same or a
            higher level; a heading inside a fenced block does not end it. Returns an empty string
            when the heading is absent.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([Parameter(Mandatory)][AllowEmptyString()][string] $Text, [Parameter(Mandatory)][string] $Heading)

        $lines = $Text.Split("`n")
        $start = [Array]::IndexOf($lines, $Heading)
        if ($start -lt 0) { return '' }
        $level = $Heading.Length - $Heading.TrimStart('#').Length
        $section = [System.Collections.Generic.List[string]]::new()
        $inFence = $false
        for ($index = $start + 1; $index -lt $lines.Count; $index++) {
            $line = $lines[$index]
            if ($line.StartsWith('```', [System.StringComparison]::Ordinal)) { $inFence = -not $inFence }
            if (-not $inFence -and $line -match '^(#+) ') {
                if ($Matches[1].Length -le $level) { break }
            }
            $section.Add($line)
        }
        return (($section -join ' ') -replace '\s+', ' ').Trim()
    }
}

Describe 'agent memory commit-point skill text (issue #1273)' {
    It 'AMC-CASE-LABELS-DISTINCT gives every row a distinct case label' -ForEach $script:CaseCount {
        @($Cases | Sort-Object -Unique).Count | Should -Be @($Cases).Count
    }

    It 'AMC <Case> holds every token in <Heading>' -ForEach $script:Row {
        # Arrange
        $section = Get-AmcSection -Text (Get-AmcText -RelativePath $File) -Heading $Heading

        # Act
        $missing = @($Tokens | Where-Object { -not $section.Contains($_) })

        # Assert
        $section.Length | Should -BeGreaterThan 0 -Because "$File carries the section $Heading"
        $missing.Count | Should -Be 0 -Because "$File is missing in ${Heading}: $($missing -join ' | ')"
    }

    Context 'section helper' {
        It 'AMC-HELPER-ABSENT returns an empty string for a missing heading' {
            # Arrange
            $text = "# Title`n`n## Other`n`nbody"

            # Act
            $section = Get-AmcSection -Text $text -Heading '## Missing'

            # Assert
            $section | Should -BeExactly ''
        }

        It 'AMC-HELPER-LEVEL keeps a deeper heading and stops at the same level' {
            # Arrange
            $text = "## A`nfirst`n### A.1`nsecond`n## B`noutside"

            # Act
            $section = Get-AmcSection -Text $text -Heading '## A'

            # Assert
            $section | Should -BeExactly 'first ### A.1 second'
        }

        It 'AMC-HELPER-SUBSECTION stops a level-three section at a level-two heading' {
            # Arrange
            $text = "### S`n  inside   text`n## Next`noutside"

            # Act
            $section = Get-AmcSection -Text $text -Heading '### S'

            # Assert
            $section | Should -BeExactly 'inside text'
        }

        It 'AMC-HELPER-FENCE ignores a heading inside a fenced block' {
            # Arrange
            $text = "## A`n``````text`n## not a heading`n```````nafter`n## B"

            # Act
            $section = Get-AmcSection -Text $text -Heading '## A'

            # Assert
            $section | Should -BeExactly '```text ## not a heading ``` after'
        }
    }
}
