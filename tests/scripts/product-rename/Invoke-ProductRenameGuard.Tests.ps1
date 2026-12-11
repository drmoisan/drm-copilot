Set-StrictMode -Version Latest

# Unit suite for scripts/product-rename/Invoke-ProductRenameGuard.ps1 (issue #1250).
#
# The script is dot-sourced, so its guard skips the run. Invoke-GitExe is mocked with its production
# parameter name over an in-memory test world; the data files, markers, and scanned files are all
# in-memory, the data serialized from ProductRename.SpecTables.ps1 (rule R5). No case reads a committed
# data file or asserts a committed span count.

BeforeDiscovery {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.SpecTables.ps1')
    $script:X4Rows = @(
        'extensions/drm-copilot/src/legacy-identity/a.ts', 'extensions/drm-copilot/test/legacy-identity/a.test.ts',
        'extensions/drm-copilot/src/lib/push-down/legacy-name-mapping.ts', 'extensions/drm-copilot/test/lib/push-down/legacy-name-mapping.test.ts',
        'docs/drm-harness-rename-runbook.md', '.dev/active/0100-open/evidence/a.md', '.dev/epics/drm-harness-rename/epic.md' | ForEach-Object { @{ Path = $_ } })
    $script:MarkerCases = @(
        @{ Case = 'a stem mismatch'; Path = 'scripts/product-rename/enforced/push-down.json'; Text = '{"schema_version":1,"surface":"python"}' }
        @{ Case = 'a tool marker'; Path = 'scripts/product-rename/enforced/tool.json'; Text = '{"schema_version":1,"surface":"tool"}' }
        @{ Case = 'a runbook marker'; Path = 'scripts/product-rename/enforced/runbook.json'; Text = '{"schema_version":1,"surface":"runbook"}' }
        @{ Case = 'an unknown stem'; Path = 'scripts/product-rename/enforced/docs.json'; Text = '{"schema_version":1,"surface":"docs"}' }
        @{ Case = 'an unknown key'; Path = 'scripts/product-rename/enforced/python.json'; Text = '{"schema_version":1,"surface":"python","mode":"x"}' }
        @{ Case = 'an exclude in full.json'; Path = 'scripts/product-rename/enforced/full.json'; Text = '{"schema_version":1,"surface":"full","exclude":["docs/a.md"]}' }
        @{ Case = 'an exclude glob outside the surface'; Path = 'scripts/product-rename/enforced/python.json'; Text = '{"schema_version":1,"surface":"python","exclude":["docs/**"]}' }
    )
}

BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.SpecTables.ps1')
    $script:ScriptPath = Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename/Invoke-ProductRenameGuard.ps1'
    . $script:ScriptPath
    $script:Marker = @{
        python      = '{"schema_version":1,"surface":"python"}'
        residual    = '{"schema_version":1,"surface":"residual"}'
        extension   = '{"schema_version":1,"surface":"extension"}'
        'push-down' = '{"schema_version":1,"surface":"push-down"}'
        full        = '{"schema_version":1,"surface":"full"}'
    }

    function Get-GuardWorld {
        param([hashtable] $File = @{}, [string[]] $Marker = @(), [hashtable] $Mode = @{}, [string] $MappingJson = (Get-ProductRenameSpecMappingJson), [string] $SurfaceJson = (Get-ProductRenameSpecSurfaceJson))
        $files = @{ 'scripts/product-rename/enforced/.gitkeep' = '' }
        foreach ($name in $Marker) { $files["scripts/product-rename/enforced/$name.json"] = $script:Marker[$name] }
        foreach ($key in $File.Keys) { $files[$key] = $File[$key] }
        return Get-ProductRenameTestWorld -File $files -Mode $Mode -MappingJson $MappingJson -SurfaceJson $SurfaceJson
    }

    function Invoke-Guard {
        $output = [System.IO.StringWriter]::new()
        $errors = [System.IO.StringWriter]::new()
        $exit = Invoke-ProductRenameGuard -Store $script:World.Store -OutputWriter $output -ErrorWriter $errors
        return [pscustomobject]@{
            ExitCode = $exit
            Lines    = @($output.ToString().Replace("`r`n", "`n").TrimEnd("`n").Split("`n") | Where-Object { $_.Length -gt 0 })
            Error    = $errors.ToString().Replace("`r`n", "`n")
        }
    }
}

