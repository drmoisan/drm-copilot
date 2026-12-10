#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Records-only delegation leg of the model-routing receipt gate (issue #1296).

.DESCRIPTION
    Decision rows drive Invoke-ModelRoutingReceiptDecision for checkpoint-free Agent(pr-author)
    delegations at the synthetic root /synthetic-worktrees/records-item: the resolution seam
    Resolve-ModelRoutingWorktreeTarget returns the synthetic root, Get-ModelRoutingCheckpoint
    returns $null, no docs profile and no release allowance exist, and Invoke-DocsOnlyGitExe is
    mocked by its git arguments (spec AC-3, AC-19). No row creates a file, starts a process,
    reads a clock, or sets an environment variable.
#>

BeforeAll {
    $script:HookRoot = (Resolve-Path "$PSScriptRoot/../../../.claude").Path
    . (Join-Path $script:HookRoot 'hooks/enforce-model-routing-receipt.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText', 'Get-CleanupWorktreeManifestContent' -Surface 'Claude'
    Mock Find-WorktreeResolutionRoot -ModuleName EpicScopeResolution { '/synthetic-worktrees/main' }
    Mock Get-ModelRoutingCheckpoint { $null }

    $script:Root = '/synthetic-worktrees/records-item'
    $script:Nul = [string][char]0
    $script:Prompt = "Open the records pull request.`nbranch: records/2026-12-10-intake`nbase: main"
    $script:Listing = "worktree /synthetic-worktrees/records-item`nHEAD 1111111111111111111111111111111111111111`nbranch refs/heads/records/2026-12-10-intake`n`nworktree /synthetic-worktrees/other-item`nHEAD 2222222222222222222222222222222222222222`nbranch refs/heads/feature/other`n"
    $script:Folder = '.dev/active/1296-records-only-changes-blocked-by-gates'

    function Set-RecordsRoutingFixture {
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
        param(
            [string] $Branch = 'records/2026-12-10-intake',
            [int] $DiffExit = 0,
            [string] $DiffOutput = "A$([char]0).dev/potential/2026-12-10-intake-a.md$([char]0)",
            [string] $MainFolder = ''
        )
        $target = [pscustomobject]@{ Status = 'OtherWorktree'; WorktreeRoot = $script:Root; ReasonCode = $null; Detail = 'synthetic records root' }
        $branchResult = [pscustomobject]@{ ExitCode = 0; Output = $Branch }
        $diffResult = [pscustomobject]@{ ExitCode = $DiffExit; Output = $DiffOutput }
        $treeResult = [pscustomobject]@{ ExitCode = 0; Output = $MainFolder }
        $listingResult = [pscustomobject]@{ ExitCode = 0; Output = $script:Listing }
        Mock Resolve-ModelRoutingWorktreeTarget { $target }.GetNewClosure()
        Mock Get-ModelRoutingDocsEstateFileText { $null }
        Mock Get-OrchestrationGateReleaseAllowanceConfigText { $null }
        Mock Get-ModelRoutingRecordsOnlyFileText { $null }
        Mock Invoke-DocsOnlyGitExe { [pscustomobject]@{ ExitCode = 128; Output = '' } }
        Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'symbolic-ref' } -MockWith ({ $branchResult }.GetNewClosure())
        Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'diff' } -MockWith ({ $diffResult }.GetNewClosure())
        Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'ls-tree' } -MockWith ({ $treeResult }.GetNewClosure())
        Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'worktree' } -MockWith ({ $listingResult }.GetNewClosure())
    }

    function Get-RecordsRoutingDecision {
        param([string] $Prompt = $script:Prompt)
        $payload = @{ tool_name = 'Agent'; tool_input = @{ subagent_type = 'pr-author'; prompt = $Prompt } } | ConvertTo-Json -Depth 5 -Compress
        return (Invoke-ModelRoutingReceiptDecision -ToolInputRaw $payload)
    }
}

