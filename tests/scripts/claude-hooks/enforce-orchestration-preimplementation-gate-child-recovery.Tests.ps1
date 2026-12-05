#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit rows for the child recovery leg of the preimplementation gate (issue #1274).

.DESCRIPTION
    Drives Get-OrchestrationChildRecoveryResult directly, and Get-OrchestrationEpicScopeDecision for
    the deny-text rows, with an in-memory receipt (Get-CheckpointContent), an in-memory staged index
    (Get-OrchestrationGateStagedIndex), an in-memory HEAD SHA
    (Get-OrchestrationChildRecoveryHeadSha), a fixed clock (Get-OrchestrationChildRecoveryUtcNow),
    an in-memory worktree listing (Get-OrchestrationGateWorktreeList), and the EpicScopeResolution
    mocks of the EpicScopeTargets suite. The recorded child worktree is
    /synthetic-worktrees/child-4242. The file creates no file and starts no child process.
#>

BeforeAll {
    $script:HookRoot = (Resolve-Path "$PSScriptRoot/../../../.claude").Path
    . (Join-Path $script:HookRoot 'hooks/enforce-orchestration-preimplementation-gate.ps1')
    . (Join-Path $script:HookRoot 'hooks/hook-epic-bound-child.ps1')
    . (Join-Path $script:HookRoot 'hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-CheckpointContent' -Surface 'Claude'
    # The gate literal also reaches the Codex gate, whose read seams get script-scope baseline mocks.
    Import-Module (Join-Path $script:HookRoot 'lib/worktree-resolution/WorktreeResolution.psm1')
    Register-EpicStateBaselineMock -Seam 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent', 'Get-WorktreeResolutionGitFileText' -Surface 'Codex'
    Import-Module (Join-Path $script:HookRoot 'lib/worktree-resolution/EpicScopeResolution.psm1')

    $script:SessionRoot = '/synthetic-worktrees/epic-coordinator'
    $script:ChildRoot = '/synthetic-worktrees/child-4242'
    $script:HeadSha = 'abcdef0123456789abcdef0123456789abcdef01'
    $script:Now = [datetime]::new(2026, 12, 4, 12, 0, 0, [System.DateTimeKind]::Utc)
    $script:Paths = @('scripts/powershell/A.ps1', 'tests/powershell/A.Tests.ps1')
    $script:MessageFile = 'artifacts/orchestration/recovery/recovery.issue-4242.message.txt'
    $script:EpicJson = '{"route_id":"epic","epic_feature_folder":"sample-epic","epic_manifest_path":".dev/epics/sample-epic/epic.md","integration_branch":"epic/sample-epic-integration","epic_issue_num":900,"features":[' +
    '{"feature_folder":"2026-12-04-child-4242","branch_name":"<branch>","issue_num":4242,"merge_status":"<status>"}]}'

    function Get-RecoveryPathHash {
        # Pure: the test's own SHA-256 of the paths joined by a line feed.
        param([string[]] $Path)
        $bytes = [System.Text.Encoding]::UTF8.GetBytes(($Path -join "`n"))
        return (-join ([System.Security.Cryptography.SHA256]::HashData($bytes) | ForEach-Object { $_.ToString('x2') }))
    }

    function Get-RecoveryReceiptText {
        # Pure: a receipt JSON text; each named override replaces one field.
        param([hashtable] $Override = @{}, [string[]] $Remove = @())
        $receipt = [ordered]@{
            schema_version    = 1
            issue             = 4242
            branch            = 'feature/child-4242'
            worktree_head_sha = $script:HeadSha
            paths             = $script:Paths
            add_paths         = $script:Paths
            paths_sha256      = (Get-RecoveryPathHash -Path $script:Paths)
            message_file      = $script:MessageFile
            scan              = [ordered]@{ pattern_set = 'child-recovery-host-tokens-v1'; pattern_ids = @('HT1', 'HT2', 'HT3', 'HT4', 'HT5', 'HT6'); result = 'clean' }
            created_at        = $script:Now.AddMinutes(-5).ToString('yyyy-MM-ddTHH:mm:ssZ')
        }
        foreach ($key in $Override.Keys) { $receipt[$key] = $Override[$key] }
        foreach ($key in $Remove) { $receipt.Remove($key) }
        return ($receipt | ConvertTo-Json -Depth 4)
    }

    function Set-RecoverySeam {
        <#
            Mock the listing, HEAD branch, receipt, staged index, HEAD SHA, and clock seams, and the
            resolver seams inside EpicScopeResolution for the decision rows.
        #>
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
        param(
            [AllowNull()] [string] $Receipt = (Get-RecoveryReceiptText),
            [string[]] $Staged = $script:Paths,
            [string] $HeadSha = $script:HeadSha,
            [string] $Status = 'pr_open',
            [string] $Branch = 'feature/child-4242',
            [switch] $NoEpic,
            [string] $ChildRoot = $script:ChildRoot,
            [string] $SessionRoot = $script:SessionRoot
        )
        $listing = "worktree $SessionRoot`nbranch refs/heads/epic/sample-epic-integration`n`nworktree $ChildRoot`nbranch refs/heads/feature/child-4242`n"
        Mock Get-OrchestrationGateWorktreeList { $listing }.GetNewClosure()
        # Built from text, not a closure, so that Pester binds $WorktreeRoot in the mock body.
        $head = [scriptblock]::Create("if (`$WorktreeRoot -like '$($ChildRoot.Replace("'", "''"))*') { return 'feature/child-4242' }; return 'epic/sample-epic-integration'")
        Mock Get-EpicScopeWorktreeHeadBranch $head
        Mock Get-EpicScopeWorktreeHeadBranch -ModuleName EpicScopeResolution $head
        $receiptText = $Receipt
        Mock Get-CheckpointContent { $receiptText }.GetNewClosure()
        $index = [pscustomobject]@{ ExitCode = 0; Output = (($Staged | ForEach-Object { "$_$([char] 0)" }) -join '') }
        Mock Get-OrchestrationGateStagedIndex { $index }.GetNewClosure()
        $sha = $HeadSha
        Mock Get-OrchestrationChildRecoveryHeadSha { $sha }.GetNewClosure()
        $now = $script:Now
        Mock Get-OrchestrationChildRecoveryUtcNow { $now }.GetNewClosure()
        $epic = if ($NoEpic) { $null } else { $script:EpicJson.Replace('<status>', $Status).Replace('<branch>', $Branch) }
        Mock Find-WorktreeResolutionRoot -ModuleName EpicScopeResolution {
            if ($Path -match '^(/synthetic-worktrees/[^/]+)') { return $Matches[1] }
            return '/synthetic-worktrees/epic-coordinator'
        }
        Mock Get-EpicScopeCheckpointText -ModuleName EpicScopeResolution { $epic }.GetNewClosure()
        Mock Test-EpicScopeMergeInProgress -ModuleName EpicScopeResolution { $true }
        Mock Resolve-WorktreeEpicTarget -ModuleName EpicScopeResolution { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = $SessionRoot; ReasonCode = $null; Detail = 'default SessionRoot target' } }
    }

    function Get-RecoveryScope {
        # Pure: the epic session scope with one recorded child.
        param([string] $Status = 'pr_open', [string] $Branch = 'feature/child-4242')
        $feature = [pscustomobject]@{ branch_name = $Branch; issue_num = 4242; merge_status = $Status }
        return [pscustomobject]@{ IsEpicScope = $true; Checkpoint = [pscustomobject]@{ route_id = 'epic'; features = @($feature) } }
    }

    function Invoke-RecoveryLeg {
        # Single act step: the leg for one command against the recorded child.
        param([string] $Command, [object] $Scope = (Get-RecoveryScope), [string] $ChildRoot = $script:ChildRoot, [string] $SessionRoot = $script:SessionRoot)
        $target = [pscustomobject]@{ Resolved = $true; Targets = @($ChildRoot); ReasonCode = $null; Detail = $null }
        return Get-OrchestrationChildRecoveryResult -Command $Command -SessionRoot $SessionRoot -TargetResult $target -SessionScope $Scope
    }

    function Get-RecoveryAdd {
        # Pure: the exact receipt add command, with optional replacement operands.
        param([string[]] $Operand = $script:Paths)
        return "git -C $($script:ChildRoot) add -- $($Operand -join ' ')"
    }

    # The run-checkpoint seam of the interception probe, mocked in its own module scope.
    Import-Module (Join-Path $script:HookRoot 'lib/worktree-resolution/WorktreeRunResolution.psm1')
    Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }
    Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeRunResolution { , [string[]] @() }
}

