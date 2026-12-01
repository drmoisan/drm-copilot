#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Parity and seam-free contracts of the direct-merge leg of the epic merge gates (issue #1246).

.DESCRIPTION
    Reads repository files only, located from $PSScriptRoot with forward-slash relative paths, so
    the suite runs on a case-sensitive file system; no hook is loaded. The rows cover byte identity
    of the four leg copies, the two core.json listings, the guarded dot-source in both merge gates
    and their bundle copies, the 700-line bound of the leg, and the absence of a read primitive, an
    artifacts/ literal, and a quoted .ps1 or .psm1 literal from the leg (decision DEC-20, PD-1). No
    row writes a file or starts a process.
#>

BeforeAll {
    # The suite names the merge gates by file only and loads no hook; the baseline seam mocks keep
    # the epic-state isolation guard satisfied for the read seams those names bring into scope.
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
    if (Get-Command Get-ChildOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ChildOrchestratorCheckpointContent' -Surface 'Codex' }
    if (Get-Command Get-EpicOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicOrchestratorCheckpointContent' -Surface 'Codex' }
    if (Get-Command Get-ParallelOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ParallelOrchestratorCheckpointContent' -Surface 'Codex' }
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:ClaudeBundle = 'extensions/drm-copilot/resources/claude-customizations'
    $script:CodexBundle = 'extensions/drm-copilot/resources/codex-and-agents-customizations'
    $script:LegPath = '.claude/hooks/enforce-epic-merge-gate-direct.ps1'

    function Get-DirectLegParityText {
        # Read one repository file as text.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return [string](Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot $RelativePath))
    }

    function Get-DirectLegParityHash {
        # Hash one repository file.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return (Get-FileHash -LiteralPath (Join-Path $script:RepoRoot $RelativePath) -Algorithm SHA256).Hash
    }
}

AfterAll {
    Remove-Item -LiteralPath 'Function:\Get-DirectLegParityText' -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath 'Function:\Get-DirectLegParityHash' -ErrorAction SilentlyContinue
}

Describe 'direct-merge leg parity and seam-free contracts (#1246)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'keeps the four copies of the leg byte-identical (AC-4, AC-19)' {
        # Arrange
        $leaf = 'enforce-epic-merge-gate-direct.ps1'
        $paths = @(".claude/hooks/$leaf", ".codex/hooks/$leaf", "$($script:ClaudeBundle)/.claude/hooks/$leaf", "$($script:CodexBundle)/.codex/hooks/$leaf")

        # Act
        $hashes = @($paths | ForEach-Object { Get-DirectLegParityHash -RelativePath $_ } | Select-Object -Unique)

        # Assert
        $hashes.Count | Should -Be 1 -Because 'the four copies of the leg are byte-identical'
    }

    It 'lists <Path> in the <Pack> core pack manifest (CD-6)' -ForEach @(
        @{ Pack = 'claude-customizations'; Path = '.claude/hooks/enforce-epic-merge-gate-direct.ps1' }
        @{ Pack = 'codex-and-agents-customizations'; Path = '.codex/hooks/enforce-epic-merge-gate-direct.ps1' }
    ) {
        # Arrange
        $manifest = Get-DirectLegParityText -RelativePath "extensions/drm-copilot/resources/$Pack/pack-manifests/core.json" | ConvertFrom-Json

        # Act and Assert
        @($manifest.paths) -ccontains $Path | Should -BeTrue -Because "core.json of $Pack lists $Path"
    }

    It 'dot-sources the leg once, guarded, in <Path> (AC-4, PD-1)' -ForEach @(
        @{ Path = '.claude/hooks/enforce-epic-merge-gate.ps1' }
        @{ Path = 'extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate.ps1' }
        @{ Path = '.codex/hooks/enforce-epic-merge-gate.ps1' }
        @{ Path = 'extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate.ps1' }
    ) {
        # Arrange
        $expected = "try { . (Join-Path `$PSScriptRoot 'enforce-epic-merge-gate-direct.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-direct.ps1' -ErrorRecord `$_ }"
        $lines = @((Get-DirectLegParityText -RelativePath $Path) -split "`r?`n")

        # Act
        $guarded = @($lines | Where-Object { $_.Trim() -ceq $expected })
        $mentions = @($lines | Where-Object { $_.Contains('enforce-epic-merge-gate-direct.ps1') })

        # Assert
        $guarded.Count | Should -Be 1 -Because "$Path dot-sources the leg through one guarded line"
        $mentions.Count | Should -Be 1 -Because "$Path names the leg file only in that line"
    }

    It 'keeps the leg below 700 lines (AC-19)' {
        # Act
        $count = @((Get-DirectLegParityText -RelativePath $script:LegPath).TrimEnd("`n").Split("`n")).Count

        # Assert
        $count | Should -BeLessThan 700
    }

    It 'keeps <Token> out of the leg (DEC-20, PD-1)' -ForEach @(
        @{ Token = 'Get-Content' }
        @{ Token = 'ReadAllText' }
        @{ Token = 'ReadAllLines' }
        @{ Token = 'artifacts/' }
    ) {
        # Act
        $text = Get-DirectLegParityText -RelativePath $script:LegPath

        # Assert
        $text.IndexOf($Token, [System.StringComparison]::OrdinalIgnoreCase) | Should -Be -1 -Because "the leg does not contain $Token"
    }

    It 'holds no quoted string literal ending in .ps1 or .psm1 in the leg (DEC-20, PD-1)' {
        # Arrange
        $tokens = $null
        $errors = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseInput((Get-DirectLegParityText -RelativePath $script:LegPath), [ref] $tokens, [ref] $errors)

        # Act
        $literals = @($tokens | Where-Object { $_.Kind -in @('StringLiteral', 'StringExpandable', 'HereStringLiteral', 'HereStringExpandable') } | ForEach-Object { $_.Value } | Where-Object { $_ -match '\.psm?1$' })

        # Assert
        $errors | Should -BeNullOrEmpty
        $null -ne $ast | Should -BeTrue
        $literals | Should -BeNullOrEmpty -Because 'the leg names no script or module file'
    }

    It 'flags a quoted .ps1 literal in in-memory leg text (negative case)' {
        # Arrange
        $tokens = $null
        $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseInput("`$x = 'other.ps1'", [ref] $tokens, [ref] $errors)

        # Act
        $literals = @($tokens | Where-Object { $_.Kind -in @('StringLiteral', 'StringExpandable', 'HereStringLiteral', 'HereStringExpandable') } | ForEach-Object { $_.Value } | Where-Object { $_ -match '\.psm?1$' })

        # Assert
        $literals.Count | Should -Be 1
    }
}
