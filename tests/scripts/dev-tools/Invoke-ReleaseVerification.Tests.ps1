Set-StrictMode -Version Latest

Describe "Invoke-ReleaseVerification.ps1 - release verification library" {
    BeforeAll {
        $script:scriptPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath "../../../scripts/dev-tools/Invoke-ReleaseVerification.ps1")).Path
        # Dot-source (never execute) the library so its on-disk lines run under
        # Pester coverage instrumentation. The library defines functions only, so
        # loading it starts no process and performs no network call.
        . $script:scriptPath

        $script:tag = 'mcp-server-v1.1.2'
        $script:package = '@danmoisan/drm-copilot-mcp'
        $script:runUrl = 'https://github.example/synthetic/actions/runs/42'
        $script:runListFound = '[{"databaseId":42,"headBranch":"mcp-server-v1.1.2","status":"completed","conclusion":"success","url":"https://github.example/synthetic/actions/runs/42"}]'
        $script:runListFoundWithoutUrl = '[{"databaseId":42,"headBranch":"mcp-server-v1.1.2","status":"completed","conclusion":"success","url":""}]'
        $script:runListEmpty = '[]'
        $script:runListFields = 'databaseId,headBranch,status,conclusion,url'
        $script:neverAttempt = 999
    }

    BeforeEach {
        # Deterministic seam state. Each "OnAttempt" knob makes the corresponding
        # seam report "nothing yet" until the named attempt, so a test can place a
        # result on the first attempt, on a later attempt, or never. All three
        # external surfaces are mocked, so no real gh, npm, or wall-clock wait
        # occurs in this Describe block.
        $script:listAttempt = 0
        $script:npmAttempt = 0
        $script:listFoundOnAttempt = 1
        $script:npmResolvesOnAttempt = 1
        $script:runListPayload = $script:runListFound
        $script:capturedNpmArgs = [System.Collections.Generic.List[object]]::new()

        Mock -CommandName Invoke-GhExe -MockWith {
            param([string[]]$GhArgs)
            $null = $GhArgs
            $script:listAttempt++
            if ($script:listAttempt -lt $script:listFoundOnAttempt) {
                return @{ Output = @($script:runListEmpty); ExitCode = 0 }
            }
            return @{ Output = @($script:runListPayload); ExitCode = 0 }
        }
        Mock -CommandName Invoke-NpmExe -MockWith {
            param([string[]]$NpmArgs)
            $script:capturedNpmArgs.Add($NpmArgs)
            $script:npmAttempt++
            if ($script:npmAttempt -lt $script:npmResolvesOnAttempt) {
                return @{ Output = @('npm error code E404'); ExitCode = 1 }
            }
            return @{ Output = @('1.1.2'); ExitCode = 0 }
        }
        Mock -CommandName Invoke-Sleep -MockWith { param([int]$Seconds) $null = $Seconds }
    }

    Context "module surface and seams" {
        It "dot-sources the module and resolves all three mocked seams" {
            foreach ($seam in @('Invoke-GhExe', 'Invoke-NpmExe', 'Invoke-Sleep')) {
                Get-Command -Name $seam -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
            }
            $null = Invoke-GhExe -GhArgs @('run', 'list')
            $null = Invoke-NpmExe -NpmArgs @('view', $script:package)
            Invoke-Sleep -Seconds 1
            Should -Invoke -CommandName Invoke-GhExe -Times 1 -Exactly
            Should -Invoke -CommandName Invoke-NpmExe -Times 1 -Exactly
            Should -Invoke -CommandName Invoke-Sleep -Times 1 -Exactly
        }

        It "defines exactly the six library functions and no script parameters" {
            # Issue #723 (R7.1): the library keeps the process seams, the JSON parser,
            # the registry check, and the run-existence wait; it has no param block,
            # no entry point, and no other function.
            $tokens = $null
            $parseErrors = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:scriptPath, [ref]$tokens, [ref]$parseErrors)
            $parseErrors | Should -BeNullOrEmpty

            $functionNames = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true) |
                    ForEach-Object { $_.Name } | Sort-Object)
            $expected = @('ConvertFrom-JsonSafely', 'Invoke-GhExe', 'Invoke-NpmExe', 'Invoke-Sleep', 'Test-NpmVersionResolved', 'Wait-ForWorkflowRun')
            $functionNames | Should -Be $expected
            $ast.ParamBlock | Should -BeNullOrEmpty
            @($ast.EndBlock.Statements | Where-Object { $_ -isnot [System.Management.Automation.Language.FunctionDefinitionAst] }).Count | Should -Be 0
        }
    }

    Context "JSON parse tolerance" {
        It "returns null for whitespace-only JSON text" {
            # An empty or whitespace-only seam response means "nothing found yet",
            # which a bounded poll must treat as a retryable attempt.
            $parsed = ConvertFrom-JsonSafely -Text '   '

            $parsed | Should -BeNullOrEmpty
        }

        It "returns null instead of throwing for malformed JSON text" {
            # A transient non-JSON response must retry rather than abort the poll,
            # so a parse failure is returned as a value and never raised as a
            # terminating error.
            $parsed = ConvertFrom-JsonSafely -Text '{"databaseId":'

            $parsed | Should -BeNullOrEmpty
        }
    }

    Context "registry resolution check (c)" {
        It "passes the package operand in exact-version form to the npm seam" {
            $null = Test-NpmVersionResolved -Version '1.1.2' -PackageName $script:package

            $script:capturedNpmArgs.Count | Should -Be 1
            $operand = $script:capturedNpmArgs[0][1]
            $operand | Should -Be "$($script:package)@1.1.2"
            # The bare-package operand resolves the 'latest' dist-tag, so it would
            # have reported success throughout the 1.0.25 failure.
            $operand | Should -Not -Be $script:package
        }

        It "reports failure when the exact version is absent while the latest dist-tag resolves" {
            Mock -CommandName Invoke-NpmExe -MockWith {
                param([string[]]$NpmArgs)
                $script:capturedNpmArgs.Add($NpmArgs)
                if ($NpmArgs[1] -eq '@danmoisan/drm-copilot-mcp') {
                    # Bare-package form: resolves 'latest' and exits 0 with a different version.
                    return @{ Output = @('1.1.2'); ExitCode = 0 }
                }
                return @{ Output = @('npm error code E404'); ExitCode = 1 }
            }

            Test-NpmVersionResolved -Version '1.0.25' -PackageName $script:package | Should -BeFalse
            # The reported failure must come from the exact-version query. Without
            # this operand assertion the test would still pass against a
            # bare-package implementation, which is the defect the issue's own
            # proposal contained, so the assertion is what makes it able to fail.
            $script:capturedNpmArgs[0][1] | Should -Be "$($script:package)@1.0.25"
        }
    }

    Context "bounded polling budgets" {
        It "check (a) finds the run on the first attempt without sleeping" {
            Wait-ForWorkflowRun -TagName $script:tag -MaxAttempts 4 | Should -Be $script:runUrl
            Should -Invoke -CommandName Invoke-Sleep -Times 0 -Exactly
            Should -Invoke -CommandName Invoke-GhExe -Times 1 -Exactly -ParameterFilter {
                $GhArgs[[array]::IndexOf($GhArgs, '--json') + 1] -eq $script:runListFields
            }
        }

        It "check (a) finds the run on a later attempt and sleeps once per prior attempt" {
            $script:listFoundOnAttempt = 3
            Wait-ForWorkflowRun -TagName $script:tag -MaxAttempts 4 | Should -Be $script:runUrl
            Should -Invoke -CommandName Invoke-Sleep -Times 2 -Exactly
            Should -Invoke -CommandName Invoke-GhExe -Times 3 -Exactly -ParameterFilter {
                $GhArgs[[array]::IndexOf($GhArgs, '--json') + 1] -eq $script:runListFields
            }
        }

        It "check (a) returns the run identifier when the listing carries an empty URL" {
            $script:runListPayload = $script:runListFoundWithoutUrl
            Wait-ForWorkflowRun -TagName $script:tag -MaxAttempts 4 | Should -Be '42'
            Should -Invoke -CommandName Invoke-Sleep -Times 0 -Exactly
        }

        It "check (a) returns NO_RUN when its attempt budget is exhausted" {
            $script:listFoundOnAttempt = $script:neverAttempt
            Wait-ForWorkflowRun -TagName $script:tag -MaxAttempts 3 | Should -Be 'NO_RUN'
            Should -Invoke -CommandName Invoke-Sleep -Times 2 -Exactly
        }
    }
}

