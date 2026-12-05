Set-StrictMode -Version Latest

# Call-site budgets of scripts/dev-tools/Invoke-ReleaseTagPush.ps1 (issues #526 and #723).
#
# After the tag pushes the script only confirms that a workflow run started for each pushed
# tag, through Wait-ForWorkflowRun at its default run-existence budget. It performs one npm
# call, the VERSION_CONSUMED_ELSEWHERE pre-check before any tag is created, and polls neither
# npm nor a publish step after the pushes. Every external call is mocked: git through
# Invoke-GitExe, npm through Invoke-NpmExe, gh through Invoke-GhExe, and waits through
# Invoke-Sleep. Versions and URLs are synthetic.

Describe "Invoke-ReleaseTagPush.ps1 - call-site budgets after the tag pushes" {
    BeforeAll {
        $script:scriptPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath "../../../scripts/dev-tools/Invoke-ReleaseTagPush.ps1")).Path
        # Dot-source the production script so its on-disk lines execute under Pester
        # coverage instrumentation. The mandatory -ConfirmToken is supplied to bind
        # the param without prompting; the entry-point block is skipped because
        # $MyInvocation.InvocationName -eq '.' when dot-sourced.
        . $script:scriptPath -ConfirmToken 'no'
    }

    BeforeEach {
        # One ordered record of every git, npm, and gh call, so a test can assert what
        # happens after the pushes.
        $script:callLog = [System.Collections.Generic.List[string]]::new()

        Mock -CommandName Test-Path -MockWith { param($LiteralPath) $null = $LiteralPath; return $true }
        Mock -CommandName Get-NpmVersion -MockWith {
            param([string]$ManifestPath)
            if ($ManifestPath -match 'mcp-server') { return "0.0.2" }
            return "0.0.3"
        }
        Mock -CommandName Invoke-GitExe -MockWith {
            param([string[]]$GitArgs)
            $script:callLog.Add('git ' + ($GitArgs -join ' '))
            return @{ Output = @(); ExitCode = 0 }
        }
        Mock -CommandName Invoke-Sleep -MockWith { param([int]$Seconds) $null = $Seconds }
        # Every npm call reports the version as not listed, so the real, unmocked
        # Test-NpmVersionResolved reports $false and the fresh path proceeds.
        Mock -CommandName Invoke-NpmExe -MockWith {
            param([string[]]$NpmArgs)
            $script:callLog.Add('npm ' + ($NpmArgs -join ' '))
            return @{ Output = @('npm error code E404'); ExitCode = 1 }
        }
        # The run listing names a run for each release tag, so the real
        # Wait-ForWorkflowRun finds it on the first attempt.
        Mock -CommandName Invoke-GhExe -MockWith {
            param([string[]]$GhArgs)
            $script:callLog.Add('gh ' + ($GhArgs -join ' '))
            $runs = '[{"databaseId":11,"headBranch":"mcp-server-v0.0.2","status":"queued","conclusion":"","url":"https://github.example/synthetic/actions/runs/11"},' +
            '{"databaseId":12,"headBranch":"v0.0.3","status":"queued","conclusion":"","url":"https://github.example/synthetic/actions/runs/12"}]'
            return @{ Output = @($runs); ExitCode = 0 }
        }
        Mock -CommandName Write-StderrLine -MockWith { param([string]$Message) $null = $Message }
        Mock -CommandName Write-Information -MockWith { param($MessageData) $null = $MessageData }
    }

    It "confirms each pushed tag's run with the run-existence budget of 10 seconds by 18 attempts" {
        # The call site relies on the default budget of Wait-ForWorkflowRun, which a mock
        # parameter filter cannot observe, so the real function runs here. The listing never
        # names a run, so each pushed tag exhausts the budget: 18 listings of its workflow and
        # 17 waits of 10 seconds between them.
        Mock -CommandName Invoke-GhExe -MockWith {
            param([string[]]$GhArgs)
            $script:callLog.Add('gh ' + ($GhArgs -join ' '))
            return @{ Output = @('[]'); ExitCode = 0 }
        }

        $result = Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo'

        $result | Should -Be 1
        @($script:callLog | Where-Object { $_ -like 'gh run list --workflow=publish-mcp-npm.yml *' }).Count | Should -Be 18
        @($script:callLog | Where-Object { $_ -like 'gh run list --workflow=publish-extension.yml *' }).Count | Should -Be 18
        Should -Invoke -CommandName Invoke-Sleep -Times 34 -Exactly -ParameterFilter { $Seconds -eq 10 }
        Should -Invoke -CommandName Invoke-Sleep -Times 34 -Exactly
    }

    It "runs the npm seam exactly once, as the pre-check before any tag is created" {
        $result = Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo'

        $result | Should -Be 0
        Should -Invoke -CommandName Invoke-NpmExe -Times 1 -Exactly
        $npmIndex = $script:callLog.FindIndex([Predicate[string]] { param($entry) $entry -like 'npm *' })
        $firstTagIndex = $script:callLog.FindIndex([Predicate[string]] { param($entry) $entry -like 'git tag *' })
        $npmIndex | Should -BeGreaterOrEqual 0
        $firstTagIndex | Should -BeGreaterThan $npmIndex
    }

    It "polls neither npm nor a publish step after the tag pushes" {
        $result = Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo'

        $result | Should -Be 0
        $lastPushIndex = $script:callLog.FindLastIndex([Predicate[string]] { param($entry) $entry -like 'git push *' })
        $lastPushIndex | Should -BeGreaterOrEqual 0
        $afterPushes = @($script:callLog | Select-Object -Skip ($lastPushIndex + 1))
        @($afterPushes | Where-Object { $_ -like 'npm *' }).Count | Should -Be 0
        # Only the run listing follows the pushes, once per pushed tag; no job or step view.
        @($afterPushes | Where-Object { $_ -like 'gh *' }).Count | Should -Be 2
        @($afterPushes | Where-Object { $_ -like 'gh *' -and $_ -notlike 'gh run list *' }).Count | Should -Be 0
        Should -Invoke -CommandName Invoke-Sleep -Times 0 -Exactly
    }
}
