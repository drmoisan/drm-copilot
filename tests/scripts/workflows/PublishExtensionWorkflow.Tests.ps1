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
        $script:jobIds = @($jobs.Keys)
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
        $stepOrder = [System.Collections.Generic.List[string]]::new()
        for ($j = 0; $j -lt $stepStarts.Count; $j++) {
            $start = $stepStarts[$j]
            $end = if ($j -lt ($stepStarts.Count - 1)) { $stepStarts[$j + 1] - 1 } else { $script:publishJobLines.Count - 1 }
            $name = ([regex]::Match($script:publishJobLines[$start], $stepPattern)).Groups['StepName'].Value
            $steps[$name] = (($script:publishJobLines[$start..$end]) -join "`n")
            $stepOrder.Add($name)
        }
        $script:publishStepText = [string]$steps['Publish to Marketplace']
        $script:nodeStepText = [string]$steps['Set up Node.js']
        $script:packageStepText = [string]$steps['Package extension']
        $script:gateStepText = [string]$steps['Wait for the pinned MCP server version on npm']
        $script:publishStepOrder = @($stepOrder)

        # The top-level trigger block: every line after the 'on:' key up to the next
        # column-zero key, without comment and blank lines.
        $triggerLines = [System.Collections.Generic.List[string]]::new()
        $inTriggerBlock = $false
        foreach ($line in $script:workflowLines) {
            if ($line -match '^on:\s*$') {
                $inTriggerBlock = $true
                continue
            }
            if ($inTriggerBlock -and $line -match '^\S') {
                break
            }
            if ($inTriggerBlock -and $line.Trim() -ne '' -and $line -notmatch '^\s*#') {
                $triggerLines.Add($line.TrimEnd())
            }
        }
        $script:triggerLines = @($triggerLines)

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

    # Issue #1254: the sweep renames the test job id, so the publish job's needs value must
    # keep naming a job that exists in the same workflow.
    It "publish job needs names an existing job" {
        $needsLines = @($script:publishJobLines | Where-Object { $_ -match '^\s{4}needs:\s*\S' })
        $needsLines.Count | Should -Be 1 -Because 'the publish job must declare one needs key'
        $needsValue = ([regex]::Match($needsLines[0], '^\s{4}needs:\s*(?<Job>[A-Za-z0-9_-]+)\s*$')).Groups['Job'].Value
        $needsValue | Should -Not -BeNullOrEmpty
        $script:jobIds | Should -Contain $needsValue
    }

    It "publish job declares no environment key" {
        $script:publishJobLines.Count | Should -BeGreaterThan 0
        $environmentKeys = @($script:publishJobLines | Where-Object { $_ -match '^\s{4}environment:' })
        $environmentKeys.Count | Should -Be 0
    }

    # Issue #723: the extension pins an exact MCP server version in its bundled Codex
    # configuration, so the Marketplace publish runs only after npm lists that version. A
    # tag-guarded gate step immediately before the publish step enforces the order.
    It "places the npm gate step immediately before the Marketplace publish step" {
        $gateIndex = [array]::IndexOf([object[]]$script:publishStepOrder, [object]'Wait for the pinned MCP server version on npm')
        $publishIndex = [array]::IndexOf([object[]]$script:publishStepOrder, [object]'Publish to Marketplace')
        $gateIndex | Should -BeGreaterOrEqual 0 -Because 'the publish job must contain the npm gate step'
        $publishIndex | Should -Be ($gateIndex + 1)
    }

    It "guards the npm gate step with the same tag condition as the publish step" {
        $script:gateStepText | Should -Not -BeNullOrEmpty
        $script:gateStepText | Should -Match "(?m)^\s+if:\s*startsWith\(github\.ref,\s*'refs/tags/v'\)\s*$"
    }

    It "runs the gate script with the explicit schedule and the bundled pin path default" {
        $script:gateStepText | Should -Not -BeNullOrEmpty
        $script:gateStepText | Should -Match '(?m)^\s+shell:\s*pwsh\s*$'
        $script:gateStepText | Should -Match '(?m)^\s+pwsh -NoProfile -File \./scripts/ci/Wait-PinnedMcpServerVersion\.ps1 -IntervalSeconds 60 -MaxAttempts 245\s*$'
        $script:gateStepText | Should -Not -Match '-ConfigPath'
        $scriptPath = Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/ci/Wait-PinnedMcpServerVersion.ps1'
        Test-Path -LiteralPath $scriptPath -PathType Leaf | Should -BeTrue
    }

    It "propagates the gate script exit code explicitly" {
        $script:gateStepText | Should -Not -BeNullOrEmpty
        $script:gateStepText | Should -Match '(?m)^\s+exit \$LASTEXITCODE\s*$'
    }

    It "schedules at least four hours of npm polling" {
        $intervalMatch = [regex]::Match($script:gateStepText, '-IntervalSeconds\s+(?<Value>\d+)')
        $attemptsMatch = [regex]::Match($script:gateStepText, '-MaxAttempts\s+(?<Value>\d+)')
        $intervalMatch.Success | Should -BeTrue -Because 'the gate step must pass -IntervalSeconds'
        $attemptsMatch.Success | Should -BeTrue -Because 'the gate step must pass -MaxAttempts'
        $waitSeconds = ([int]$attemptsMatch.Groups['Value'].Value - 1) * [int]$intervalMatch.Groups['Value'].Value
        $waitSeconds | Should -BeGreaterOrEqual 14400
    }

    It "bounds the gate step and publish job timeouts by the schedule and the runner limit" {
        $intervalMatch = [regex]::Match($script:gateStepText, '-IntervalSeconds\s+(?<Value>\d+)')
        $attemptsMatch = [regex]::Match($script:gateStepText, '-MaxAttempts\s+(?<Value>\d+)')
        $stepTimeoutMatch = [regex]::Match($script:gateStepText, '(?m)^\s{8}timeout-minutes:\s*(?<Value>\d+)\s*$')
        $jobTimeoutLines = @($script:publishJobLines | Where-Object { $_ -match '^\s{4}timeout-minutes:\s*\d+\s*$' })
        $stepTimeoutMatch.Success | Should -BeTrue -Because 'the gate step must declare timeout-minutes'
        $jobTimeoutLines.Count | Should -Be 1 -Because 'the publish job must declare timeout-minutes'

        $scheduleMinutes = (([int]$attemptsMatch.Groups['Value'].Value - 1) * [int]$intervalMatch.Groups['Value'].Value) / 60
        $stepTimeout = [int]$stepTimeoutMatch.Groups['Value'].Value
        $jobTimeout = [int]([regex]::Match($jobTimeoutLines[0], '\d+').Value)

        $stepTimeout | Should -BeGreaterThan $scheduleMinutes
        $stepTimeout | Should -BeLessOrEqual 360
        $jobTimeout | Should -BeGreaterOrEqual $stepTimeout
        $jobTimeout | Should -BeLessOrEqual 360
    }

    It "lets a gate failure fail the job before the publish step" {
        $script:gateStepText | Should -Not -BeNullOrEmpty
        $script:gateStepText | Should -Not -Match 'continue-on-error'
    }

    It "keeps the trigger set of tag pushes, manual dispatch, and scoped pull requests" {
        $expected = @(
            '  push:'
            '    tags:'
            '      - "v*"'
            '  workflow_dispatch:'
            '  pull_request:'
            '    paths:'
            '      - "extensions/drm-harness/**"'
            '      - ".github/workflows/publish-extension.yml"'
        )
        $script:triggerLines.Count | Should -Be $expected.Count
        for ($i = 0; $i -lt $expected.Count; $i++) {
            $script:triggerLines[$i] | Should -BeExactly $expected[$i]
        }
    }
}
