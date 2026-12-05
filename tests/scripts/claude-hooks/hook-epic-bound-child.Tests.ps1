#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit rows for the bound-child step-aside of the preimplementation gate (issue #1274).

.DESCRIPTION
    Drives Get-OrchestrationEpicBoundChildAdmission of hook-epic-bound-child.ps1 directly with an
    in-memory epic scope, an in-memory worktree listing (Get-OrchestrationGateWorktreeList), an
    in-memory HEAD branch (Get-EpicScopeWorktreeHeadBranch), and an in-memory transcript head
    (Read-TranscriptHead). The session root is /synthetic-worktrees/epic-coordinator and the
    recorded child worktree is /synthetic-worktrees/child-4242. The file creates no file and starts
    no child process.
#>

BeforeAll {
    $script:HookRoot = (Resolve-Path "$PSScriptRoot/../../../.claude").Path
    . (Join-Path $script:HookRoot 'hooks/enforce-orchestration-preimplementation-gate.ps1')
    . (Join-Path $script:HookRoot 'hooks/hook-epic-bound-child.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
    # The gate literal also reaches the Codex gate, and the parity row reaches the owner-directive
    # hook (which defines functions only), so their read seams get script-scope baseline mocks.
    . (Join-Path $script:HookRoot 'hooks/owner-directive-pass-down-target.ps1')
    Import-Module (Join-Path $script:HookRoot 'lib/worktree-resolution/WorktreeResolution.psm1')
    Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent', 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent', 'Get-WorktreeResolutionGitFileText', 'Read-OwnerDirectiveFileText' -Surface 'Codex'

    $script:SessionRoot = '/synthetic-worktrees/epic-coordinator'
    $script:ChildRoot = '/synthetic-worktrees/child-4242'
    $script:ChildBranch = 'feature/child-4242'
    $script:TargetMixed = [pscustomobject]@{ Verdict = 'deny'; ReasonCode = 'target-mixed' }
    $script:Envelope = [pscustomobject]@{ agent_id = 'a1b2c3'; transcript_path = '/synthetic-transcripts/session-1.jsonl' }

    function Get-BoundChildScope {
        # Pure: an epic session scope whose features[] holds the given entries.
        param([object[]] $Feature = @())
        return [pscustomobject]@{ IsEpicScope = $true; Checkpoint = [pscustomobject]@{ route_id = 'epic'; features = $Feature } }
    }

    function Get-BoundChildFeature {
        # Pure: one features[] entry.
        param([string] $Branch = 'feature/child-4242', [string] $Status = 'pr_open', [object] $Issue = 4242)
        return [pscustomobject]@{ branch_name = $Branch; merge_status = $Status; issue_num = $Issue }
    }

    function Get-BoundChildTarget {
        # Pure: a resolved per-segment target result.
        param([string[]] $Target = @('/synthetic-worktrees/child-4242/scripts/powershell/Sample.ps1'))
        return [pscustomobject]@{ Resolved = $true; Targets = $Target; ReasonCode = $null; Detail = $null }
    }

    function Set-BoundChildSeam {
        <#
            Mock the listing, HEAD, and transcript seams. The prompt is the first user entry of the
            transcript head; a $null prompt makes the transcript unreadable.
        #>
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
        param([AllowNull()] [string] $Prompt, [string] $Head = 'feature/child-4242', [switch] $ChildPrunable)
        $listing = "worktree /synthetic-worktrees/epic-coordinator`nbranch refs/heads/epic/sample-integration`n`nworktree /synthetic-worktrees/child-4242`nbranch refs/heads/$Head`n"
        if ($ChildPrunable) { $listing += "prunable gitdir file points to non-existent location`n" }
        $listing += "`nworktree /synthetic-worktrees/child-5151`nbranch refs/heads/feature/child-5151`n"
        Mock Get-OrchestrationGateWorktreeList { $listing }.GetNewClosure()
        $headBranch = $Head
        Mock Get-EpicScopeWorktreeHeadBranch { $headBranch }.GetNewClosure()
        $line = if ($null -eq $Prompt) { $null } else { [string[]] @((@{ type = 'user'; message = @{ content = $Prompt } } | ConvertTo-Json -Depth 4 -Compress)) }
        Mock Read-TranscriptHead { $line }.GetNewClosure()
    }

    function Get-BoundChildPrompt {
        # Pure: a delegation prompt carrying the given branch labels and issue lines.
        param([string[]] $Branch = @('feature/child-4242'), [int[]] $Issue = @(4242))
        $lines = @('Execute the approved plan.') + @($Branch | ForEach-Object { "branch: $_" }) + @($Issue | ForEach-Object { "Canonical issue number for this feature is $_." })
        return ($lines -join "`n")
    }

    function Invoke-BoundChildAdmission {
        # Single act step.
        param([object] $Verdict = $script:TargetMixed, [object] $Target = (Get-BoundChildTarget), [object] $Scope, [AllowNull()] [object] $Envelope = $script:Envelope)
        return Get-OrchestrationEpicBoundChildAdmission -Verdict $Verdict -TargetResult $Target -SessionRoot $script:SessionRoot -SessionScope $Scope -Envelope $Envelope
    }
}

Describe 'Get-OrchestrationEpicBoundChildAdmission (issue #1274)' {

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'admits a bound subagent whose single target lies in the recorded child worktree with merge_status <Status>' -ForEach @(
        @{ Status = 'worktree_created' }
        @{ Status = 'pr_open' }
        @{ Status = 'ci_green' }
        @{ Status = 'merge_conflict' }
    ) {
        # Arrange
        Set-BoundChildSeam -Prompt (Get-BoundChildPrompt)
        $scope = Get-BoundChildScope -Feature @((Get-BoundChildFeature -Status $Status), (Get-BoundChildFeature -Branch 'feature/child-5151' -Issue 5151))

        # Act
        $result = Invoke-BoundChildAdmission -Scope $scope

        # Assert
        $result.Admitted | Should -BeTrue -Because "merge_status $Status is a non-terminal child status"
        $result.Failure | Should -BeNullOrEmpty
        $result.WorktreeRoot | Should -Be $script:ChildRoot
        $result.Issue | Should -Be 4242
    }

    It 'refuses with Failure <Failure> (<Label>)' -ForEach @(
        @{ Label = 'verdict is not target-mixed'; Failure = 'not-target-mixed'; Case = 'verdict' }
        @{ Label = 'session root is not epic scope'; Failure = 'not-target-mixed'; Case = 'not-epic' }
        @{ Label = 'no agent_id'; Failure = 'no-agent-id'; Case = 'no-agent' }
        @{ Label = 'two worktrees'; Failure = 'target-not-single-worktree'; Case = 'two-targets' }
        @{ Label = 'target in the session root'; Failure = 'target-not-single-worktree'; Case = 'session-target' }
        @{ Label = 'unresolved target result'; Failure = 'target-not-single-worktree'; Case = 'unresolved' }
        @{ Label = 'child registered only as prunable'; Failure = 'target-not-single-worktree'; Case = 'prunable' }
        @{ Label = 'transcript unreadable'; Failure = 'transcript-unreadable'; Case = 'no-transcript' }
        @{ Label = 'two branch labels'; Failure = 'branch-label-count'; Case = 'two-labels' }
        @{ Label = 'no canonical issue line'; Failure = 'issue-line-count'; Case = 'no-issue' }
        @{ Label = 'HEAD branch not recorded'; Failure = 'branch-not-recorded'; Case = 'unrecorded' }
        @{ Label = 'duplicate branch_name entry'; Failure = 'branch-not-recorded'; Case = 'duplicate' }
        @{ Label = 'merge_status not_started'; Failure = 'merge-status-terminal'; Case = 'terminal'; Status = 'not_started' }
        @{ Label = 'merge_status merged'; Failure = 'merge-status-terminal'; Case = 'terminal'; Status = 'merged' }
        @{ Label = 'merge_status worktree_removed'; Failure = 'merge-status-terminal'; Case = 'terminal'; Status = 'worktree_removed' }
        @{ Label = 'merge_status blocked_conflict_loop_limit'; Failure = 'merge-status-terminal'; Case = 'terminal'; Status = 'blocked_conflict_loop_limit' }
        @{ Label = 'prompt issue differs from the record'; Failure = 'issue-mismatch'; Case = 'issue-mismatch' }
        @{ Label = 'branch label differs from HEAD'; Failure = 'head-branch-mismatch'; Case = 'label-mismatch' }
    ) {
        # Arrange
        $verdict = $script:TargetMixed
        $target = Get-BoundChildTarget
        $envelope = $script:Envelope
        $prompt = Get-BoundChildPrompt
        $features = @((Get-BoundChildFeature), (Get-BoundChildFeature -Branch 'feature/child-5151' -Issue 5151))
        $prunable = $false
        switch ($Case) {
            'verdict' { $verdict = [pscustomobject]@{ Verdict = 'deny'; ReasonCode = 'target-unresolvable' } }
            'no-agent' { $envelope = [pscustomobject]@{ transcript_path = '/synthetic-transcripts/session-1.jsonl' } }
            'two-targets' { $target = Get-BoundChildTarget -Target @('/synthetic-worktrees/child-4242/a.ps1', '/synthetic-worktrees/child-5151/b.ps1') }
            'session-target' { $target = Get-BoundChildTarget -Target @('/synthetic-worktrees/epic-coordinator/a.ps1') }
            'unresolved' { $target = [pscustomobject]@{ Resolved = $false; Targets = @(); ReasonCode = 'target-unresolvable'; Detail = 'relative' } }
            'prunable' { $prunable = $true }
            'no-transcript' { $prompt = $null }
            'two-labels' { $prompt = Get-BoundChildPrompt -Branch @('feature/child-4242', 'feature/child-5151') }
            'no-issue' { $prompt = Get-BoundChildPrompt -Issue @() }
            'unrecorded' { $features = @((Get-BoundChildFeature -Branch 'feature/child-5151' -Issue 5151)) }
            'duplicate' { $features = @((Get-BoundChildFeature), (Get-BoundChildFeature -Issue 4243)) }
            'terminal' { $features = @((Get-BoundChildFeature -Status $Status), (Get-BoundChildFeature -Branch 'feature/child-5151' -Issue 5151)) }
            'issue-mismatch' { $prompt = Get-BoundChildPrompt -Issue @(5151) }
            'label-mismatch' { $prompt = Get-BoundChildPrompt -Branch @('feature/child-5151') }
        }
        Set-BoundChildSeam -Prompt $prompt -ChildPrunable:$prunable
        $scope = if ($Case -eq 'not-epic') { [pscustomobject]@{ IsEpicScope = $false; Checkpoint = $null } } else { Get-BoundChildScope -Feature $features }

        # Act
        $result = Invoke-BoundChildAdmission -Verdict $verdict -Target $target -Scope $scope -Envelope $envelope

        # Assert
        $result.Admitted | Should -BeFalse -Because "the case '$Label' fails a bound-child conjunct"
        $result.Failure | Should -BeExactly $Failure
    }

    It 'does not read the transcript when <Label>' -ForEach @(
        @{ Label = 'the verdict is not target-mixed'; Case = 'verdict' }
        @{ Label = 'agent_id is absent'; Case = 'no-agent' }
    ) {
        # Arrange
        Set-BoundChildSeam -Prompt (Get-BoundChildPrompt)
        $verdict = if ($Case -eq 'verdict') { [pscustomobject]@{ Verdict = 'evaluate'; ReasonCode = $null } } else { $script:TargetMixed }
        $envelope = if ($Case -eq 'no-agent') { [pscustomobject]@{ agent_id = ''; transcript_path = '/synthetic-transcripts/session-1.jsonl' } } else { $script:Envelope }

        # Act
        $null = Invoke-BoundChildAdmission -Verdict $verdict -Scope (Get-BoundChildScope -Feature @((Get-BoundChildFeature))) -Envelope $envelope

        # Assert
        Should -Invoke Read-TranscriptHead -Times 0 -Exactly -Because 'BC-8 reads the transcript only for target-mixed with agent_id'
        Should -Invoke Get-OrchestrationGateWorktreeList -Times 0 -Exactly -Because 'no listing runs before agent_id is checked'
    }

    It 'derives the subagent transcript path for <Label>' -ForEach @(
        @{ Label = 'a root session transcript'; Path = '/synthetic-transcripts/session-1.jsonl'; Expected = '/synthetic-transcripts/session-1/subagents/agent-a1b2c3.jsonl' }
        @{ Label = 'an agent-<id>.jsonl leaf'; Path = '/synthetic-transcripts/session-1/subagents/agent-a1b2c3.jsonl'; Expected = '/synthetic-transcripts/session-1/subagents/agent-a1b2c3.jsonl' }
        @{ Label = 'a path that is not jsonl'; Path = '/synthetic-transcripts/session-1.txt'; Expected = $null }
    ) {
        # Act
        $result = Get-OrchestrationBoundChildTranscriptPath -TranscriptPath $Path -AgentId 'a1b2c3'

        # Assert
        $result | Should -Be $Expected
    }

    It 'keeps the transcript path body equal to Get-OwnerDirectiveSubagentTranscriptPath' {
        # Arrange
        $sources = @{
            Owner = Join-Path $script:HookRoot 'hooks/owner-directive-pass-down-target.ps1'
            Bound = Join-Path $script:HookRoot 'hooks/hook-epic-bound-child.ps1'
        }
        $bodies = @{}
        foreach ($key in $sources.Keys) {
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($sources[$key], [ref] $null, [ref] $null)
            $name = if ($key -eq 'Owner') { 'Get-OwnerDirectiveSubagentTranscriptPath' } else { 'Get-OrchestrationBoundChildTranscriptPath' }
            $function = $ast.Find({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq $name }, $true)
            $bodies[$key] = ($function.Body.Extent.Text -replace "`r`n", "`n")
        }

        # Assert
        $bodies.Bound | Should -BeExactly $bodies.Owner -Because 'the step-aside derives the transcript path exactly as the owner-directive pass-down hook does'
    }
}
