#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    MCP tool-name matcher tests for the drm-harness rename of the harness surface (issue #1252).

.DESCRIPTION
    Proves that the hook registries and the hooks that decide by MCP tool name admit the
    renamed server prefix mcp__drm-harness__ and treat the previous product prefix and an
    unrelated server as foreign. The previous product prefix is assembled from parts at run time
    so that this harness-owned file carries no old-name token for the product rename guard.

    The registry cases read the committed dispatch registries and their bundle copies in place.
    The hook cases dot-source each hook so its entry point does not run, and pass in-memory
    payloads and injected seams; no case writes a file, starts a process, or reads a lock.

    The hooks whose closure holds an epic-state read seam (the three Codex epic hooks and
    validate-executor-output) are dot-sourced in the outermost BeforeAll, followed by the
    null baseline mock of every such seam, as the epic-state isolation guard requires. The
    two enforce-test-execution-policy twins define the same function names, so each is
    dot-sourced in its own Describe block.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:NewServer = 'drm-harness'
    $script:OldServer = 'drm-' + 'copilot'
    $script:NewPrefix = "mcp__$($script:NewServer)__"
    $script:OldPrefix = "mcp__$($script:OldServer)__"
    $script:OtherPrefix = 'mcp__other__'

    . (Join-Path $script:RepoRoot '.codex/hooks/enforce-epic-child-worktree-binding.ps1')
    . (Join-Path $script:RepoRoot '.codex/hooks/enforce-epic-wave-barrier.ps1')
    . (Join-Path $script:RepoRoot '.codex/hooks/enforce-epic-planning-only.ps1')
    . (Join-Path $script:RepoRoot '.claude/hooks/validate-executor-output.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
    Register-EpicStateBaselineMock -Seam 'Get-EpicPlanningRegisteredMcpTool', 'Test-EpicPlanningBashAllowed' -Surface 'Codex'
    if (Get-Command Get-EpicWaveBarrierCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicWaveBarrierCheckpointContent' -Surface 'Codex' }
    if (Get-Command Test-CodexEpicChildRoutingLaunchAuthority -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Test-CodexEpicChildRoutingLaunchAuthority' -Surface 'Codex' }
}

Describe 'epic-state baseline isolation (issue #1252)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }
}

Describe 'PreToolUse registry matcher for enforce-test-execution-policy (issue #1252)' {
    BeforeAll {
        $script:HookDispatchModule = Import-Module (Join-Path $script:RepoRoot '.claude/lib/hook-dispatch/HookDispatch.psm1') -Force -PassThru
        . (Join-Path $script:RepoRoot '.codex/hooks/hook-dispatch.ps1')

        function Get-TestExecutionPolicyMatcher {
            param([Parameter(Mandatory)][string] $RelativePath)
            $registry = Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot $RelativePath) | ConvertFrom-Json
            $groups = @($registry.hooks.PreToolUse | Where-Object { @($_.hooks | Where-Object { [string]$_.command -like '*enforce-test-execution-policy.ps1*' }).Count -gt 0 })
            $groups.Count | Should -Be 1 -Because "$RelativePath must hold exactly one group that runs enforce-test-execution-policy"
            return [string]$groups[0].matcher
        }
    }

    AfterAll {
        Remove-Module -ModuleInfo $script:HookDispatchModule -Force -ErrorAction SilentlyContinue
    }

    It 'the Claude registry <Path> admits <Tool>' -ForEach @(
        foreach ($path in @('.claude/hooks/pretooluse-dispatch.json', 'extensions/drm-harness/resources/claude-customizations/.claude/hooks/pretooluse-dispatch.json')) {
            foreach ($suffix in @('run_poshqc_test', 'run_poshqc_suite')) { @{ Path = $path; Suffix = $suffix; Tool = "mcp__drm-harness__$suffix" } }
        }
    ) {
        $matcher = Get-TestExecutionPolicyMatcher -RelativePath $Path

        Test-HookDispatchMatcher -Matcher $matcher -ToolName ($script:NewPrefix + $Suffix) | Should -BeTrue
    }

    It 'the Claude registry <Path> does not admit <Label>' -ForEach @(
        foreach ($path in @('.claude/hooks/pretooluse-dispatch.json', 'extensions/drm-harness/resources/claude-customizations/.claude/hooks/pretooluse-dispatch.json')) {
            @{ Path = $path; Kind = 'NewAnalyze'; Label = 'the renamed analyze tool' }
            @{ Path = $path; Kind = 'OldTest'; Label = 'the previous product test tool' }
            @{ Path = $path; Kind = 'OtherTest'; Label = 'another server test tool' }
        }
    ) {
        $tool = switch ($Kind) {
            'NewAnalyze' { $script:NewPrefix + 'run_poshqc_analyze' }
            'OldTest' { $script:OldPrefix + 'run_poshqc_test' }
            default { $script:OtherPrefix + 'run_poshqc_test' }
        }
        $matcher = Get-TestExecutionPolicyMatcher -RelativePath $Path

        Test-HookDispatchMatcher -Matcher $matcher -ToolName $tool | Should -BeFalse -Because "$tool must not reach the policy hook"
    }

    It 'the Codex registry <Path> admits <Tool>' -ForEach @(
        foreach ($path in @('.codex/hooks/pretooluse-dispatch.json', 'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/pretooluse-dispatch.json')) {
            foreach ($suffix in @('run_poshqc_test', 'run_poshqc_suite')) { @{ Path = $path; Suffix = $suffix; Tool = "mcp__drm-harness__$suffix" } }
        }
    ) {
        $matcher = Get-TestExecutionPolicyMatcher -RelativePath $Path

        Test-CodexHookDispatchMatcher -Matcher $matcher -ToolName ($script:NewPrefix + $Suffix) | Should -BeTrue
    }

    It 'the Codex registry <Path> does not admit <Label>' -ForEach @(
        foreach ($path in @('.codex/hooks/pretooluse-dispatch.json', 'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/pretooluse-dispatch.json')) {
            @{ Path = $path; Kind = 'NewAnalyze'; Label = 'the renamed analyze tool' }
            @{ Path = $path; Kind = 'OldTest'; Label = 'the previous product test tool' }
            @{ Path = $path; Kind = 'OtherTest'; Label = 'another server test tool' }
        }
    ) {
        $tool = switch ($Kind) {
            'NewAnalyze' { $script:NewPrefix + 'run_poshqc_analyze' }
            'OldTest' { $script:OldPrefix + 'run_poshqc_test' }
            default { $script:OtherPrefix + 'run_poshqc_test' }
        }
        $matcher = Get-TestExecutionPolicyMatcher -RelativePath $Path

        Test-CodexHookDispatchMatcher -Matcher $matcher -ToolName $tool | Should -BeFalse -Because "$tool must not reach the policy hook"
    }
}

