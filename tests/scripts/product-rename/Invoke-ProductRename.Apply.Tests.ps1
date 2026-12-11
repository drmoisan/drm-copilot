Set-StrictMode -Version Latest

# Unit suite for scripts/product-rename/Invoke-ProductRename.ps1 (issue #1250): apply mode, reference
# scope, and the Cross-Child Contract rows X-1, X-3, X-4, and X-8. Split from
# Invoke-ProductRename.Tests.ps1 by the plan's split clause.
#
# Invoke-GitExe and Invoke-GhExe are mocked with their production parameter names over an in-memory test
# world whose data files are serialized from ProductRename.SpecTables.ps1 (rule R5). The X-3 rows are
# driven by the fixture's extension pairs and the X-1 file by the fixture's spans; no case reads a
# committed data file or asserts a committed count.

BeforeDiscovery {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.SpecTables.ps1')
    $script:PairRows = @(Get-ProductRenameSpecExtensionPair | ForEach-Object { @{ Form = $_.from; Target = $_.to } })
    $script:X4Rows = @(
        'extensions/drm-copilot/src/legacy-identity/a.ts', 'extensions/drm-copilot/test/legacy-identity/a.test.ts',
        'extensions/drm-copilot/src/lib/push-down/legacy-name-mapping.ts', 'extensions/drm-copilot/test/lib/push-down/legacy-name-mapping.test.ts',
        'docs/drm-harness-rename-runbook.md', '.dev/active/0100-open/evidence/a.md' | ForEach-Object { @{ Path = $_ } })
}

BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.SpecTables.ps1')
    . (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename/Invoke-ProductRename.ps1')
    $script:Utf8 = [System.Text.UTF8Encoding]::new($false)

    function Get-TestWorld {
        param([hashtable] $File = @{})
        $files = @{
            'scripts/dev_tools/drm_copilot_tool.py'                     = "import drm_copilot`n"
            'packages/discovery-runtime/src/drm_copilot_discovery/a.py' = "x = 'drmcopilot'`n"
            'extensions/drm-copilot/package.json'                       = '{"name":"drm-copilot"}'
            '.dev/active/0100-open/issue.md'                            = "- Issue: #100`n"
        }
        foreach ($key in $File.Keys) { $files[$key] = $File[$key] }
        return Get-ProductRenameTestWorld -File $files
    }

    function Invoke-Tool {
        param([hashtable] $Arguments)
        $writer = [System.IO.StringWriter]::new()
        $result = Invoke-ProductRename @Arguments -Store $script:World.Store -ErrorWriter $writer
        return [pscustomobject]@{ ExitCode = $result.ExitCode; Report = [string]$result.Report; Error = $writer.ToString().Replace("`r`n", "`n") }
    }

    function Get-Text {
        param([string] $Path)
        return $script:Utf8.GetString($script:World.Data[$Path])
    }

    function Get-Section {
        param([string] $Report, [string] $Heading)
        $lines = $Report.Split("`n")
        $start = [array]::IndexOf($lines, $Heading)
        $end = $start + 1
        while ($end -lt $lines.Count -and -not $lines[$end].StartsWith('## ')) { $end++ }
        return ($lines[($start + 1)..($end - 1)] -join "`n")
    }

    function ConvertTo-Cell {
        param([string] $Value)
        return $Value.Replace('\', '&#92;')
    }
}

Describe 'Invoke-ProductRename.ps1 apply and reference scope' {
    BeforeAll {
        Mock Invoke-GitExe { Invoke-ProductRenameTestGit -World $script:World -GitArgs $GitArgs }
        Mock Invoke-GhExe { Invoke-ProductRenameTestGh -World $script:World -GhArgs $GhArgs }
    }

    BeforeEach {
        $script:World = Get-TestWorld
    }

    Context 'Apply' {
        It 'rewrites the selected surface and runs git mv deepest-first after creating each parent' {
            $result = Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }
            $result.ExitCode | Should -Be 0
            $result.Report | Should -Match '(?m)^- Mode: apply$'
            @($script:World.Log) | Should -Be @(
                'write packages/discovery-runtime/src/drm_copilot_discovery/a.py', 'write scripts/dev_tools/drm_copilot_tool.py',
                'ensure packages/discovery-runtime/src', 'mv packages/discovery-runtime/src/drm_copilot_discovery packages/discovery-runtime/src/drm_harness_discovery',
                'ensure scripts/dev_tools', 'mv scripts/dev_tools/drm_copilot_tool.py scripts/dev_tools/drm_harness_tool.py')
            Get-Text -Path 'scripts/dev_tools/drm_harness_tool.py' | Should -BeExactly "import drm_harness`n"
            (Get-Section -Report $result.Report -Heading '## Path Renames') | Should -Match ([regex]::Escape('| directory | applied |'))
        }

        It 'issues each move as a mv argument list with the -- separator' {
            $null = Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }
            Should -Invoke Invoke-GitExe -Exactly -Times 1 -ParameterFilter { ($GitArgs -join ' ') -ceq 'mv -- scripts/dev_tools/drm_copilot_tool.py scripts/dev_tools/drm_harness_tool.py' }
        }

        It 'reports zero changes on a run after an apply and writes nothing on a second apply' {
            $null = Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }
            $script:World.Log.Clear()
            $again = Invoke-Tool -Arguments @{ Surface = 'python' }
            foreach ($row in '| Files changed | 0 |', '| Occurrences | 0 |', '| Path renames | 0 |') { $again.Report | Should -Match ([regex]::Escape($row)) }
            (Get-Section -Report $again.Report -Heading '## Cross-Surface References').Trim() | Should -BeExactly 'None.'
            $null = Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }
            $script:World.Log.Count | Should -Be 0
        }

        It 'stops on a failing move with the applied moves listed' {
            $script:World.FailGit['mv scripts/dev_tools/drm_copilot_tool.py'] = $true
            $result = Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }
            $result.ExitCode | Should -Be 6
            $result.Error | Should -BeExactly ("PRODUCT_RENAME_MOVE_FAILED: scripts/dev_tools/drm_copilot_tool.py -> scripts/dev_tools/drm_harness_tool.py`n" +
                "applied: packages/discovery-runtime/src/drm_copilot_discovery -> packages/discovery-runtime/src/drm_harness_discovery`n")
        }

        It 'exits 6 when a store write fails and when a directory creation fails' {
            $script:World.FailWrite = $true
            (Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }).Error | Should -Match '\APRODUCT_RENAME_WRITE_FAILED: packages/'
            $script:World = Get-TestWorld
            $script:World.FailEnsure = $true
            $result = Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }
            $result.ExitCode | Should -Be 6
            $result.Error | Should -Match '\APRODUCT_RENAME_WRITE_FAILED: packages/discovery-runtime/src: '
        }

        It 'does not write a file whose bytes do not change' {
            $script:World = Get-TestWorld -File @{ 'scripts/dev_tools/plain.py' = "x = 1`n" }
            $null = Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }
            $script:World.Writes | Should -Not -Contain 'scripts/dev_tools/plain.py'
        }

        It 'leaves X1 to X7 paths unwritten and unmoved' {
            $script:World = Get-TestWorld -File @{
                '.dev/completed/drm-copilot-x/a.md'                          = "drm-copilot`n"
                '.dev/active/0200-closed/issue.md'                           = "- Issue: #200`n"
                '.dev/active/0200-closed/drm-copilot.md'                     = "drm-copilot`n"
                '.dev/epics/drm-harness-rename/drm-copilot.md'               = "drm-copilot`n"
                '.dev/active/1250-drm-harness-rename-tool-and-guard/plan.md' = "drm-copilot`n"
                'scripts/product-rename/drm-copilot.md'                      = "drm-copilot`n"
                'poetry.lock'                                                = "drm-copilot`n"
                'tests/scripts/dev_tools/slug.py'                            = "url = 'drmoisan/drm-copilot'`n"
            }
            $script:World.GhResult['200'] = [pscustomobject]@{ ExitCode = 0; Output = '{"state":"CLOSED"}' }
            foreach ($surface in 'residual', 'python') { $null = Invoke-Tool -Arguments @{ Surface = $surface; Apply = $true } }
            $touched = @($script:World.Log | Where-Object { $_ -match 'completed|0200-closed|epics|1250-|product-rename|poetry.lock|slug.py' })
            $touched | Should -BeNullOrEmpty
            Get-Text -Path 'tests/scripts/dev_tools/slug.py' | Should -BeExactly "url = 'drmoisan/drm-copilot'`n"
        }

        It 'reports a directory unit of another surface as deferred-to-owner and does not move it' {
            $script:World = Get-TestWorld -File @{ 'extensions/drm-copilot/resources/claude/a.md' = "drm-copilot`n" }
            $result = Invoke-Tool -Arguments @{ Surface = 'harness'; Apply = $true }
            (Get-Section -Report $result.Report -Heading '## Path Renames') | Should -Match ([regex]::Escape('| extensions/drm-copilot | extensions/drm-harness | directory | deferred-to-owner:extension |'))
            @($script:World.Log | Where-Object { $_.StartsWith('mv ') }) | Should -BeNullOrEmpty
        }

        It 'writes no file of another surface for a surface without follow-through' {
            $script:World = Get-TestWorld -File @{ 'docs/ref.md' = "extensions/drm-copilot drm_copilot_discovery`n" }
            $null = Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }
            @($script:World.Writes | Where-Object { -not ($_.StartsWith('scripts/dev_tools/') -or $_.StartsWith('packages/discovery-runtime/')) }) | Should -BeNullOrEmpty
        }
    }

    Context 'Reference scope' {
        It 'applies only the extension pairs, keeps other tokens, renames nothing, and reports only cross-surface rows' {
            $script:World = Get-TestWorld -File @{
                'docs/ref.md'                     = "see extensions/drm-copilot/ and drm_copilot`n"
                'docs/span.md'                    = "extensions/drm-copilot/discovery`n"
                '.dev/completed/0001-x/a.md'      = "extensions/drm-copilot`n"
                'scripts/product-rename/notes.md' = "extensions/drm-copilot`n"
            }
            $result = Invoke-Tool -Arguments @{ Surface = 'extension'; ReferenceScope = $true; Apply = $true }
            $result.ExitCode | Should -Be 0
            Get-Text -Path 'docs/ref.md' | Should -BeExactly "see extensions/drm-harness/ and drm_copilot`n"
            Get-Text -Path 'docs/span.md' | Should -BeExactly "extensions/drm-copilot/discovery`n"
            Get-Text -Path '.dev/completed/0001-x/a.md' | Should -BeExactly "extensions/drm-copilot`n"
            Get-Text -Path 'scripts/product-rename/notes.md' | Should -BeExactly "extensions/drm-copilot`n"
            @($script:World.Log | Where-Object { $_.StartsWith('mv ') }) | Should -BeNullOrEmpty
            $result.Report | Should -Match '(?m)^- Scope: reference$'
            (Get-Section -Report $result.Report -Heading '## Files').Trim() | Should -BeExactly 'None.'
            (Get-Section -Report $result.Report -Heading '## Path Renames').Trim() | Should -BeExactly 'None.'
            (Get-Section -Report $result.Report -Heading '## Cross-Surface References') | Should -Match ([regex]::Escape('| docs/ref.md | residual | `extensions/drm-copilot` | 1 |'))
            @($script:World.Writes) | Should -Be @('docs/ref.md')
        }
    }

    Context 'Cross-Child Contracts' {
        It 'X-3: carries <Form> in a residual file with the extension folder move' -ForEach $script:PairRows {
            $script:World = Get-TestWorld -File @{ 'docs/ref.md' = "path $Form`n" }
            $dry = Invoke-Tool -Arguments @{ Surface = 'extension'; DryRun = $true }
            (Get-Section -Report $dry.Report -Heading '## Cross-Surface References') | Should -Match ([regex]::Escape("| docs/ref.md | residual | ``$(ConvertTo-Cell -Value $Form)`` | 1 |"))
            (Get-Section -Report $dry.Report -Heading '## Path Renames') | Should -Match ([regex]::Escape('| extensions/drm-copilot | extensions/drm-harness | directory | planned |'))
            $script:World = Get-TestWorld -File @{ 'docs/ref.md' = "path $Form`n" }
            $null = Invoke-Tool -Arguments @{ Surface = 'extension'; Apply = $true }
            Get-Text -Path 'docs/ref.md' | Should -BeExactly "path $Target`n"
            $script:World.Log | Should -Contain 'mv extensions/drm-copilot extensions/drm-harness'
        }

        It 'X-4: leaves <Path> out of the report and unwritten in dry run, apply, and reference scope' -ForEach $script:X4Rows {
            foreach ($arguments in @(@{ Surface = 'extension' }, @{ Surface = 'extension'; Apply = $true }, @{ Surface = 'extension'; ReferenceScope = $true; Apply = $true }, @{ Surface = 'residual'; Apply = $true })) {
                $script:World = Get-TestWorld -File @{ $Path = "drm-copilot extensions/drm-copilot`n" }
                $result = Invoke-Tool -Arguments $arguments
                $result.ExitCode | Should -Be 0
                $result.Report | Should -Not -Match ([regex]::Escape("| $Path |"))
                $script:World.Writes | Should -Not -Contain $Path
            }
        }

        It 'X-1: keeps every unqualified fixture span 1 to 14 after an apply' {
            $text = (@(Get-ProductRenameSpecSpan | Where-Object { $_.Number -le 14 } | ForEach-Object { $_.Value }) -join "`n") + "`n"
            $script:World = Get-TestWorld -File @{ 'docs/spans.md' = $text }
            $null = Invoke-Tool -Arguments @{ Surface = 'residual'; Apply = $true }
            Get-Text -Path 'docs/spans.md' | Should -BeExactly $text
            $script:World.Writes | Should -Not -Contain 'docs/spans.md'
        }

        It 'X-8: excludes an unbound folder and a failed lookup, and leaves their files unwritten' {
            $script:World = Get-TestWorld -File @{
                '.dev/active/0300-nobind/plan.md' = "drm-copilot`n"
                '.dev/active/0400-x/issue.md'     = "- Issue: #77`n"
                '.dev/active/0400-x/plan.md'      = "drm-copilot`n"
            }
            $script:World.GhResult['77'] = [pscustomobject]@{ ExitCode = 1; Output = '' }
            $result = Invoke-Tool -Arguments @{ Surface = 'residual'; Apply = $true }
            $folders = Get-Section -Report $result.Report -Heading '## .dev/active Folders'
            $folders | Should -Match ([regex]::Escape('| 0300-nobind | - | UNRESOLVED | exclude | unresolved |'))
            $folders | Should -Match ([regex]::Escape('| 0400-x | #77 | LOOKUP_FAILED | exclude | lookup-failed |'))
            $script:World.Writes | Should -Not -Contain '.dev/active/0300-nobind/plan.md'
            $script:World.Writes | Should -Not -Contain '.dev/active/0400-x/plan.md'
            @($script:World.GhArgs | ForEach-Object { $_[2] }) | Should -Be @('77', '100')
        }
    }
}
