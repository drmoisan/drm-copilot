Set-StrictMode -Version Latest

Describe "DrmHarnessPromptSupport.ps1" {
    BeforeAll {
        $scriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $PSCommandPath }
        $script:supportScriptPath = Join-Path -Path $scriptRoot -ChildPath "../../../scripts/dev-tools/DrmHarnessPromptSupport.ps1"
        # Capture the global prompt before the support script can replace it; Set-DrmHarnessPrompt
        # writes Function:\global:prompt, so the restore below targets the same global function.
        $originalPromptFunction = Get-Item -LiteralPath Function:\prompt -ErrorAction SilentlyContinue
        $script:originalPrompt = if ($null -ne $originalPromptFunction) { $originalPromptFunction.ScriptBlock } else { $null }
        . $script:supportScriptPath

        # The support script defines these functions in the global scope; AfterAll removes them.
        $script:SupportGlobalFunctions = @(
            'Get-DrmHarnessNormalizedPath', 'Test-DrmHarnessPathWithinRepo', 'Get-DrmHarnessPromptPath',
            'Get-DrmHarnessPromptText', 'Set-DrmHarnessPrompt', 'Resolve-DrmHarnessActivationScriptPath',
            'Start-DrmHarnessPromptSession'
        )

        # Portable fixture root: fully qualified on every host (the checkout drive on Windows,
        # '/' elsewhere) and never created; every repository and environment path joins from it.
        $script:FixtureRoot = Join-Path ([System.IO.Path]::GetPathRoot($scriptRoot)) 'enter-drmharnessshell-root'
        $script:RepoRoot = Join-Path $script:FixtureRoot 'drm-harness'
        $script:VenvPath = Join-Path $script:RepoRoot '.venv'
    }

    AfterEach {
        if ($null -ne $script:originalPrompt) {
            Set-Item -Path Function:\global:prompt -Value $script:originalPrompt
        }
        else {
            Remove-Item -Path Function:\prompt -Force -ErrorAction SilentlyContinue
        }
    }

    AfterAll {
        foreach ($functionName in $script:SupportGlobalFunctions) {
            Remove-Item -Path ("Function:\{0}" -f $functionName) -Force -ErrorAction SilentlyContinue
        }
    }

    Context "Get-DrmHarnessPromptPath" {
        It "returns a root marker when the current location is the repo root" {
            $result = Get-DrmHarnessPromptPath `
                -RepoRootPath $script:RepoRoot `
                -LocationPath $script:RepoRoot

            $result | Should -Be "\"
        }

        It "returns a repo-relative path with a leading backslash for nested folders" {
            $result = Get-DrmHarnessPromptPath `
                -RepoRootPath $script:RepoRoot `
                -LocationPath (Join-Path -Path $script:RepoRoot -ChildPath 'scripts' -AdditionalChildPath 'dev-tools')

            $result | Should -Be "\scripts\dev-tools"
        }

        It "falls back to the absolute path when the location is outside the repo root" {
            $result = Get-DrmHarnessPromptPath `
                -RepoRootPath $script:RepoRoot `
                -LocationPath $script:FixtureRoot

            $result | Should -Be $script:FixtureRoot
        }
    }

    Context "Set-DrmHarnessPrompt" {
        It "renders the requested prompt name with the repo-relative folder" {
            # The location delegate is built from literal text so it keeps its value after the
            # production code re-binds it with GetNewClosure.
            $docsPath = Join-Path $script:RepoRoot 'docs'
            # The escape keeps the single-quoted literal valid for any path, including one with a quote.
            $escapedDocsPath = [System.Management.Automation.Language.CodeGeneration]::EscapeSingleQuotedStringContent($docsPath)
            Set-DrmHarnessPrompt `
                -RepoRootPath $script:RepoRoot `
                -PromptName "drm-harness" `
                -GetLocationPath ([scriptblock]::Create("'$escapedDocsPath'"))

            (& $function:prompt) | Should -Be "(drm-harness):\docs> "
        }
    }

    Context "Start-DrmHarnessPromptSession" {
        It "activates the virtual environment with the requested prompt name and installs the custom prompt" {
            $script:capturedActivationScriptPath = $null
            $script:capturedPromptName = $null
            $scriptsPath = Join-Path $script:RepoRoot 'scripts'
            # The escape keeps the single-quoted literal valid for any path, including one with a quote.
            $escapedScriptsPath = [System.Management.Automation.Language.CodeGeneration]::EscapeSingleQuotedStringContent($scriptsPath)

            Start-DrmHarnessPromptSession `
                -RepoRootPath $script:RepoRoot `
                -VirtualEnvironmentPath $script:VenvPath `
                -PromptName "drm-harness" `
                -ActivateEnvironment {
                param(
                    [string]$ActivationScriptPath,
                    [string]$ResolvedPromptName
                )

                $script:capturedActivationScriptPath = $ActivationScriptPath
                $script:capturedPromptName = $ResolvedPromptName
            } `
                -GetLocationPath ([scriptblock]::Create("'$escapedScriptsPath'")) `
                -ResolveActivationScriptPath {
                param([string]$RepoRootPath, [string]$VirtualEnvironmentPath)
                $null = $RepoRootPath
                Join-Path -Path $VirtualEnvironmentPath -ChildPath "Scripts\Activate.ps1"
            }

            $script:capturedActivationScriptPath | Should -Be (Join-Path -Path $script:VenvPath -ChildPath "Scripts\Activate.ps1")
            $script:capturedPromptName | Should -Be "drm-harness"
            (& $function:prompt) | Should -Be "(drm-harness):\scripts> "
        }
    }

    Context "Get-DrmHarnessNormalizedPath" {
        It "resolves a relative path against the PowerShell location, not the process directory" {
            # Arrange: the location seam supplies a fixture base, so neither the PowerShell location nor
            # the process directory is read or changed (issue #1096).
            $base = $script:FixtureRoot

            # Act
            $result = Get-DrmHarnessNormalizedPath -Path 'relative-repo' -GetLocationPath { $base }.GetNewClosure()

            # Assert
            $result | Should -BeExactly (Join-Path $script:FixtureRoot 'relative-repo')
        }

        It "resolves a relative path against the current PowerShell location by default" {
            # Act: the default seam reads the PowerShell location.
            $result = Get-DrmHarnessNormalizedPath -Path 'relative-repo'

            # Assert
            $result | Should -BeExactly (Join-Path $PWD.ProviderPath 'relative-repo')
        }

        It "returns an absolute path unchanged apart from a trimmed trailing separator" {
            $result = Get-DrmHarnessNormalizedPath -Path ($script:RepoRoot + [System.IO.Path]::DirectorySeparatorChar)

            $result | Should -BeExactly $script:RepoRoot
        }
    }

    Context "Resolve-DrmHarnessActivationScriptPath" {
        It "resolves a relative virtual environment path against the PowerShell location, not the process directory" {
            # Arrange: no real path is read; the existence probe is mocked and the location seam supplies
            # a fixture base (issue #1096).
            Mock Test-Path { $true }
            $base = $script:FixtureRoot
            $expected = Join-Path $script:FixtureRoot (Join-Path -Path 'relative-venv' -ChildPath "Scripts\Activate.ps1")

            # Act
            $result = Resolve-DrmHarnessActivationScriptPath -RepoRootPath $script:RepoRoot -VirtualEnvironmentPath 'relative-venv' -GetLocationPath { $base }.GetNewClosure()

            # Assert
            $result | Should -BeExactly $expected
        }

        It "resolves a relative virtual environment path against the current PowerShell location by default" {
            # Arrange: no real path is read; the existence probe is mocked.
            Mock Test-Path { $true }
            $expected = Join-Path $PWD.ProviderPath (Join-Path -Path 'relative-venv' -ChildPath "Scripts\Activate.ps1")

            # Act
            $result = Resolve-DrmHarnessActivationScriptPath -RepoRootPath $script:RepoRoot -VirtualEnvironmentPath 'relative-venv'

            # Assert
            $result | Should -BeExactly $expected
        }

        It "throws when the activation script is absent" {
            Mock Test-Path { $false }

            { Resolve-DrmHarnessActivationScriptPath -RepoRootPath $script:RepoRoot } |
                Should -Throw "*Virtual environment activation script not found*"
        }
    }
}

Describe "Enter-DrmHarnessShell.ps1" {
    BeforeAll {
        $scriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $PSCommandPath }
        $script:DefaultRepoRoot = [System.IO.Path]::GetFullPath((Join-Path -Path $scriptRoot -ChildPath "../../.."))
        $script:EntryScriptPath = Join-Path -Path $script:DefaultRepoRoot -ChildPath 'scripts' -AdditionalChildPath 'dev-tools', 'Enter-DrmHarnessShell.ps1'
        . (Join-Path -Path $scriptRoot -ChildPath "../../../scripts/dev-tools/DrmHarnessPromptSupport.ps1")

        # The support script defines these functions in the global scope; AfterAll removes them.
        $script:SupportGlobalFunctions = @(
            'Get-DrmHarnessNormalizedPath', 'Test-DrmHarnessPathWithinRepo', 'Get-DrmHarnessPromptPath',
            'Get-DrmHarnessPromptText', 'Set-DrmHarnessPrompt', 'Resolve-DrmHarnessActivationScriptPath',
            'Start-DrmHarnessPromptSession'
        )

        # The entry script dot-sources the support script again; the mock still takes precedence,
        # so no environment is activated and no prompt is replaced.
        Mock Start-DrmHarnessPromptSession { }
    }

    AfterAll {
        foreach ($functionName in $script:SupportGlobalFunctions) {
            Remove-Item -Path ("Function:\{0}" -f $functionName) -Force -ErrorAction SilentlyContinue
        }
    }

    It "forwards explicit repository root, virtual environment, and prompt name values" {
        # Arrange: fixture paths that are never created or read.
        $repoRoot = Join-Path ([System.IO.Path]::GetPathRoot($script:DefaultRepoRoot)) 'enter-drmharnessshell-entry'
        $venvPath = Join-Path $repoRoot 'custom-venv'

        # Act
        & $script:EntryScriptPath -RepoRootPath $repoRoot -VirtualEnvironmentPath $venvPath -PromptName 'fixture-prompt'

        # Assert
        Should -Invoke Start-DrmHarnessPromptSession -Times 1 -Exactly -ParameterFilter {
            $RepoRootPath -ceq $repoRoot -and $VirtualEnvironmentPath -ceq $venvPath -and $PromptName -ceq 'fixture-prompt'
        }
    }

    It "forwards the repository root, its .venv, and drm-harness when no argument is given" {
        # Arrange
        $expectedVenvPath = Join-Path $script:DefaultRepoRoot '.venv'

        # Act
        & $script:EntryScriptPath

        # Assert
        Should -Invoke Start-DrmHarnessPromptSession -Times 1 -Exactly -ParameterFilter {
            $RepoRootPath -ceq $script:DefaultRepoRoot -and $VirtualEnvironmentPath -ceq $expectedVenvPath -and $PromptName -ceq 'drm-harness'
        }
    }

    It "keeps the .venv default of the script location when only the repository root is given" {
        # Arrange: a fixture root that is never created or read.
        $repoRoot = Join-Path ([System.IO.Path]::GetPathRoot($script:DefaultRepoRoot)) 'enter-drmharnessshell-entry'
        $expectedVenvPath = Join-Path $script:DefaultRepoRoot '.venv'

        # Act
        & $script:EntryScriptPath -RepoRootPath $repoRoot

        # Assert
        Should -Invoke Start-DrmHarnessPromptSession -Times 1 -Exactly -ParameterFilter {
            $RepoRootPath -ceq $repoRoot -and $VirtualEnvironmentPath -ceq $expectedVenvPath
        }
    }

    It "forwards an explicitly empty virtual environment path instead of the default" {
        # Act
        & $script:EntryScriptPath -VirtualEnvironmentPath ''

        # Assert
        Should -Invoke Start-DrmHarnessPromptSession -Times 1 -Exactly -ParameterFilter {
            $RepoRootPath -ceq $script:DefaultRepoRoot -and $VirtualEnvironmentPath -ceq ''
        }
    }

    It "forwards an explicitly empty repository root, which the session function rejects" {
        # Act and assert: substituting the default would let the call succeed.
        { & $script:EntryScriptPath -RepoRootPath '' } | Should -Throw "*RepoRootPath*empty string*"
        Should -Invoke Start-DrmHarnessPromptSession -Times 0 -Exactly
    }
}
