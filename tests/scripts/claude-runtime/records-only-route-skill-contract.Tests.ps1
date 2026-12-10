#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    The records route (issue #1296) in the orchestrate, feature-promotion-lifecycle, and pr-author
    skill copies.

.DESCRIPTION
    Each row reads one committed copy, takes the body of one named section up to the next heading
    of the same or a higher level, collapses whitespace runs to one space, and checks ordinal
    tokens. The removal rows delete one token from an in-memory copy of the text and confirm that
    the same check reports it missing. No row writes a file or starts a process.
#>

BeforeDiscovery {
    $claudeBundle = 'extensions/drm-harness/resources/claude-customizations'
    $agentsBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations'
    $script:OrchestrateClaudeRows = @(
        @{ Path = '.claude/skills/orchestrate/SKILL.md' }
        @{ Path = "$claudeBundle/.claude/skills/orchestrate/SKILL.md" }
    )
    $script:OrchestrateAgentsRows = @(
        @{ Path = '.agents/skills/orchestrate/SKILL.md' }
        @{ Path = "$agentsBundle/.agents/skills/orchestrate/SKILL.md" }
    )
    $script:LifecycleRows = @(
        @{ Path = '.agents/skills/feature-promotion-lifecycle/SKILL.md' }
        @{ Path = "$agentsBundle/.agents/skills/feature-promotion-lifecycle/SKILL.md" }
        @{ Path = '.claude/skills/feature-promotion-lifecycle/SKILL.md' }
        @{ Path = "$claudeBundle/.claude/skills/feature-promotion-lifecycle/SKILL.md" }
    )
    $script:PrAuthorRows = @(
        @{ Path = '.agents/skills/pr-author/SKILL.md' }
        @{ Path = "$agentsBundle/.agents/skills/pr-author/SKILL.md" }
        @{ Path = '.claude/skills/pr-author/SKILL.md' }
        @{ Path = "$claudeBundle/.claude/skills/pr-author/SKILL.md" }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:LifecycleHeading = '## Committing Promotion Records'
    $script:LifecycleTokens = @('records/<yyyy-MM-dd>-<slug>', 'git -C <abs> add -- <files or directories>', 'git -C <abs> commit -F <file>', 'pathless over a records-only staged index', '`branch: <branch>`', '`base: main`', 'gh pr merge <N> --merge --match-head-commit <sha>', 'requires `--match-head-commit`', '`--admin` is refused', 'git fetch origin main', 'Use `-F <file>` for a message that would name a promotion tool', 'RECORDS_ONLY_', '.dev/research/', 'docs/research/', '(R5)')
    $script:PrAuthorHeading = '## Checkpoint-Free Records Delegation (issue #1296)'
    $script:PrAuthorTokens = @('`branch: <branch>`', '`base: main`', 'exactly once', 'records/<yyyy-MM-dd>-<slug>', 'RECORDS_ONLY_DELEGATION_<CODE>', 'git fetch origin main', 'gh pr create --head <branch> --base main', 'gh pr merge <N> --merge --match-head-commit <head sha>', 'required by policy', '.claude/agent-memory/')
    $script:VerdictHeading = '## Review Verdict Status (review/verdict)'
    $script:VerdictTokens = @('one or more new promoted folders', 'issue-first (`<number>-<name>`)', 'its issue number is read from the folder name', 'R1 to R5 path classes')

    function Get-RecordsRouteText {
        # Read one committed copy with LF line endings.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return ((Get-Content -LiteralPath (Join-Path $script:RepoRoot $RelativePath) -Raw) -replace "`r`n", "`n")
    }

    function Get-RecordsRouteSection {
        # Return the whitespace-collapsed body of the section under Heading, or $null when absent.
        param([Parameter(Mandatory)] [string] $Text, [Parameter(Mandatory)] [string] $Heading)
        $level = ($Heading -split ' ')[0].Length
        $match = [regex]::Match($Text, '(?ms)^' + [regex]::Escape($Heading) + '[ \t]*\n(?<body>.*?)(?=^#{1,' + $level + '} |\z)')
        if (-not $match.Success) { return $null }
        return ($match.Groups['body'].Value -replace '\s+', ' ')
    }

    function Get-RecordsRouteMissingToken {
        # Return each token absent from the section under Heading; the heading itself when absent.
        param([Parameter(Mandatory)] [string] $Text, [Parameter(Mandatory)] [string] $Heading, [Parameter(Mandatory)] [string[]] $Token)
        $section = Get-RecordsRouteSection -Text $Text -Heading $Heading
        if ($null -eq $section) { return @($Heading) }
        return @($Token | Where-Object { -not $section.Contains($_, [System.StringComparison]::Ordinal) })
    }
}

AfterAll {
    foreach ($name in @('Get-RecordsRouteText', 'Get-RecordsRouteSection', 'Get-RecordsRouteMissingToken')) {
        Remove-Item -LiteralPath "function:$name" -ErrorAction SilentlyContinue
    }
}

Describe 'records route skill contract (issue #1296)' {
    Context 'orchestrate skill' {
        It 'routes a standalone merged-feature follow-up through the records route under Epic Mode Bounded Return in <Path>' -ForEach $script:OrchestrateClaudeRows {
            # Act
            $missing = Get-RecordsRouteMissingToken -Text (Get-RecordsRouteText -RelativePath $Path) -Heading '## Epic Mode Bounded Return' -Token @('records route (issue #1296)', '## Committing Promotion Records', 'a new orchestrated run')
            $section = Get-RecordsRouteSection -Text (Get-RecordsRouteText -RelativePath $Path) -Heading '## Epic Mode Bounded Return'

            # Assert
            $missing | Should -BeNullOrEmpty
            $section.Contains('git commit -m <msg> -- <paths>', [System.StringComparison]::Ordinal) | Should -BeFalse -Because 'the standalone sentence no longer names the path-limited commit route'
        }

        It 'points records-only changes to the records route and keeps the five steps under Adding One Non-Code Root File in <Path>' -ForEach $script:OrchestrateClaudeRows {
            # Act
            $missing = Get-RecordsRouteMissingToken -Text (Get-RecordsRouteText -RelativePath $Path) -Heading '### Adding One Non-Code Root File' -Token @('needs no checkpoint', '## Committing Promotion Records', '1. Promote an issue', '2. Run the small route', '3. Write the file.', '4. Stage and commit the file.', '5. Open the pull request through `pr-author`.')

            # Assert
            $missing | Should -BeNullOrEmpty
        }

        It 'routes a standalone merged-feature follow-up through the records route under Pre-Implementation Gate in <Path>' -ForEach $script:OrchestrateAgentsRows {
            # Act
            $missing = Get-RecordsRouteMissingToken -Text (Get-RecordsRouteText -RelativePath $Path) -Heading '## Pre-Implementation Gate' -Token @('records route (issue #1296)', '## Committing Promotion Records', 'a new orchestrated run')

            # Assert
            $missing | Should -BeNullOrEmpty
        }

        It 'states issue-first and multiple folders for PromotionPr in <Path>' -ForEach ($script:OrchestrateClaudeRows + $script:OrchestrateAgentsRows) {
            # Act
            $missing = Get-RecordsRouteMissingToken -Text (Get-RecordsRouteText -RelativePath $Path) -Heading $script:VerdictHeading -Token $script:VerdictTokens

            # Assert
            $missing | Should -BeNullOrEmpty
        }
    }

    It 'states the records route in Committing Promotion Records in <Path>' -ForEach $script:LifecycleRows {
        # Act
        $missing = Get-RecordsRouteMissingToken -Text (Get-RecordsRouteText -RelativePath $Path) -Heading $script:LifecycleHeading -Token $script:LifecycleTokens

        # Assert
        $missing | Should -BeNullOrEmpty
    }

    It 'states the records delegation contract in <Path>' -ForEach $script:PrAuthorRows {
        # Act
        $missing = Get-RecordsRouteMissingToken -Text (Get-RecordsRouteText -RelativePath $Path) -Heading $script:PrAuthorHeading -Token $script:PrAuthorTokens

        # Assert
        $missing | Should -BeNullOrEmpty
    }

    Context 'in-memory removal rows' {
        It 'reports <Token> missing when it is removed from <Path>' -ForEach @(
            @{ Path = '.claude/skills/orchestrate/SKILL.md'; Heading = '## Epic Mode Bounded Return'; Token = 'records route (issue #1296)' }
            @{ Path = '.agents/skills/orchestrate/SKILL.md'; Heading = '## Review Verdict Status (review/verdict)'; Token = 'one or more new promoted folders' }
            @{ Path = '.agents/skills/feature-promotion-lifecycle/SKILL.md'; Heading = '## Committing Promotion Records'; Token = 'git fetch origin main' }
            @{ Path = '.claude/skills/feature-promotion-lifecycle/SKILL.md'; Heading = '## Committing Promotion Records'; Token = 'records/<yyyy-MM-dd>-<slug>' }
            @{ Path = '.agents/skills/feature-promotion-lifecycle/SKILL.md'; Heading = '## Committing Promotion Records'; Token = '(R5)' }
            @{ Path = '.agents/skills/pr-author/SKILL.md'; Heading = '## Checkpoint-Free Records Delegation (issue #1296)'; Token = 'RECORDS_ONLY_DELEGATION_<CODE>' }
            @{ Path = '.claude/skills/pr-author/SKILL.md'; Heading = '## Checkpoint-Free Records Delegation (issue #1296)'; Token = 'gh pr merge <N> --merge --match-head-commit <head sha>' }
        ) {
            # Arrange: the committed text carries the token; the in-memory copy drops every occurrence.
            $text = Get-RecordsRouteText -RelativePath $Path
            $removed = $text.Replace($Token, '')

            # Act
            $before = Get-RecordsRouteMissingToken -Text $text -Heading $Heading -Token @($Token)
            $after = Get-RecordsRouteMissingToken -Text $removed -Heading $Heading -Token @($Token)

            # Assert
            $before | Should -BeNullOrEmpty
            $after | Should -Be @($Token)
        }
    }
}

Describe 'records route brief, rule, and hook header contract (issue #1296)' {
    BeforeDiscovery {
        $claudeBundle = 'extensions/drm-harness/resources/claude-customizations'
        $agentsBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations'
        $script:BriefRows = @(
            @{ Path = '.agents/skills/execution-environment/SKILL.md' }
            @{ Path = "$agentsBundle/.agents/skills/execution-environment/SKILL.md" }
            @{ Path = '.claude/skills/execution-environment/SKILL.md' }
            @{ Path = "$claudeBundle/.claude/skills/execution-environment/SKILL.md" }
        )
        $script:RuleRows = @(
            @{ Path = '.claude/rules/orchestrator-state.md' }
            @{ Path = "$claudeBundle/.claude/rules/orchestrator-state.md" }
            @{ Path = '.agents/skills/orchestrator-state/SKILL.md' }
            @{ Path = "$agentsBundle/.agents/skills/orchestrator-state/SKILL.md" }
        )
        $script:HookHeaderRows = @(
            @{ Path = '.claude/hooks/enforce-pr-author-skill.docs-only.ps1'; Pattern = '(?m)^\s*E7 DOCS_ONLY_EXEMPTION_NON_DOCS_PATH\s+-.*$' }
            @{ Path = "$claudeBundle/.claude/hooks/enforce-pr-author-skill.docs-only.ps1"; Pattern = '(?m)^\s*E7 DOCS_ONLY_EXEMPTION_NON_DOCS_PATH\s+-.*$' }
            @{ Path = '.claude/hooks/enforce-pr-author-skill.ps1'; Pattern = '(?s)every listed path is admitted:.*?Otherwise the' }
            @{ Path = "$claudeBundle/.claude/hooks/enforce-pr-author-skill.ps1"; Pattern = '(?s)every listed path is admitted:.*?Otherwise the' }
        )
    }

    BeforeAll {
        $script:BriefTokens = @('Records-only legs (#1296)', 'directly after the bookkeeping leg', 'receipt sub-leg', 'after the docs-estate leg', 'RECORDS_ONLY_<CODE>', 'RECORDS_ONLY_DELEGATION_<CODE>', 'refuses `--admin`', 'git fetch origin main', 'Codex gap')
        $script:ContractTokens = @('tests/scripts/claude-hooks/hook-records-only-context.Parity.Tests.ps1', 'tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1', 'tests/scripts/claude-runtime/records-only-route-skill-contract.Tests.ps1')
        $script:RuleHeading = '## Records-Only Legs (issue #1296)'
        $script:RuleTokens = @('No checkpoint key', 'directly after the bookkeeping leg', 'after the docs-estate leg', 'RECORDS_ONLY_<CODE>', 'RECORDS_ONLY_DELEGATION_<CODE>', 'records/<yyyy-MM-dd>-<slug>', 'refuses `--admin`', '--match-head-commit', 'git fetch origin main', 'Codex has the preimplementation leg')
    }

    It 'states the records-only legs under Hook Execution Context in <Path>' -ForEach $script:BriefRows {
        # Act
        $missing = Get-RecordsRouteMissingToken -Text (Get-RecordsRouteText -RelativePath $Path) -Heading '## Hook Execution Context' -Token $script:BriefTokens

        # Assert
        $missing | Should -BeNullOrEmpty
    }

    It 'lists the three new suites under Contract Tests That Pin Mirrored Files in <Path>' -ForEach $script:BriefRows {
        # Act
        $missing = Get-RecordsRouteMissingToken -Text (Get-RecordsRouteText -RelativePath $Path) -Heading '## Contract Tests That Pin Mirrored Files' -Token $script:ContractTokens

        # Assert
        $missing | Should -BeNullOrEmpty
    }

    It 'states the records-only legs in the orchestrator-state rule copy <Path>' -ForEach $script:RuleRows {
        # Act
        $missing = Get-RecordsRouteMissingToken -Text (Get-RecordsRouteText -RelativePath $Path) -Heading $script:RuleHeading -Token $script:RuleTokens

        # Assert
        $missing | Should -BeNullOrEmpty
    }

    It 'names .dev/ and .claude/agent-memory/ in the E7 header block of <Path> (AC-18)' -ForEach $script:HookHeaderRows {
        # Act
        $match = [regex]::Match((Get-RecordsRouteText -RelativePath $Path), $Pattern)
        $block = $match.Value -replace '\s+', ' '

        # Assert
        $match.Success | Should -BeTrue
        $block.Contains('.dev/', [System.StringComparison]::Ordinal) | Should -BeTrue
        $block.Contains('.claude/agent-memory/', [System.StringComparison]::Ordinal) | Should -BeTrue
        $block.Contains('every path starts with docs/', [System.StringComparison]::Ordinal) | Should -BeFalse -Because 'the docs-only header no longer limits the set to docs/'
    }

    It 'reports <Token> missing when it is removed from <Path>' -ForEach @(
        @{ Path = '.agents/skills/execution-environment/SKILL.md'; Heading = '## Hook Execution Context'; Token = 'RECORDS_ONLY_DELEGATION_<CODE>' }
        @{ Path = '.claude/skills/execution-environment/SKILL.md'; Heading = '## Contract Tests That Pin Mirrored Files'; Token = 'tests/scripts/claude-runtime/records-only-route-skill-contract.Tests.ps1' }
        @{ Path = '.claude/rules/orchestrator-state.md'; Heading = '## Records-Only Legs (issue #1296)'; Token = 'directly after the bookkeeping leg' }
        @{ Path = '.agents/skills/orchestrator-state/SKILL.md'; Heading = '## Records-Only Legs (issue #1296)'; Token = 'git fetch origin main' }
    ) {
        # Arrange: the committed text carries the token; the in-memory copy drops every occurrence.
        $text = Get-RecordsRouteText -RelativePath $Path

        # Act
        $before = Get-RecordsRouteMissingToken -Text $text -Heading $Heading -Token @($Token)
        $after = Get-RecordsRouteMissingToken -Text $text.Replace($Token, '') -Heading $Heading -Token @($Token)

        # Assert
        $before | Should -BeNullOrEmpty
        $after | Should -Be @($Token)
    }
}
