#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit rows for the Invoke-ChildWorktreeRecovery.ps1 entry point (issue #1274).

.DESCRIPTION
    Dot-sources the entry point (its guard skips the exit line) and mocks Invoke-ChildRecoveryPlan
    and the output seam Write-ChildWorktreeRecoveryLine, so no git process runs and no file is
    written.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    . (Join-Path $script:RepoRoot '.claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1')

    function Set-EntryPointOutcome {
        # Mock the plan with one outcome and capture the printed lines.
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
        param([int] $ExitCode, [string[]] $Output = @(), [string[]] $ErrorLine = @())
        $result = [pscustomobject]@{ ExitCode = $ExitCode; Code = $null; Detail = $null; Output = $Output; Error = $ErrorLine }
        Mock Invoke-ChildRecoveryPlan { $result }.GetNewClosure()
        $script:Printed = [System.Collections.Generic.List[string]]::new()
        # A closure-bound mock body cannot read its own parameters, so the body writes to script scope.
        Mock Write-ChildWorktreeRecoveryLine { $script:Printed.Add("${Stream}:$Text") }
    }
}

Describe 'Invoke-ChildWorktreeRecoveryEntryPoint (issue #1274)' {

    It 'maps <Outcome> to exit <Code>' -ForEach @(
        @{ Outcome = 'a planned recovery'; Code = 0; Output = @('git -C /synthetic-worktrees/child-4242 add -- a.ps1'); ErrorLine = @() }
        @{ Outcome = 'a record failure'; Code = 2; Output = @(); ErrorLine = @('CHILD_RECOVERY_RECORD_NOT_FOUND: no features record for issue 4242') }
        @{ Outcome = 'a privacy finding'; Code = 3; Output = @(); ErrorLine = @('CHILD_RECOVERY_PRIVACY_FINDING: a.ps1 HT3') }
        @{ Outcome = 'nothing to commit'; Code = 4; Output = @(); ErrorLine = @('CHILD_RECOVERY_NOTHING_TO_COMMIT: clean') }
    ) {
        # Arrange
        Set-EntryPointOutcome -ExitCode $Code -Output $Output -ErrorLine $ErrorLine

        # Act
        $exit = Invoke-ChildWorktreeRecoveryEntryPoint -IssueNumber 4242 -SessionRoot '/synthetic-worktrees/epic-coordinator'

        # Assert
        $exit | Should -Be $Code
        @($script:Printed) | Should -Be @(@($Output | ForEach-Object { "Out:$_" }) + @($ErrorLine | ForEach-Object { "Error:$_" }))
    }

    It 'maps an unexpected error to exit 1' {
        # Arrange
        Set-EntryPointOutcome -ExitCode 0
        Mock Invoke-ChildRecoveryPlan { throw 'boom' }

        # Act
        $exit = Invoke-ChildWorktreeRecoveryEntryPoint -IssueNumber 4242 -SessionRoot '/synthetic-worktrees/epic-coordinator'

        # Assert
        $exit | Should -Be 1
        @($script:Printed) | Should -Be @('Error:CHILD_RECOVERY_UNEXPECTED: boom')
    }

    It 'binds the real git, file, and clock seams to Invoke-ChildRecoveryPlan' {
        # Arrange
        Set-EntryPointOutcome -ExitCode 0

        # Act
        $null = Invoke-ChildWorktreeRecoveryEntryPoint -IssueNumber 4242 -SessionRoot '/synthetic-worktrees/epic-coordinator'

        # Assert
        Should -Invoke Invoke-ChildRecoveryPlan -Times 1 -Exactly -ParameterFilter {
            $IssueNumber -eq 4242 -and $SessionRoot -ceq '/synthetic-worktrees/epic-coordinator' -and
            $GitInvoker -is [scriptblock] -and $ReadText -is [scriptblock] -and $WriteText -is [scriptblock] -and $Clock -is [scriptblock]
        }
    }

    It 'binds a clock seam that returns UTC time' {
        # Act
        $seam = Get-ChildWorktreeRecoverySeam
        $now = & $seam.Clock

        # Assert
        $now.Kind | Should -Be ([System.DateTimeKind]::Utc)
    }

    It 'binds a file reader that returns null for an absent path' {
        # Act
        $seam = Get-ChildWorktreeRecoverySeam
        $text = & $seam.ReadText '/synthetic-worktrees/absent/artifacts/orchestration/epic-orchestrator-state.json'

        # Assert
        $text | Should -BeNullOrEmpty
    }

    It 'writes an <Stream> line to the matching console stream' -ForEach @(
        @{ Stream = 'Out' }
        @{ Stream = 'Error' }
    ) {
        # Arrange: capture both console writers in memory and restore them afterwards.
        $originalOut = [Console]::Out
        $originalError = [Console]::Error
        $capturedOut = [System.IO.StringWriter]::new()
        $capturedError = [System.IO.StringWriter]::new()
        try {
            [Console]::SetOut($capturedOut)
            [Console]::SetError($capturedError)

            # Act
            Write-ChildWorktreeRecoveryLine -Stream $Stream -Text 'CHILD_RECOVERY_SAMPLE_LINE'
        } finally {
            [Console]::SetOut($originalOut)
            [Console]::SetError($originalError)
        }

        # Assert
        $expected = if ($Stream -eq 'Out') { $capturedOut } else { $capturedError }
        $other = if ($Stream -eq 'Out') { $capturedError } else { $capturedOut }
        $expected.ToString().TrimEnd() | Should -BeExactly 'CHILD_RECOVERY_SAMPLE_LINE' -Because "the $Stream stream receives the line"
        $other.ToString() | Should -BeNullOrEmpty -Because 'the other stream receives nothing'
    }
}
