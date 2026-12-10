#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Records-only leg of the Codex preimplementation gate (issue #1296).

.DESCRIPTION
    Gate-level rows drive Invoke-OrchestrationPreimplementationGateDecision of
    .codex/hooks/enforce-orchestration-preimplementation-gate.ps1 with the mapped tool_input JSON
    the Codex decision consumes, for a checkpoint-free worktree whose changes are records (spec
    AC-1, AC-2, AC-19).

    Isolation: the issue #737 baseline isolation form. Read-OrchestrationGateCheckpoint is mocked to
    the synthetic worktree /synthetic-worktrees/records-item with empty checkpoint text, the
    bookkeeping configuration and the staged-index reader are mocked, and every git fact comes from
    a mock of Invoke-DocsOnlyGitExe filtered on its git arguments. No row reads a real worktree
    listing, checkpoint, configuration file, or git index, and no row creates a file.
#>

Describe 'Codex enforce-orchestration-preimplementation-gate records-only leg (issue #1296)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        $script:UnderTest = Join-Path $script:RepoRoot '.codex/hooks/enforce-orchestration-preimplementation-gate.ps1'
        . $script:UnderTest
        . (Join-Path $PSScriptRoot '../claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
        Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent', 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent', 'Get-WorktreeResolutionGitFileText' -Surface 'Codex'
        Mock Get-EpicScopeCheckpointText { $null }

        $script:Nul = [string][char]0
        $script:Folder = '.dev/active/1296-records-only-changes-blocked-by-gates'
        $script:Listing = "worktree /synthetic-worktrees/records-item`nHEAD 1111111111111111111111111111111111111111`nbranch refs/heads/records/2026-12-10-intake`n"

        function Set-CodexRecordsLegGitFact {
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

        function Get-CodexRecordsLegGateDecision {
            <#
            .SYNOPSIS
                Run the Codex gate decision for one mapped Bash command at the synthetic root.
            #>
            param([Parameter(Mandatory)][string] $Command)

            $toolInputRaw = @{ command = $Command } | ConvertTo-Json -Compress -Depth 5
            return Invoke-OrchestrationPreimplementationGateDecision -ToolInputRaw $toolInputRaw
        }
    }

    BeforeEach {
        Mock Read-OrchestrationGateCheckpoint { [pscustomobject]@{ Resolved = $true; Raw = ''; Path = '/synthetic-worktrees/records-item/artifacts/orchestration/orchestrator-state.json'; DenyReason = $null } }
        Mock Get-OrchestrationGateBookkeepingConfigText { $null }
        Mock Get-OrchestrationGateStagedIndex { [pscustomobject]@{ ExitCode = 0; Output = '' } }
        Mock Get-OrchestrationGateReleaseAllowanceConfigText { $null }
        Set-CodexRecordsLegGitFact
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Codex' -Seam 'Get-EpicScopeCheckpointText' }

    Context 'fail-before rows (spec AC-19)' {
        It 'admits a directory operand add of .dev/active/`<F>' {
            # Arrange: the intake batch stages the new promoted folder and the intake root together;
            # the folder is absent from origin/main, so its files are R2 additions.
            Set-CodexRecordsLegGitFact -Expansion ("? $($script:Folder)/issue.md$($script:Nul)? .dev/potential/promoted/2026-12-09-intake-b.md$($script:Nul)")

            # Act
            $decision = Get-CodexRecordsLegGateDecision -Command "git -C /synthetic-worktrees/records-item add -- $($script:Folder) .dev/potential"

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }

        It 'admits a pathless commit -F over a records-only staged index' {
            # Arrange: the staged index holds one intake record and one new promoted-folder file.
            $names = ".dev/potential/2026-12-10-intake-a.md$($script:Nul)$($script:Folder)/issue.md$($script:Nul)"
            Mock Get-OrchestrationGateStagedIndex -MockWith ({ [pscustomobject]@{ ExitCode = 0; Output = $names } }.GetNewClosure())
            Set-CodexRecordsLegGitFact -StagedNameStatus ("A$($script:Nul).dev/potential/2026-12-10-intake-a.md$($script:Nul)A$($script:Nul)$($script:Folder)/issue.md$($script:Nul)")

            # Act
            $decision = Get-CodexRecordsLegGateDecision -Command 'git -C /synthetic-worktrees/records-item commit -F commit-message.txt'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }
    }
}
