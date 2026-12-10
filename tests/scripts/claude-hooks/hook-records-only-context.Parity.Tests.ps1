#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Parity contracts of the shared records-only classifier (issue #1296).

.DESCRIPTION
    Hashes, reads, and parses committed files only, located from $PSScriptRoot; no hook is loaded.
    The rows cover the byte identity and size of the four copies of hook-records-only-context.ps1,
    its listing in both core.json pack manifests, the absence of Python and Poetry text, and the
    RecordsOnly prefix of every function and script-scope variable the file defines. No row writes
    a file or starts a process.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:Leaf = 'hook-records-only-context.ps1'
    $script:HookRoots = @(
        '.claude/hooks'
        '.codex/hooks'
        'extensions/drm-harness/resources/claude-customizations/.claude/hooks'
        'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks'
    )

    function Get-RecordsParityText {
        # Read one committed file as text.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return [string](Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot $RelativePath))
    }

    function Get-RecordsParityNameViolation {
        # Return each function name and script-scope variable name a script defines without the RecordsOnly marker.
        param([Parameter(Mandatory)] [string] $Text)
        $tokens = $null
        $errors = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseInput($Text, [ref] $tokens, [ref] $errors)
        $names = [System.Collections.Generic.List[string]]::new()
        foreach ($function in $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)) {
            if (-not $function.Name.Contains('-RecordsOnly')) { $names.Add($function.Name) }
        }
        foreach ($assignment in $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.AssignmentStatementAst] }, $true)) {
            $target = $assignment.Left
            if ($target -is [System.Management.Automation.Language.ConvertExpressionAst]) { $target = $target.Child }
            if ($target -is [System.Management.Automation.Language.VariableExpressionAst] -and $target.VariablePath.IsScript) {
                $name = $target.VariablePath.UserPath -replace '^script:', ''
                if (-not $name.StartsWith('RecordsOnly', [System.StringComparison]::Ordinal)) { $names.Add($name) }
            }
        }
        return @($names | ForEach-Object { [string]$_ })
    }
}

Describe 'hook-records-only-context.ps1 parity contracts (issue #1296)' {
    It 'keeps the four copies byte-identical and at most 500 lines' {
        # Arrange
        $copies = @($script:HookRoots | ForEach-Object { "$_/$($script:Leaf)" })

        # Act
        $hashes = @($copies | ForEach-Object { (Get-FileHash -LiteralPath (Join-Path $script:RepoRoot $_) -Algorithm SHA256).Hash })
        $lineCounts = @($copies | ForEach-Object { @(Get-Content -LiteralPath (Join-Path $script:RepoRoot $_)).Count })

        # Assert
        $hashes.Count | Should -Be 4
        @($hashes | Select-Object -Unique).Count | Should -Be 1 -Because "every copy must equal .claude/hooks/$($script:Leaf)"
        @($lineCounts | Where-Object { $_ -gt 500 }).Count | Should -Be 0 -Because "each copy stays at or below 500 lines ($($lineCounts -join ', '))"
    }

    It 'lists the file in the <Surface> core.json pack manifest' -ForEach @(
        @{ Surface = 'Claude'; Manifest = 'extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json'; Entry = '.claude/hooks/hook-records-only-context.ps1' }
        @{ Surface = 'Codex'; Manifest = 'extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json'; Entry = '.codex/hooks/hook-records-only-context.ps1' }
    ) {
        # Act
        $paths = @((Get-RecordsParityText -RelativePath $Manifest | ConvertFrom-Json).paths)

        # Assert
        @($paths | Where-Object { $_ -ceq $Entry }).Count | Should -Be 1 -Because "$Manifest lists $Entry once"
    }

    It 'keeps Python and Poetry out of the copy under <Root>' -ForEach @(
        @{ Root = '.claude/hooks' }
        @{ Root = '.codex/hooks' }
        @{ Root = 'extensions/drm-harness/resources/claude-customizations/.claude/hooks' }
        @{ Root = 'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks' }
    ) {
        # Act
        $text = Get-RecordsParityText -RelativePath "$Root/$($script:Leaf)"

        # Assert
        $text | Should -Not -Match 'python' -Because 'the classifier invokes no Python'
        $text | Should -Not -Match 'poetry' -Because 'the classifier invokes no Poetry'
    }

    It 'prefixes every function and script-scope name with RecordsOnly' {
        # Act
        $violations = @(Get-RecordsParityNameViolation -Text (Get-RecordsParityText -RelativePath ".claude/hooks/$($script:Leaf)"))

        # Assert
        $violations | Should -BeNullOrEmpty -Because 'every name of the shared file carries the RecordsOnly marker'
    }

    It 'reports a name without the marker (<Label>)' -ForEach @(
        @{ Label = 'function'; Text = 'function Get-Other { }'; Expected = 'Get-Other' }
        @{ Label = 'script variable'; Text = '$script:Other = 1'; Expected = 'Other' }
        @{ Label = 'typed script variable'; Text = '[int] $script:Typed = 1'; Expected = 'Typed' }
        @{ Label = 'prefixed names'; Text = 'function Get-RecordsOnlyThing { }; $script:RecordsOnlyLimit = 1'; Expected = $null }
    ) {
        # Act
        $violations = @(Get-RecordsParityNameViolation -Text $Text)

        # Assert
        if ($null -eq $Expected) { $violations.Count | Should -Be 0 } else { $violations | Should -Be @($Expected) }
    }
}
