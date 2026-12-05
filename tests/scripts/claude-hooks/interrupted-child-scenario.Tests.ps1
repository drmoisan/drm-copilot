#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Scenario rows for an interrupted epic child resumed and recovered from the coordinator (issue #1274).

.DESCRIPTION
    One synthetic topology: the coordinator /synthetic-worktrees/epic-coordinator is on the epic
    integration branch, the child worktree /synthetic-worktrees/child-4242 is on feature/child-4242
    with a modified and an untracked entry in an in-memory porcelain text, and a duplicate
    preparation worktree /synthetic-worktrees/child-4242-prep records the same issue. The rows
    compose the Claude preimplementation gate, ChildWorktreeRecovery.psm1, and the owner pass-down
    child seam through their seams only. The file creates no file and starts no child process.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:HookRoot = Join-Path $script:RepoRoot '.claude'
    . (Join-Path $script:HookRoot 'hooks/enforce-orchestration-preimplementation-gate.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-CheckpointContent' -Surface 'Claude'
    # The gate literal also reaches the Codex gate, whose read seams get script-scope baseline mocks.
    Import-Module (Join-Path $script:HookRoot 'lib/worktree-resolution/WorktreeResolution.psm1')
    Register-EpicStateBaselineMock -Seam 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent', 'Get-WorktreeResolutionGitFileText' -Surface 'Codex'
    Import-Module (Join-Path $script:HookRoot 'lib/worktree-resolution/EpicScopeResolution.psm1')
    Import-Module (Join-Path $script:HookRoot 'lib/child-recovery/ChildWorktreeRecovery.psm1')
    Import-Module (Join-Path $script:HookRoot 'lib/orchestrator-state/OrchestratorStateOwnerDirectives.psm1') -ErrorAction Stop
    Import-Module (Join-Path $script:HookRoot 'lib/orchestrator-state/OrchestratorStateOwnerDirectiveSelection.psm1') -ErrorAction Stop
    . (Join-Path $script:HookRoot 'hooks/validate-orchestrator-output-owner-pass-down.ps1')

    $script:Session = (Get-Location).Path.Replace('\', '/')
    $script:Child = '/synthetic-worktrees/child-4242'
    $script:HeadSha = 'abcdef0123456789abcdef0123456789abcdef01'
    $script:Now = [datetime]::new(2026, 12, 4, 12, 0, 0, [System.DateTimeKind]::Utc)
    $script:EpicJson = '{"route_id":"epic","epic_feature_folder":"sample-epic","epic_manifest_path":".dev/epics/sample-epic/epic.md","integration_branch":"epic/sample-epic-integration","epic_issue_num":900,"features":[' +
    '{"feature_folder":"2026-12-04-child-4242","branch_name":"feature/child-4242","issue_num":4242,"merge_status":"worktree_created"}]}'
    $script:ReadyItem = '{"issue-num":"4242","feature-folder":".dev/active/child-4242","route_id":"large","lifecycle_ready":true}'
    $script:Listing = "worktree $($script:Session)`nbranch refs/heads/epic/sample-epic-integration`n`n" +
    "worktree /synthetic-worktrees/child-4242`nbranch refs/heads/feature/child-4242`n`n" +
    "worktree /synthetic-worktrees/child-4242-prep`nbranch refs/heads/feature/child-4242-prep`n"
    $script:Porcelain = " M scripts/powershell/Child.ps1$([char] 0)?? tests/powershell/Child.Tests.ps1$([char] 0)"

    function Set-ScenarioSeam {
        # Mock the coordinator, child, listing, HEAD, and clock seams of the topology.
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
        param()
        $epic = $script:EpicJson
        Mock Find-WorktreeResolutionRoot -ModuleName EpicScopeResolution {
            if ($Path -match '^(/synthetic-worktrees/[^/]+)') { return $Matches[1] }
            return '/synthetic-worktrees/epic-coordinator'
        }
        Mock Get-EpicScopeCheckpointText -ModuleName EpicScopeResolution { $epic }.GetNewClosure()
        $head = { if ($WorktreeRoot -like '/synthetic-worktrees/child-4242*') { return 'feature/child-4242' } return 'epic/sample-epic-integration' }
        Mock Get-EpicScopeWorktreeHeadBranch -ModuleName EpicScopeResolution $head
        Mock Get-EpicScopeWorktreeHeadBranch $head
        Mock Test-EpicScopeMergeInProgress -ModuleName EpicScopeResolution { $true }
        Mock Resolve-WorktreeEpicTarget -ModuleName EpicScopeResolution { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = $SessionRoot; ReasonCode = $null; Detail = 'default SessionRoot target' } }
        $listing = $script:Listing
        Mock Get-OrchestrationGateWorktreeList { $listing }.GetNewClosure()
        $sha = $script:HeadSha
        Mock Get-OrchestrationChildRecoveryHeadSha { $sha }.GetNewClosure()
        $later = $script:Now.AddMinutes(2)
        Mock Get-OrchestrationChildRecoveryUtcNow { $later }.GetNewClosure()
    }

    function Invoke-ScenarioPlan {
        # Plan the recovery of issue 4242 with in-memory seams; returns the result and the written files.
        param([string] $Porcelain = $script:Porcelain)
        $writes = [ordered]@{}
        $files = @{ "$($script:Session)/artifacts/orchestration/epic-orchestrator-state.json" = ('{"route_id":"epic","features":[{"issue_num":4242,"branch_name":"feature/child-4242","merge_status":"worktree_created"}]}') }
        $porcelain = $Porcelain
        $sha = $script:HeadSha
        $listing = $script:Listing
        $now = $script:Now
        $seam = @{
            GitInvoker = { param($WorktreeRoot, [string[]] $Arguments) $null = $WorktreeRoot; switch ($Arguments[0]) { 'status' { [pscustomobject]@{ ExitCode = 0; Output = $porcelain } } 'worktree' { [pscustomobject]@{ ExitCode = 0; Output = $listing } } default { [pscustomobject]@{ ExitCode = 0; Output = $sha } } } }.GetNewClosure()
            ReadText   = { param($Path) if ($files.ContainsKey($Path)) { $files[$Path] } else { '' } }.GetNewClosure()
            WriteText  = { param($Path, $Content) $writes[$Path] = $Content }.GetNewClosure()
            Clock      = { $now }.GetNewClosure()
        }
        $result = Invoke-ChildRecoveryPlan -IssueNumber 4242 -SessionRoot $script:Session @seam
        return [pscustomobject]@{ Result = $result; Writes = $writes }
    }

    function Get-ScenarioDecision {
        # Single act step: one gate decision against the ready child checkpoint.
        param([string] $Command = '', [string] $FilePath = '', [hashtable] $Envelope = @{})
        $toolInput = if ($FilePath) { @{ tool_name = 'Edit'; tool_input = @{ file_path = $FilePath; old_string = 'a'; new_string = 'b' } } } else { @{ tool_name = 'Bash'; tool_input = @{ command = $Command } } }
        foreach ($key in $Envelope.Keys) { $toolInput[$key] = $Envelope[$key] }
        return Invoke-OrchestrationPreimplementationGateDecision -ToolInputRaw ($toolInput | ConvertTo-Json -Depth 5 -Compress) -CheckpointRaw $script:ReadyItem
    }

    $script:Bound = @{ agent_id = 'a1b2c3'; transcript_path = '/synthetic-transcripts/session-1.jsonl' }
    $script:BoundPrompt = "Resume the child.`nbranch: feature/child-4242`nCanonical issue number for this feature is 4242."

    Mock Resolve-OrchestrationGateTarget { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = '/synthetic-worktrees/default-session'; ReasonCode = $null; Detail = 'default SessionRoot target (issue #690)' } }
    Import-Module (Join-Path $script:HookRoot 'lib/worktree-resolution/WorktreeRunResolution.psm1')
    Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }
    Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeRunResolution { , [string[]] @() }
}