Describe 'model-routing gate records-only delegation leg (#1296)' {
    BeforeEach {
        Set-RecordsRoutingFixture
    }

    It 'baseline mock interception probe (#1296)' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'fail-before rows (spec AC-19)' {
        It 'admits a checkpoint-free pr-author delegation with a records-only diff' {
            # Act
            $decision = Get-RecordsRoutingDecision

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }
    }

    Context 'delegation leg decisions (spec AC-3, AC-6, AC-9)' {
        It 'admits an AC-6 delegation whose diff is a follow-up in a finished folder' {
            # Arrange
            Set-RecordsRoutingFixture -DiffOutput "A$([char]0)$($script:Folder)/evidence/other/note.md$([char]0)" -MainFolder "$($script:Folder)`n"

            # Act
            $decision = Get-RecordsRoutingDecision

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }

        It 'denies <Name> with <Code>' -ForEach @(
            @{ Name = 'a missing branch label'; Prompt = "Open the records pull request.`nbase: main"; Branch = 'records/2026-12-10-intake'; Diff = "A`0.dev/potential/a.md`0"; Code = 'LABEL_INVALID' }
            @{ Name = 'a repeated branch label'; Prompt = "branch: records/2026-12-10-intake`nbranch: records/2026-12-10-intake`nbase: main"; Branch = 'records/2026-12-10-intake'; Diff = "A`0.dev/potential/a.md`0"; Code = 'LABEL_INVALID' }
            @{ Name = 'a base other than main'; Prompt = "branch: records/2026-12-10-intake`nbase: development"; Branch = 'records/2026-12-10-intake'; Diff = "A`0.dev/potential/a.md`0"; Code = 'LABEL_INVALID' }
            @{ Name = 'a HEAD mismatch'; Prompt = "branch: records/2026-12-10-intake`nbase: main"; Branch = 'records/2026-12-10-other'; Diff = "A`0.dev/potential/a.md`0"; Code = 'LABEL_INVALID' }
            @{ Name = 'a mixed diff'; Prompt = "branch: records/2026-12-10-intake`nbase: main"; Branch = 'records/2026-12-10-intake'; Diff = "A`0.dev/potential/a.md`0M`0src/app.ps1`0"; Code = 'PATH_NOT_RECORD' }
            @{ Name = 'an empty diff'; Prompt = "branch: records/2026-12-10-intake`nbase: main"; Branch = 'records/2026-12-10-intake'; Diff = ''; Code = 'STAGED_INDEX_EMPTY' }
        ) {
            # Arrange
            Set-RecordsRoutingFixture -Branch $Branch -DiffOutput $Diff

            # Act
            $decision = Get-RecordsRoutingDecision -Prompt $Prompt
            $reason = [string]$decision.hookSpecificOutput.permissionDecisionReason

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            $reason | Should -BeLike "MODEL_ROUTING_RECEIPT_BLOCKED:* Records-only delegation leg not applied: RECORDS_ONLY_DELEGATION_${Code}: *"
        }

        It 'denies a follow-up in an open folder with FOLDER_OPEN' {
            # Arrange
            Set-RecordsRoutingFixture -DiffOutput "A$([char]0)$($script:Folder)/notes.md$([char]0)" -MainFolder "$($script:Folder)`n"
            $open = '{"feature-folder":"' + $script:Folder + '","next_step":"S5_atomic_execution"}'
            Mock Get-ModelRoutingRecordsOnlyFileText -MockWith ({ param([string] $Path) if ($Path -ceq '/synthetic-worktrees/other-item/artifacts/orchestration/orchestrator-state.json') { $open } }.GetNewClosure())

            # Act
            $reason = [string](Get-RecordsRoutingDecision).hookSpecificOutput.permissionDecisionReason

            # Assert
            $reason | Should -BeLike '* Records-only delegation leg not applied: RECORDS_ONLY_DELEGATION_FOLDER_OPEN: *'
        }

        It 'keeps the receipt path and text when a checkpoint is present' {
            # Arrange
            Mock Get-ModelRoutingCheckpoint { [pscustomobject]@{ issue_number = 1296; model_routing_receipts = @() } }
            Mock Get-ModelRoutingRecordsOnlyDecision { [pscustomobject]@{ Allowed = $true; DenySuffix = '' } }

            # Act
            $decision = Get-RecordsRoutingDecision
            $reason = [string]$decision.hookSpecificOutput.permissionDecisionReason

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            $reason | Should -Not -BeLike '*Records-only delegation leg*'
            Should -Invoke Get-ModelRoutingRecordsOnlyDecision -Times 0 -Exactly
        }

        It 'gives STAGED_INDEX_UNREADABLE without throwing for <Name>' -ForEach @(
            @{ Name = 'a failed diff read'; Exit = 128; Throws = $false }
            @{ Name = 'a timed-out diff read'; Exit = 124; Throws = $false }
            @{ Name = 'a throwing diff seam'; Exit = 0; Throws = $true }
        ) {
            # Arrange
            Set-RecordsRoutingFixture -DiffExit $Exit
            if ($Throws) { Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'diff' } -MockWith { throw 'diff seam failed' } }

            # Act
            $direct = Get-ModelRoutingRecordsOnlyDecision -PromptText $script:Prompt -WorktreeRoot $script:Root
            $decision = Get-RecordsRoutingDecision

            # Assert
            $direct.DenySuffix | Should -BeLike ' Records-only delegation leg not applied: RECORDS_ONLY_DELEGATION_STAGED_INDEX_UNREADABLE: *'
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            [string]$decision.hookSpecificOutput.permissionDecisionReason | Should -BeLike 'MODEL_ROUTING_RECEIPT_BLOCKED:*RECORDS_ONLY_DELEGATION_STAGED_INDEX_UNREADABLE: *'
        }

        It 'gives FOLDER_UNRESOLVED without throwing for <Name>' -ForEach @(
            @{ Name = 'a failed ls-tree read'; TreeFails = $true; ListingThrows = $false }
            @{ Name = 'a throwing listing seam'; TreeFails = $false; ListingThrows = $true }
        ) {
            # Arrange
            Set-RecordsRoutingFixture -DiffOutput "A$([char]0)$($script:Folder)/notes.md$([char]0)" -MainFolder "$($script:Folder)`n"
            if ($TreeFails) { Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'ls-tree' } -MockWith { [pscustomobject]@{ ExitCode = 128; Output = '' } } }
            if ($ListingThrows) { Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'worktree' } -MockWith { throw 'listing seam failed' } }

            # Act
            $direct = Get-ModelRoutingRecordsOnlyDecision -PromptText $script:Prompt -WorktreeRoot $script:Root
            $decision = Get-RecordsRoutingDecision

            # Assert
            $direct.DenySuffix | Should -BeLike ' Records-only delegation leg not applied: RECORDS_ONLY_DELEGATION_FOLDER_UNRESOLVED: *'
            [string]$decision.hookSpecificOutput.permissionDecisionReason | Should -BeLike 'MODEL_ROUTING_RECEIPT_BLOCKED:*RECORDS_ONLY_DELEGATION_FOLDER_UNRESOLVED: *'
        }

        It 'places the records suffix between the docs-estate and release suffixes' {
            # Arrange
            Mock Get-ModelRoutingDocsEstateDecision { [pscustomobject]@{ Allowed = $false; DenySuffix = ' <docs>' } }
            Mock Get-ModelRoutingReleaseDecision { [pscustomobject]@{ Allowed = $false; DenySuffix = ' <release>' } }
            Set-RecordsRoutingFixture -DiffOutput ''

            # Act
            $reason = [string](Get-RecordsRoutingDecision).hookSpecificOutput.permissionDecisionReason

            # Assert
            $reason | Should -BeLike '* <docs> Records-only delegation leg not applied: RECORDS_ONLY_DELEGATION_STAGED_INDEX_EMPTY: * <release>'
        }
    }

    Context 'delegation leg function rows (spec AC-9)' {
        It 'declines with <Code> for <Name>' -ForEach @(
            @{ Name = 'a blank worktree root'; Root = ''; Checkpoint = 'absent'; Head = 0; Diff = "A`0.dev/potential/a.md`0"; Code = 'FOLDER_UNRESOLVED' }
            @{ Name = 'a throwing checkpoint reader'; Root = '/synthetic-worktrees/records-item'; Checkpoint = 'throws'; Head = 0; Diff = "A`0.dev/potential/a.md`0"; Code = 'FOLDER_UNRESOLVED' }
            @{ Name = 'a checkpoint at the root'; Root = '/synthetic-worktrees/records-item'; Checkpoint = 'present'; Head = 0; Diff = "A`0.dev/potential/a.md`0"; Code = 'CHECKPOINT_PRESENT' }
            @{ Name = 'a failed HEAD read'; Root = '/synthetic-worktrees/records-item'; Checkpoint = 'absent'; Head = 128; Diff = "A`0.dev/potential/a.md`0"; Code = 'STAGED_INDEX_UNREADABLE' }
            @{ Name = 'a diff that is not NUL-terminated'; Root = '/synthetic-worktrees/records-item'; Checkpoint = 'absent'; Head = 0; Diff = 'A .dev/potential/a.md'; Code = 'STAGED_INDEX_UNREADABLE' }
        ) {
            # Arrange: every fact comes from a scriptblock seam.
            $fact = @{ Head = $Head; Diff = $Diff; Checkpoint = $Checkpoint }
            $git = {
                param([string] $Root, [string[]] $GitArgs)
                $fact.GitRoot = $Root
                if ($GitArgs[0] -ceq 'symbolic-ref') { return [pscustomobject]@{ ExitCode = $fact.Head; Output = 'records/2026-12-10-intake' } }
                return [pscustomobject]@{ ExitCode = 0; Output = $fact.Diff }
            }.GetNewClosure()
            $reader = {
                param([string] $Path)
                $fact.CheckpointPath = $Path
                if ($fact.Checkpoint -ceq 'throws') { throw 'checkpoint seam failed' }
                if ($fact.Checkpoint -ceq 'present') { return '{"issue_number":1296}' }
                return $null
            }.GetNewClosure()

            # Act
            $result = Get-ModelRoutingRecordsOnlyDecision -PromptText $script:Prompt -WorktreeRoot $Root -GitInvoker $git -CheckpointTextReader $reader

            # Assert
            $result.Allowed | Should -BeFalse
            $result.DenySuffix | Should -BeLike " Records-only delegation leg not applied: RECORDS_ONLY_DELEGATION_${Code}: *"
        }

        It 'declines with FOLDER_UNRESOLVED when the folder decision throws' {
            # Arrange
            Mock Get-RecordsOnlyFolderDecision { throw 'folder decision failed' }

            # Act
            $result = Get-ModelRoutingRecordsOnlyDecision -PromptText $script:Prompt -WorktreeRoot $script:Root

            # Assert
            $result.DenySuffix | Should -BeLike ' Records-only delegation leg not applied: RECORDS_ONLY_DELEGATION_FOLDER_UNRESOLVED: *'
        }
    }
}

Describe 'model-routing records-only file-text seam (#1296)' {
    It 'reads a committed file and returns $null for an absent one through the file-text seam' {
        # Arrange: the leg file itself is a committed file; the sibling name does not exist.
        $present = Join-Path $script:HookRoot 'hooks/enforce-model-routing-receipt-records.ps1'
        $absent = Join-Path $script:HookRoot 'hooks/no-such-records-file.json'

        # Act
        $text = Get-ModelRoutingRecordsOnlyFileText -Path $present
        $missing = Get-ModelRoutingRecordsOnlyFileText -Path $absent

        # Assert
        $text | Should -Match 'Get-ModelRoutingRecordsOnlyDecision'
        $missing | Should -BeNullOrEmpty
    }
}