Describe 'Invoke-ProductRenameGuard.ps1' {
    BeforeAll {
        Mock Invoke-GitExe { Invoke-ProductRenameTestGit -World $script:World -GitArgs $GitArgs }
    }

    Context 'Modes' {
        It 'passes with no marker even when files hold tokens' {
            $script:World = Get-GuardWorld -File @{ 'docs/a.md' = "drm-copilot`n"; 'scripts/dev_tools/a.py' = "drm_copilot`n" }
            $result = Invoke-Guard
            $result.ExitCode | Should -Be 0
            $result.Lines | Should -Be @('PRODUCT_RENAME_GUARD_PASS: enforced=none; full=false')
        }

        It 'treats .gitkeep alone as no marker' {
            $script:World = Get-GuardWorld
            (Invoke-Guard).Lines[-1] | Should -BeExactly 'PRODUCT_RENAME_GUARD_PASS: enforced=none; full=false'
        }

        It 'passes a clean marked surface' {
            $script:World = Get-GuardWorld -Marker 'python' -File @{ 'scripts/dev_tools/a.py' = "x = 1`n" }
            $result = Invoke-Guard
            $result.ExitCode | Should -Be 0
            $result.Lines | Should -Be @('PRODUCT_RENAME_GUARD_PASS: enforced=python; full=false')
        }

        It 'exits 1 with the finding line for a token in a marked surface' {
            $script:World = Get-GuardWorld -Marker 'python', 'extension' -File @{ 'scripts/dev_tools/a.py' = "x = 'drm-copilot'`n" }
            $result = Invoke-Guard
            $result.ExitCode | Should -Be 1
            $result.Lines | Should -Be @("scripts/dev_tools/a.py:1:6: drm-copilot (python)", 'PRODUCT_RENAME_GUARD_FINDINGS: 1 findings in 1 files; enforced=extension,python; full=false')
        }

        It 'passes a token in an unmarked surface' {
            $script:World = Get-GuardWorld -Marker 'python' -File @{ 'docs/guide.md' = "drm-copilot`n" }
            (Invoke-Guard).ExitCode | Should -Be 0
        }

        It 'scans every non-excluded path under full.json and names the claiming surface' {
            $script:World = Get-GuardWorld -Marker 'full' -File @{
                'docs/b.md'                          = "x drm-copilot`n"
                'scripts/dev_tools/a.py'             = "drm_copilot`n"
                'scripts/product-rename/notes.md'    = "drm-copilot`n"
                'poetry.lock'                        = "drm-copilot`n"
                'package-lock.json'                  = "drm-copilot`n"
                '.dev/potential/2026-01-01-other.md' = "drm-copilot`n"
                '.dev/active/0100-open/plan.md'      = "drm-copilot`n"
            }
            $result = Invoke-Guard
            $result.ExitCode | Should -Be 1
            $result.Lines | Should -Be @('docs/b.md:1:3: drm-copilot (residual)', 'scripts/dev_tools/a.py:1:1: drm_copilot (python)', 'PRODUCT_RENAME_GUARD_FINDINGS: 2 findings in 2 files; enforced=none; full=true')
        }

        It 'reports the longest matching from, 1-based lines, character columns, and sorted findings' {
            $text = "first`n" + [char]0xE9 + "drmcopilotextension`r`nx DRM Copilot drmcopilot`n"
            $script:World = Get-GuardWorld -Marker 'residual' -File @{ 'docs/b.md' = $text; 'docs/a.md' = "  drmCopilot`n" }
            $result = Invoke-Guard
            $result.Lines | Should -Be @(
                'docs/a.md:1:3: drmCopilot (residual)', 'docs/b.md:2:2: drmcopilotextension (residual)',
                'docs/b.md:3:3: DRM Copilot (residual)', 'docs/b.md:3:15: drmcopilot (residual)',
                'PRODUCT_RENAME_GUARD_FINDINGS: 4 findings in 2 files; enforced=residual; full=false')
        }

        It 'reports a CRLF line at the same line and column as its LF form' {
            $script:World = Get-GuardWorld -Marker 'residual' -File @{ 'docs/lf.md' = "a`nb drm-copilot`n"; 'docs/crlf.md' = "a`r`nb drm-copilot`r`n" }
            $result = Invoke-Guard
            $result.Lines[0] | Should -BeExactly 'docs/crlf.md:2:3: drm-copilot (residual)'
            $result.Lines[1] | Should -BeExactly 'docs/lf.md:2:3: drm-copilot (residual)'
        }

        It 'gives no finding for binary, non-UTF-8, UTF-16, and symlink files' {
            $script:World = Get-GuardWorld -Marker 'full' -File @{
                'docs/bin.dat'   = [byte[]](@(0x64, 0x00) + [System.Text.Encoding]::ASCII.GetBytes('drm-copilot'))
                'docs/latin.txt' = [byte[]](@(0xE9, 0x20) + [System.Text.Encoding]::ASCII.GetBytes('drm-copilot'))
                'docs/utf16.txt' = [byte[]](@(0xFF, 0xFE) + [System.Text.Encoding]::Unicode.GetBytes('drm-copilot'))
                'docs/link'      = 'drm-copilot'
            } -Mode @{ 'docs/link' = '120000' }
            $result = Invoke-Guard
            $result.ExitCode | Should -Be 0
            $result.Lines | Should -Be @('PRODUCT_RENAME_GUARD_PASS: enforced=none; full=true')
        }

        It 'removes a marker exclude glob path from the scan (X8)' {
            $script:World = Get-GuardWorld -File @{
                'scripts/product-rename/enforced/push-down.json'                  = '{"schema_version":1,"surface":"push-down","exclude":["extensions/*/src/lib/push-down/legacy-server-names.ts"]}'
                'extensions/drm-copilot/src/lib/push-down/legacy-server-names.ts' = "'drm-copilot'`n"
            }
            (Invoke-Guard).ExitCode | Should -Be 0
        }
    }

    Context 'Errors' {
        It 'exits 2 with PRODUCT_RENAME_MARKER_INVALID for <Case>' -ForEach $script:MarkerCases {
            $script:World = Get-GuardWorld -File @{ $Path = $Text; 'docs/a.md' = "x`n" }
            $result = Invoke-Guard
            $result.ExitCode | Should -Be 2
            $result.Error | Should -Match ("\APRODUCT_RENAME_MARKER_INVALID: " + [regex]::Escape($Path) + ": [^`n]+`n\z")
        }

        It 'exits 3 for an invalid mapping or surface file' {
            $script:World = Get-GuardWorld -MappingJson '{'
            $result = Invoke-Guard
            $result.ExitCode | Should -Be 3
            $result.Error | Should -Match '\APRODUCT_RENAME_MAPPING_INVALID: '
            $script:World = Get-GuardWorld -SurfaceJson '[]'
            (Invoke-Guard).Error | Should -Match '\APRODUCT_RENAME_SURFACES_INVALID: '
        }

        It 'exits 4 for a collision' {
            $object = Get-ProductRenameSpecSurfaceObject
            foreach ($index in 3, 6) { $object.surfaces[$index].include = [string[]]@($object.surfaces[$index].include) + 'docs/**' }
            $script:World = Get-GuardWorld -SurfaceJson (Get-ProductRenameSpecSurfaceJson -Object $object) -File @{ 'docs/a.md' = 'x' }
            $result = Invoke-Guard
            $result.ExitCode | Should -Be 4
            $result.Error | Should -BeExactly "PRODUCT_RENAME_SURFACE_COLLISION: docs/a.md: harness, release`n"
        }

        It 'exits 7 when <Command> fails' -ForEach @(@{ Command = 'ls-files -z' }, @{ Command = 'ls-files -s -z' }) {
            $script:World = Get-GuardWorld
            $script:World.FailGit[$Command] = $true
            $result = Invoke-Guard
            $result.ExitCode | Should -Be 7
            $result.Error | Should -Match '\APRODUCT_RENAME_GIT_FAILED: '
        }
    }

    Context 'Cross-Child Contracts' {
        It 'X-4: gives no finding under full.json for <Path>' -ForEach $script:X4Rows {
            $script:World = Get-GuardWorld -Marker 'full' -File @{ $Path = "drm-copilot`n" }
            (Invoke-Guard).ExitCode | Should -Be 0
        }

        It 'X-1: gives no finding for a file holding every unqualified fixture span 1 to 14' {
            $text = (@(Get-ProductRenameSpecSpan | Where-Object { $_.Number -le 14 } | ForEach-Object { $_.Value }) -join "`n") + "`n"
            $script:World = Get-GuardWorld -Marker 'full' -File @{ 'docs/spans.md' = $text }
            (Invoke-Guard).ExitCode | Should -Be 0
        }

        It 'reports the old repository slug outside records and test fixtures' {
            $text = "drmoisan/drm-copilot`n"
            $script:World = Get-GuardWorld -Marker 'full' -File @{ 'docs/slug.md' = $text; 'tests/fixtures/slug.json' = $text }
            (Invoke-Guard).Lines | Should -Be @('docs/slug.md:1:10: drm-copilot (residual)', 'PRODUCT_RENAME_GUARD_FINDINGS: 1 findings in 1 files; enforced=none; full=true')
        }

        It 'X-5: span 16 protects only the Legacy line under a push-down marker' {
            $text = "`$legacyRulesetName = 'drm-copilot CI Required Gate'`n`$RulesetName = 'drm-copilot CI Required Gate'`n"
            $script:World = Get-GuardWorld -Marker 'push-down' -File @{ 'scripts/ci/Set-CiRequiredChecks.ps1' = $text }
            (Invoke-Guard).Lines | Should -Be @('scripts/ci/Set-CiRequiredChecks.ps1:2:17: drm-copilot (push-down)', 'PRODUCT_RENAME_GUARD_FINDINGS: 1 findings in 1 files; enforced=push-down; full=false')
        }

        It 'X-5: span 17 protects only the deprecated line under an extension marker' {
            $text = "- ``drmCopilotExtension.run`` (deprecated)`n- ``drmCopilotExtension.open```n"
            $script:World = Get-GuardWorld -Marker 'extension' -File @{ 'extensions/drm-copilot/README.md' = $text }
            (Invoke-Guard).Lines | Should -Be @('extensions/drm-copilot/README.md:2:4: drmCopilotExtension (extension)', 'PRODUCT_RENAME_GUARD_FINDINGS: 1 findings in 1 files; enforced=extension; full=false')
        }
    }

    Context 'Default store selection' {
        It 'uses the default store when none is given' {
            $script:World = Get-GuardWorld
            Mock Get-ProductRenameGuardStore { $script:World.Store }
            Invoke-ProductRenameGuard -OutputWriter ([System.IO.StringWriter]::new()) -ErrorWriter ([System.IO.StringWriter]::new()) | Should -Be 0
            Should -Invoke Get-ProductRenameGuardStore -Exactly -Times 1
        }
    }
}