Describe 'interrupted child scenario baseline isolation (issue #1274)' {

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }
}

Describe 'interrupted child scenario (issue #1274)' {

    It 'denies the unbound resume Edit with target-mixed' {
        # Arrange
        Set-ScenarioSeam
        Mock Get-OrchestrationBoundChildPromptText { 'Resume the child.' }

        # Act
        $decision = Get-ScenarioDecision -FilePath "$($script:Child)/scripts/powershell/Child.ps1" -Envelope $script:Bound

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -Match 'target-mixed'
    }

    It 'admits the bound resume Edit' {
        # Arrange
        Set-ScenarioSeam
        $prompt = $script:BoundPrompt
        Mock Get-OrchestrationBoundChildPromptText { $prompt }.GetNewClosure()

        # Act
        $decision = Get-ScenarioDecision -FilePath "$($script:Child)/scripts/powershell/Child.ps1" -Envelope $script:Bound

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow'
    }

    It 'plans the recovery receipt and commands' {
        # Act
        $plan = Invoke-ScenarioPlan

        # Assert
        $plan.Result.ExitCode | Should -Be 0
        @($plan.Result.Output).Count | Should -Be 3
        ($plan.Writes["$($script:Session)/artifacts/orchestration/recovery/recovery.issue-4242.json"] | ConvertFrom-Json).paths | Should -Be @('scripts/powershell/Child.ps1', 'tests/powershell/Child.Tests.ps1')
    }

    It 'admits the recovery add' {
        # Arrange
        Set-ScenarioSeam
        $plan = Invoke-ScenarioPlan
        $receipt = $plan.Writes["$($script:Session)/artifacts/orchestration/recovery/recovery.issue-4242.json"]
        Mock Get-CheckpointContent { $receipt }.GetNewClosure()

        # Act
        $decision = Get-ScenarioDecision -Command @($plan.Result.Output)[0]

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because 'the main session runs the printed add under a fresh receipt'
    }

    It 'admits the recovery commit' {
        # Arrange
        Set-ScenarioSeam
        $plan = Invoke-ScenarioPlan
        $receipt = $plan.Writes["$($script:Session)/artifacts/orchestration/recovery/recovery.issue-4242.json"]
        Mock Get-CheckpointContent { $receipt }.GetNewClosure()
        Mock Get-OrchestrationGateStagedIndex { [pscustomobject]@{ ExitCode = 0; Output = "scripts/powershell/Child.ps1$([char] 0)tests/powershell/Child.Tests.ps1$([char] 0)" } }

        # Act
        $decision = Get-ScenarioDecision -Command @($plan.Result.Output)[1]

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because 'the staged index equals the receipt paths'
    }

    It 'admits the recovery add and commit for a staged deletion, a rename, an unstaged deletion, a modification, and an untracked file' {
        # Arrange
        Set-ScenarioSeam
        $nul = [string] [char] 0
        $plan = Invoke-ScenarioPlan -Porcelain ("D  gone/B.ps1${nul}R  new/B.ps1${nul}old/B.ps1${nul} D unstaged/C.ps1${nul} M mod/D.ps1${nul}?? untracked/E.ps1${nul}")
        $receipt = $plan.Writes["$($script:Session)/artifacts/orchestration/recovery/recovery.issue-4242.json"]
        Mock Get-CheckpointContent { $receipt }.GetNewClosure()
        $full = (@('gone/B.ps1', 'mod/D.ps1', 'new/B.ps1', 'old/B.ps1', 'unstaged/C.ps1', 'untracked/E.ps1') | ForEach-Object { "$_$nul" }) -join ''
        Mock Get-OrchestrationGateStagedIndex { [pscustomobject]@{ ExitCode = 0; Output = $full } }.GetNewClosure()
        $add = @($plan.Result.Output)[0]

        # Act
        $addDecision = Get-ScenarioDecision -Command $add
        $commitDecision = Get-ScenarioDecision -Command @($plan.Result.Output)[1]

        # Assert
        $add | Should -Match ' add -- '
        $add | Should -Not -Match 'gone/B\.ps1|old/B\.ps1' -Because 'the printed add omits the staged deletion and the rename source'
        $addDecision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because 'RL-6 admits the add of the receipt add_paths'
        $commitDecision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because 'the staged index equals the full receipt path set'
    }

    It 'resolves one child checkpoint by branch among duplicates' {
        # Arrange
        Mock Get-WorktreeItemCheckpointIssue { if ($WorktreeRoot -like '/synthetic-worktrees/child-4242*') { 4242 } }
        # The resolver lists worktrees through this in-memory invoker instead of running git.
        $listing = $script:Listing
        $invoker = { param($SessionRoot) $null = $SessionRoot; $listing }.GetNewClosure()
        # A script-block default value is evaluated at binding, so the default returns the invoker.
        $PSDefaultParameterValues = @{ 'Resolve-HookTargetWorktree:WorktreeListInvoker' = { $invoker }.GetNewClosure() }

        # Act
        $result = Resolve-OrchestratorOutputOwnerPassDownChild -Issue '4242' -Branch 'feature/child-4242' -SessionRoot $script:Session

        # Assert
        $result.Status | Should -BeExactly 'Resolved'
        $result.WorktreeRoot | Should -BeExactly '/synthetic-worktrees/child-4242'
    }
}