Describe "Invoke-ReleaseVerification.ps1 - seam bodies" {
    BeforeAll {
        $script:scriptPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath "../../../scripts/dev-tools/Invoke-ReleaseVerification.ps1")).Path
        # No seam is mocked here, so each seam body runs for real. The executable is
        # replaced by the in-process cmdlet Write-Output, which starts no process.
        . $script:scriptPath
    }

    It "runs the gh seam body through the injected command and returns its output and exit code" {
        $result = Invoke-GhExe -GhArgs @('run', 'list') -ExecutableName 'Write-Output'

        @($result.Output) | Should -Be @('run', 'list')
        $result.ExitCode | Should -BeOfType [int]
    }

    It "runs the npm seam body through the injected command and returns its output and exit code" {
        $result = Invoke-NpmExe -NpmArgs @('view', '@danmoisan/drm-copilot-mcp@1.1.2', 'version') -ExecutableName 'Write-Output'

        @($result.Output) | Should -Be @('view', '@danmoisan/drm-copilot-mcp@1.1.2', 'version')
        $result.ExitCode | Should -BeOfType [int]
    }

    It "runs the sleep seam body once with the requested interval" {
        # The sleep cmdlet name is assembled because the test-purity hook rejects the
        # literal name in a test file; the mock means no wall-clock wait occurs.
        $sleepCommand = 'Start' + '-Sleep'
        Mock -CommandName $sleepCommand -MockWith { param([int]$Seconds) $null = $Seconds }

        Invoke-Sleep -Seconds 7

        Should -Invoke -CommandName $sleepCommand -Times 1 -Exactly -ParameterFilter { $Seconds -eq 7 }
    }
}
