#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Wording contract for the documentation changes of issue #1270 (items 2, 5, and 8).

.DESCRIPTION
    Per-copy, section-scoped rows: the cleanup-merged-worktrees placeholders and cleanup-manifest
    sentence, the atomic-plan-contract self-review resolver wording, the atomic-executor tool list,
    the execution-environment tool route, and the orchestrate root-file subsection. Each row family
    has one negative case that removes its token from an in-memory copy and shows the check fails.
    Section text is whitespace-normalized; the suite reads tracked files only and writes nothing.
#>

BeforeDiscovery {
    $claudeBundle = 'extensions/drm-copilot/resources/claude-customizations'
    $codexBundle = 'extensions/drm-copilot/resources/codex-and-agents-customizations'
    $script:CleanupCopy = @(
        @{ Path = '.claude/skills/cleanup-merged-worktrees/SKILL.md' },
        @{ Path = "$claudeBundle/.claude/skills/cleanup-merged-worktrees/SKILL.md" }
    )
    $script:ContractCopy = @(
        @{ Path = '.agents/skills/atomic-plan-contract/SKILL.md' },
        @{ Path = '.claude/skills/atomic-plan-contract/SKILL.md' },
        @{ Path = "$claudeBundle/.claude/skills/atomic-plan-contract/SKILL.md" },
        @{ Path = "$codexBundle/.agents/skills/atomic-plan-contract/SKILL.md" }
    )
    $script:ExecutorCopy = @(
        @{ Path = '.claude/agents/atomic-executor.md' },
        @{ Path = "$claudeBundle/.claude/agents/atomic-executor.md" }
    )
    $script:BriefCopy = @(
        @{ Path = '.agents/skills/execution-environment/SKILL.md' },
        @{ Path = '.claude/skills/execution-environment/SKILL.md' },
        @{ Path = "$claudeBundle/.claude/skills/execution-environment/SKILL.md" },
        @{ Path = "$codexBundle/.agents/skills/execution-environment/SKILL.md" }
    )
    $script:OrchestrateCopy = @(
        @{ Path = '.claude/skills/orchestrate/SKILL.md' },
        @{ Path = "$claudeBundle/.claude/skills/orchestrate/SKILL.md" }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $script:Resolver = 'mcp__drm-copilot__resolve_policy_audit_template_asset'
    $script:PlaceholderValue = @(
        '"worktree_path": "<repo-root>/.claude/worktrees/agent-0f1c2d"',
        '"worktree_path": "<repo-root>/.claude/worktrees/agent-91ee43"'
    )
    $script:ManifestRouteToken = 'removed through the cleanup-manifest route'
    $script:RootFileStep = @(
        'Promote an issue',
        'Run the small route of this skill until the checkpoint is ready',
        'Write the file.',
        'Stage and commit the file.',
        'Open the pull request through `pr-author`.'
    )

    function Get-TestFileText {
        param([string] $RelativePath)
        [System.IO.File]::ReadAllText((Join-Path $script:RepoRoot $RelativePath))
    }

    function Get-TestSectionText {
        param([string] $Text, [string] $Heading)
        $lines = $Text -split "`n"
        $start = -1
        for ($index = 0; $index -lt $lines.Count; $index++) {
            if ($lines[$index].TrimEnd("`r") -ceq $Heading) { $start = $index; break }
        }
        if ($start -lt 0) { return '' }
        $level = ($Heading -split ' ')[0]
        $body = [System.Collections.Generic.List[string]]::new()
        for ($index = $start + 1; $index -lt $lines.Count; $index++) {
            $marker = ($lines[$index] -split ' ')[0]
            if ($marker -match '^#+$' -and $marker.Length -le $level.Length) { break }
            $body.Add($lines[$index])
        }
        return (($body -join ' ') -replace '\s+', ' ')
    }

    function Get-TestSelfReviewBullet {
        param([string] $Text)
        $line = @($Text -split "`n" | Where-Object { $_.StartsWith('- **Final-phase self-review.**', [System.StringComparison]::Ordinal) })
        if ($line.Count -ne 1) { return '' }
        return $line[0]
    }

    function Test-CleanupWording {
        param([string] $Text)
        $example = Get-TestSectionText -Text $Text -Heading '### Example'
        $fields = Get-TestSectionText -Text $Text -Heading '### `removals[]` record fields'
        foreach ($value in $script:PlaceholderValue) {
            if (-not $example.Contains($value)) { return $false }
        }
        return $fields.Contains($script:ManifestRouteToken)
    }

    function Test-ContractWording {
        param([string] $Text)
        $bullet = Get-TestSelfReviewBullet -Text $Text
        foreach ($token in @('`resolve_policy_audit_template_asset`', '`template`', '`code-review-template`', '`feature-audit-template`', 'never a returned absolute path')) {
            if (-not $bullet.Contains($token)) { return $false }
        }
        return -not $Text.Contains('.dev/templates/policy_audit/')
    }

    function Test-ExecutorToolList {
        param([string] $Text)
        $frontmatter = ($Text -split "`n---", 2)[0]
        return $frontmatter.Contains("- `"$($script:Resolver)`"")
    }

    function Test-BriefToolRoute {
        param([string] $Text)
        $section = Get-TestSectionText -Text $Text -Heading '## Tool Routes by Agent'
        $bullet = @(($section -split ' - ') | Where-Object { $_.StartsWith('`atomic-executor` has no PowerShell tool', [System.StringComparison]::Ordinal) })
        return $bullet.Count -eq 1 -and $bullet[0].Contains("``$($script:Resolver)``")
    }

    function Test-RootFileSubsection {
        param([string] $Text)
        $section = Get-TestSectionText -Text $Text -Heading '### Adding One Non-Code Root File'
        if ([string]::IsNullOrEmpty($section)) { return $false }
        foreach ($step in $script:RootFileStep) {
            if (-not $section.Contains($step)) { return $false }
        }
        return $true
    }
}

Describe 'cleanup-merged-worktrees wording (issue #1270, AC-3 and AC-34)' {
    It '<Path> holds both placeholder worktree paths and the cleanup-manifest route sentence' -ForEach $script:CleanupCopy {
        Test-CleanupWording -Text (Get-TestFileText -RelativePath $Path) | Should -BeTrue
    }

    It 'fails when the cleanup-manifest token is removed from an in-memory copy' {
        $text = (Get-TestFileText -RelativePath '.claude/skills/cleanup-merged-worktrees/SKILL.md').Replace($script:ManifestRouteToken, 'removed elsewhere')
        Test-CleanupWording -Text $text | Should -BeFalse
    }
}

Describe 'atomic-plan-contract self-review wording (issue #1270, AC-18)' {
    It '<Path> resolves the templates through the MCP tool and names no repository template folder' -ForEach $script:ContractCopy {
        Test-ContractWording -Text (Get-TestFileText -RelativePath $Path) | Should -BeTrue
    }

    It 'fails when the absolute-path token is removed from an in-memory copy' {
        $text = (Get-TestFileText -RelativePath '.claude/skills/atomic-plan-contract/SKILL.md').Replace('never a returned absolute path', 'the returned path')
        Test-ContractWording -Text $text | Should -BeFalse
    }
}

Describe 'atomic-executor tool list (issue #1270, AC-19)' {
    It '<Path> lists the policy-audit template resolver tool' -ForEach $script:ExecutorCopy {
        Test-ExecutorToolList -Text (Get-TestFileText -RelativePath $Path) | Should -BeTrue
    }

    It 'fails when the tool is removed from an in-memory copy' {
        $text = (Get-TestFileText -RelativePath '.claude/agents/atomic-executor.md').Replace("  - `"$($script:Resolver)`"", '')
        Test-ExecutorToolList -Text $text | Should -BeFalse
    }
}

Describe 'execution-environment tool route (issue #1270, AC-20)' {
    It '<Path> lists the resolver in the atomic-executor bullet of Tool Routes by Agent' -ForEach $script:BriefCopy {
        Test-BriefToolRoute -Text (Get-TestFileText -RelativePath $Path) | Should -BeTrue
    }

    It 'fails when the tool is removed from an in-memory copy' {
        $text = (Get-TestFileText -RelativePath '.claude/skills/execution-environment/SKILL.md').Replace("``$($script:Resolver)``", '`another_tool`')
        Test-BriefToolRoute -Text $text | Should -BeFalse
    }
}

Describe 'orchestrate root-file subsection (issue #1270, AC-33)' {
    It '<Path> holds the Adding One Non-Code Root File subsection with its five steps' -ForEach $script:OrchestrateCopy {
        Test-RootFileSubsection -Text (Get-TestFileText -RelativePath $Path) | Should -BeTrue
    }

    It 'fails when a step is removed from an in-memory copy' {
        $text = (Get-TestFileText -RelativePath '.claude/skills/orchestrate/SKILL.md').Replace('Stage and commit the file.', 'Keep the file.')
        Test-RootFileSubsection -Text $text | Should -BeFalse
    }
}