Describe 'enforce-orchestration-preimplementation-gate-child-recovery.ps1 baseline isolation (issue #1274)' {

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }
}

Describe 'Get-OrchestrationChildRecoveryResult (issue #1274)' {

    It 'allows the exact commit with <Form>' -ForEach @(
        @{ Form = '-F'; Command = 'git -C /synthetic-worktrees/child-4242 commit -F /synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt' }
        @{ Form = '--file'; Command = 'git -C /synthetic-worktrees/child-4242 commit --file /synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt' }
        @{ Form = '--file='; Command = 'git -C /synthetic-worktrees/child-4242 commit --file=/synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt' }
    ) {
        # Arrange
        Set-RecoverySeam

        # Act
        $result = Invoke-RecoveryLeg -Command $Command

        # Assert
        $result.Status | Should -Be 'Allowed' -Because "the commit with $Form names the receipt message file"
        Should -Invoke Get-CheckpointContent -Times 1 -Exactly -ParameterFilter { $Path -ceq '/synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.json' }
    }

    It 'allows the quoted <Form> printed for roots containing a space' -ForEach @(
        @{ Form = 'add'; Command = "git -C '/synthetic-worktrees/child 4242' add -- 'scripts/powershell/A.ps1' 'tests/powershell/A.Tests.ps1'" }
        @{ Form = '-F commit'; Command = "git -C '/synthetic-worktrees/child 4242' commit -F '/synthetic-worktrees/epic coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt'" }
    ) {
        # Arrange
        Set-RecoverySeam -ChildRoot '/synthetic-worktrees/child 4242' -SessionRoot '/synthetic-worktrees/epic coordinator'

        # Act
        $result = Invoke-RecoveryLeg -Command $Command -ChildRoot '/synthetic-worktrees/child 4242' -SessionRoot '/synthetic-worktrees/epic coordinator'

        # Assert
        $result.Status | Should -Be 'Allowed' -Because "RL-6 and RL-7 compare the dequoted -C value and -F path of the printed $Form"
    }

    It 'allows a receipt aged exactly 60 minutes' {
        # Arrange
        Set-RecoverySeam -Receipt (Get-RecoveryReceiptText -Override @{ created_at = $script:Now.AddMinutes(-60).ToString('yyyy-MM-ddTHH:mm:ssZ') })

        # Act
        $result = Invoke-RecoveryLeg -Command (Get-RecoveryAdd)

        # Assert
        $result.Status | Should -Be 'Allowed' -Because 'RL-3 admits a receipt no older than 60 minutes'
    }

    It 'denies <Label> with CHILD_RECOVERY_<Code>' -ForEach @(
        @{ Label = 'an extra path'; Code = 'PATHS_MISMATCH'; Command = 'git -C /synthetic-worktrees/child-4242 add -- scripts/powershell/A.ps1 tests/powershell/A.Tests.ps1 scripts/powershell/B.ps1' }
        @{ Label = 'a missing path'; Code = 'PATHS_MISMATCH'; Command = 'git -C /synthetic-worktrees/child-4242 add -- scripts/powershell/A.ps1' }
        @{ Label = 'a duplicate path'; Code = 'PATHS_MISMATCH'; Command = 'git -C /synthetic-worktrees/child-4242 add -- scripts/powershell/A.ps1 tests/powershell/A.Tests.ps1 scripts/powershell/A.ps1' }
        @{ Label = 'a path differing only in letter case'; Code = 'PATHS_MISMATCH'; Command = 'git -C /synthetic-worktrees/child-4242 add -- scripts/powershell/a.ps1 tests/powershell/A.Tests.ps1' }
        @{ Label = 'a stale receipt aged 61 minutes'; Code = 'RECEIPT_STALE'; Receipt = @{ created_at = '2026-12-04T10:59:00Z' } }
        @{ Label = 'a future receipt'; Code = 'RECEIPT_FUTURE'; Receipt = @{ created_at = '2026-12-04T12:01:00Z' } }
        @{ Label = 'a moved HEAD'; Code = 'HEAD_MOVED'; HeadSha = '0000000000000000000000000000000000000000' }
        @{ Label = 'a branch mismatch'; Code = 'BRANCH_MISMATCH'; Receipt = @{ branch = 'feature/child-5151' } }
        @{ Label = 'a path-hash mismatch'; Code = 'PATH_HASH_MISMATCH'; Receipt = @{ paths_sha256 = '00' } }
        @{ Label = 'a scan that is not clean'; Code = 'SCAN_NOT_CLEAN'; Receipt = @{ scan = @{ pattern_set = 'child-recovery-host-tokens-v1'; result = 'finding' } } }
        @{ Label = 'a missing receipt'; Code = 'RECEIPT_MISSING'; Missing = $true }
        @{ Label = 'an invalid receipt'; Code = 'RECEIPT_INVALID'; Raw = '{not json' }
        @{ Label = 'receipt schema_version 2'; Code = 'RECEIPT_INVALID'; Receipt = @{ schema_version = 2 } }
        @{ Label = 'a receipt for another issue'; Code = 'RECEIPT_INVALID'; Receipt = @{ issue = 5151 } }
        @{ Label = 'an add option other than --'; Code = 'COMMAND_SHAPE'; Command = 'git -C /synthetic-worktrees/child-4242 add -f -- scripts/powershell/A.ps1 tests/powershell/A.Tests.ps1' }
        @{ Label = 'commit -a'; Code = 'COMMAND_SHAPE'; Command = 'git -C /synthetic-worktrees/child-4242 commit -a -F /synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt' }
        @{ Label = 'commit --amend'; Code = 'COMMAND_SHAPE'; Command = 'git -C /synthetic-worktrees/child-4242 commit --amend -F /synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt' }
        @{ Label = 'commit -m'; Code = 'COMMAND_SHAPE'; Command = 'git -C /synthetic-worktrees/child-4242 commit -m wip' }
        @{ Label = 'commit --no-verify'; Code = 'COMMAND_SHAPE'; Command = 'git -C /synthetic-worktrees/child-4242 commit --no-verify -F /synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt' }
        @{ Label = 'commit --allow-empty'; Code = 'COMMAND_SHAPE'; Command = 'git -C /synthetic-worktrees/child-4242 commit --allow-empty -F /synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt' }
        @{ Label = 'a pathspec on commit'; Code = 'COMMAND_SHAPE'; Command = 'git -C /synthetic-worktrees/child-4242 commit -F /synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt -- scripts/powershell/A.ps1' }
        @{ Label = 'a wrong message file'; Code = 'MESSAGE_FILE_MISMATCH'; Command = 'git -C /synthetic-worktrees/child-4242 commit -F /synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/other.txt' }
        @{ Label = 'a chained segment'; Code = 'COMMAND_SHAPE'; Command = 'git -C /synthetic-worktrees/child-4242 add -- scripts/powershell/A.ps1 tests/powershell/A.Tests.ps1 && git -C /synthetic-worktrees/child-4242 status' }
        @{ Label = 'an index mismatch'; Code = 'INDEX_MISMATCH'; Command = 'git -C /synthetic-worktrees/child-4242 commit -F /synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt'; Staged = @('scripts/powershell/A.ps1') }
    ) {
        # Arrange
        $receipt = if ($_.ContainsKey('Missing')) { $null } elseif ($_.ContainsKey('Raw')) { $_.Raw } elseif ($_.ContainsKey('Receipt')) { Get-RecoveryReceiptText -Override $_.Receipt } else { Get-RecoveryReceiptText }
        $staged = if ($_.ContainsKey('Staged')) { [string[]] $_.Staged } else { $script:Paths }
        $sha = if ($_.ContainsKey('HeadSha')) { $_.HeadSha } else { $script:HeadSha }
        Set-RecoverySeam -Receipt $receipt -Staged $staged -HeadSha $sha
        $command = if ($_.ContainsKey('Command')) { $_.Command } else { Get-RecoveryAdd }

        # Act
        $result = Invoke-RecoveryLeg -Command $command

        # Assert
        $result.Status | Should -Be 'Denied' -Because "$Label fails a recovery-leg condition"
        $result.Code | Should -BeExactly "CHILD_RECOVERY_$Code"
        $result.Detail | Should -Not -BeNullOrEmpty
    }

    It 'denies a receipt whose add_paths is <Label> with CHILD_RECOVERY_RECEIPT_INVALID' -ForEach @(
        @{ Label = 'absent'; Remove = @('add_paths'); Override = @{} }
        @{ Label = 'a string equal to a member of paths'; Remove = @(); Override = @{ add_paths = 'scripts/powershell/A.ps1' } }
        @{ Label = 'holding a path not in paths'; Remove = @(); Override = @{ add_paths = @('scripts/powershell/A.ps1', 'scripts/powershell/Other.ps1') } }
        @{ Label = 'holding one member of paths twice'; Remove = @(); Override = @{ add_paths = @('scripts/powershell/A.ps1', 'scripts/powershell/A.ps1') } }
    ) {
        # Arrange
        Set-RecoverySeam -Receipt (Get-RecoveryReceiptText -Override $Override -Remove $Remove)

        # Act
        $result = Invoke-RecoveryLeg -Command (Get-RecoveryAdd)

        # Assert
        $result.Status | Should -Be 'Denied' -Because "RL-2 rejects add_paths $Label"
        $result.Code | Should -BeExactly 'CHILD_RECOVERY_RECEIPT_INVALID'
    }

    Context 'a receipt with a staged deletion and a rename' {

        BeforeAll {
            # Full set: a staged deletion, both rename paths, and a modification; add set: the rename destination and the modification.
            $script:FullSet = @('gone/B.ps1', 'mod/D.ps1', 'new/B.ps1', 'old/B.ps1')
            $script:SplitReceipt = Get-RecoveryReceiptText -Override @{ paths = $script:FullSet; add_paths = @('mod/D.ps1', 'new/B.ps1'); paths_sha256 = (Get-RecoveryPathHash -Path $script:FullSet) }
            $script:EmptyAddReceipt = Get-RecoveryReceiptText -Override @{ paths = @('gone/B.ps1'); add_paths = @(); paths_sha256 = (Get-RecoveryPathHash -Path @('gone/B.ps1')) }
            $script:Commit = 'git -C /synthetic-worktrees/child-4242 commit -F /synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt'
        }

        It 'allows the add of the add_paths operands for a receipt with a staged deletion and a rename' {
            # Arrange
            Set-RecoverySeam -Receipt $script:SplitReceipt

            # Act
            $result = Invoke-RecoveryLeg -Command (Get-RecoveryAdd -Operand @('mod/D.ps1', 'new/B.ps1'))

            # Assert
            $result.Status | Should -Be 'Allowed' -Because 'RL-6 compares the add operands with add_paths'
        }

        It 'denies the full path set as add operands with CHILD_RECOVERY_PATHS_MISMATCH' {
            # Arrange
            Set-RecoverySeam -Receipt $script:SplitReceipt

            # Act
            $result = Invoke-RecoveryLeg -Command (Get-RecoveryAdd -Operand $script:FullSet)

            # Assert
            $result.Status | Should -Be 'Denied' -Because 'the deleted path and the rename source are not add operands'
            $result.Code | Should -BeExactly 'CHILD_RECOVERY_PATHS_MISMATCH'
        }

        It 'denies an add when add_paths is empty with CHILD_RECOVERY_PATHS_MISMATCH' {
            # Arrange
            Set-RecoverySeam -Receipt $script:EmptyAddReceipt -Staged @('gone/B.ps1')

            # Act
            $result = Invoke-RecoveryLeg -Command (Get-RecoveryAdd -Operand @('gone/B.ps1'))

            # Assert
            $result.Status | Should -Be 'Denied' -Because 'RL-6 admits no add for an empty add_paths'
            $result.Code | Should -BeExactly 'CHILD_RECOVERY_PATHS_MISMATCH'
        }

        It 'allows the commit on the staged-index binding alone when add_paths is empty' {
            # Arrange
            Set-RecoverySeam -Receipt $script:EmptyAddReceipt -Staged @('gone/B.ps1')

            # Act
            $result = Invoke-RecoveryLeg -Command $script:Commit

            # Assert
            $result.Status | Should -Be 'Allowed' -Because 'RL-8 binds the commit to a staged index equal to paths'
        }

        It 'allows the commit when the staged index holds the deletion and both rename paths' {
            # Arrange
            Set-RecoverySeam -Receipt $script:SplitReceipt -Staged $script:FullSet

            # Act
            $result = Invoke-RecoveryLeg -Command $script:Commit

            # Assert
            $result.Status | Should -Be 'Allowed' -Because 'the staged index read with --no-renames lists the deletion and both rename paths'
        }
    }

    It 'reports NotApplicable for <Label>' -ForEach @(
        @{ Label = 'an unrecorded branch'; Branch = 'feature/other'; Status = 'pr_open' }
        @{ Label = 'a terminal child'; Branch = 'feature/child-4242'; Status = 'merged' }
    ) {
        # Arrange
        Set-RecoverySeam

        # Act
        $result = Invoke-RecoveryLeg -Command (Get-RecoveryAdd) -Scope (Get-RecoveryScope -Status $Status -Branch $Branch)

        # Assert
        $result.Status | Should -Be 'NotApplicable' -Because "RL-1 does not hold for $Label"
        Should -Invoke Get-CheckpointContent -Times 0 -Exactly -Because 'no receipt is read when the leg does not apply'
    }
}

