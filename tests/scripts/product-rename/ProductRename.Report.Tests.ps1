Set-StrictMode -Version Latest

# Unit suite for scripts/product-rename/ProductRename.Report.psm1 (issue #1250).
#
# Every case renders in-memory inputs; the advisory rows come from the spec-table fixture
# ProductRename.SpecTables.ps1 (decision TG-D19). No case reads a committed data file.

BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.SpecTables.ps1')
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename/ProductRename.Mapping.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename/ProductRename.Report.psm1') -Force -ErrorAction Stop
    $script:Advisories = @((Get-ProductRenameSpecSurfaceObject).hash_coupled_advisories | ForEach-Object { [pscustomobject]@{ Path = $_.path; Owner = $_.owner; Note = $_.note } })
    $script:Headings = @('# Product Rename Report', '## Summary', '## Files', '## Path Renames', '## .dev/active Folders', '## Skipped Files', '## Cross-Surface References', '## Hash-Coupled Advisories', '## .dev Areas Outside D1a')

    function Get-FullReport {
        # A report input with rows in every section.
        $detailB = [ordered]@{ 'drm-copilot' = 2; 'drmcopilot' = 1 }
        return @{
            Mode = 'dry-run'; Surface = 'extension'; Scope = 'full-mapping'; MappingVersion = 1
            Files        = @(
                [pscustomobject]@{ Path = 'b.md'; Surface = 'extension'; Detail = $detailB }
                [pscustomobject]@{ Path = 'B.md'; Surface = 'extension'; Detail = [ordered]@{ 'drmCopilot' = 1 } }
                [pscustomobject]@{ Path = 'a.md'; Surface = 'extension'; Detail = [ordered]@{ 'DRM Copilot' = 1 } }
            )
            PathRenames  = @(
                [pscustomobject]@{ Old = 'extensions/drm-copilot'; New = 'extensions/drm-harness'; Unit = 'directory'; Status = 'planned' }
                [pscustomobject]@{ Old = 'docs/drmcopilot.md'; New = 'docs/drmharness.md'; Unit = 'file'; Status = 'applied' }
                [pscustomobject]@{ Old = 'packages/x/drm_copilot_discovery'; New = 'packages/x/drm_harness_discovery'; Unit = 'directory'; Status = 'deferred-to-owner:python' }
            )
            Folders      = @(
                [pscustomobject]@{ Folder = '0002-b'; Issue = [long]2; State = 'CLOSED'; Decision = 'exclude'; Reason = 'closed' }
                [pscustomobject]@{ Folder = '0001-a'; Issue = [long]1; State = 'OPEN'; Decision = 'include'; Reason = 'open' }
                [pscustomobject]@{ Folder = '0003-c'; Issue = $null; State = 'UNRESOLVED'; Decision = 'exclude'; Reason = 'unresolved' }
                [pscustomobject]@{ Folder = '0004-d'; Issue = [long]4; State = 'LOOKUP_FAILED'; Decision = 'exclude'; Reason = 'lookup-failed' }
                [pscustomobject]@{ Folder = '0005-e'; Issue = $null; State = 'MISMATCH'; Decision = 'exclude'; Reason = 'mismatch' }
            )
            Skipped      = @(
                [pscustomobject]@{ Path = 'img.png'; Reason = 'BINARY' }
                [pscustomobject]@{ Path = 'latin1.txt'; Reason = 'NOT_UTF8' }
                [pscustomobject]@{ Path = 'utf16.txt'; Reason = 'UNSUPPORTED_ENCODING' }
                [pscustomobject]@{ Path = 'link'; Reason = 'SYMLINK' }
            )
            CrossSurface = @(
                [pscustomobject]@{ Path = 'tests/a.py'; Owner = 'python'; Reference = 'extensions/drm-copilot'; Occurrences = 2 }
                [pscustomobject]@{ Path = 'tests/a.ps1'; Owner = 'residual'; Reference = 'extensions\drm-copilot'; Occurrences = 1 }
            )
            Advisories   = $script:Advisories
            DevAreas     = @([pscustomobject]@{ Area = '.dev/potential/'; Count = 3 }, [pscustomobject]@{ Area = '.dev/epics/'; Count = 0 })
        }
    }
}

