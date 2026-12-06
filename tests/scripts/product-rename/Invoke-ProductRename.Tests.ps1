Set-StrictMode -Version Latest

# Unit suite for scripts/product-rename/Invoke-ProductRename.ps1 (issue #1250): parameters, exit codes,
# named errors, issue lookups, dry-run behavior, and the default seams.
#
# The script is dot-sourced, so its guard skips the run and only the functions are defined. Invoke-GitExe
# and Invoke-GhExe are mocked with their production parameter names over an in-memory test world whose
# data files are serialized from the spec-table fixture ProductRename.SpecTables.ps1 (rule R5); no case
# reads a committed data file, starts a process, or writes a file. Apply, reference-scope, and contract
# cases are in Invoke-ProductRename.Apply.Tests.ps1.

BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.SpecTables.ps1')
    $script:ScriptPath = Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename/Invoke-ProductRename.ps1'
    . $script:ScriptPath

    $script:BaseFile = @{
        'docs/guide.md'                                             = "drm-copilot guide`n"
        'scripts/dev_tools/drm_copilot_tool.py'                     = "import drm_copilot`n"
        'packages/discovery-runtime/src/drm_copilot_discovery/a.py' = "x = 'drmcopilot'`n"
        'extensions/drm-copilot/package.json'                       = '{"name":"drm-copilot"}'
        '.dev/active/0100-open/issue.md'                            = "- Issue: #100`n"
        '.dev/active/0100-open/plan.md'                             = "drm-copilot`n"
        '.dev/active/0200-closed/issue.md'                          = "- Issue: #200`n"
        '.dev/active/0200-closed/plan.md'                           = "drm-copilot`n"
    }

    function Get-TestWorld {
        param([hashtable] $Extra = @{}, [string] $MappingJson = (Get-ProductRenameSpecMappingJson), [string] $SurfaceJson = (Get-ProductRenameSpecSurfaceJson), [hashtable] $Mode = @{})
        $files = @{}
        foreach ($key in $script:BaseFile.Keys) { $files[$key] = $script:BaseFile[$key] }
        foreach ($key in $Extra.Keys) { $files[$key] = $Extra[$key] }
        $world = Get-ProductRenameTestWorld -File $files -Mode $Mode -MappingJson $MappingJson -SurfaceJson $SurfaceJson
        $world.GhResult['200'] = [pscustomobject]@{ ExitCode = 0; Output = '{"state":"CLOSED"}' }
        return $world
    }

    function Invoke-Tool {
        param([hashtable] $Arguments = @{})
        $writer = [System.IO.StringWriter]::new()
        $result = Invoke-ProductRename @Arguments -Store $script:World.Store -ErrorWriter $writer
        return [pscustomobject]@{ ExitCode = $result.ExitCode; Report = $result.Report; Error = $writer.ToString().Replace("`r`n", "`n") }
    }

    function Get-Section {
        param([string] $Report, [string] $Heading)
        $lines = $Report.Split("`n")
        $start = [array]::IndexOf($lines, $Heading)
        $end = $start + 1
        while ($end -lt $lines.Count -and -not $lines[$end].StartsWith('## ')) { $end++ }
        return ($lines[($start + 1)..($end - 1)] -join "`n")
    }
}

