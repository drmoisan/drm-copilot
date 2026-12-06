#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Repository gate: the push-down payload holds no personal data (issue #1270).

.DESCRIPTION
    Enumerates every file, dot-entries included, under the five push-down payload roots below
    extensions/drm-copilot/resources/, applies the PD1 to PD4 patterns of
    config/push-down-privacy-patterns.json with no git user name (PD5 is a publisher-only rule, so the
    gate reads no machine configuration), and expects zero findings. A failure names the relative
    path and the pattern id only. The suite also asserts that neither copy of .claude/settings.json
    carries permissions.additionalDirectories. It starts no process and runs in the existing
    PowerShell CI shards. The gate reads every file on disk under the payload roots through
    Get-PushDownPrivacyFileList, untracked and ignored files included; in a CI checkout that file
    set equals the tracked set.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    Import-Module -Name (Join-Path $script:RepoRoot 'scripts/ci/PushDownPrivacyScan.psm1') -Force -ErrorAction Stop
    $patternText = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'config/push-down-privacy-patterns.json') -Raw
    $script:Pattern = ConvertFrom-PushDownPrivacyPatternText -Text $patternText
    $script:PayloadRoot = @(
        'extensions/drm-copilot/resources/claude-customizations',
        'extensions/drm-copilot/resources/codex-and-agents-customizations',
        'extensions/drm-copilot/resources/customizations',
        'extensions/drm-copilot/resources/ci-workflows',
        'extensions/drm-copilot/resources/claude-dir-customizations'
    )
    $script:PayloadFile = Get-PushDownPrivacyFileList -Root $script:RepoRoot -RelativeRoot $script:PayloadRoot
}

AfterAll {
    Remove-Module -Name PushDownPrivacyScan -Force -ErrorAction SilentlyContinue
}

Describe 'Push-down payload privacy gate' {
    It 'enumerates files under each of the five payload roots' {
        foreach ($root in $script:PayloadRoot) {
            @($script:PayloadFile | Where-Object { $_.StartsWith("$root/", [System.StringComparison]::Ordinal) }).Count |
                Should -BeGreaterThan 0 -Because "$root is a payload root"
        }
    }

    It 'includes dot-entries such as claude-customizations/.claude/settings.json' {
        $script:PayloadFile | Should -Contain 'extensions/drm-copilot/resources/claude-customizations/.claude/settings.json'
    }

    It 'reports zero PD1 to PD4 findings across the five payload roots' {
        # Act
        $findings = [System.Collections.Generic.List[string]]::new()
        foreach ($relative in $script:PayloadFile) {
            $text = [System.IO.File]::ReadAllText((Join-Path $script:RepoRoot $relative))
            foreach ($finding in (Find-PushDownPrivacyFinding -Text $text -RelativePath $relative -GitUserName '' -Pattern $script:Pattern)) {
                $findings.Add("$($finding.RelativePath) ($($finding.PatternId))")
            }
        }

        # Assert
        $findings.Count | Should -Be 0 -Because ("privacy findings: " + ($findings -join '; '))
    }
}

Describe '.claude/settings.json permissions' {
    It 'carries no permissions.additionalDirectories in <_>' -ForEach @(
        '.claude/settings.json',
        'extensions/drm-copilot/resources/claude-customizations/.claude/settings.json'
    ) {
        # Arrange
        $settings = Get-Content -LiteralPath (Join-Path $script:RepoRoot $_) -Raw | ConvertFrom-Json -AsHashtable

        # Assert
        $settings.ContainsKey('permissions') | Should -BeTrue
        $settings['permissions'].ContainsKey('additionalDirectories') | Should -BeFalse
    }
}
