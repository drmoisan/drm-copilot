#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Preimplementation gate rows for the bound-child step-aside of the epic-scope decision (issue #1274).

.DESCRIPTION
    Drives Invoke-OrchestrationPreimplementationGateDecision of the Claude gate with the
    EpicScopeResolution mocks of the EpicScopeTargets suite: the session root maps to
    /synthetic-worktrees/epic-coordinator, whose HEAD is the epic integration branch, and the
    recorded child worktree /synthetic-worktrees/child-4242 has HEAD feature/child-4242, so a target
    there is target-mixed. Each row passes an envelope with agent_id and transcript_path and mocks
    the prompt seam Get-OrchestrationBoundChildPromptText inside the row. The worktree listing, the
    receipt read, and the staged index are in-memory mocks. The file creates no file and starts no
    child process.
#>

BeforeAll {
    $script:HookRoot = (Resolve-Path "$PSScriptRoot/../../../.claude").Path
    . (Join-Path $script:HookRoot 'hooks/enforce-orchestration-preimplementation-gate.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-CheckpointContent' -Surface 'Claude'
    # The gate literal also reaches the Codex gate, whose read seams get script-scope baseline mocks.
    Import-Module (Join-Path $script:HookRoot 'lib/worktree-resolution/WorktreeResolution.psm1')
    Register-EpicStateBaselineMock -Seam 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent', 'Get-WorktreeResolutionGitFileText' -Surface 'Codex'
    Import-Module (Join-Path $script:HookRoot 'lib/worktree-resolution/EpicScopeResolution.psm1')

    $script:EpicJson = '{"route_id":"epic","epic_feature_folder":"sample-epic","epic_manifest_path":".dev/epics/sample-epic/epic.md","integration_branch":"epic/sample-epic-integration","epic_issue_num":900,"features":[' +
    '{"feature_folder":"2026-12-04-child-4242","branch_name":"feature/child-4242","issue_num":4242,"merge_status":"<status>"},' +
    '{"feature_folder":"2026-12-04-child-5151","branch_name":"feature/child-5151","issue_num":5151,"merge_status":"pr_open"}]}'
    $script:ReadyItem = '{"issue-num":"4242","feature-folder":".dev/active/child-4242","route_id":"large","lifecycle_ready":true}'
    $script:NotReadyItem = '{"issue-num":"4242","route_id":"large","lifecycle_ready":false}'
    $script:SingleFeatureReason = 'PREIMPLEMENTATION_GATE_BLOCKED: Implementation operations require artifacts/orchestration/orchestrator-state.json to contain issue number, feature folder, route metadata, lifecycle readiness, and checkpoint state before implementation begins.'
    $script:Envelope = @{ agent_id = 'a1b2c3'; transcript_path = '/synthetic-transcripts/session-1.jsonl' }
    $script:ChildFile = '/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'

    function Set-BoundChildGateSeam {
        <#
            Mock the resolver seams inside EpicScopeResolution and the listing at script scope. The
            first features[] entry takes merge_status $Status (and branch_name $Branch when given).
        #>
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
        param([string] $Status = 'pr_open', [string] $Branch = 'feature/child-4242', [AllowNull()] [string] $CheckpointText = $script:EpicJson)
        $text = if ($null -eq $CheckpointText) { $null } else { $CheckpointText.Replace('<status>', $Status).Replace('"branch_name":"feature/child-4242"', "`"branch_name`":`"$Branch`"") }
        Mock Find-WorktreeResolutionRoot -ModuleName EpicScopeResolution {
            if ($Path -match '^(/synthetic-worktrees/[^/]+)') { return $Matches[1] }
            return '/synthetic-worktrees/epic-coordinator'
        }
        Mock Get-EpicScopeCheckpointText -ModuleName EpicScopeResolution { $text }.GetNewClosure()
        $head = {
            if ($WorktreeRoot -like '/synthetic-worktrees/child-4242*') { return 'feature/child-4242' }
            if ($WorktreeRoot -like '/synthetic-worktrees/child-5151*') { return 'feature/child-5151' }
            return 'epic/sample-epic-integration'
        }
        Mock Get-EpicScopeWorktreeHeadBranch -ModuleName EpicScopeResolution $head
        Mock Get-EpicScopeWorktreeHeadBranch $head
        Mock Test-EpicScopeMergeInProgress -ModuleName EpicScopeResolution { $true }
        Mock Resolve-WorktreeEpicTarget -ModuleName EpicScopeResolution { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = $SessionRoot; ReasonCode = $null; Detail = 'default SessionRoot target' } }
        $listing = "worktree /synthetic-worktrees/epic-coordinator`nbranch refs/heads/epic/sample-epic-integration`n`n" +
        "worktree /synthetic-worktrees/child-4242`nbranch refs/heads/feature/child-4242`n`nworktree /synthetic-worktrees/child-5151`nbranch refs/heads/feature/child-5151`n"
        Mock Get-OrchestrationGateWorktreeList { $listing }.GetNewClosure()
    }

    function Get-BoundChildPrompt {
        # Pure: a delegation prompt carrying the given branch labels and issue lines.
        param([string[]] $Branch = @('feature/child-4242'), [int[]] $Issue = @(4242))
        $lines = @('Execute the approved plan.') + @($Branch | ForEach-Object { "branch: $_" }) + @($Issue | ForEach-Object { "Canonical issue number for this feature is $_." })
        return ($lines -join "`n")
    }

    function Get-BoundChildGateDecision {
        # Single act step: decide one Bash command or one Edit path, with or without the envelope.
        param([string] $Command = '', [string] $FilePath = '', [string] $Checkpoint = $script:ReadyItem, [switch] $NoEnvelope, [hashtable] $Envelope = $script:Envelope)
        $toolInput = if ($FilePath) { @{ tool_name = 'Edit'; tool_input = @{ file_path = $FilePath; old_string = 'a'; new_string = 'b' } } } else { @{ tool_name = 'Bash'; tool_input = @{ command = $Command } } }
        if (-not $NoEnvelope) { foreach ($key in $Envelope.Keys) { $toolInput[$key] = $Envelope[$key] } }
        return Invoke-OrchestrationPreimplementationGateDecision -ToolInputRaw ($toolInput | ConvertTo-Json -Depth 5 -Compress) -CheckpointRaw $Checkpoint
    }

    Mock Resolve-OrchestrationGateTarget { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = '/synthetic-worktrees/default-session'; ReasonCode = $null; Detail = 'default SessionRoot target (issue #690)' } }
    Import-Module (Join-Path $script:HookRoot 'lib/worktree-resolution/WorktreeRunResolution.psm1')
    Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }
    Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeRunResolution { , [string[]] @() }
}