Describe 'Get-OrchestrationEpicScopeDecision child recovery leg (issue #1274)' {

    BeforeAll {
        $script:Session = (Get-Location).Path.Replace('\', '/')
        $script:SessionCommit = "git -C /synthetic-worktrees/child-4242 commit -F $($script:Session)/$($script:MessageFile)"
    }

    It 'allows the exact receipt add for <Caller>' -ForEach @(
        @{ Caller = 'a main-session caller with no agent_id'; Envelope = $null }
        @{ Caller = 'a subagent caller'; Envelope = @{ agent_id = 'a1b2c3'; transcript_path = '/synthetic-transcripts/session-1.jsonl' } }
    ) {
        # Arrange
        Set-RecoverySeam
        Mock Get-OrchestrationBoundChildPromptText { 'Execute the approved plan.' }

        # Act
        $decision = Get-OrchestrationEpicScopeDecision -Command (Get-RecoveryAdd) -Envelope $Envelope

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "RL-9 admits $Caller with a valid receipt"
    }

    It 'appends the RL-10 suffix to the unchanged deny text' {
        # Arrange
        Set-RecoverySeam -Status 'merged'
        $base = (Get-OrchestrationEpicScopeDecision -Command (Get-RecoveryAdd)).hookSpecificOutput.permissionDecisionReason
        Set-RecoverySeam -Receipt $null

        # Act
        $reason = (Get-OrchestrationEpicScopeDecision -Command (Get-RecoveryAdd)).hookSpecificOutput.permissionDecisionReason

        # Assert
        $reason.StartsWith($base + ' Child recovery leg not applied: CHILD_RECOVERY_RECEIPT_MISSING: ', [System.StringComparison]::Ordinal) | Should -BeTrue -Because 'RL-10 appends the leg code after the unchanged target-mixed text'
    }

    It 'keeps the unchanged deny text without suffix for an unrecorded branch' {
        # Arrange
        Set-RecoverySeam -Branch 'feature/other'

        # Act
        $reason = (Get-OrchestrationEpicScopeDecision -Command (Get-RecoveryAdd)).hookSpecificOutput.permissionDecisionReason

        # Assert
        $reason.Contains('target-mixed') | Should -BeTrue
        $reason.Contains('Child recovery leg not applied') | Should -BeFalse -Because 'a NotApplicable leg leaves the text unchanged'
    }

    It 'keeps the unchanged deny text without suffix for a Write or Edit leg' {
        # Arrange
        Set-RecoverySeam -Receipt $null

        # Act
        $reason = (Get-OrchestrationEpicScopeDecision -FilePath '/synthetic-worktrees/child-4242/scripts/powershell/A.ps1').hookSpecificOutput.permissionDecisionReason

        # Assert
        $reason.Contains('target-mixed') | Should -BeTrue
        $reason.Contains('Child recovery leg not applied') | Should -BeFalse -Because 'the leg applies to a Bash command leg only'
        Should -Invoke Get-CheckpointContent -Times 0 -Exactly
    }

    It 'leaves a parallel coordinator root unaffected' {
        # Arrange
        Set-RecoverySeam -NoEpic

        # Act
        $decision = Get-OrchestrationEpicScopeDecision -Command $script:SessionCommit

        # Assert
        $decision | Should -BeNullOrEmpty -Because 'RL-11: a root that is not epic scope keeps the single-feature path'
        Should -Invoke Get-CheckpointContent -Times 0 -Exactly
    }
}

Describe 'child recovery leg seams and helpers (issue #1274)' {

    It 'reads the worktree HEAD SHA through the git seam and trims it' {
        # Arrange
        $sha = $script:HeadSha
        Mock Invoke-DocsOnlyGitExe { [pscustomobject]@{ ExitCode = 0; Output = "$sha`n" } }.GetNewClosure()

        # Act
        $result = Get-OrchestrationChildRecoveryHeadSha -WorktreeRoot $script:ChildRoot

        # Assert
        $result | Should -BeExactly $script:HeadSha
        Should -Invoke Invoke-DocsOnlyGitExe -Times 1 -Exactly -ParameterFilter { $WorktreeRoot -ceq '/synthetic-worktrees/child-4242' -and ($GitArgs -join ' ') -ceq 'rev-parse HEAD' }
    }

    It 'returns an empty HEAD SHA when git fails' {
        # Arrange
        Mock Invoke-DocsOnlyGitExe { [pscustomobject]@{ ExitCode = 128; Output = 'fatal: not a git repository' } }

        # Act
        $result = Get-OrchestrationChildRecoveryHeadSha -WorktreeRoot $script:ChildRoot

        # Assert
        $result | Should -BeExactly '' -Because 'an unreadable HEAD never matches the receipt'
    }

    It 'returns the clock in UTC' {
        # Act
        $now = Get-OrchestrationChildRecoveryUtcNow

        # Assert
        $now.Kind | Should -Be ([System.DateTimeKind]::Utc)
    }

    It 'converts created_at given as <Label> to <Expected>' -ForEach @(
        @{ Label = 'a UTC DateTime'; Value = [datetime]::new(2026, 12, 4, 11, 30, 0, [System.DateTimeKind]::Utc); Expected = '2026-12-04T11:30:00Z' }
        @{ Label = 'a DateTimeOffset'; Value = [System.DateTimeOffset]::new(2026, 12, 4, 13, 30, 0, [timespan]::FromHours(2)); Expected = '2026-12-04T11:30:00Z' }
        @{ Label = 'an ISO 8601 string'; Value = '2026-12-04T11:30:00Z'; Expected = '2026-12-04T11:30:00Z' }
        @{ Label = 'an unparseable string'; Value = 'not a date'; Expected = 'null' }
        @{ Label = 'null'; Value = $null; Expected = 'null' }
    ) {
        # Act
        $result = ConvertTo-OrchestrationChildRecoveryUtc -Value $Value

        # Assert
        $actual = if ($null -eq $result) { 'null' } else { $result.ToString('yyyy-MM-ddTHH:mm:ssZ', [System.Globalization.CultureInfo]::InvariantCulture) }
        $actual | Should -BeExactly $Expected
        if ($null -ne $result) { $result.Kind | Should -Be ([System.DateTimeKind]::Utc) }
    }

    It 'denies <Label> with CHILD_RECOVERY_COMMAND_SHAPE' -ForEach @(
        @{ Label = 'a -C selector naming another worktree'; Command = 'git -C /synthetic-worktrees/other-9999 add -- scripts/powershell/A.ps1 tests/powershell/A.Tests.ps1' }
        @{ Label = 'git add without -C'; Command = 'git add -- scripts/powershell/A.ps1 tests/powershell/A.Tests.ps1' }
    ) {
        # Arrange
        $receipt = [pscustomobject]@{ paths = $script:Paths; message_file = $script:MessageFile }

        # Act
        $failure = Get-OrchestrationChildRecoveryShapeFailure -Command $Command -SessionRoot $script:SessionRoot -WorktreeRoot $script:ChildRoot -Receipt $receipt

        # Assert
        $failure.Code | Should -BeExactly 'CHILD_RECOVERY_COMMAND_SHAPE'
        $failure.Detail | Should -BeExactly 'the command is not git -C <worktree> add or commit'
    }
}