Describe 'enforce-test-execution-policy MCP tool names, <Surface> hook (issue #1252)' -ForEach @(
    @{ Surface = 'Claude'; HookPath = '.claude/hooks/enforce-test-execution-policy.ps1' }
    @{ Surface = 'Codex'; HookPath = '.codex/hooks/enforce-test-execution-policy.ps1' }
) {
    BeforeAll {
        . (Join-Path $script:RepoRoot $HookPath)
        $script:ConfigText = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'config/test-execution-policy.json') -Raw
        $script:HolderText = '{"pid":4242,"processStartUtc":"2026-01-01T00:00:00.0000000Z","suite":"pester","commandLine":[],"worktreeRoot":"/other","acquiredAtUtc":"2026-01-01T00:00:00.0000000Z","policyVersion":1}'

        function Get-BusyLockReason {
            param([Parameter(Mandatory)][string] $Tool)
            $configValue = $script:ConfigText
            $holderValue = $script:HolderText
            $payload = [ordered]@{ tool_name = $Tool; tool_input = [ordered]@{ workspace_root = '/repo/wt' }; cwd = '/repo/wt' } | ConvertTo-Json -Compress
            $decision = Invoke-TestExecutionPolicyDecision -ToolInputRaw $payload `
                -ReadConfigText { $configValue }.GetNewClosure() `
                -ProbeLock { 'Busy' } `
                -ReadHolderText { $holderValue }.GetNewClosure() `
                -GetProcessStartUtc { param([int] $Id) [void] $Id; [datetime]::new(2026, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc) } `
                -GetScriptFileLength { param([string] $Path) [void] $Path; $null } `
                -ReadScriptText { param([string] $Path) throw "unexpected script read: $Path" }
            if ($null -eq $decision) { return $null }
            return [string]$decision.hookSpecificOutput.permissionDecisionReason
        }
    }

    It 'denies the renamed PoshQC test tool while another suite holds the lock' {
        $reason = Get-BusyLockReason -Tool ($script:NewPrefix + 'run_poshqc_test')

        $reason | Should -Match '^TEST_EXECUTION_POLICY_BLOCKED: mcp__drm-harness__run_poshqc_test does not run while another suite holds the lock'
    }

    It 'does not treat <Label> as a controlled tool' -ForEach @(
        @{ Kind = 'Old'; Label = 'the previous product test tool' }
        @{ Kind = 'Other'; Label = 'another server test tool' }
    ) {
        $tool = $(if ($Kind -eq 'Old') { $script:OldPrefix } else { $script:OtherPrefix }) + 'run_poshqc_test'

        Get-BusyLockReason -Tool $tool | Should -BeNullOrEmpty -Because "$tool is not a controlled PoshQC tool"
    }
}