Describe 'enforce-orchestration-preimplementation-gate.ps1 baseline isolation (issue #1274)' {

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }
}

Describe 'enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274)' {

    It 'allows a bound Edit against a ready child checkpoint' {
        # Arrange
        Set-BoundChildGateSeam
        Mock Get-OrchestrationBoundChildPromptText { Get-BoundChildPrompt }

        # Act
        $decision = Get-BoundChildGateDecision -FilePath $script:ChildFile

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because 'the bound child steps aside to its ready checkpoint (BC-1 to BC-5)'
        Should -Invoke Get-OrchestrationBoundChildPromptText -Times 1 -Exactly
    }

    It 'allows a bound git -C add' {
        # Arrange
        Set-BoundChildGateSeam
        Mock Get-OrchestrationBoundChildPromptText { Get-BoundChildPrompt }

        # Act
        $decision = Get-BoundChildGateDecision -Command 'git -C /synthetic-worktrees/child-4242 add scripts/powershell/Sample.ps1'

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because 'the bound child steps aside to its ready checkpoint'
    }

    It 'denies a bound Edit with the single-feature text when the child checkpoint is not ready' {
        # Arrange
        Set-BoundChildGateSeam
        Mock Get-OrchestrationBoundChildPromptText { Get-BoundChildPrompt }

        # Act
        $decision = Get-BoundChildGateDecision -FilePath $script:ChildFile -Checkpoint $script:NotReadyItem

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny' -Because 'BC-6 requires the child checkpoint to be ready'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly $script:SingleFeatureReason
    }

    It 'keeps the unchanged deny text for <Label>' -ForEach @(
        @{ Label = 'an unbound caller'; FilePath = '/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Command = ''; Prompt = 'Execute the approved plan.'; Status = 'pr_open'; Agent = 'a1b2c3' }
        @{ Label = 'no agent_id'; FilePath = '/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Command = ''; Prompt = ''; Status = 'pr_open'; Agent = '' }
        @{ Label = 'a branch that is not recorded'; FilePath = '/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Command = ''; Prompt = ''; Status = 'pr_open'; Agent = 'a1b2c3'; Branch = 'feature/other' }
        @{ Label = 'merge_status not_started'; FilePath = '/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Command = ''; Prompt = ''; Status = 'not_started'; Agent = 'a1b2c3' }
        @{ Label = 'merge_status merged'; FilePath = '/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Command = ''; Prompt = ''; Status = 'merged'; Agent = 'a1b2c3' }
        @{ Label = 'merge_status worktree_removed'; FilePath = '/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Command = ''; Prompt = ''; Status = 'worktree_removed'; Agent = 'a1b2c3' }
        @{ Label = 'merge_status blocked_conflict_loop_limit'; FilePath = '/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Command = ''; Prompt = ''; Status = 'blocked_conflict_loop_limit'; Agent = 'a1b2c3' }
        @{ Label = 'an issue mismatch'; FilePath = '/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Command = ''; Prompt = "branch: feature/child-4242`nCanonical issue number for this feature is 5151."; Status = 'pr_open'; Agent = 'a1b2c3' }
        @{ Label = 'two branch labels'; FilePath = '/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Command = ''; Prompt = "branch: feature/child-4242`nbranch: feature/child-5151`nCanonical issue number for this feature is 4242."; Status = 'pr_open'; Agent = 'a1b2c3' }
        @{ Label = 'two targets'; FilePath = ''; Command = 'git -C /synthetic-worktrees/child-4242 add a.ps1 && git -C /synthetic-worktrees/child-5151 add b.ps1'; Prompt = ''; Status = 'pr_open'; Agent = 'a1b2c3' }
        @{ Label = 'a relative -C selector'; FilePath = ''; Command = 'git -C child-4242 add scripts/powershell/Sample.ps1'; Prompt = ''; Status = 'pr_open'; Agent = 'a1b2c3' }
        # A lone segment without -C resolves to the ready session root, so each refusal pairs it with a child -C segment.
        @{ Label = 'git without -C'; FilePath = ''; Command = 'git -C /synthetic-worktrees/child-4242 add a.ps1 && git add /synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Prompt = ''; Status = 'pr_open'; Agent = 'a1b2c3' }
        @{ Label = 'a classified non-git segment'; FilePath = ''; Command = 'git -C /synthetic-worktrees/child-4242 add a.ps1 && rm /synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'; Prompt = ''; Status = 'pr_open'; Agent = 'a1b2c3' }
    ) {
        # Arrange
        $branch = if ($_.ContainsKey('Branch')) { $_.Branch } else { 'feature/child-4242' }
        Set-BoundChildGateSeam -Status $Status -Branch $branch
        $promptText = if ($Prompt) { $Prompt } else { Get-BoundChildPrompt }
        Mock Get-OrchestrationBoundChildPromptText { $promptText }.GetNewClosure()
        $envelope = @{ agent_id = $Agent; transcript_path = '/synthetic-transcripts/session-1.jsonl' }

        # Act
        $bound = Get-BoundChildGateDecision -Command $Command -FilePath $FilePath -Checkpoint $script:ReadyItem -Envelope $envelope
        $plain = Get-BoundChildGateDecision -Command $Command -FilePath $FilePath -Checkpoint $script:ReadyItem -NoEnvelope

        # Assert
        $bound.hookSpecificOutput.permissionDecision | Should -Be $plain.hookSpecificOutput.permissionDecision -Because "BC-7 keeps today's verdict for $Label"
        $bound.hookSpecificOutput.permissionDecisionReason | Should -BeExactly $plain.hookSpecificOutput.permissionDecisionReason -Because "BC-7 keeps today's deny text for $Label"
        $bound.hookSpecificOutput.permissionDecision | Should -Be 'deny' -Because "$Label is refused"
    }

    It 'does not call the prompt seam when <Label>' -ForEach @(
        @{ Label = 'the verdict is not target-mixed'; Command = 'git -C /synthetic-worktrees/epic-coordinator add scripts/powershell/Sample.ps1'; Agent = 'a1b2c3' }
        @{ Label = 'agent_id is absent'; Command = 'git -C /synthetic-worktrees/child-4242 add scripts/powershell/Sample.ps1'; Agent = '' }
    ) {
        # Arrange
        Set-BoundChildGateSeam
        Mock Get-OrchestrationBoundChildPromptText { Get-BoundChildPrompt }

        # Act
        $null = Get-BoundChildGateDecision -Command $Command -Envelope @{ agent_id = $Agent; transcript_path = '/synthetic-transcripts/session-1.jsonl' }

        # Assert
        Should -Invoke Get-OrchestrationBoundChildPromptText -Times 0 -Exactly -Because 'BC-8 reads the prompt only for target-mixed with agent_id'
    }

    It 'leaves a parallel coordinator root unaffected' {
        # Arrange
        Set-BoundChildGateSeam -CheckpointText $null
        Mock Get-OrchestrationBoundChildPromptText { Get-BoundChildPrompt }

        # Act
        $bound = Get-BoundChildGateDecision -FilePath $script:ChildFile -Checkpoint $script:NotReadyItem
        $plain = Get-BoundChildGateDecision -FilePath $script:ChildFile -Checkpoint $script:NotReadyItem -NoEnvelope

        # Assert
        $bound.hookSpecificOutput.permissionDecisionReason | Should -BeExactly $plain.hookSpecificOutput.permissionDecisionReason -Because 'PA-1: a root that is not epic scope keeps the single-feature decision'
        $bound.hookSpecificOutput.permissionDecisionReason | Should -BeExactly $script:SingleFeatureReason
        Should -Invoke Get-OrchestrationBoundChildPromptText -Times 0 -Exactly
    }
}