Describe 'Invoke-ProductRename.ps1' {
    BeforeAll {
        Mock Invoke-GitExe { Invoke-ProductRenameTestGit -World $script:World -GitArgs $GitArgs }
        Mock Invoke-GhExe { Invoke-ProductRenameTestGh -World $script:World -GhArgs $GhArgs }
    }

    BeforeEach {
        $script:World = Get-TestWorld
    }

    Context 'Parameter rules and exit codes' {
        It 'gives <Code> (exit <Exit>) for <Case>' -ForEach @(
            @{ Case = '-DryRun with -Apply'; Arguments = @{ DryRun = $true; Apply = $true; Surface = 'python' }; Code = 'PRODUCT_RENAME_USAGE_INVALID'; Exit = 2 }
            @{ Case = '-Apply without -Surface'; Arguments = @{ Apply = $true }; Code = 'PRODUCT_RENAME_USAGE_INVALID'; Exit = 2 }
            @{ Case = '-ReferenceScope without -Surface'; Arguments = @{ ReferenceScope = $true }; Code = 'PRODUCT_RENAME_USAGE_INVALID'; Exit = 2 }
            @{ Case = '-Repository owner'; Arguments = @{ Repository = 'owner' }; Code = 'PRODUCT_RENAME_USAGE_INVALID'; Exit = 2 }
            @{ Case = '-Repository a/b/c'; Arguments = @{ Repository = 'a/b/c' }; Code = 'PRODUCT_RENAME_USAGE_INVALID'; Exit = 2 }
            @{ Case = '-Surface tool'; Arguments = @{ Surface = 'tool' }; Code = 'PRODUCT_RENAME_SURFACE_NOT_INVOCABLE'; Exit = 2 }
            @{ Case = '-Surface runbook'; Arguments = @{ Surface = 'runbook' }; Code = 'PRODUCT_RENAME_SURFACE_NOT_INVOCABLE'; Exit = 2 }
            @{ Case = '-Surface Python (case-sensitive)'; Arguments = @{ Surface = 'Python' }; Code = 'PRODUCT_RENAME_SURFACE_UNKNOWN'; Exit = 2 }
            @{ Case = '-Surface docs'; Arguments = @{ Surface = 'docs' }; Code = 'PRODUCT_RENAME_SURFACE_UNKNOWN'; Exit = 2 }
            @{ Case = 'an absolute -ReportPath'; Arguments = @{ ReportPath = '/abs/report.md' }; Code = 'PRODUCT_RENAME_REPORT_PATH_INVALID'; Exit = 2 }
            @{ Case = 'a drive-qualified -ReportPath'; Arguments = @{ ReportPath = 'C:/report.md' }; Code = 'PRODUCT_RENAME_REPORT_PATH_INVALID'; Exit = 2 }
            @{ Case = 'a -ReportPath with a backslash'; Arguments = @{ ReportPath = 'docs\report.md' }; Code = 'PRODUCT_RENAME_REPORT_PATH_INVALID'; Exit = 2 }
            @{ Case = 'a -ReportPath with a .. segment'; Arguments = @{ ReportPath = 'docs/../report.md' }; Code = 'PRODUCT_RENAME_REPORT_PATH_INVALID'; Exit = 2 }
        ) {
            $result = Invoke-Tool -Arguments $Arguments
            $result.ExitCode | Should -Be $Exit
            $result.Error | Should -Match "\A${Code}: [^`n]+`n\z"
            $result.Report | Should -BeNullOrEmpty
            $script:World.GhArgs.Count | Should -Be 0
        }

        It 'exits 3 for an invalid mapping file' {
            $script:World = Get-TestWorld -MappingJson '{'
            $result = Invoke-Tool
            $result.ExitCode | Should -Be 3
            $result.Error | Should -Match '\APRODUCT_RENAME_MAPPING_INVALID: JSON: '
        }

        It 'exits 3 for an invalid surface file' {
            $object = Get-ProductRenameSpecSurfaceObject
            $object.schema_version = 2
            $script:World = Get-TestWorld -SurfaceJson (Get-ProductRenameSpecSurfaceJson -Object $object)
            $result = Invoke-Tool -Arguments @{ Surface = 'python' }
            $result.ExitCode | Should -Be 3
            $result.Error | Should -Match '\APRODUCT_RENAME_SURFACES_INVALID: S1: '
        }

        It 'exits 4 with one line per colliding path outside the selected surface' {
            $object = Get-ProductRenameSpecSurfaceObject
            foreach ($index in 3, 6) { $object.surfaces[$index].include = [string[]]@($object.surfaces[$index].include) + 'docs/**' }
            $script:World = Get-TestWorld -SurfaceJson (Get-ProductRenameSpecSurfaceJson -Object $object) -Extra @{ 'docs/other.md' = 'x' }
            $result = Invoke-Tool -Arguments @{ Surface = 'python' }
            $result.ExitCode | Should -Be 4
            $result.Error | Should -BeExactly "PRODUCT_RENAME_SURFACE_COLLISION: docs/guide.md: harness, release`nPRODUCT_RENAME_SURFACE_COLLISION: docs/other.md: harness, release`n"
        }

        It 'exits 7 when <Command> fails' -ForEach @(@{ Command = 'ls-files -z' }, @{ Command = 'ls-files -s -z' }) {
            $script:World.FailGit[$Command] = $true
            $result = Invoke-Tool -Arguments @{ Surface = 'python' }
            $result.ExitCode | Should -Be 7
            $result.Error | Should -Match '\APRODUCT_RENAME_GIT_FAILED: '
        }

        It 'exits 7 when git status fails in apply mode' {
            $script:World.FailGit['status --porcelain=v1 -z'] = $true
            (Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }).ExitCode | Should -Be 7
        }

        It 'exits 5 for a dirty tree before any write and before any gh call' {
            $script:World.Status = " M docs/guide.md$([char]0)"
            $result = Invoke-Tool -Arguments @{ Surface = 'python'; Apply = $true }
            $result.ExitCode | Should -Be 5
            $result.Error | Should -Match '\APRODUCT_RENAME_TREE_DIRTY: '
            $script:World.Writes.Count | Should -Be 0
            $script:World.GhArgs.Count | Should -Be 0
        }
    }

    Context 'Dry run' {
        It 'is the default mode with neither switch and performs the issue lookups' {
            $result = Invoke-Tool
            $result.ExitCode | Should -Be 0
            $result.Report | Should -Match '(?m)^- Mode: dry-run$'
            $result.Report | Should -Match '(?m)^- Surface: all$'
            $script:World.GhArgs.Count | Should -Be 2
        }

        It 'reports every invocable surface without -Surface' {
            $files = Get-Section -Report (Invoke-Tool).Report -Heading '## Files'
            $files | Should -Match ([regex]::Escape('| docs/guide.md | residual | 1 |'))
            $files | Should -Match ([regex]::Escape('| scripts/dev_tools/drm_copilot_tool.py | python | 1 |'))
            $files | Should -Match ([regex]::Escape('| extensions/drm-copilot/package.json | extension | 1 |'))
            $files | Should -Match ([regex]::Escape('| .dev/active/0100-open/plan.md | residual | 1 |'))
            $files | Should -Not -Match '0200-closed'
        }

        It 'produces byte-identical reports on two runs' {
            $first = (Invoke-Tool -Arguments @{ Surface = 'python' }).Report
            $script:World = Get-TestWorld
            (Invoke-Tool -Arguments @{ Surface = 'python' }).Report | Should -BeExactly $first
        }

        It 'records zero store writes and zero git mv' {
            $null = Invoke-Tool -Arguments @{ Surface = 'python'; DryRun = $true }
            $script:World.Log.Count | Should -Be 0
            Should -Invoke Invoke-GitExe -Exactly -Times 0 -ParameterFilter { $GitArgs[0] -ceq 'mv' }
        }

        It 'records zero store writes and zero git mv for -Apply -WhatIf' {
            $writer = [System.IO.StringWriter]::new()
            $result = Invoke-ProductRename -Surface python -Apply -WhatIf -Store $script:World.Store -ErrorWriter $writer
            $result.ExitCode | Should -Be 0
            $script:World.Log.Count | Should -Be 0
        }

        It 'lists the .dev/active folders with and without -Surface' {
            foreach ($arguments in @(@{}, @{ Surface = 'python' })) {
                $script:World = Get-TestWorld
                $folders = Get-Section -Report (Invoke-Tool -Arguments $arguments).Report -Heading '## .dev/active Folders'
                $folders | Should -Match ([regex]::Escape('| 0100-open | #100 | OPEN | include | open |'))
                $folders | Should -Match ([regex]::Escape('| 0200-closed | #200 | CLOSED | exclude | closed |'))
            }
        }

        It 'reports the skip reasons' {
            $script:World = Get-TestWorld -Extra @{
                'docs/img.bin'   = [byte[]](0x64, 0x00, 0x63)
                'docs/utf16.txt' = [byte[]](0xFF, 0xFE, 0x64, 0x00)
                'docs/latin.txt' = [byte[]](0x64, 0xE9, 0x28)
                'docs/link'      = 'target'
            } -Mode @{ 'docs/link' = '120000' }
            $skipped = Get-Section -Report (Invoke-Tool -Arguments @{ Surface = 'residual' }).Report -Heading '## Skipped Files'
            $skipped | Should -Match ([regex]::Escape('| docs/img.bin | BINARY |'))
            $skipped | Should -Match ([regex]::Escape('| docs/utf16.txt | UNSUPPORTED_ENCODING |'))
            $skipped | Should -Match ([regex]::Escape('| docs/latin.txt | NOT_UTF8 |'))
            $skipped | Should -Match ([regex]::Escape('| docs/link | SYMLINK |'))
        }

        It 'writes the report through the store at a valid -ReportPath, not to the output, and does not rewrite that path' {
            $script:World = Get-TestWorld -Extra @{ 'docs/report.md' = "drm-copilot old report`n" }
            $result = Invoke-Tool -Arguments @{ Surface = 'residual'; ReportPath = 'docs/report.md' }
            $result.ExitCode | Should -Be 0
            $result.Report | Should -BeNullOrEmpty
            $written = [System.Text.Encoding]::UTF8.GetString($script:World.Data['docs/report.md'])
            $written | Should -Match '\A# Product Rename Report'
            $written | Should -Not -Match ([regex]::Escape('| docs/report.md |'))
            @($script:World.Writes) | Should -Be @('docs/report.md')
        }

        It 'exits 6 when the report write fails' {
            $script:World.FailWrite = $true
            $result = Invoke-Tool -Arguments @{ ReportPath = 'docs/report.md' }
            $result.ExitCode | Should -Be 6
            $result.Error | Should -Match '\APRODUCT_RENAME_WRITE_FAILED: docs/report.md: '
        }
    }

    Context 'Issue lookups (X-8)' {
        It 'maps each lookup result to its folder state' {
            $script:World = Get-TestWorld -Extra @{
                '.dev/active/0301-a/issue.md' = "- Issue: #301`n"
                '.dev/active/0302-b/issue.md' = "- Issue: #302`n"
                '.dev/active/0303-c/issue.md' = "- Issue: #303`n"
                '.dev/active/0304-d/issue.md' = "- Issue: #304`n"
            }
            $script:World.GhResult['301'] = [pscustomobject]@{ ExitCode = 1; Output = '' }
            $script:World.GhResult['302'] = [pscustomobject]@{ ExitCode = 0; Output = '' }
            $script:World.GhResult['303'] = [pscustomobject]@{ ExitCode = 0; Output = 'not json' }
            $script:World.GhResult['304'] = [pscustomobject]@{ ExitCode = 0; Output = '{"state":"MERGED"}' }
            $result = Invoke-Tool
            $result.ExitCode | Should -Be 0
            foreach ($folder in '0301-a', '0302-b', '0303-c', '0304-d') {
                $result.Report | Should -Match ([regex]::Escape("| $folder | #$($folder.Substring(1, 3)) | LOOKUP_FAILED | exclude | lookup-failed |"))
            }
        }

        It 'looks each issue up once, in ascending order, as an issue view argument list' {
            $script:World = Get-TestWorld -Extra @{ '.dev/active/0050-dup/issue.md' = "- Issue: #200`n"; '.dev/active/0900-z/issue.md' = "- Issue: #9`n" }
            $null = Invoke-Tool
            @($script:World.GhArgs | ForEach-Object { $_ -join ' ' }) | Should -Be @('issue view 9 --json state', 'issue view 100 --json state', 'issue view 200 --json state')
        }

        It 'appends --repo only when -Repository is given and never produces a mutating argument' {
            $null = Invoke-Tool -Arguments @{ Repository = 'octo/repo' }
            foreach ($ghArgs in $script:World.GhArgs) {
                @($ghArgs[0..4]) | Should -Be @('issue', 'view', $ghArgs[2], '--json', 'state')
                @($ghArgs[5..6]) | Should -Be @('--repo', 'octo/repo')
                foreach ($word in 'edit', 'comment', 'close', 'create', 'api') { $ghArgs | Should -Not -Contain $word }
            }
        }

        It 'names the bound number, not the folder number, and makes no gh call for an unbound folder' {
            $script:World = Get-TestWorld -Extra @{ '.dev/active/0400-x/issue.md' = "- Issue: #77`n"; '.dev/active/0500-nobind/plan.md' = "drm-copilot`n" }
            $result = Invoke-Tool
            $calls = @($script:World.GhArgs | ForEach-Object { $_[2] })
            $calls | Should -Contain '77'
            $calls | Should -Not -Contain '400'
            $calls | Should -Not -Contain '500'
            $result.Report | Should -Match ([regex]::Escape('| 0500-nobind | - | UNRESOLVED | exclude | unresolved |'))
        }
    }

    Context 'Default store selection' {
        It 'uses the default store when none is given' {
            Mock New-ProductRenameDefaultStore { $script:World.Store }
            $result = Invoke-ProductRename -Surface python -ErrorWriter ([System.IO.StringWriter]::new())
            $result.ExitCode | Should -Be 0
            Should -Invoke New-ProductRenameDefaultStore -Exactly -Times 1
        }
    }
}