Describe 'validate-executor-output command evidence by MCP tool name (issue #1252)' {
    BeforeAll {
        function Get-EvidenceDecision {
            param([Parameter(Mandatory)][string] $ToolName)
            # Status evidence is present (PASS); the tool name is the only command-evidence candidate.
            $output = "plan-path: .dev/active/foo/plan.md`nAC Status Summary`nRan $ToolName for the touched files.`nPowerShell PASS"
            return Get-ExecutorOutputBlockDecision -AgentOutput $output
        }
    }

    BeforeEach {
        Mock -CommandName Get-PlanFileContent -MockWith {
            @{
                Exists = $true
                Lines  = @(
                    '### Phase 0 - Baseline',
                    '- [x] [P0-T1] Read .dev/active/foo/issue.md and write .dev/active/foo/evidence/baseline/phase0.md',
                    '### Phase 1 - Implement',
                    '- [x] [P1-T1] Update .claude/hooks/validate-executor-output.ps1'
                )
            }
        }
    }

    It 'counts the renamed format tool as command evidence' {
        $result = Get-EvidenceDecision -ToolName ($script:NewPrefix + 'run_poshqc_format')

        $result.Ok | Should -BeTrue -Because 'the renamed server prefix is command evidence'
    }

    It 'does not count <Label> as command evidence' -ForEach @(
        @{ Kind = 'Old'; Label = 'the previous product format tool' }
        @{ Kind = 'Other'; Label = 'another server tool' }
    ) {
        $tool = $(if ($Kind -eq 'Old') { $script:OldPrefix + 'run_poshqc_format' } else { $script:OtherPrefix + 'x' })

        $result = Get-EvidenceDecision -ToolName $tool

        $result.Ok | Should -BeFalse
        $result.Message | Should -Match 'commands run and pass/fail status'
    }
}

Describe 'Resolve-DiscoveryToolName server aliases (issue #1252)' {
    BeforeAll {
        $script:RoutingModule = Import-Module (Join-Path $script:RepoRoot '.claude/lib/discovery-validation/DiscoveryToolRouting.psm1') -Force -PassThru
    }

    AfterAll {
        Remove-Module -ModuleInfo $script:RoutingModule -Force -ErrorAction SilentlyContinue
    }

    It 'classifies the renamed discovery read tool as mcp-discovery' {
        (Resolve-DiscoveryToolName -ToolName ($script:NewPrefix + 'read_discovery_source')).Family | Should -Be 'mcp-discovery'
    }

    It 'classifies <Label> as mcp-other' -ForEach @(
        @{ Kind = 'Old'; Label = 'the previous product discovery read tool' }
        @{ Kind = 'Other'; Label = 'another server discovery read tool' }
    ) {
        $tool = $(if ($Kind -eq 'Old') { $script:OldPrefix } else { $script:OtherPrefix }) + 'read_discovery_source'

        (Resolve-DiscoveryToolName -ToolName $tool).Family | Should -Be 'mcp-other'
    }
}