Describe 'Invoke-ProductRenameGuard.ps1 shape and default seams' {
    BeforeAll {
        function Invoke-TestCommandDouble {
            [CmdletBinding(PositionalBinding = $false)]
            [OutputType([string])]
            param([Parameter(ValueFromRemainingArguments = $true)] [string[]] $Rest)
            "args:$($Rest -join ' ')"
        }
    }

    It 'declares no parameter of its own and never defines or calls a gh wrapper' {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ScriptPath, [ref]$null, [ref]$null)
        @($ast.ParamBlock.Parameters).Count | Should -Be 0
        $names = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() })
        $names | Should -Not -Contain 'Invoke-GhExe'
        $names | Should -Not -Contain 'gh'
        $functions = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true) | ForEach-Object { $_.Name })
        $functions | Should -Not -Contain 'Invoke-GhExe'
    }

    It 'runs git in the repository root through the command double' {
        $result = Invoke-GitExe -GitArgs @('ls-files', '-z') -GitCommand 'Invoke-TestCommandDouble'
        $result.Output | Should -Match '^args:-C .+ ls-files -z$'
    }

    It 'reads bytes through the default store and returns $null for a missing path' {
        $store = Get-ProductRenameGuardStore
        (& $store.ReadBytes 'scripts/product-rename/Invoke-ProductRenameGuard.ps1').Length | Should -BeGreaterThan 0
        & $store.ReadBytes 'scripts/product-rename/no-such-file.md' | Should -BeNullOrEmpty
    }
}