Describe 'Invoke-ProductRename.ps1 default seams' {
    BeforeAll {
        function Invoke-TestCommandDouble {
            [CmdletBinding(PositionalBinding = $false)]
            [OutputType([string])]
            param([Parameter(ValueFromRemainingArguments = $true)] [string[]] $Rest)
            "args:$($Rest -join ' ')"
        }
    }

    It 'runs git in the repository root through the command double' {
        $result = Invoke-GitExe -GitArgs @('ls-files', '-z') -GitCommand 'Invoke-TestCommandDouble'
        $result.Output | Should -Match '^args:-C .+ ls-files -z$'
        $result.PSObject.Properties.Name | Should -Contain 'ExitCode'
    }

    It 'runs gh through the command double' {
        $result = Invoke-GhExe -GhArgs @('issue', 'view', '1', '--json', 'state') -GhCommand 'Invoke-TestCommandDouble'
        $result.Output | Should -BeExactly 'args:issue view 1 --json state'
    }

    It 'reads bytes through the default store and returns $null for a missing path' {
        $store = New-ProductRenameDefaultStore
        (& $store.ReadBytes 'scripts/product-rename/Invoke-ProductRename.ps1').Length | Should -BeGreaterThan 0
        & $store.ReadBytes 'scripts/product-rename/no-such-file.md' | Should -BeNullOrEmpty
        Get-ProductRenameRepositoryRoot | Should -Not -BeNullOrEmpty
    }
}
