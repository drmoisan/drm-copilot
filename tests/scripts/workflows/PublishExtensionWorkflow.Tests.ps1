Set-StrictMode -Version Latest

# Workflow-invariant suite for .github/workflows/publish-extension.yml (issue #724).
#
# The Marketplace publish step authenticates through Marketplace Trusted Publishing
# (GitHub OIDC) instead of a personal access token. The suite pins the job-level
# permissions that the token exchange requires, the publish command, the absence of any
# personal access token reference, the tag guard, and the absence of an environment key.
#
# Node and pin invariants: the '--oidc' option exists only from @vscode/vsce 4.1.1, which
# declares Node 22 or later in its engines. The publish job therefore runs Node 22 or later,
# and both vsce invocations of that job use one pinned range with a lower bound of at least
# 4.1.1, so an older engine-compatible release is never resolved.
#
# Location note (issue #526): the Pester runner discovers tests only under the roots
# declared in scripts/powershell/PoshQC/settings/pester.runsettings.psd1, so this file
# lives under 'tests/scripts/workflows/'.
#
# The workflow is read from disk as text and asserted with line-oriented and regular
# expression checks. No YAML parser module is imported, and no external process,
# temporary file, or network call is made.

Describe "publish-extension.yml workflow invariants" {
    BeforeAll {
        $script:workflowPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath "../../../.github/workflows/publish-extension.yml")).Path
        $script:workflowLines = @(Get-Content -LiteralPath $script:workflowPath)
        $script:workflowText = ($script:workflowLines -join "`n")

        # Partition the 'jobs:' mapping into job blocks. A job starts at a line holding
        # exactly two spaces, the job id, and a colon; it runs to the line before the next
        # job start.
        $jobPattern = '^\s{2}(?<JobId>[A-Za-z0-9_-]+):\s*$'
        $jobsIndex = [array]::IndexOf($script:workflowLines, 'jobs:')
        $jobStarts = @()
        for ($i = $jobsIndex + 1; $i -lt $script:workflowLines.Count; $i++) {
            if ($script:workflowLines[$i] -match $jobPattern) {
                $jobStarts += $i
            }
        }
        $jobs = @{}
        for ($j = 0; $j -lt $jobStarts.Count; $j++) {
            $start = $jobStarts[$j]
            $end = if ($j -lt ($jobStarts.Count - 1)) { $jobStarts[$j + 1] - 1 } else { $script:workflowLines.Count - 1 }
            $id = ([regex]::Match($script:workflowLines[$start], $jobPattern)).Groups['JobId'].Value
            $jobs[$id] = @($script:workflowLines[$start..$end])
        }
        $script:publishJobLines = @($jobs['publish'])
        $script:publishJobText = ($script:publishJobLines -join "`n")

        # Partition the publish job into step blocks. A step begins at exactly six spaces
        # followed by '- name:'. The job itself carries a 'name:' key at four spaces with no
        # leading dash, so the partition never confuses the job with a step.
        $stepPattern = '^\s{6}-\s+name:\s*(?<StepName>.+?)\s*$'
        $stepStarts = @()
        for ($i = 0; $i -lt $script:publishJobLines.Count; $i++) {
            if ($script:publishJobLines[$i] -match $stepPattern) {
                $stepStarts += $i
            }
        }
        $steps = @{}
        for ($j = 0; $j -lt $stepStarts.Count; $j++) {
            $start = $stepStarts[$j]
            $end = if ($j -lt ($stepStarts.Count - 1)) { $stepStarts[$j + 1] - 1 } else { $script:publishJobLines.Count - 1 }
            $name = ([regex]::Match($script:publishJobLines[$start], $stepPattern)).Groups['StepName'].Value
            $steps[$name] = (($script:publishJobLines[$start..$end]) -join "`n")
        }
        $script:publishStepText = [string]$steps['Publish to Marketplace']
        $script:nodeStepText = [string]$steps['Set up Node.js']
        $script:packageStepText = [string]$steps['Package extension']

        # The job-level permissions mapping: the lines after a four-space 'permissions:'
        # key that are indented deeper than the key, up to the next four-space key.
        $permissionLines = [System.Collections.Generic.List[string]]::new()
        $inPermissions = $false
        foreach ($line in $script:publishJobLines) {
            if ($line -match '^\s{4}permissions:\s*$') {
                $inPermissions = $true
                continue
            }
            if ($inPermissions -and $line -match '^\s{0,4}\S') {
                break
            }
            if ($inPermissions) {
                $permissionLines.Add($line)
            }
        }
        $script:publishPermissionsText = ($permissionLines -join "`n")
    }

    It "publish job declares permissions contents read" {
        $script:publishJobLines.Count | Should -BeGreaterThan 0
        $script:publishPermissionsText | Should -Match '(?m)^\s{6}contents:\s*read\s*$'
    }

    It "publish job declares permissions id-token write" {
        $script:publishPermissionsText | Should -Match '(?m)^\s{6}id-token:\s*write\s*$'
    }

    It "workflow declares no top-level permissions key" {
        $script:workflowLines.Count | Should -BeGreaterThan 0
        $topLevel = @($script:workflowLines | Where-Object { $_ -match '^permissions:' })
        $topLevel.Count | Should -Be 0
    }

    It "publish step runs vsce publish --oidc" {
        $script:publishStepText | Should -Not -BeNullOrEmpty
        $script:publishStepText | Should -Match '(?m)^\s+run:\s*npx --yes @vscode/vsce@\S+ publish --oidc\s*$'
    }

    It "publish job setup-node uses Node 22 or later" {
        $script:nodeStepText | Should -Not -BeNullOrEmpty
        $nodeMatch = [regex]::Match($script:nodeStepText, '(?m)^\s+node-version:\s*["'']?(?<Major>\d+)')
        $nodeMatch.Success | Should -BeTrue -Because 'the setup-node step must declare a numeric node-version'
        [int]$nodeMatch.Groups['Major'].Value | Should -BeGreaterOrEqual 22
    }

    It "publish step pins vsce to a range with lower bound at least 4.1.1" {
        $script:publishStepText | Should -Not -BeNullOrEmpty
        $pinMatch = [regex]::Match($script:publishStepText, '@vscode/vsce@\^(?<Lower>\d+\.\d+\.\d+)(?=\s)')
        $pinMatch.Success | Should -BeTrue -Because 'the publish run line must pin vsce to a caret range'
        [version]$pinMatch.Groups['Lower'].Value | Should -BeGreaterOrEqual ([version]'4.1.1')
    }

    It "package step uses the same vsce pin as the publish step" {
        $script:packageStepText | Should -Not -BeNullOrEmpty
        $packageMatch = [regex]::Match($script:packageStepText, '@vscode/vsce@(?<Spec>\S+)\s+package\b')
        $publishMatch = [regex]::Match($script:publishStepText, '@vscode/vsce@(?<Spec>\S+)\s+publish\b')
        $packageMatch.Success | Should -BeTrue -Because 'the package run line must carry a pinned vsce spec'
        $publishMatch.Success | Should -BeTrue -Because 'the publish run line must carry a pinned vsce spec'
        $packageMatch.Groups['Spec'].Value | Should -Not -BeNullOrEmpty
        $packageMatch.Groups['Spec'].Value | Should -Be $publishMatch.Groups['Spec'].Value
    }

    It "workflow contains neither --pat nor VSCE_PAT" {
        $script:workflowText | Should -Not -Match '--pat\b'
        $script:workflowText | Should -Not -Match 'VSCE_PAT'
    }

    It "publish step keeps the tag guard" {
        $script:publishStepText | Should -Not -BeNullOrEmpty
        $script:publishStepText | Should -Match "(?m)^\s+if:\s*startsWith\(github\.ref,\s*'refs/tags/v'\)\s*$"
    }

    It "publish job declares no environment key" {
        $script:publishJobLines.Count | Should -BeGreaterThan 0
        $environmentKeys = @($script:publishJobLines | Where-Object { $_ -match '^\s{4}environment:' })
        $environmentKeys.Count | Should -Be 0
    }
}
