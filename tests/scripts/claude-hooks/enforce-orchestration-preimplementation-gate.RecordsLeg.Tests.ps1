#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Records-only leg of the Claude preimplementation gate (issue #1296).

.DESCRIPTION
    Gate-level rows drive Invoke-OrchestrationPreimplementationGateDecision of
    .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 for a checkpoint-free worktree
    whose changes are records (spec AC-1, AC-2, AC-4, AC-19).

    Isolation: the issue #737 baseline isolation form. Read-OrchestrationGateCheckpoint is mocked to
    the synthetic worktree /synthetic-worktrees/records-item with empty checkpoint text, the
    bookkeeping configuration and the staged-index reader are mocked, and every git fact comes from
    a mock of Invoke-DocsOnlyGitExe filtered on its git arguments. No row reads a real worktree
    listing, checkpoint, configuration file, or git index, and no row creates a file.
#>

Describe 'enforce-orchestration-preimplementation-gate.ps1 records-only leg (issue #1296)' {
    BeforeAll {
        $script:UnderTest = (Resolve-Path "$PSScriptRoot/../../../.claude/hooks/enforce-orchestration-preimplementation-gate.ps1").Path
        . $script:UnderTest
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        if (Get-Command Get-WorktreeResolutionGitFileText -ErrorAction SilentlyContinue) { Mock Get-WorktreeResolutionGitFileText { $null } }
        Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-EpicScopeCheckpointText' -Surface 'Claude'
        Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent', 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent' -Surface 'Codex'
        Import-Module (Resolve-Path "$PSScriptRoot/../../../.claude/lib/worktree-resolution/EpicScopeResolution.psm1").Path
        Mock Get-EpicScopeCheckpointText -ModuleName EpicScopeResolution { $null }
        Mock Resolve-OrchestrationGateTarget { [pscustomobject]@{ Status = 'OtherWorktree'; WorktreeRoot = '/synthetic-worktrees/records-item'; ReasonCode = $null; Detail = 'synthetic records worktree (issue #1296)' } }
        Import-Module (Resolve-Path "$PSScriptRoot/../../../.claude/lib/worktree-resolution/WorktreeRunResolution.psm1").Path
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }
        Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeRunResolution { , [string[]] @() }

        $script:Root = '/synthetic-worktrees/records-item'
        $script:Nul = [string][char]0
        $script:GenericDenyText = 'PREIMPLEMENTATION_GATE_BLOCKED: Implementation operations require artifacts/orchestration/orchestrator-state.json to contain issue number, feature folder, route metadata, lifecycle readiness, and checkpoint state before implementation begins.'
        $script:Listing = "worktree /synthetic-worktrees/records-item`nHEAD 1111111111111111111111111111111111111111`nbranch refs/heads/records/2026-12-10-intake`n"

        function Set-RecordsLegGitFact {
            <#
            .SYNOPSIS
                Mock the git facts of the synthetic records worktree by their git arguments.
            #>
            [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
            param(
                [string] $Expansion = '',
                [string] $StagedNameStatus = '',
                [string] $BranchDiff = '',
                [string] $MainFolder = ''
            )

            $expansionResult = [pscustomobject]@{ ExitCode = 0; Output = $Expansion }
            $stagedResult = [pscustomobject]@{ ExitCode = 0; Output = $StagedNameStatus }
            $branchResult = [pscustomobject]@{ ExitCode = 0; Output = $BranchDiff }
            $treeResult = [pscustomobject]@{ ExitCode = 0; Output = $MainFolder }
            $listingResult = [pscustomobject]@{ ExitCode = 0; Output = $script:Listing }
            Mock Invoke-DocsOnlyGitExe { [pscustomobject]@{ ExitCode = 128; Output = '' } }
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'ls-files' } -MockWith ({ $expansionResult }.GetNewClosure())
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'diff' -and $GitArgs -ccontains '--cached' } -MockWith ({ $stagedResult }.GetNewClosure())
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'diff' -and $GitArgs -cnotcontains '--cached' } -MockWith ({ $branchResult }.GetNewClosure())
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'ls-tree' } -MockWith ({ $treeResult }.GetNewClosure())
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'worktree' } -MockWith ({ $listingResult }.GetNewClosure())
        }

        function Get-RecordsLegGateDecision {
            <#
            .SYNOPSIS
                Run the gate decision for one Bash command or one Write path at the synthetic root.
            #>
            param([string] $Command, [string] $FilePath)

            $toolInput = if ($FilePath) { @{ file_path = $FilePath; content = '{}' } } else { @{ command = $Command } }
            $toolName = if ($FilePath) { 'Write' } else { 'Bash' }
            $toolInputRaw = @{ tool_name = $toolName; tool_input = $toolInput } | ConvertTo-Json -Compress -Depth 5
            return Invoke-OrchestrationPreimplementationGateDecision -ToolInputRaw $toolInputRaw
        }
    }

    BeforeEach {
        Mock Read-OrchestrationGateCheckpoint { [pscustomobject]@{ Resolved = $true; Raw = ''; Path = '/synthetic-worktrees/records-item/artifacts/orchestration/orchestrator-state.json'; DenyReason = $null } }
        Mock Get-OrchestrationGateBookkeepingConfigText { $null }
        Mock Get-OrchestrationGateStagedIndex { [pscustomobject]@{ ExitCode = 0; Output = '' } }
        Mock Get-OrchestrationGateReleaseAllowanceConfigText { $null }
        Set-RecordsLegGitFact
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'fail-before rows (spec AC-19)' {
        It 'admits a directory operand add of .dev/potential' {
            # Arrange: the expansion of the directory operand is two new intake records.
            Set-RecordsLegGitFact -Expansion ("? .dev/potential/2026-12-10-intake-a.md$($script:Nul)? .dev/potential/promoted/2026-12-09-intake-b.md$($script:Nul)")

            # Act
            $decision = Get-RecordsLegGateDecision -Command 'git -C /synthetic-worktrees/records-item add -- .dev/potential'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }

        It 'admits a pathless commit -F over a records-only staged index' {
            # Arrange: the staged index holds one intake record and one new promoted-folder file.
            $folderFile = '.dev/active/1296-records-only-changes-blocked-by-gates/issue.md'
            $names = ".dev/potential/2026-12-10-intake-a.md$($script:Nul)$folderFile$($script:Nul)"
            Mock Get-OrchestrationGateStagedIndex -MockWith ({ [pscustomobject]@{ ExitCode = 0; Output = $names } }.GetNewClosure())
            Set-RecordsLegGitFact -StagedNameStatus ("A$($script:Nul).dev/potential/2026-12-10-intake-a.md$($script:Nul)A$($script:Nul)$folderFile$($script:Nul)")

            # Act
            $decision = Get-RecordsLegGateDecision -Command 'git -C /synthetic-worktrees/records-item commit -F commit-message.txt'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }

        It 'admits the receipt Write beneath a checkpoint-free root with a records-only diff' {
            # Arrange: the branch diff against origin/main is intake records only.
            Set-RecordsLegGitFact -BranchDiff ("A$($script:Nul).dev/potential/2026-12-10-intake-a.md$($script:Nul)D$($script:Nul).dev/potential/2026-12-09-intake-b.md$($script:Nul)")

            # Act
            $decision = Get-RecordsLegGateDecision -FilePath '/synthetic-worktrees/records-item/artifacts/pr_body_1295.receipt.json'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }
    }
}
