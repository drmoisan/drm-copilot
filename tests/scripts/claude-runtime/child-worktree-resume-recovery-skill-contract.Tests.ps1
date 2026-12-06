#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Contract guard for the child resume and recovery text of the skills, rule, executor, and brief (issue #1274).

.DESCRIPTION
    Each row reads one copy, extracts the named level-two section (or the named level-three
    subsection inside its level-two section), collapses its whitespace, and requires every token of
    the row, compared ordinally with String.Contains. The new child-worktree-recovery skill is read
    whole. The executor rows read `## Execution Protocol` of every executor copy, require the
    `**Task commits (issue #1274).**` paragraph after the `[expect-fail]` paragraph, and require
    `## Toolchain Commands` to hold no `git push`. The brief rows select the labeled bullet of
    `## Hook Execution Context`. A privacy row applies PD1 to PD4 of
    config/push-down-privacy-patterns.json to every new file of issue #1274 and to the #1274
    sections of the edited files.

    Reads committed text only. No test creates a file, starts a process, or reads a clock.
#>

BeforeDiscovery {
    $claudeBundle = 'extensions/drm-harness/resources/claude-customizations/'
    $codexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations/'

    $skill = '.claude/skills/child-worktree-recovery/SKILL.md'
    $epicRun = '.claude/skills/epic-run/SKILL.md'
    $parallel = '.claude/skills/parallel-orchestrate/SKILL.md'
    $orchestrate = @('.claude/skills/orchestrate/SKILL.md', ($claudeBundle + '.claude/skills/orchestrate/SKILL.md'), '.agents/skills/orchestrate/SKILL.md', ($codexBundle + '.agents/skills/orchestrate/SKILL.md'))
    $rule = @('.claude/rules/orchestrator-state.md', ($claudeBundle + '.claude/rules/orchestrator-state.md'), '.agents/skills/orchestrator-state/SKILL.md', ($codexBundle + '.agents/skills/orchestrator-state/SKILL.md'))
    $brief = @('.claude/skills/execution-environment/SKILL.md', ($claudeBundle + '.claude/skills/execution-environment/SKILL.md'), '.agents/skills/execution-environment/SKILL.md', ($codexBundle + '.agents/skills/execution-environment/SKILL.md'))
    $executor = [System.Collections.Generic.List[string]]::new()
    $executor.Add('.claude/agents/atomic-executor.md')
    $executor.Add($claudeBundle + '.claude/agents/atomic-executor.md')
    foreach ($suffix in @('', '-c1', '-c2', '-c3', '-c3-elevated', '-c4')) {
        $executor.Add(".codex/agents/atomic-executor$suffix.toml")
        $executor.Add($codexBundle + ".codex/agents/atomic-executor$suffix.toml")
    }

    $rows = [System.Collections.Generic.List[hashtable]]::new()
    foreach ($file in @($skill, ($claudeBundle + $skill))) {
        $rows.Add(@{ Case = "SKILL [$file]"; File = $file; Heading = ''; Sub = ''; Tokens = @('Invoke-ChildWorktreeRecovery.ps1', 'recovery.issue-', 'commit -F', 'push -u origin', 'artifacts/orchestration/handoff/', 'CHILD_RECOVERY_PRIVACY_FINDING', 'policy-level control', 'own checkpoint') })
        $rows.Add(@{ Case = "SKILL-PROCEDURE [$file]"; File = $file; Heading = '## Procedure'; Sub = ''; Tokens = @("-C '<W>'", 'add_paths') })
        $rows.Add(@{ Case = "SKILL-RECEIPT [$file]"; File = $file; Heading = '## Receipt and Gate Leg'; Sub = ''; Tokens = @('add_paths', 'paths_sha256', 'staged index', 'already staged') })
        $rows.Add(@{ Case = "SKILL-ARCHIVE [$file]"; File = $file; Heading = '## After the Commit'; Sub = ''; Tokens = @('move it to', 'artifacts/orchestration/handoff/') })
    }
    foreach ($file in @($epicRun, ($claudeBundle + $epicRun))) {
        $rows.Add(@{ Case = "RUN [$file]"; File = $file; Heading = '## Resuming a Stopped Child (issue #1274)'; Sub = ''; Tokens = @('branch:', 'Canonical issue number for this feature is', 'git -C', 'run-test-suite.sh', 'artifacts/orchestration/handoff/', 'child-worktree-recovery') })
    }
    foreach ($file in @($parallel, ($claudeBundle + $parallel))) {
        $rows.Add(@{ Case = "PARALLEL [$file]"; File = $file; Heading = '## Per-Item Branch and Worktree Lifecycle'; Sub = '### Resuming a Stopped Item (issue #1274)'; Tokens = @('not epic scope', 'child-worktree-recovery', 'own checkpoint') })
    }
    foreach ($file in $orchestrate) {
        $rows.Add(@{ Case = "CADENCE [$file]"; File = $file; Heading = '## Task Commit Cadence (issue #1274)'; Sub = ''; Tokens = @('merge-base', '...HEAD', 'empty staged set', '.claude/agent-memory/') })
        $rows.Add(@{ Case = "DENIAL [$file]"; File = $file; Heading = '## Gate Denial Recording (issue #1274)'; Sub = ''; Tokens = @('gate_denial', 'policy_hold', 'reason_code') })
    }
    foreach ($file in $rule) {
        $rows.Add(@{ Case = "RULE [$file]"; File = $file; Heading = '## Gate Denial Key (issue #1274)'; Sub = ''; Tokens = @('gate_denial', 'policy_hold', 'reason_code', 'recovery') })
    }
    foreach ($file in $executor) {
        $rows.Add(@{ Case = "EXECUTOR [$file]"; File = $file; Heading = '## Execution Protocol'; Sub = ''; Tokens = @('**Task commits (issue #1274).**', 'git add --', 'git commit', '.claude/agent-memory/', 'git push -u origin', 'S5') })
    }
    foreach ($file in $brief) {
        $rows.Add(@{ Case = "BRIEF-TEST [$file]"; File = $file; Heading = '## Contract Tests That Pin Mirrored Files'; Sub = ''; Tokens = @('child-worktree-resume-recovery-skill-contract.Tests.ps1') })
    }
    $script:SectionRow = $rows.ToArray()
    $script:OrderRow = @($executor | ForEach-Object { @{ Case = "ORDER [$_]"; File = $_ } })
    $script:AbsenceRow = @($executor | ForEach-Object { @{ Case = "ABSENCE [$_]"; File = $_ } })
    $script:BulletRow = @($brief | ForEach-Object { @{ Case = "BRIEF-BULLET [$_]"; File = $_ } })
    $script:NoCopyRow = @(@($skill, ($claudeBundle + $skill)) | ForEach-Object { @{ Case = "SKILL-NOCOPY [$_]"; File = $_ } })
    $script:CaseCount = @(@{ Cases = @($script:SectionRow.Case + $script:OrderRow.Case + $script:AbsenceRow.Case + $script:BulletRow.Case + $script:NoCopyRow.Case) })
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $script:ClaudeBundle = 'extensions/drm-harness/resources/claude-customizations/'
    $script:CodexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations/'
    $script:BulletLabel = 'Bound-child step-aside and child recovery leg (#1274)'

    function Get-CwrText {
        <#
        .SYNOPSIS
            Return the LF-normalized text of one repository file, or $null when it is absent.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([Parameter(Mandatory)][string] $RelativePath)

        $full = Join-Path $script:RepoRoot $RelativePath
        if (-not [System.IO.File]::Exists($full)) { return $null }
        return ([System.IO.File]::ReadAllText($full)).Replace("`r`n", "`n")
    }

    function Get-CwrSection {
        <#
        .SYNOPSIS
            Return the lines of the section that starts with the exact heading, up to the next heading of the same or a higher level.
        #>
        [CmdletBinding()]
        [OutputType([string[]])]
        param([Parameter(Mandatory)][AllowEmptyCollection()][AllowEmptyString()][string[]] $Line, [Parameter(Mandatory)][string] $Heading)

        $start = [Array]::IndexOf($Line, $Heading)
        if ($start -lt 0) { return [string[]]@() }
        $level = $Heading.IndexOf(' ')
        $section = [System.Collections.Generic.List[string]]::new()
        $inFence = $false
        for ($index = $start + 1; $index -lt $Line.Count; $index++) {
            if ($Line[$index].StartsWith('```', [System.StringComparison]::Ordinal)) { $inFence = -not $inFence }
            if (-not $inFence -and $Line[$index] -match '^(#+) ' -and $Matches[1].Length -le $level) { break }
            $section.Add($Line[$index])
        }
        return [string[]]$section.ToArray()
    }

    function Get-CwrScopedText {
        <#
        .SYNOPSIS
            Return the whitespace-collapsed text of a file, its level-two section, or a subsection of that section.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([Parameter(Mandatory)][string] $File, [AllowEmptyString()][string] $Heading = '', [AllowEmptyString()][string] $Sub = '')

        $text = Get-CwrText -RelativePath $File
        if ($null -eq $text) { return '' }
        $lines = [string[]] $text.Split("`n")
        if ($Heading) { $lines = Get-CwrSection -Line $lines -Heading $Heading }
        if ($Sub) { $lines = Get-CwrSection -Line $lines -Heading $Sub }
        return (($lines -join ' ') -replace '\s+', ' ').Trim()
    }

    function Get-CwrBullet {
        <#
        .SYNOPSIS
            Return the whitespace-collapsed list item of a section that begins with the label, or ''.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([Parameter(Mandatory)][AllowEmptyCollection()][AllowEmptyString()][string[]] $Line, [Parameter(Mandatory)][string] $Label)

        $current = $null
        foreach ($text in $Line) {
            $trimmed = $text.Trim()
            $isItem = $trimmed -match '^[-*]\s'
            if ($null -ne $current -and ($trimmed.Length -eq 0 -or $isItem -or $trimmed.StartsWith('#', [System.StringComparison]::Ordinal))) { break }
            if ($null -ne $current) { $current = "$current $trimmed"; continue }
            if ($isItem -and ($trimmed -replace '^[-*]\s+', '').StartsWith($Label, [System.StringComparison]::Ordinal)) { $current = $trimmed }
        }
        if ($null -eq $current) { return '' }
        return ($current -replace '\s+', ' ').Trim()
    }
}

