#Requires -Version 7.0
<#
.SYNOPSIS
    Tests of TestCadenceCoverage.psm1 (issue #1244, rules BL and T6-3): coverage parsing, the baseline
    result and its fallback details, the evidence reader, and the head-against-baseline comparison.
.DESCRIPTION
    Every coverage, JUnit, and evidence text is held in memory; no test reads or writes a file.
#>

BeforeAll {
    $repositoryRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../../..')).ProviderPath
    Import-Module (Join-Path -Path $repositoryRoot -ChildPath '.claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1') -Force
    $script:Koverage = @'
<?xml version="1.0" encoding="utf-8"?>
<report name="Pester">
  <package name=".claude/hooks">
    <sourcefile name="a.ps1"><counter type="INSTRUCTION" missed="1" covered="9" /><counter type="LINE" missed="1" covered="9" /></sourcefile>
    <sourcefile name="b.ps1"><counter type="LINE" missed="3" covered="1" /></sourcefile>
  </package>
  <package name=".claude/worktrees/agent-x/scripts/ci">
    <sourcefile name="c.psm1"><counter type="LINE" missed="0" covered="5" /></sourcefile>
  </package>
  <counter type="LINE" missed="4" covered="15" />
</report>
'@
    $script:CoverageJson = '{"totals":{"covered_lines":90,"num_statements":100,"covered_branches":30,"num_branches":40},"files":{"scripts\\dev_tools\\a.py":{"summary":{"covered_lines":9,"num_statements":10,"covered_branches":3,"num_branches":4}},"scripts/b.py":{"summary":{"covered_lines":1,"num_statements":2,"covered_branches":0,"num_branches":0}}}}'
    $script:JUnit = '<testsuites><testsuite name="x" tests="5" failures="1" errors="0" skipped="1" /></testsuites>'

    function Get-TccResult {
        # Returns a baseline-shaped result with the given figures.
        param([string] $Source = 'ci-merge-base', [int] $Failed = 0, $Line = 90, $Branch = 80, [object[]] $File = @())
        return [ordered]@{ suite = 'pytest'; source = $Source; tests_failed = $Failed; repo_line_coverage = $Line; repo_branch_coverage = $Branch; files = @($File | ForEach-Object { [ordered]@{ path = $_[0]; line_coverage = $_[1]; branch_coverage = $_[2] } }) }
    }
}

Describe 'TestCadenceCoverage parsing' {
    It 'TCC-PARSE-KOVERAGE reads repository and per-file line coverage from a JaCoCo report' {
        $result = ConvertFrom-TestCadencePesterCoverage -Text $script:Koverage
        $result.RepoLine | Should -Be 78.95
        $result.RepoBranch | Should -BeNullOrEmpty
        @($result.Files | ForEach-Object { $_.path }) | Should -Be @('.claude/hooks/a.ps1', '.claude/hooks/b.ps1', 'scripts/ci/c.psm1')
        @($result.Files | ForEach-Object { $_.line_coverage }) | Should -Be @(90, 25, 100)
        $result.Files[0].branch_coverage | Should -BeNullOrEmpty
    }

    It 'TCC-PARSE-COVERAGE-JSON reads line and branch coverage from a coverage.py report' {
        $result = ConvertFrom-TestCadencePythonCoverage -Text $script:CoverageJson
        $result.RepoLine | Should -Be 90
        $result.RepoBranch | Should -Be 75
        $result.Files[0].line_coverage | Should -Be 90
        $result.Files[0].branch_coverage | Should -Be 75
        $result.Files[1].branch_coverage | Should -BeNullOrEmpty
    }

    It 'TCC-PARSE-PATH-NORMALIZED gives repository-relative forward-slash paths' {
        (ConvertFrom-TestCadencePythonCoverage -Text $script:CoverageJson).Files[0].path | Should -BeExactly 'scripts/dev_tools/a.py'
        ConvertTo-TestCadenceCoveragePath -Path '.claude\worktrees\agent-x\scripts\x.ps1' | Should -BeExactly 'scripts/x.ps1'
    }

    It 'returns null for text that does not parse' {
        ConvertFrom-TestCadencePesterCoverage -Text 'not xml' | Should -BeNullOrEmpty
        ConvertFrom-TestCadencePythonCoverage -Text '{' | Should -BeNullOrEmpty
    }
}

Describe 'TestCadenceCoverage baseline result (BL-2, BL-3)' {
    It 'TCC-BASELINE-DETAIL-<Code> falls back to local-fallback' -ForEach @(
        @{ Code = 'BASELINE_NO_GREEN_RUN'; RunId = $null; State = 'present'; Coverage = 'x' }
        @{ Code = 'BASELINE_ARTIFACT_EXPIRED'; RunId = 5; State = 'expired'; Coverage = 'x' }
        @{ Code = 'BASELINE_ARTIFACT_MISSING'; RunId = 5; State = 'missing'; Coverage = 'x' }
        @{ Code = 'BASELINE_COVERAGE_ABSENT'; RunId = 5; State = 'present'; Coverage = $null }
        @{ Code = 'BASELINE_UNPARSEABLE'; RunId = 5; State = 'present'; Coverage = 'not xml' }
    ) {
        $result = Get-TestCadenceBaselineResult -Suite pester -RunId $RunId -ArtifactState $State -JUnitText @($script:JUnit) -CoverageText $Coverage
        $result.source | Should -BeExactly 'local-fallback'
        $result.reason | Should -BeExactly 'CI_BASELINE_UNAVAILABLE'
        $result.detail | Should -BeExactly $Code
    }

    It 'reads counts and coverage for a usable CI baseline' {
        $result = Get-TestCadenceBaselineResult -Suite pester -RunId 7 -ArtifactState present -JUnitText @($script:JUnit) -CoverageText $script:Koverage
        $result.source | Should -BeExactly 'ci-merge-base'
        $result.reason | Should -BeExactly 'CI_BASELINE_OK'
        $result.tests_passed | Should -Be 3
        $result.tests_failed | Should -Be 1
        $result.repo_line_coverage | Should -Be 78.95
        $result.repo_branch_coverage | Should -BeNullOrEmpty
    }

    It 'TCC-BASELINE-EVIDENCE-READ reads the suites of the Result JSON line' {
        $text = "Timestamp: x`nResult JSON: " + (ConvertTo-Json -InputObject ([ordered]@{ suites = @((Get-TccResult)) }) -Depth 6 -Compress)
        $suites = ConvertFrom-TestCadenceBaselineEvidence -Text $text
        @($suites).Count | Should -Be 1
        $suites[0]['source'] | Should -BeExactly 'ci-merge-base'
    }

    It 'TCC-BASELINE-EVIDENCE-UNREADABLE returns null for <Case>' -ForEach @(
        @{ Case = 'no Result JSON line'; Text = 'Timestamp: x' }
        @{ Case = 'an unparseable line'; Text = 'Result JSON: {' }
        @{ Case = 'two lines'; Text = "Result JSON: {`"suites`":[]}`nResult JSON: {`"suites`":[]}" }
    ) {
        ConvertFrom-TestCadenceBaselineEvidence -Text $Text | Should -BeNullOrEmpty
    }
}

Describe 'TestCadenceCoverage comparison (BL-5, T6-3)' {
    It 'TCC-COMPARE-<Reason> reports the reason' -ForEach @(
        @{ Reason = 'COMPARE_NEW_FAILURE'; Head = @{ Failed = 1 } }
        @{ Reason = 'COMPARE_FILE_COVERAGE_DROP'; Head = @{ File = @(, @('a.py', 89, 80)) } }
        @{ Reason = 'COMPARE_REPO_COVERAGE_DROP'; Head = @{ Line = 89.99 } }
        @{ Reason = 'COMPARE_BELOW_THRESHOLD'; Head = @{ File = @(, @('a.py', 90, 74.9)) }; Changed = @('a.py') }
        @{ Reason = 'COMPARE_OK'; Head = @{ File = @(, @('a.py', 90, 80)) } }
    ) {
        $baseline = Get-TccResult -File @(, @('a.py', 90, 74.9))
        $head = Get-TccResult @Head
        $changed = if ($Changed) { $Changed } else { @() }
        $result = Compare-TestCadenceCoverage -Baseline $baseline -Head $head -ChangedPath $changed
        @($result.reasons) | Should -Be @($Reason)
        $result.status | Should -BeExactly $(if ($Reason -eq 'COMPARE_OK') { 'pass' } else { 'fail' })
    }

    It 'TCC-COMPARE-COMPARE_ARTIFACT_MISSING reports not-run when the head is missing' {
        $result = Compare-TestCadenceCoverage -Baseline (Get-TccResult) -Head $null
        $result.status | Should -BeExactly 'not-run'
        @($result.reasons) | Should -Be @('COMPARE_ARTIFACT_MISSING')
    }

    It 'TCC-COMPARE-NEW-FILE-THRESHOLD holds a file absent from the baseline to the thresholds' {
        $result = Compare-TestCadenceCoverage -Baseline (Get-TccResult) -Head (Get-TccResult -File @(, @('new.py', 84.9, 90)))
        @($result.reasons) | Should -Be @('COMPARE_BELOW_THRESHOLD')
        $result.findings[0].path | Should -BeExactly 'new.py'
        $result.findings[0].baseline | Should -BeNullOrEmpty
    }

    It 'TCC-COMPARE-PESTER-BRANCH-NULL compares line coverage only for pester' {
        $baseline = Get-TccResult -Branch $null -File @(, @('a.ps1', 90, $null))
        $result = Compare-TestCadenceCoverage -Baseline $baseline -Head (Get-TccResult -Branch $null -File @(, @('a.ps1', 90, $null))) -ChangedPath @('a.ps1')
        $result.status | Should -BeExactly 'pass'
        @($result.reasons) | Should -Be @('COMPARE_OK')
    }

    It 'TCC-COMPARE-BASELINE-FALLBACK reports COMPARE_ARTIFACT_MISSING for a local-fallback baseline (DEC-59)' {
        $result = Compare-TestCadenceCoverage -Baseline (Get-TccResult -Source 'local-fallback') -Head (Get-TccResult)
        $result.status | Should -BeExactly 'not-run'
        @($result.reasons) | Should -Be @('COMPARE_ARTIFACT_MISSING')
    }

    It 'lists several reasons in the fixed order' {
        $result = Compare-TestCadenceCoverage -Baseline (Get-TccResult -File @(, @('a.py', 90, 80))) -Head (Get-TccResult -Failed 2 -Line 10 -File @(, @('a.py', 50, 80)))
        @($result.reasons) | Should -Be @('COMPARE_NEW_FAILURE', 'COMPARE_FILE_COVERAGE_DROP', 'COMPARE_REPO_COVERAGE_DROP')
    }
}
