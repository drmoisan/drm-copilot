Set-StrictMode -Version Latest

# Workflow-invariant suite for the issue #1250 product rename guard: the reusable workflow
# .github/workflows/_product-rename-guard.yml and its ungated caller job in .github/workflows/ci.yml.
#
# Both files are read from disk as text; ci.yml is partitioned into job blocks at lines of two spaces, an
# identifier, and a colon under the top-level 'jobs:' key (the technique of CiRequiredGateWorkflow.Tests.ps1).
# No YAML module, process, temporary file, or network call is used.

BeforeAll {
    $workflowDirectory = Join-Path -Path $PSScriptRoot -ChildPath '../../../.github/workflows'
    $script:GuardText = ([System.IO.File]::ReadAllText((Join-Path -Path $workflowDirectory -ChildPath '_product-rename-guard.yml'))).Replace("`r`n", "`n")
    $ciLines = @(([System.IO.File]::ReadAllText((Join-Path -Path $workflowDirectory -ChildPath 'ci.yml'))).Replace("`r`n", "`n").Split("`n") | ForEach-Object { $_.TrimEnd() })

    $script:CiJob = [ordered]@{}
    $inJobs = $false
    $current = $null
    foreach ($line in $ciLines) {
        if ($line -match '^jobs:[ \t]*$') { $inJobs = $true; continue }
        if (-not $inJobs) { continue }
        if ($line -match '^\S') { break }
        if ($line -match '^ {2}(?<JobId>[A-Za-z0-9_-]+):[ \t]*$') {
            $current = [System.Collections.Generic.List[string]]::new()
            $script:CiJob[$Matches['JobId']] = $current
            continue
        }
        if ($null -ne $current) { $current.Add($line) }
    }

    function Get-TriggerKey {
        # The two-space keys of the top-level 'on:' block of a workflow text.
        param([string] $Text)
        $keys = [System.Collections.Generic.List[string]]::new()
        $inOn = $false
        foreach ($line in $Text.Split("`n")) {
            if ($line -match '^on:[ \t]*$') { $inOn = $true; continue }
            if ($inOn -and $line -match '^\S') { break }
            if ($inOn -and $line -match '^ {2}(?<Key>[A-Za-z_]+):') { $keys.Add($Matches['Key']) }
        }
        return , $keys.ToArray()
    }
}

Describe '_product-rename-guard.yml' {
    It 'is triggered only by workflow_call and workflow_dispatch' {
        $keys = Get-TriggerKey -Text $script:GuardText
        ($keys -join ',') | Should -BeExactly 'workflow_call,workflow_dispatch'
    }

    It 'declares the job product-rename-guard named Product Rename Guard on ubuntu-latest' {
        $script:GuardText | Should -Match '(?m)^ {2}product-rename-guard:$'
        $script:GuardText | Should -Match '(?m)^ {4}name: Product Rename Guard$'
        $script:GuardText | Should -Match '(?m)^ {4}runs-on: ubuntu-latest$'
        $jobsBlock = $script:GuardText.Substring($script:GuardText.IndexOf("`njobs:`n", [System.StringComparison]::Ordinal))
        @([regex]::Matches($jobsBlock, '(?m)^ {2}[A-Za-z0-9_-]+:$')).Count | Should -Be 1 -Because 'the workflow has one job, so the check context is product-rename-guard / Product Rename Guard'
    }

    It 'grants contents: read only' {
        $script:GuardText | Should -Match '(?m)^permissions:\n {2}contents: read$'
        $script:GuardText | Should -Match '(?m)^ {4}permissions:\n {6}contents: read$'
        $script:GuardText | Should -Not -Match 'write'
    }

    It 'checks out without persisted credentials and runs the guard in one pwsh step' {
        $script:GuardText | Should -Match '(?m)^ {8}uses: actions/checkout@'
        $script:GuardText | Should -Match '(?m)^ {10}persist-credentials: false$'
        @([regex]::Matches($script:GuardText, '(?m)^ {8}shell: pwsh$')).Count | Should -Be 1
        @([regex]::Matches($script:GuardText, '(?m)^ {8}run: \./scripts/product-rename/Invoke-ProductRenameGuard\.ps1$')).Count | Should -Be 1
    }

    It 'reads no github.event field and declares no path filter' {
        $script:GuardText | Should -Not -Match 'github\.event'
        $script:GuardText | Should -Not -Match '(?m)^\s*paths(-ignore)?:'
    }
}

Describe 'ci.yml product-rename-guard caller' {
    It 'calls the reusable workflow with no needs: and no if:' {
        $script:CiJob.Contains('product-rename-guard') | Should -BeTrue
        $job = $script:CiJob['product-rename-guard'] -join "`n"
        $job | Should -Match '(?m)^ {4}uses: \./\.github/workflows/_product-rename-guard\.yml$'
        $job | Should -Not -Match '(?m)^ {4}needs:'
        $job | Should -Not -Match '(?m)^ {4}if:'
    }

    It 'is listed in the ci-required-gate needs: list' {
        @($script:CiJob['ci-required-gate'] | Where-Object { $_ -match '^ {6}- product-rename-guard$' }).Count | Should -Be 1
    }
}