AfterAll {
    Remove-Module -Name PushDownPrivacyScan -Force -ErrorAction SilentlyContinue
}

Describe 'child worktree resume and recovery text (issue #1274)' {
    It 'CWR-CASE-LABELS-DISTINCT gives every row a distinct case label' -ForEach $script:CaseCount {
        @($Cases | Sort-Object -Unique).Count | Should -Be @($Cases).Count
    }

    It 'CWR <Case> holds every token' -ForEach $script:SectionRow {
        # Act
        $scoped = Get-CwrScopedText -File $File -Heading $Heading -Sub $Sub
        $missing = @($Tokens | Where-Object { -not $scoped.Contains($_) })

        # Assert
        $scoped.Length | Should -BeGreaterThan 0 -Because "$File carries the scoped text"
        $missing.Count | Should -Be 0 -Because "$File is missing: $($missing -join ' | ')"
    }

    It 'CWR <Case> holds no copy instruction in After the Commit' -ForEach $script:NoCopyRow {
        # Act
        $scoped = Get-CwrScopedText -File $File -Heading '## After the Commit'

        # Assert
        $scoped.Length | Should -BeGreaterThan 0 -Because "$File carries the After the Commit section"
        $scoped.Contains('copy it to') | Should -BeFalse -Because 'CR-10 archives a superseded checkpoint by a move, not a copy'
    }

    It 'CWR <Case> places the task-commit paragraph after the expect-fail paragraph' -ForEach $script:OrderRow {
        # Act
        $scoped = Get-CwrScopedText -File $File -Heading '## Execution Protocol'
        $expectFail = $scoped.IndexOf('`[expect-fail]` tasks:', [System.StringComparison]::Ordinal)
        $commits = $scoped.IndexOf('**Task commits (issue #1274).**', [System.StringComparison]::Ordinal)

        # Assert
        $expectFail | Should -BeGreaterOrEqual 0
        $commits | Should -BeGreaterThan $expectFail -Because 'decision D-9 places the paragraph after the expect-fail paragraph'
    }

    It 'CWR <Case> keeps git push out of Toolchain Commands' -ForEach $script:AbsenceRow {
        # Act
        $scoped = Get-CwrScopedText -File $File -Heading '## Toolchain Commands'

        # Assert
        $scoped.Length | Should -BeGreaterThan 0
        $scoped.Contains('git push') | Should -BeFalse -Because 'the Git line of Toolchain Commands stays unchanged'
    }

    It 'CWR <Case> carries the bound-child bullet after the post-fan-in bullet' -ForEach $script:BulletRow {
        # Arrange
        $text = Get-CwrText -RelativePath $File
        $lines = if ($null -eq $text) { [string[]]@() } else { Get-CwrSection -Line ([string[]] $text.Split("`n")) -Heading '## Hook Execution Context' }

        # Act
        $bullet = Get-CwrBullet -Line $lines -Label $script:BulletLabel
        $missing = @(@('Get-OrchestrationEpicBoundChildAdmission', 'Get-OrchestrationChildRecoveryResult', 'Codex', 'policy-level control') | Where-Object { -not $bullet.Contains($_) })
        $joined = $lines -join "`n"

        # Assert
        $bullet.Length | Should -BeGreaterThan 0 -Because "$File carries the labeled bullet"
        $missing.Count | Should -Be 0 -Because "missing: $($missing -join ' | ')"
        $joined.IndexOf('- Post-fan-in allowance (#1136)', [System.StringComparison]::Ordinal) | Should -BeLessThan $joined.IndexOf("- $($script:BulletLabel)", [System.StringComparison]::Ordinal)
    }

    It 'CWR-BRIEF-IDENTITY keeps the four brief copies byte-identical' {
        # Act
        $hashes = @(
            '.claude/skills/execution-environment/SKILL.md'
            ($script:ClaudeBundle + '.claude/skills/execution-environment/SKILL.md')
            '.agents/skills/execution-environment/SKILL.md'
            ($script:CodexBundle + '.agents/skills/execution-environment/SKILL.md')
        ) | ForEach-Object { (Get-FileHash -LiteralPath (Join-Path $script:RepoRoot $_) -Algorithm SHA256).Hash }

        # Assert
        @($hashes | Sort-Object -Unique).Count | Should -Be 1
    }

    It 'CWR-PRIVACY finds no PD1 to PD4 match in the new files and the #1274 sections' {
        # Arrange
        Import-Module -Name (Join-Path $script:RepoRoot 'scripts/ci/PushDownPrivacyScan.psm1') -Force -ErrorAction Stop
        # The converter returns its array with a comma-return; the parentheses enumerate it so Where-Object sees each pattern.
        $pattern = @((ConvertFrom-PushDownPrivacyPatternText -Text (Get-CwrText -RelativePath 'config/push-down-privacy-patterns.json')) | Where-Object { $_.Id -ne 'PD5' })
        $newFile = @(
            '.claude/hooks/hook-epic-bound-child.ps1'
            '.claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1'
            '.claude/lib/child-recovery/ChildWorktreeRecovery.psm1'
            '.claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1'
            '.claude/skills/child-worktree-recovery/SKILL.md'
            'tests/scripts/claude-hooks/hook-epic-bound-child.Tests.ps1'
            'tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1'
            'tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1'
            'tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1'
            'tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1'
            'tests/scripts/claude-lib/child-recovery/Invoke-ChildWorktreeRecovery.Tests.ps1'
            'tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1'
        )
        $scope = [System.Collections.Generic.List[object]]::new()
        foreach ($file in $newFile) { $scope.Add(@{ Path = $file; Text = (Get-CwrText -RelativePath $file) }) }
        $scope.Add(@{ Path = '.claude/skills/epic-run/SKILL.md#resume'; Text = (Get-CwrScopedText -File '.claude/skills/epic-run/SKILL.md' -Heading '## Resuming a Stopped Child (issue #1274)') })
        $scope.Add(@{ Path = '.claude/skills/parallel-orchestrate/SKILL.md#resume'; Text = (Get-CwrScopedText -File '.claude/skills/parallel-orchestrate/SKILL.md' -Heading '## Per-Item Branch and Worktree Lifecycle' -Sub '### Resuming a Stopped Item (issue #1274)') })
        $scope.Add(@{ Path = '.claude/skills/orchestrate/SKILL.md#cadence'; Text = (Get-CwrScopedText -File '.claude/skills/orchestrate/SKILL.md' -Heading '## Task Commit Cadence (issue #1274)') })
        $scope.Add(@{ Path = '.claude/skills/orchestrate/SKILL.md#denial'; Text = (Get-CwrScopedText -File '.claude/skills/orchestrate/SKILL.md' -Heading '## Gate Denial Recording (issue #1274)') })
        $scope.Add(@{ Path = '.claude/rules/orchestrator-state.md#gate-denial'; Text = (Get-CwrScopedText -File '.claude/rules/orchestrator-state.md' -Heading '## Gate Denial Key (issue #1274)') })
        $scope.Add(@{ Path = '.claude/agents/atomic-executor.md#execution-protocol'; Text = (Get-CwrScopedText -File '.claude/agents/atomic-executor.md' -Heading '## Execution Protocol') })

        # Act
        $findings = [System.Collections.Generic.List[string]]::new()
        foreach ($entry in $scope) {
            if ([string]::IsNullOrEmpty($entry.Text)) { $findings.Add("$($entry.Path) (absent)"); continue }
            foreach ($finding in (Find-PushDownPrivacyFinding -Text $entry.Text -RelativePath $entry.Path -GitUserName '' -Pattern $pattern)) { $findings.Add("$($finding.RelativePath) ($($finding.PatternId))") }
        }

        # Assert
        $findings.Count | Should -Be 0 -Because ('privacy findings: ' + ($findings -join '; '))
    }
}