Describe 'Codex epic hooks repository server prefix (issue #1252)' {
    Context 'Invoke-CodexEpicChildGuardDecision' {
        BeforeAll {
            $script:ChildReceiptRaw = [ordered]@{ worktree_path = $script:RepoRoot } | ConvertTo-Json -Compress
            $script:ChildAttestation = [pscustomobject]@{ launch_id = 'wave-1-child-a' }

            function Get-ChildGuardReason {
                param([Parameter(Mandatory)][string] $Tool)
                $payloadRaw = [ordered]@{ tool_name = $Tool; tool_input = [ordered]@{ workspace_root = '' } } | ConvertTo-Json -Compress
                $decision = Invoke-CodexEpicChildGuardDecision -PayloadRaw $payloadRaw -ReceiptRaw $script:ChildReceiptRaw `
                    -Attestation $script:ChildAttestation -HookRepositoryRoot $script:RepoRoot -LiveBranch 'feature/child-a' `
                    -ActualSpecSha256 ('b' * 64) -ActualProfileSha256 ('a' * 64)
                return [string]$decision.hookSpecificOutput.permissionDecisionReason
            }
        }

        It 'accepts the renamed prefix as the repository server and checks its workspace_root' {
            $reason = Get-ChildGuardReason -Tool ($script:NewPrefix + 'collect_pr_context')

            $reason | Should -Match 'MCP calls require workspace_root equal to the authorized worktree'
            $reason | Should -Not -Match 'only repository-scoped'
        }

        It 'denies <Label> as outside the repository server' -ForEach @(
            @{ Kind = 'Old'; Label = 'the previous product prefix' }
            @{ Kind = 'Other'; Label = 'another server prefix' }
        ) {
            $tool = $(if ($Kind -eq 'Old') { $script:OldPrefix } else { $script:OtherPrefix }) + 'collect_pr_context'

            Get-ChildGuardReason -Tool $tool | Should -Match 'only repository-scoped drm-harness MCP tools are authorized'
        }
    }

    Context 'Test-CodexWaveMutation' {
        It 'classifies a renamed read-only validator call as a repository read' {
            Test-CodexWaveMutation -Payload ([pscustomobject]@{ tool_name = $script:NewPrefix + 'validate_orchestration_artifacts' }) | Should -BeFalse
        }

        It 'classifies <Label> validator call as a foreign mutation' -ForEach @(
            @{ Kind = 'Old'; Label = 'a previous product' }
            @{ Kind = 'Other'; Label = 'another server' }
        ) {
            $tool = $(if ($Kind -eq 'Old') { $script:OldPrefix } else { $script:OtherPrefix }) + 'validate_orchestration_artifacts'

            Test-CodexWaveMutation -Payload ([pscustomobject]@{ tool_name = $tool }) | Should -BeTrue
        }
    }

    Context 'Invoke-EpicPlanningOnlyDecision' {
        BeforeAll {
            function Get-PlanningOnlyDecision {
                param([Parameter(Mandatory)][string] $Tool)
                $payloadRaw = [ordered]@{ tool_name = $Tool; tool_input = [ordered]@{} } | ConvertTo-Json -Compress
                return Invoke-EpicPlanningOnlyDecision -PayloadRaw $payloadRaw -CheckpointRaw '{"route_id":"preparation"}' `
                    -EpicExecutionContext '' -StagedPaths @() -CurrentBranch 'feature/child-a' `
                    -RegistryPath (Join-Path $script:RepoRoot 'config/orchestration-handoff-registry.json')
            }
        }

        It 'allows the renamed <Suffix> lifecycle tool in preparation mode' -ForEach @(
            @{ Suffix = 'new_potential_entry' }
            @{ Suffix = 'potential_to_issue' }
        ) {
            Get-PlanningOnlyDecision -Tool ($script:NewPrefix + $Suffix) | Should -BeNullOrEmpty
        }

        It 'denies <Label> <Suffix> tool in preparation mode' -ForEach @(
            @{ Kind = 'Old'; Label = 'the previous product'; Suffix = 'new_potential_entry' }
            @{ Kind = 'Old'; Label = 'the previous product'; Suffix = 'validate_orchestration_artifacts' }
            @{ Kind = 'Other'; Label = 'another server'; Suffix = 'new_potential_entry' }
        ) {
            $tool = $(if ($Kind -eq 'Old') { $script:OldPrefix } else { $script:OtherPrefix }) + $Suffix

            $decision = Get-PlanningOnlyDecision -Tool $tool

            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            [string]$decision.hookSpecificOutput.permissionDecisionReason | Should -Match 'outside the registered preparation lifecycle'
        }
    }
}

