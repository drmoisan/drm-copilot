Set-StrictMode -Version Latest

# Unit tests for scripts/ci/Wait-PinnedMcpServerVersion.ps1 (issue #723).
#
# The script is dot-sourced, so its entry block is skipped. Every seam is mocked: config
# text is supplied in memory, npm output is synthetic, and no process, network call, wait,
# or temporary file is used. All versions are synthetic.

Describe "Wait-PinnedMcpServerVersion gate" {
    BeforeAll {
        $script:scriptPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/ci/Wait-PinnedMcpServerVersion.ps1')).Path
        . $script:scriptPath

        $script:packageName = '@danmoisan/drm-copilot-mcp'

        function Get-PinText {
            param([Parameter(Mandatory)] [string] $Operand)
            return "[mcp_servers.drm-copilot]`ncommand = `"npx`"`nargs = [`"-y`", `"$Operand`"]`nrequired = true`n"
        }
    }

    BeforeEach {
        $script:lines = [System.Collections.Generic.List[string]]::new()
        $script:npmReplies = [System.Collections.Generic.Queue[string]]::new()
        Mock -CommandName Write-PinnedMcpLine -MockWith { param($Message) $script:lines.Add($Message) }
        Mock -CommandName Invoke-PinnedMcpSleep -MockWith { }
        Mock -CommandName Invoke-PinnedMcpNpmView -MockWith {
            if ($script:npmReplies.Count -gt 0) { return $script:npmReplies.Dequeue() }
            return ''
        }
    }

    Context "pin reading" {
        It "returns the version of a release pin" {
            $pin = Get-PinnedMcpServerVersion -ConfigText (Get-PinText -Operand "$script:packageName@7.8.9")
            $pin.Version | Should -Be '7.8.9'
            $pin.Error | Should -BeNullOrEmpty
        }

        It "returns the version of a prerelease pin" {
            $pin = Get-PinnedMcpServerVersion -ConfigText (Get-PinText -Operand "$script:packageName@7.8.9-rc.1+build.5")
            $pin.Version | Should -Be '7.8.9-rc.1+build.5'
            $pin.Error | Should -BeNullOrEmpty
        }

        It "reports PIN_CONFIG_MISSING for null config text" {
            $pin = Get-PinnedMcpServerVersion -ConfigText $null
            $pin.Error | Should -Be 'PIN_CONFIG_MISSING'
            $pin.Version | Should -BeNullOrEmpty
        }

        It "reports PIN_MISSING for empty config text" {
            (Get-PinnedMcpServerVersion -ConfigText '').Error | Should -Be 'PIN_MISSING'
        }

        It "reports PIN_MISSING when no args entry names the package" {
            $text = "[mcp_servers.other]`ncommand = `"npx`"`nargs = [`"-y`", `"@example/other-server@1.0.0`"]`n"
            (Get-PinnedMcpServerVersion -ConfigText $text).Error | Should -Be 'PIN_MISSING'
        }

        It "reports PIN_MISSING for an entry that names the package without a version" {
            (Get-PinnedMcpServerVersion -ConfigText (Get-PinText -Operand $script:packageName)).Error | Should -Be 'PIN_MISSING'
        }

        It "reports PIN_AMBIGUOUS for two entries even when their values agree" {
            $text = (Get-PinText -Operand "$script:packageName@7.8.9") + (Get-PinText -Operand "$script:packageName@7.8.9")
            $pin = Get-PinnedMcpServerVersion -ConfigText $text
            $pin.Error | Should -Be 'PIN_AMBIGUOUS'
            $pin.Version | Should -BeNullOrEmpty
        }

        It "reports PIN_MALFORMED for a dist-tag value" {
            (Get-PinnedMcpServerVersion -ConfigText (Get-PinText -Operand "$script:packageName@latest")).Error | Should -Be 'PIN_MALFORMED'
        }
    }

    Context "pin errors end the gate before any npm call" {
        It "fails with <Code> and makes no npm call" -ForEach @(
            @{ Code = 'PIN_CONFIG_MISSING'; Text = $null }
            @{ Code = 'PIN_MISSING'; Text = '' }
            @{ Code = 'PIN_AMBIGUOUS'; Text = 'TWO_ENTRIES' }
            @{ Code = 'PIN_MALFORMED'; Text = 'LATEST' }
        ) {
            $script:configText = switch ($Text) {
                'TWO_ENTRIES' { (Get-PinText -Operand "$script:packageName@7.8.9") + (Get-PinText -Operand "$script:packageName@7.8.8") }
                'LATEST' { Get-PinText -Operand "$script:packageName@latest" }
                default { $Text }
            }
            Mock -CommandName Get-PinnedMcpConfigText -MockWith { $script:configText }

            $result = Invoke-PinnedMcpServerVersionGate -ConfigPath 'synthetic/config.toml' -IntervalSeconds 60 -MaxAttempts 5

            $result | Should -Be 1
            Should -Invoke -CommandName Invoke-PinnedMcpNpmView -Times 0 -Exactly
            Should -Invoke -CommandName Invoke-PinnedMcpSleep -Times 0 -Exactly
            $errorLines = @($script:lines | Where-Object { $_ -like '::error::*' })
            $errorLines.Count | Should -Be 1
            $errorLines[0] | Should -Match $Code
            $errorLines[0] | Should -Match 'Nothing was published'
            $errorLines[0] | Should -Match 'synthetic/config\.toml'
        }
    }

    Context "polling" {
        BeforeEach {
            Mock -CommandName Get-PinnedMcpConfigText -MockWith { Get-PinText -Operand "$script:packageName@7.8.9" }
        }

        It "queries the exact-version operand and never the bare package name" {
            $script:npmReplies.Enqueue('7.8.9')
            Invoke-PinnedMcpServerVersionGate -IntervalSeconds 60 -MaxAttempts 3 | Should -Be 0
            Should -Invoke -CommandName Invoke-PinnedMcpNpmView -Times 1 -Exactly -ParameterFilter { $PackageOperand -eq '@danmoisan/drm-copilot-mcp@7.8.9' }
            Should -Invoke -CommandName Invoke-PinnedMcpNpmView -Times 0 -Exactly -ParameterFilter { $PackageOperand -eq '@danmoisan/drm-copilot-mcp' }
        }

        It "succeeds on the first attempt without sleeping" {
            $script:npmReplies.Enqueue('7.8.9')
            Invoke-PinnedMcpServerVersionGate -IntervalSeconds 60 -MaxAttempts 5 | Should -Be 0
            Should -Invoke -CommandName Invoke-PinnedMcpNpmView -Times 1 -Exactly
            Should -Invoke -CommandName Invoke-PinnedMcpSleep -Times 0 -Exactly
            @($script:lines | Where-Object { $_ -like '::error::*' }).Count | Should -Be 0
        }

        It "succeeds on attempt four after three sleeps" {
            foreach ($reply in @('', '', '', '7.8.9')) { $script:npmReplies.Enqueue($reply) }
            Invoke-PinnedMcpServerVersionGate -IntervalSeconds 60 -MaxAttempts 5 | Should -Be 0
            Should -Invoke -CommandName Invoke-PinnedMcpNpmView -Times 4 -Exactly
            Should -Invoke -CommandName Invoke-PinnedMcpSleep -Times 3 -Exactly -ParameterFilter { $Seconds -eq 60 }
        }

        It "fails after MaxAttempts queries with MaxAttempts minus one sleeps and one recovery error" {
            Invoke-PinnedMcpServerVersionGate -IntervalSeconds 45 -MaxAttempts 6 | Should -Be 1
            Should -Invoke -CommandName Invoke-PinnedMcpNpmView -Times 6 -Exactly
            Should -Invoke -CommandName Invoke-PinnedMcpSleep -Times 5 -Exactly -ParameterFilter { $Seconds -eq 45 }
            Should -Invoke -CommandName Invoke-PinnedMcpSleep -Times 5 -Exactly
            $errorLines = @($script:lines | Where-Object { $_ -like '::error::*' })
            $errorLines.Count | Should -Be 1
            $errorLines[0] | Should -Match ([regex]::Escape('@danmoisan/drm-copilot-mcp@7.8.9'))
            $errorLines[0] | Should -Match 're-run'
            $errorLines[0] | Should -Match 'The Marketplace publish did not run'
        }

        It "stops on an unexpected version without sleeping" {
            $script:npmReplies.Enqueue('7.8.8')
            Invoke-PinnedMcpServerVersionGate -IntervalSeconds 60 -MaxAttempts 5 | Should -Be 1
            Should -Invoke -CommandName Invoke-PinnedMcpNpmView -Times 1 -Exactly
            Should -Invoke -CommandName Invoke-PinnedMcpSleep -Times 0 -Exactly
            $errorLines = @($script:lines | Where-Object { $_ -like '::error::*' })
            $errorLines.Count | Should -Be 1
            $errorLines[0] | Should -Match "'7\.8\.8'"
            $errorLines[0] | Should -Match "'7\.8\.9'"
        }
    }

    Context "config read seam" {
        It "returns the text of the repository's bundled config" {
            $bundled = Join-Path -Path $PSScriptRoot -ChildPath '../../../extensions/drm-harness/resources/codex-and-agents-customizations/.codex/config.toml'
            $text = Get-PinnedMcpConfigText -Path $bundled
            $text | Should -Match ([regex]::Escape('@danmoisan/drm-copilot-mcp@'))
            (Get-PinnedMcpServerVersion -ConfigText $text).Error | Should -BeNullOrEmpty
        }

        It "returns null for a non-existent repository-relative path" {
            Get-PinnedMcpConfigText -Path 'synthetic/absent/config.toml' | Should -BeNullOrEmpty
            $null -eq (Get-PinnedMcpConfigText -Path 'synthetic/absent/config.toml') | Should -BeTrue
        }

        It "entry function reports PIN_CONFIG_MISSING for an absent config through the real read seam" {
            $result = Invoke-PinnedMcpServerVersionGate -ConfigPath 'synthetic/absent/config.toml' -IntervalSeconds 60 -MaxAttempts 5
            $result | Should -Be 1
            Should -Invoke -CommandName Invoke-PinnedMcpNpmView -Times 0 -Exactly
            $errorLines = @($script:lines | Where-Object { $_ -like '::error::*' })
            $errorLines.Count | Should -Be 1
            $errorLines[0] | Should -Match 'PIN_CONFIG_MISSING'
        }
    }

    Context "script text" {
        It "guards the entry block and ends it with explicit exits" {
            $text = Get-Content -LiteralPath $script:scriptPath -Raw
            $text | Should -Match ([regex]::Escape("if (`$MyInvocation.InvocationName -ne '.') {"))
            $text | Should -Match '(?m)^\s+exit 0\s*$'
            $text | Should -Match '(?m)^\s*exit 1\s*$'
        }

        It "calls the sleep cmdlet only inside Invoke-PinnedMcpSleep" {
            $sleepToken = 'Start' + '-Sleep'
            $text = Get-Content -LiteralPath $script:scriptPath -Raw
            [regex]::Matches($text, [regex]::Escape($sleepToken)).Count | Should -Be 1
            $ast = [System.Management.Automation.Language.Parser]::ParseInput($text, [ref]$null, [ref]$null)
            $sleepFunction = $ast.Find({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Invoke-PinnedMcpSleep' }, $true)
            $sleepFunction | Should -Not -BeNullOrEmpty
            $sleepFunction.Extent.Text | Should -Match ([regex]::Escape($sleepToken))
        }
    }
}

Describe "Wait-PinnedMcpServerVersion seam bodies" {
    BeforeAll {
        . (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/ci/Wait-PinnedMcpServerVersion.ps1')).Path
    }

    It "npm view seam returns the first emitted line of the injected executable" {
        Invoke-PinnedMcpNpmView -PackageOperand '@example/synthetic@1.2.3' -ExecutableName 'Write-Output' | Should -Be 'view'
    }

    It "npm view seam returns an empty string without an error record when the executable emits no output" {
        function Invoke-SyntheticSilentNpmView { $null = $args }
        $seamErrors = $null
        $result = Invoke-PinnedMcpNpmView -PackageOperand '@example/synthetic@9.9.9' -ExecutableName 'Invoke-SyntheticSilentNpmView' -ErrorVariable seamErrors -ErrorAction SilentlyContinue
        $result -is [string] | Should -BeTrue -Because 'the seam documents an empty string for an absent line'
        $result.Length | Should -Be 0
        @($seamErrors).Count | Should -Be 0 -Because 'an unlisted version must not write an error record'
    }

    It "sleep seam waits once for the supplied interval" {
        Mock -CommandName ('Start' + '-Sleep') -MockWith { }
        Invoke-PinnedMcpSleep -Seconds 17
        Should -Invoke -CommandName ('Start' + '-Sleep') -Times 1 -Exactly -ParameterFilter { $Seconds -eq 17 }
    }

    It "line seam writes exactly the supplied text to the information stream" {
        $records = @(Write-PinnedMcpLine -Message 'synthetic gate line' 6>&1)
        $records.Count | Should -Be 1
        [string]$records[0] | Should -Be 'synthetic gate line'
    }
}
