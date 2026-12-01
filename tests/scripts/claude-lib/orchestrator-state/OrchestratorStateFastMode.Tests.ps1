#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Epic fast mode in the PowerShell completion validator (issue #1246).

.DESCRIPTION
    The committed corpus tests/fixtures/orchestrator_state_fast_mode pins the pr_gate waiver, the
    pr-author receipt waiver, and the fast-mode child_ci error to the Python and TypeScript ports:
    each file records a checkpoint and the ordered errors every runtime must emit through
    Get-OrchestratorStateFastModeCompletionError. The fixtures are read in place; no file is written
    and no process is started.
#>

BeforeDiscovery {
    $corpusDirectory = (Resolve-Path "$PSScriptRoot/../../../../tests/fixtures/orchestrator_state_fast_mode").Path
    $script:CorpusCase = @(Get-ChildItem -Path $corpusDirectory -Filter '*.json' -File | Sort-Object -Property Name | ForEach-Object { @{ FixtureName = $_.BaseName; FixturePath = $_.FullName } })
    $script:CorpusCount = @(@{ DiscoveredCount = $script:CorpusCase.Count; CommittedCount = 10 })
}

BeforeAll {
    $script:LibDir = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/orchestrator-state").Path
}

Describe 'epic fast-mode completion corpus (issue #1246)' {
    BeforeAll {
        Import-Module (Join-Path $script:LibDir 'OrchestratorStateCompletion.psm1') -Force
    }

    It 'OFM-CORPUS-COUNT discovers exactly <CommittedCount> fixture files' -ForEach $script:CorpusCount {
        $DiscoveredCount | Should -Be $CommittedCount
    }

    It 'OFM-CORPUS-<FixtureName>' -ForEach $script:CorpusCase {
        # Arrange
        $fixture = Get-Content -Path $FixturePath -Raw | ConvertFrom-Json
        $expected = @($fixture.expected_errors) -join "`n"

        # Act
        $actual = @(Get-OrchestratorStateFastModeCompletionError -State $fixture.checkpoint) -join "`n"

        # Assert
        $fixture.name | Should -BeExactly $FixtureName
        $actual | Should -BeExactly $expected
    }
}

Describe 'fast-mode predicates (issue #1246)' {
    BeforeAll {
        Import-Module (Join-Path $script:LibDir 'OrchestratorStateFastMode.psm1') -Force
    }

    It 'OFM-PREDICATE-<Case> reports <Expected>' -ForEach @(
        @{ Case = 'FAST'; Json = '{"epic_mode": true, "fast_mode": true, "child_ci": "integration_only"}'; Expected = $true }
        @{ Case = 'STRING-FAST'; Json = '{"epic_mode": true, "fast_mode": "true", "child_ci": "integration_only"}'; Expected = $false }
        @{ Case = 'KEY-CASE-VARIANT'; Json = '{"epic_mode": true, "Fast_Mode": true, "child_ci": "integration_only"}'; Expected = $false }
        @{ Case = 'CHILD-CI-CASE-VARIANT'; Json = '{"epic_mode": true, "fast_mode": true, "child_ci": "Integration_Only"}'; Expected = $false }
        @{ Case = 'EPIC-MODE-FALSE'; Json = '{"epic_mode": false, "fast_mode": true, "child_ci": "integration_only"}'; Expected = $false }
    ) {
        # Arrange
        $state = $Json | ConvertFrom-Json

        # Act
        $actual = Test-OrchestratorStateChildFastMode -State $state

        # Assert
        $actual | Should -Be $Expected
    }

    It 'OFM-CHILD-CI-ERROR-<Case> returns <Count> error' -ForEach @(
        @{ Case = 'PER-CHILD'; Json = '{"epic_mode": true, "fast_mode": true, "child_ci": "per_child"}'; Count = 1 }
        @{ Case = 'OPTED-OUT'; Json = '{"epic_mode": true, "fast_mode": true, "child_ci": "integration_only"}'; Count = 0 }
        @{ Case = 'NOT-FAST'; Json = '{"epic_mode": true, "child_ci": "per_child"}'; Count = 0 }
    ) {
        # Arrange
        $state = $Json | ConvertFrom-Json

        # Act
        $errors = @(Get-OrchestratorStateFastModeChildCiError -State $state)

        # Assert
        $errors.Count | Should -Be $Count
        if ($Count -eq 1) { $errors[0] | Should -BeExactly 'Checkpoint completion validation failed: fast_mode requires child_ci integration_only.' }
    }
}