Describe 'Format-ProductRenameReport' {
    BeforeAll {
        $script:Full = Format-ProductRenameReport -Report (Get-FullReport)
        $script:FullLines = $script:Full.Split("`n")
        $script:Empty = Format-ProductRenameReport -Report @{ Mode = 'apply'; Surface = 'python'; Scope = 'full-mapping'; MappingVersion = 3 }
    }

    It 'renders the nine sections in the order of ### Report Format' {
        $positions = @($script:Headings | ForEach-Object { [array]::IndexOf($script:FullLines, $_) })
        $positions | Should -Not -Contain -1
        for ($i = 1; $i -lt $positions.Count; $i++) { $positions[$i] | Should -BeGreaterThan $positions[$i - 1] }
    }

    It 'renders None. for each empty section' {
        $lines = $script:Empty.Split("`n")
        foreach ($heading in $script:Headings[2..8]) {
            $lines[[array]::IndexOf($lines, $heading) + 2] | Should -BeExactly 'None.' -Because "$heading is empty"
        }
    }

    It 'writes the four header lines with their values' {
        $script:FullLines[2..5] | Should -Be @('- Mode: dry-run', '- Surface: extension', '- Scope: full-mapping', '- Mapping version: 1')
        $reference = Format-ProductRenameReport -Report @{ Mode = 'dry-run'; Surface = 'all'; Scope = 'reference'; MappingVersion = 1 }
        $reference | Should -Match '(?m)^- Surface: all$'
        $reference | Should -Match '(?m)^- Scope: reference$'
    }

    It 'writes the six summary rows in spec order' {
        $start = [array]::IndexOf($script:FullLines, '## Summary')
        $script:FullLines[($start + 2)..($start + 9)] | Should -Be @(
            '| Metric | Value |', '| --- | --- |', '| Files changed | 3 |', '| Occurrences | 5 |', '| Path renames | 2 |',
            '| .dev/active folders included | 1 |', '| .dev/active folders excluded | 4 |', '| Skipped files | 4 |')
    }

    It 'lists files ordinally with the per-source detail in mapping order' {
        $script:Full | Should -Match ([regex]::Escape('| B.md | extension | 1 | `drmCopilot` x1 |'))
        $script:Full | Should -Match ([regex]::Escape('| b.md | extension | 3 | `drm-copilot` x2; `drmcopilot` x1 |'))
        $script:Full.IndexOf('| B.md |') | Should -BeLessThan $script:Full.IndexOf('| a.md |')
        $script:Full.IndexOf('| a.md |') | Should -BeLessThan $script:Full.IndexOf('| b.md |')
    }

    It 'renders path renames with Unit and the planned, applied, and deferred statuses' {
        $script:Full | Should -Match ([regex]::Escape('| extensions/drm-copilot | extensions/drm-harness | directory | planned |'))
        $script:Full | Should -Match ([regex]::Escape('| docs/drmcopilot.md | docs/drmharness.md | file | applied |'))
        $script:Full | Should -Match ([regex]::Escape('| directory | deferred-to-owner:python |'))
    }

    It 'renders a folder row for each state with #<N> or -' {
        $script:Full | Should -Match ([regex]::Escape('| 0001-a | #1 | OPEN | include | open |'))
        $script:Full | Should -Match ([regex]::Escape('| 0002-b | #2 | CLOSED | exclude | closed |'))
        $script:Full | Should -Match ([regex]::Escape('| 0003-c | - | UNRESOLVED | exclude | unresolved |'))
        $script:Full | Should -Match ([regex]::Escape('| 0004-d | #4 | LOOKUP_FAILED | exclude | lookup-failed |'))
        $script:Full | Should -Match ([regex]::Escape('| 0005-e | - | MISMATCH | exclude | mismatch |'))
    }

    It 'renders skipped rows for each reason' {
        foreach ($reason in 'BINARY', 'NOT_UTF8', 'UNSUPPORTED_ENCODING', 'SYMLINK') { $script:Full | Should -Match "\| $reason \|" }
    }

    It 'renders cross-surface rows with owner, reference, and count, a backslash as an entity' {
        $script:Full | Should -Match ([regex]::Escape('| tests/a.py | python | `extensions/drm-copilot` | 2 |'))
        $script:Full | Should -Match ([regex]::Escape('| tests/a.ps1 | residual | `extensions&#92;drm-copilot` | 1 |'))
    }

    It 'renders the hash-coupled advisories and the .dev areas' {
        foreach ($advisory in $script:Advisories) { $script:Full | Should -Match ([regex]::Escape("| $($advisory.Path) | $($advisory.Owner) | $($advisory.Note) |")) }
        $script:Full | Should -Match ([regex]::Escape('| .dev/potential/ | 3 |'))
        $script:Full | Should -Match ([regex]::Escape('| .dev/epics/ | 0 |'))
    }

    It 'uses LF endings with exactly one trailing newline' {
        $script:Full.Contains("`r") | Should -BeFalse
        $script:Full.EndsWith("`n") | Should -BeTrue
        $script:Full.EndsWith("`n`n") | Should -BeFalse
    }

    It 'holds no drive letter, leading / path, backslash, host name, user name, or timestamp' {
        $script:Full | Should -Not -Match '[A-Za-z]:[\\/]'
        $script:Full | Should -Not -Match '(?m)(^|[\s|`(])/[A-Za-z]'
        $script:Full.Contains('\') | Should -BeFalse
        $script:Full | Should -Not -Match '\d{4}-\d{2}-\d{2}T\d{2}'
        $script:Full.Contains([System.Environment]::MachineName) | Should -BeFalse
        $script:Full.Contains([System.Environment]::UserName) | Should -BeFalse
    }

    It 'renders the same text for the same input' {
        Format-ProductRenameReport -Report (Get-FullReport) | Should -BeExactly $script:Full
    }

    It 'escapes a pipe inside a cell' {
        $text = Format-ProductRenameReport -Report @{ Mode = 'dry-run'; Surface = 'all'; Scope = 'full-mapping'; MappingVersion = 1; Skipped = @([pscustomobject]@{ Path = 'a|b'; Reason = 'BINARY' }) }
        $text | Should -Match ([regex]::Escape('| a&#124;b | BINARY |'))
    }

    It 'accepts a pscustomobject input' {
        $text = Format-ProductRenameReport -Report ([pscustomobject]@{ Mode = 'dry-run'; Surface = 'all'; Scope = 'full-mapping'; MappingVersion = 1; Files = $null })
        $text | Should -Match '(?m)^- Mode: dry-run$'
    }
}

Describe 'Guard output and findings' {
    It 'formats finding lines sorted by path, line, then column, then the findings summary' {
        $findings = @(
            [pscustomobject]@{ Path = 'b.md'; Line = 1; Column = 1; Token = 'drm-copilot'; Surface = 'residual' }
            [pscustomobject]@{ Path = 'a.md'; Line = 10; Column = 1; Token = 'drm-copilot'; Surface = 'python' }
            [pscustomobject]@{ Path = 'a.md'; Line = 2; Column = 7; Token = 'drmcopilot'; Surface = 'python' }
            [pscustomobject]@{ Path = 'a.md'; Line = 2; Column = 3; Token = 'DRM Copilot'; Surface = 'python' }
        )
        Format-ProductRenameGuardOutput -Finding $findings -Enforced @('python', 'extension') -Full | Should -Be @(
            'a.md:2:3: DRM Copilot (python)', 'a.md:2:7: drmcopilot (python)', 'a.md:10:1: drm-copilot (python)', 'b.md:1:1: drm-copilot (residual)',
            'PRODUCT_RENAME_GUARD_FINDINGS: 4 findings in 2 files; enforced=extension,python; full=true')
    }

    It 'formats the pass line with no markers' {
        Format-ProductRenameGuardOutput -Finding @() -Enforced @() | Should -Be @('PRODUCT_RENAME_GUARD_PASS: enforced=none; full=false')
    }

    It 'computes 1-based line and character column, the same for CRLF and LF' {
        $mapping = ConvertFrom-ProductRenameMappingJson -JsonText (Get-ProductRenameSpecMappingJson)
        $lf = Get-ProductRenameGuardFinding -Text ("x`n" + [char]0xE9 + "drm-copilot drmcopilotext`n") -Path 'a.md' -Surface 'residual' -Mapping $mapping
        $crlf = Get-ProductRenameGuardFinding -Text ("x`r`n" + [char]0xE9 + "drm-copilot drmcopilotext`r`n") -Path 'a.md' -Surface 'residual' -Mapping $mapping
        @($lf | ForEach-Object { "$($_.Line):$($_.Column):$($_.Token)" }) | Should -Be @('2:2:drm-copilot', '2:14:drmcopilotext')
        @($crlf | ForEach-Object { "$($_.Line):$($_.Column):$($_.Token)" }) | Should -Be @('2:2:drm-copilot', '2:14:drmcopilotext')
    }

    It 'finds tokens on several lines' {
        $mapping = ConvertFrom-ProductRenameMappingJson -JsonText (Get-ProductRenameSpecMappingJson)
        $found = Get-ProductRenameGuardFinding -Text ("drm-copilot`n`nnone`n  DrmCopilot") -Path 'a.md' -Surface 'python' -Mapping $mapping
        @($found | ForEach-Object { "$($_.Line):$($_.Column):$($_.Token):$($_.Surface)" }) | Should -Be @('1:1:drm-copilot:python', '4:3:DrmCopilot:python')
    }
}

Describe 'Named errors' {
    It 'maps <Code> to exit <Exit>' -ForEach @(
        @{ Code = 'PRODUCT_RENAME_GUARD_FINDINGS'; Exit = 1 }
        @{ Code = 'PRODUCT_RENAME_USAGE_INVALID'; Exit = 2 }
        @{ Code = 'PRODUCT_RENAME_SURFACE_UNKNOWN'; Exit = 2 }
        @{ Code = 'PRODUCT_RENAME_SURFACE_NOT_INVOCABLE'; Exit = 2 }
        @{ Code = 'PRODUCT_RENAME_REPORT_PATH_INVALID'; Exit = 2 }
        @{ Code = 'PRODUCT_RENAME_MARKER_INVALID'; Exit = 2 }
        @{ Code = 'PRODUCT_RENAME_MAPPING_INVALID'; Exit = 3 }
        @{ Code = 'PRODUCT_RENAME_SURFACES_INVALID'; Exit = 3 }
        @{ Code = 'PRODUCT_RENAME_SURFACE_COLLISION'; Exit = 4 }
        @{ Code = 'PRODUCT_RENAME_TREE_DIRTY'; Exit = 5 }
        @{ Code = 'PRODUCT_RENAME_MOVE_FAILED'; Exit = 6 }
        @{ Code = 'PRODUCT_RENAME_WRITE_FAILED'; Exit = 6 }
        @{ Code = 'PRODUCT_RENAME_GIT_FAILED'; Exit = 7 }
    ) {
        Get-ProductRenameExitCode -Code $Code | Should -Be $Exit
    }

    It 'writes every line of a named error and returns its exit code' {
        $writer = [System.IO.StringWriter]::new()
        $record = $null
        try { throw (New-ProductRenameError -Code 'PRODUCT_RENAME_MOVE_FAILED' -Detail 'a -> b' -Line @('PRODUCT_RENAME_MOVE_FAILED: a -> b', 'applied: c -> d')) } catch { $record = $_ }
        Write-ProductRenameNamedError -ErrorRecord $record -Writer $writer | Should -Be 6
        $writer.ToString().Replace("`r`n", "`n") | Should -BeExactly "PRODUCT_RENAME_MOVE_FAILED: a -> b`napplied: c -> d`n"
    }

    It 'rethrows an error that is not a named error' {
        $record = $null
        try { throw 'plain failure' } catch { $record = $_ }
        { Write-ProductRenameNamedError -ErrorRecord $record -Writer ([System.IO.StringWriter]::new()) } | Should -Throw 'plain failure'
    }
}
