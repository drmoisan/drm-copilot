#Requires -Version 7.0
<#
.SYNOPSIS
    Tests of the harness self-test fixture module (issue #1247).
#>

BeforeAll {
    Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '../../scripts/HarnessFixture.psm1') -Force
}

AfterAll {
    Remove-Module -Name HarnessFixture -ErrorAction SilentlyContinue
}

Describe 'HarnessFixture greeting module' {
    It 'HFX-GREETING-NAMES-PERSON returns the greeting for the name' {
        # Arrange
        $name = 'Ada'

        # Act
        $greeting = Get-HarnessFixtureGreeting -Name $name

        # Assert
        $greeting | Should -BeExactly 'Hello, Ada.'
    }

    It 'HFX-GREETING-REJECTS-EMPTY rejects an empty name' {
        { Get-HarnessFixtureGreeting -Name '' } | Should -Throw
    }
}
