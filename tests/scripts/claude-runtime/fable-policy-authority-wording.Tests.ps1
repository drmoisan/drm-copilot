#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Wording contract: config/orchestration-routing.json is the single authority for the
    fable_policy default (issue #1270, item 6).

.DESCRIPTION
    Section-scoped rows over the orchestrate, epic-orchestrate, parallel-orchestrate, and
    parallel-plan skills, the generated orchestrator-state rule, the generated epic-orchestrator
    agent, and the generated epic-plan skill, each with its claude-customizations bundle copy.
    Every row requires the authority sentence and rejects the five fixed-default phrasings that the
    research for issue #1270 found; the coordinator rows also require that every child delegation
    prompt carries the resolved marker line. Section text is whitespace-normalized, so a reflow
    does not change a result. The suite reads tracked files only and writes nothing.
#>

BeforeDiscovery {
    $bundle = 'extensions/drm-harness/resources/claude-customizations'
    $pairs = @(
        @{ Id = 'ORCHESTRATE'; Path = '.claude/skills/orchestrate/SKILL.md'; Heading = '## Model Selection'; Coordinator = $false },
        @{ Id = 'EPIC-ORCHESTRATE'; Path = '.claude/skills/epic-orchestrate/SKILL.md'; Heading = '## Model Selection'; Coordinator = $true },
        @{ Id = 'PARALLEL-ORCHESTRATE'; Path = '.claude/skills/parallel-orchestrate/SKILL.md'; Heading = '## Model Selection'; Coordinator = $true },
        @{ Id = 'PARALLEL-PLAN'; Path = '.claude/skills/parallel-plan/SKILL.md'; Heading = '## Preparation Fan-Out'; Coordinator = $true },
        @{ Id = 'ORCHESTRATOR-STATE-RULE'; Path = '.claude/rules/orchestrator-state.md'; Heading = '## Model-Budget Contract'; Coordinator = $false },
        @{ Id = 'EPIC-ORCHESTRATOR-AGENT'; Path = '.claude/agents/epic-orchestrator.md'; Heading = '## Delegation Model'; Coordinator = $true },
        @{ Id = 'EPIC-PLAN'; Path = '.claude/skills/epic-plan/SKILL.md'; Heading = '## Preparation-Mode Child Delegation'; Coordinator = $false }
    )
    $script:SurfaceRow = @(
        foreach ($pair in $pairs) {
            $pair
            @{ Id = "$($pair.Id)-BUNDLE"; Path = "$bundle/$($pair.Path)"; Heading = $pair.Heading; Coordinator = $pair.Coordinator }
        }
    )
    $script:EpicPlanRow = @(
        @{ Id = 'EPIC-PLAN'; Path = '.claude/skills/epic-plan/SKILL.md' },
        @{ Id = 'EPIC-PLAN-BUNDLE'; Path = "$bundle/.claude/skills/epic-plan/SKILL.md" }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $script:AuthorityToken = 'the single authority for the default'
    $script:ForbiddenPhrase = @(
        'default `disabled`',
        'Default `fable_policy` is `disabled` when the marker is absent',
        'is `disabled` when the marker is absent',
        'The default is `disabled` when the marker is absent',
        'defaulting to `disabled`'
    )

    function Get-TestSectionText {
        param([string] $Text, [string] $Heading)
        $lines = $Text -split "`n"
        $start = -1
        for ($index = 0; $index -lt $lines.Count; $index++) {
            if ($lines[$index].TrimEnd("`r") -ceq $Heading) { $start = $index; break }
        }
        if ($start -lt 0) { return $null }
        $body = [System.Collections.Generic.List[string]]::new()
        for ($index = $start + 1; $index -lt $lines.Count; $index++) {
            if ($lines[$index] -match '^## ') { break }
            $body.Add($lines[$index])
        }
        return (($body -join ' ') -replace '\s+', ' ')
    }

    function Get-TestFileText {
        param([string] $RelativePath)
        [System.IO.File]::ReadAllText((Join-Path $script:RepoRoot $RelativePath))
    }

    function Get-TestForbiddenMatch {
        param([string] $SectionText)
        @($script:ForbiddenPhrase | Where-Object { $SectionText.Contains($_) })
    }
}

Describe 'fable_policy default authority wording (issue #1270)' {
    It '<Id> states the authority sentence in <Heading>' -ForEach $script:SurfaceRow {
        $section = Get-TestSectionText -Text (Get-TestFileText -RelativePath $Path) -Heading $Heading

        $section | Should -Not -BeNullOrEmpty -Because "$Path has the heading $Heading"
        $section | Should -BeLike "*$($script:AuthorityToken)*"
        $section.Contains('`model_budget.fable_policy` in `config/orchestration-routing.json`') | Should -BeTrue
    }

    It '<Id> states no fixed default value in <Heading>' -ForEach $script:SurfaceRow {
        $section = Get-TestSectionText -Text (Get-TestFileText -RelativePath $Path) -Heading $Heading

        @(Get-TestForbiddenMatch -SectionText $section).Count | Should -Be 0
    }

    It '<Id> requires the resolved marker line in every child delegation prompt' -ForEach @($script:SurfaceRow | Where-Object { $_.Coordinator }) {
        $section = Get-TestSectionText -Text (Get-TestFileText -RelativePath $Path) -Heading $Heading

        $section.Contains('every child delegation prompt carries the resolved `model_budget.fable_policy: <value>.` line', [System.StringComparison]::OrdinalIgnoreCase) | Should -BeTrue
        $section | Should -BeLike '*never omits*'
    }
}

Describe 'epic-plan preparation kickoff marker (issue #1270)' {
    It '<Id> kickoff line ends with the model-budget marker and keeps both preparation markers' -ForEach $script:EpicPlanRow {
        $kickoff = @((Get-TestFileText -RelativePath $Path) -split "`n" | Where-Object { $_.StartsWith('> `Preparation mode: true. route_id: preparation. epic_feature_folder:', [System.StringComparison]::Ordinal) })

        $kickoff.Count | Should -Be 1
        $kickoff[0].TrimEnd("`r").EndsWith('model_budget.fable_policy: <value>.`', [System.StringComparison]::Ordinal) | Should -BeTrue
        $kickoff[0] | Should -BeLike '*Preparation mode: true*'
        $kickoff[0] | Should -BeLike '*route_id: preparation*'
    }
}

Describe 'fable_policy wording rows discriminate (issue #1270)' {
    It 'the authority check fails when the token is removed from an in-memory copy' {
        $text = Get-TestFileText -RelativePath '.claude/skills/orchestrate/SKILL.md'
        $mutated = $text.Replace($script:AuthorityToken, 'a source for the default')

        $section = Get-TestSectionText -Text $mutated -Heading '## Model Selection'

        $section | Should -Not -BeLike "*$($script:AuthorityToken)*"
    }

    It 'the forbidden-phrase check finds a reintroduced fixed default in an in-memory copy' {
        $text = Get-TestFileText -RelativePath '.claude/rules/orchestrator-state.md'
        $mutated = $text.Replace('defined in `config/orchestration-routing.json`.', 'defined in `config/orchestration-routing.json`, defaulting to `disabled`.')

        $section = Get-TestSectionText -Text $mutated -Heading '## Model-Budget Contract'

        @(Get-TestForbiddenMatch -SectionText $section).Count | Should -BeGreaterThan 0
    }
}
