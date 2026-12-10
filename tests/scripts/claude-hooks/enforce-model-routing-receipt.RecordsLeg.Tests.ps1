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
    $script:Listing = "worktree /synthetic-worktrees/records-item`nHEAD 1111111111111111111111111111111111111111`nbranch refs/heads/records/2026-12-10-intake`n"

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
}