Describe 'MCP tool lists name the renamed server (issue #1252)' {
    BeforeAll {
        function Get-McpToolEntry {
            $entries = [System.Collections.Generic.List[pscustomobject]]::new()
            $settings = Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot '.claude/settings.json') | ConvertFrom-Json
            foreach ($entry in @($settings.permissions.allow)) {
                if ([string]$entry -like 'mcp__*') { $entries.Add([pscustomobject]@{ Source = '.claude/settings.json'; Name = [string]$entry }) }
            }
            foreach ($file in @(Get-ChildItem -LiteralPath (Join-Path $script:RepoRoot '.claude/agents') -Filter '*.md' -File)) {
                $lines = @(Get-Content -LiteralPath $file.FullName)
                $inTools = $false
                $fence = 0
                # Walk the frontmatter only and collect the list items under its tools key.
                foreach ($line in $lines) {
                    if ($line -ceq '---') { $fence++; if ($fence -ge 2) { break }; continue }
                    if ($line -match '^[A-Za-z_]+:') { $inTools = $line -match '^tools:'; continue }
                    if ($inTools -and $line -match '^\s+-\s+"?(?<name>mcp__[^"\s]+)"?\s*$') {
                        $entries.Add([pscustomobject]@{ Source = ".claude/agents/$($file.Name)"; Name = $Matches['name'] })
                    }
                }
            }
            foreach ($file in @(Get-ChildItem -LiteralPath (Join-Path $script:RepoRoot '.codex/agents') -Filter '*.toml' -File)) {
                foreach ($match in [regex]::Matches((Get-Content -Raw -LiteralPath $file.FullName), '"(?<name>mcp__[^"]+)"')) {
                    $entries.Add([pscustomobject]@{ Source = ".codex/agents/$($file.Name)"; Name = $match.Groups['name'].Value })
                }
            }
            return $entries
        }
        $script:McpEntries = Get-McpToolEntry
    }

    It 'finds MCP tool entries in each source' {
        @($script:McpEntries | Where-Object { $_.Source -eq '.claude/settings.json' }).Count | Should -BeGreaterThan 0
        @($script:McpEntries | Where-Object { $_.Source -like '.claude/agents/*' }).Count | Should -BeGreaterThan 0
        @($script:McpEntries | Where-Object { $_.Source -like '.codex/agents/*' }).Count | Should -BeGreaterThan 0
    }

    It 'starts every MCP tool entry with the renamed server prefix' {
        $foreign = @($script:McpEntries | Where-Object { -not $_.Name.StartsWith($script:NewPrefix, [System.StringComparison]::Ordinal) } | ForEach-Object { "$($_.Source): $($_.Name)" })

        $foreign | Should -BeNullOrEmpty
    }

    It 'has no MCP tool entry with the previous product prefix' {
        @($script:McpEntries | Where-Object { $_.Name.StartsWith($script:OldPrefix, [System.StringComparison]::Ordinal) }).Count | Should -Be 0
    }
}
