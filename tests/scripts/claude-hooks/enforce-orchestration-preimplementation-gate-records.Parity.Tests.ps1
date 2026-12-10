#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Parity contracts of the records-only gate legs (issue #1296).

.DESCRIPTION
    Hashes and reads committed files only, located from $PSScriptRoot; no hook is loaded. The rows
    cover the byte identity and size of the four copies of
    enforce-orchestration-preimplementation-gate-records.ps1, its listing in both core.json pack
    manifests, and the guarded dot-source of the shared classifier. No row writes a file or
    starts a process.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:Leaf = 'enforce-orchestration-preimplementation-gate-records.ps1'
    $script:HookRoots = @(
        '.claude/hooks'
        '.codex/hooks'
        'extensions/drm-harness/resources/claude-customizations/.claude/hooks'
        'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks'
    )

    function Get-RecordsLegParityText {
        # Read one committed file as text.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return [string](Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot $RelativePath))
    }

    function Get-RecordsLegParityHash {
        # Hash one committed file.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return (Get-FileHash -LiteralPath (Join-Path $script:RepoRoot $RelativePath) -Algorithm SHA256).Hash
    }
}

Describe 'records-only gate leg parity contracts (issue #1296)' {
    It 'keeps the four copies of the preimplementation leg byte-identical and at most 500 lines' {
        # Arrange
        $copies = @($script:HookRoots | ForEach-Object { "$_/$($script:Leaf)" })

        # Act
        $hashes = @($copies | ForEach-Object { Get-RecordsLegParityHash -RelativePath $_ })
        $lineCounts = @($copies | ForEach-Object { @(Get-Content -LiteralPath (Join-Path $script:RepoRoot $_)).Count })

        # Assert
        $hashes.Count | Should -Be 4
        @($hashes | Select-Object -Unique).Count | Should -Be 1 -Because "every copy must equal .claude/hooks/$($script:Leaf)"
        @($lineCounts | Where-Object { $_ -gt 500 }).Count | Should -Be 0 -Because "each copy stays at or below 500 lines ($($lineCounts -join ', '))"
    }

    It 'lists <Entry> in the <Surface> core.json pack manifest' -ForEach @(
        @{ Surface = 'Claude'; Manifest = 'extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json'; Entry = '.claude/hooks/enforce-orchestration-preimplementation-gate-records.ps1' }
        @{ Surface = 'Codex'; Manifest = 'extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json'; Entry = '.codex/hooks/enforce-orchestration-preimplementation-gate-records.ps1' }
    ) {
        # Act
        $paths = @((Get-RecordsLegParityText -RelativePath $Manifest | ConvertFrom-Json).paths)

        # Assert
        @($paths | Where-Object { $_ -ceq $Entry }).Count | Should -Be 1 -Because "$Manifest lists $Entry once"
    }

    It 'dot-sources the shared classifier in the guarded form in the copy under <Root>' -ForEach @(
        @{ Root = '.claude/hooks' }
        @{ Root = '.codex/hooks' }
        @{ Root = 'extensions/drm-harness/resources/claude-customizations/.claude/hooks' }
        @{ Root = 'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks' }
    ) {
        # Arrange
        $guarded = "try { . (Join-Path `$PSScriptRoot 'hook-records-only-context.ps1') } catch { Add-HookDependencyFailure -Name 'hook-records-only-context.ps1' -ErrorRecord `$_ }"

        # Act
        $text = Get-RecordsLegParityText -RelativePath "$Root/$($script:Leaf)"

        # Assert
        $text.Contains($guarded) | Should -BeTrue -Because 'the shared classifier loads through the dependency guard'
        ([regex]::Matches($text, [regex]::Escape("'hook-records-only-context.ps1')"))).Count | Should -Be 1 -Because 'one dot-source of the shared classifier'
        $text | Should -Not -Match 'python' -Because 'the leg invokes no Python'
    }

    It 'keeps the bundle copy of <Leaf> byte-identical to the source' -ForEach @(
        @{ Leaf = 'enforce-model-routing-receipt-records.ps1' }
        @{ Leaf = 'enforce-model-routing-receipt.ps1' }
    ) {
        # Act
        $source = Get-RecordsLegParityHash -RelativePath ".claude/hooks/$Leaf"
        $bundle = Get-RecordsLegParityHash -RelativePath "extensions/drm-harness/resources/claude-customizations/.claude/hooks/$Leaf"

        # Assert
        $bundle | Should -Be $source -Because "the claude-customizations bundle copy of $Leaf equals .claude/hooks/$Leaf"
    }

    It 'lists the delegation leg once in the Claude core.json pack manifest' {
        # Act
        $paths = @((Get-RecordsLegParityText -RelativePath 'extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json' | ConvertFrom-Json).paths)

        # Assert
        @($paths | Where-Object { $_ -ceq '.claude/hooks/enforce-model-routing-receipt-records.ps1' }).Count | Should -Be 1
    }

    It 'loads the shared classifier and the development-docs module in the guarded form in the delegation leg' {
        # Act
        $text = Get-RecordsLegParityText -RelativePath '.claude/hooks/enforce-model-routing-receipt-records.ps1'
        $lineCount = @(Get-Content -LiteralPath (Join-Path $script:RepoRoot '.claude/hooks/enforce-model-routing-receipt-records.ps1')).Count

        # Assert
        $text.Contains("try { . (Join-Path `$PSScriptRoot 'hook-records-only-context.ps1') } catch { Add-HookDependencyFailure -Name 'hook-records-only-context.ps1' -ErrorRecord `$_ }") | Should -BeTrue
        $text | Should -Match 'DevelopmentDocsRoot\.psm1' -Because 'the leg imports the development-docs module'
        $text | Should -Match 'Add-HookDependencyFailure -Name ''DevelopmentDocsRoot\.psm1''' -Because 'the module import is guarded'
        $text | Should -Not -Match 'python' -Because 'the leg invokes no Python'
        $lineCount | Should -BeLessOrEqual 500
    }
}
