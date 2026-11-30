#Requires -Version 7.0
<#
.SYNOPSIS
    Tests of Invoke-TestCadence.ps1 (issue #1244): refresh job mapping (TRJ) and run selection (TRN),
    run qualification, the six commands' result fields and exit codes, resolve, diagnose downloads,
    the CI merge-base baseline, compare, the evidence bodies, path validation, and dot-sourcing.
.DESCRIPTION
    gh, git, the clock, and every file read and write go through mocked seams (Invoke-TestCadenceGhExe,
    Invoke-TestCadenceGitExe, Read-TestCadenceText, Read-TestCadenceDirectory, Write-TestCadenceText);
    no test touches the network or the file system beyond reading committed data.
#>

BeforeDiscovery {
    $dataRoot = Join-Path -Path $PSScriptRoot -ChildPath 'data'
    $script:TrjCases = @((Get-Content -Raw -LiteralPath (Join-Path $dataRoot 'refresh-job-mapping.json') | ConvertFrom-Json -AsHashtable)['cases'])
    $script:TrnCases = @((Get-Content -Raw -LiteralPath (Join-Path $dataRoot 'refresh-run-selection.json') | ConvertFrom-Json -AsHashtable)['cases'])
}

BeforeAll {
    $repositoryRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../../..')).ProviderPath
    $script:EntryScript = Join-Path -Path $repositoryRoot -ChildPath '.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1'
    $script:DotSourceOutput = @(. $script:EntryScript)
    $dataRoot = Join-Path -Path $PSScriptRoot -ChildPath 'data'
    $script:Trj = Get-Content -Raw -LiteralPath (Join-Path $dataRoot 'refresh-job-mapping.json') | ConvertFrom-Json -AsHashtable
    $script:Trn = Get-Content -Raw -LiteralPath (Join-Path $dataRoot 'refresh-run-selection.json') | ConvertFrom-Json -AsHashtable
    $script:ConfigText = Get-Content -Raw -LiteralPath (Join-Path -Path $repositoryRoot -ChildPath 'config/test-cadence.json')
    $script:Config = (ConvertFrom-TestCadenceConfig -Text $script:ConfigText).Config
    $script:Clock = [datetime]::new(2026, 11, 28, 12, 0, 0, [System.DateTimeKind]::Utc)
    $script:Now = { [datetime]::new(2026, 11, 28, 12, 0, 0, [System.DateTimeKind]::Utc) }
    $script:Files = @{}

    function Get-ItcJob {
        # Returns gh job objects from a name-to-seconds map, all successful, starting at 10:00:00Z.
        param([System.Collections.IDictionary] $Seconds, [hashtable] $Times = @{})
        $start = [datetime]::new(2026, 11, 28, 10, 0, 0, [System.DateTimeKind]::Utc)
        return @(foreach ($name in $Seconds.Keys) {
                $span = if ($Times.ContainsKey($name)) { $Times[$name] } else { @($start.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'"), $start.AddSeconds([int] $Seconds[$name]).ToString("yyyy-MM-dd'T'HH:mm:ss'Z'")) }
                @{ name = $name; conclusion = 'success'; startedAt = $span[0]; completedAt = $span[1] }
            })
    }

    function Get-ItcRun {
        # Returns one qualifying run with the TRJ jobs and the two coverage artifacts.
        param([long] $Id, [string] $Created, [string] $Sha = ('a' * 40))
        return @{ databaseId = $Id; createdAt = $Created; event = 'push'; headBranch = 'main'; status = 'completed'; conclusion = 'success'; headSha = $Sha
            jobs = @(Get-ItcJob -Seconds $script:Trj['jobs']); artifacts = @(@{ name = 'poshqc-test-results'; expired = $false }, @{ name = 'python-coverage'; expired = $false }); viewExit = 0
        }
    }

    function Join-ItcArgument {
        # Merges argument tables left to right; a later table's key replaces an earlier one.
        param([hashtable[]] $Part)
        $merged = @{}
        foreach ($table in $Part) { foreach ($key in $table.Keys) { $merged[$key] = $table[$key] } }
        return $merged
    }

    function Initialize-ItcGitHub {
        # Installs the gh and git fakes over the runs in script:Runs.
        param([object[]] $Run, [int] $ListExit = 0, [int] $DownloadExit = 0)
        $script:Runs = @($Run); $script:ListExit = $ListExit; $script:DownloadExit = $DownloadExit
        Mock Invoke-TestCadenceGhExe {
            param([string[]] $GhArgs)
            $json = { param($Value) [pscustomobject]@{ ExitCode = 0; Output = (ConvertTo-Json -InputObject $Value -Depth 8 -Compress) } }
            if ($GhArgs[0] -eq 'run' -and $GhArgs[1] -eq 'list') {
                if ($script:ListExit -ne 0) { return [pscustomobject]@{ ExitCode = $script:ListExit; Output = 'error' } }
                return (& $json @($script:Runs | ForEach-Object { @{ databaseId = $_.databaseId; createdAt = $_.createdAt; event = $_.event; headBranch = $_.headBranch; status = $_.status; conclusion = $_.conclusion; headSha = $_.headSha } }))
            }
            if ($GhArgs[0] -eq 'run' -and $GhArgs[1] -eq 'view') {
                $run = @($script:Runs | Where-Object { [string] $_.databaseId -eq $GhArgs[2] })[0]
                if ($run.viewExit -ne 0) { return [pscustomobject]@{ ExitCode = $run.viewExit; Output = 'error' } }
                return (& $json @{ jobs = $run.jobs })
            }
            if ($GhArgs[0] -eq 'api') {
                $id = ($GhArgs[1] -split '/')[-2]
                return (& $json @{ artifacts = @(@($script:Runs | Where-Object { [string] $_.databaseId -eq $id })[0].artifacts) })
            }
            if ($GhArgs[0] -eq 'run' -and $GhArgs[1] -eq 'download') { return [pscustomobject]@{ ExitCode = $script:DownloadExit; Output = '' } }
            throw "unexpected gh call: $($GhArgs -join ' ')"
        }
        Mock Invoke-TestCadenceGitExe { param([string[]] $GitArgs) if ($GitArgs[0] -eq 'merge-base' -and $GitArgs[1] -eq '--is-ancestor') { [pscustomobject]@{ ExitCode = 0; Output = '' } } else { [pscustomobject]@{ ExitCode = 0; Output = ('a' * 40) } } }
        Mock Write-TestCadenceText { param([string] $Path, [string] $Text) $script:Files[$Path] = $Text }
        Mock Read-TestCadenceText { param([string] $Path) if ($Path -eq 'config/test-cadence.json') { $script:ConfigText } else { $script:Files[$Path] } }
        Mock Read-TestCadenceDirectory { param([string] $Path) if ($script:Directory.ContainsKey($Path)) { , @($script:Directory[$Path]) } else { , @() } }
    }

    $script:PesterShard = '<testsuites><testsuite name="D:\a\drm-copilot\drm-copilot\tests\scripts\a.Tests.ps1" tests="2" failures="0" errors="0" skipped="0" time="1" /></testsuites>'
    $script:Koverage = '<report name="Pester"><package name="scripts/ci"><sourcefile name="c.psm1"><counter type="LINE" missed="1" covered="9" /></sourcefile></package><counter type="LINE" missed="1" covered="9" /></report>'
}

Describe 'Invoke-TestCadence refresh job mapping (TRJ)' {
    BeforeEach { $script:Files = @{}; $script:Directory = @{} }

    It 'ITC-TRJ-CASE <id> records the table seconds and job names' -ForEach $script:TrjCases {
        # Arrange: one qualifying run whose JOBS carry the row's change.
        $seconds = [ordered]@{} + $script:Trj['jobs']
        $change = $_['change']
        if ($change.Contains('only')) { foreach ($name in @($seconds.Keys | Where-Object { $_ -like 'poshqc / PowerShell QC shard *' })) { $seconds.Remove($name) }; foreach ($k in $change['only'].Keys) { $seconds[$k] = $change['only'][$k] } }
        foreach ($group in 'add', 'set') { if ($change.Contains($group)) { foreach ($k in $change[$group].Keys) { $seconds[$k] = $change[$group][$k] } } }
        $times = if ($change.Contains('times')) { $change['times'] } else { @{} }
        $run = Get-ItcRun -Id 1 -Created '2026-11-28T11:00:00Z'
        $run.jobs = @(Get-ItcJob -Seconds $seconds -Times $times)
        Initialize-ItcGitHub -Run @($run)

        # Act
        $result = Invoke-TestCadenceRefresh -RecordPath 'artifacts/test-cadence/ci-timings.json' -ConfigPath 'config/test-cadence.json' -NowProvider $script:Now
        $record = ConvertFrom-Json -InputObject $script:Files['artifacts/test-cadence/ci-timings.json'] -AsHashtable

        # Assert
        $result.reason | Should -BeExactly 'REFRESH_OK'
        foreach ($suite in $_['expected'].Keys) {
            $want = $_['expected'][$suite]
            $record['suites'][$suite]['seconds'] | Should -Be $want['seconds'] -Because "$suite seconds"
            @($record['suites'][$suite]['jobs'] | ForEach-Object { $_['name'] } | Sort-Object) | Should -Be @($want['names'] | Sort-Object)
            if ($want.Contains('excluded')) { foreach ($name in $want['excluded']) { @($record['suites'][$suite]['jobs'] | Where-Object { $_['name'] -eq $name }).Count | Should -Be 0 } }
        }
    }

    It 'ITC-TRJ-IDS-PINNED holds exactly TRJ-01 to TRJ-14' -ForEach @(@{ Ids = @($script:TrjCases | ForEach-Object { $_['id'] }) }) { $Ids | Should -Be @(1..14 | ForEach-Object { 'TRJ-{0:D2}' -f $_ }) }
}

Describe 'Invoke-TestCadence refresh run selection (TRN)' {
    BeforeEach { $script:Files = @{}; $script:Directory = @{} }

    It 'ITC-TRN-CASE <id> selects the table run and writes the record as stated' -ForEach $script:TrnCases {
        # Arrange: runs A and B from the data file, with the row's changes.
        $row = $_
        $runs = @{}
        foreach ($key in 'A', 'B') { $spec = $script:Trn['runs'][$key]; $runs[$key] = Get-ItcRun -Id $spec['databaseId'] -Created (ConvertTo-TestCadenceUtcText -Value $spec['createdAt']) -Sha $spec['headSha'] }
        foreach ($key in 'A', 'B') {
            $change = $row["change_$($key.ToLower())"]
            if ($null -eq $change) { continue }
            $run = $runs[$key]
            foreach ($field in 'event', 'headBranch', 'status', 'conclusion', 'createdAt', 'databaseId') { if ($change.Contains($field)) { $run[$field] = if ($field -eq 'createdAt') { ConvertTo-TestCadenceUtcText -Value $change[$field] } else { $change[$field] } } }
            if ($change['full_run'] -eq 'skipped') { @($run.jobs | Where-Object { $_.name -eq 'CI full run' })[0].conclusion = 'skipped' }
            if ($change['full_run'] -eq 'absent') { $run.jobs = @($run.jobs | Where-Object { $_.name -ne 'CI full run' }) }
            if ($change.Contains('remove_prefix')) { $run.jobs = @($run.jobs | Where-Object { -not $_.name.StartsWith($change['remove_prefix']) }) }
            if ($change.Contains('job_conclusion')) { foreach ($name in $change['job_conclusion'].Keys) { @($run.jobs | Where-Object { $_.name -eq $name })[0].conclusion = $change['job_conclusion'][$name] } }
            if ($change.Contains('artifact_expired')) { @($run.artifacts | Where-Object { $_.name -eq $change['artifact_expired'] })[0].expired = $true }
            if ($change.Contains('artifact_absent')) { $run.artifacts = @($run.artifacts | Where-Object { $_.name -ne $change['artifact_absent'] }) }
        }
        if ($row['view_exit_a']) { $runs['A'].viewExit = $row['view_exit_a'] }
        $order = if ($row['order']) { $row['order'] } else { @('A', 'B') }
        Initialize-ItcGitHub -Run @($order | ForEach-Object { $runs[$_] }) -ListExit $(if ($row['list_exit']) { $row['list_exit'] } else { 0 })
        if ($row['existing_record']) { $script:Files['artifacts/test-cadence/ci-timings.json'] = 'existing' }

        # Act
        $result = Invoke-TestCadenceRefresh -RecordPath 'artifacts/test-cadence/ci-timings.json' -ConfigPath 'config/test-cadence.json' -NowProvider $script:Now

        # Assert
        $result.reason | Should -BeExactly $row['reason']
        $result.exit_code | Should -Be $row['exit']
        Should -Invoke Write-TestCadenceText -Times $row['writes'] -Exactly
        if ($row['writes'] -eq 0) { if ($row['existing_record']) { $script:Files['artifacts/test-cadence/ci-timings.json'] | Should -BeExactly 'existing' }; return }
        $text = $script:Files['artifacts/test-cadence/ci-timings.json']
        $record = ConvertFrom-Json -InputObject $text -AsHashtable
        $record['run_id'] | Should -Be $runs[$row['selection']].databaseId
        if ($row['per_file']) { foreach ($suite in $row['per_file'].Keys) { $record['suites'][$suite]['per_file_coverage'] | Should -Be $row['per_file'][$suite] } }
        if ($row['read_back']) {
            $state = Get-TestCadenceRecordState -Text $text -Config $script:Config -NowProvider $script:Now -AncestryProvider { 0 }
            $state.State | Should -BeExactly $row['read_back'] -Because "record detail $($state.Detail)"
            $text | Should -Not -Match '[A-Za-z]:[\\/]|Users|home/|session'
        }
    }

    It 'ITC-TRN-IDS-PINNED holds exactly TRN-01 to TRN-20' -ForEach @(@{ Ids = @($script:TrnCases | ForEach-Object { $_['id'] }) }) { $Ids | Should -Be @(1..20 | ForEach-Object { 'TRN-{0:D2}' -f $_ }) }

    It 'ITC-REFRESH-QUALIFY-<Case> skips the newer run and selects the older qualifying run' -ForEach @(
        @{ Case = 'NEGATIVE-DURATION'; Job = 'poshqc / PowerShell QC shard 1'; Edit = 'negative' }
        @{ Case = 'NO-STARTED-AT'; Job = 'quality-checks7 / Python 3.13 coverage shard 1'; Edit = 'nostart' }
        @{ Case = 'NO-COMPLETED-AT'; Job = 'root-typescript-tests / Root TypeScript Tests (ubuntu-latest)'; Edit = 'noend' }
        @{ Case = 'NO-JOB-PYTEST'; Job = 'quality-checks7 / Python 3.13 coverage shard '; Edit = 'remove' }
        @{ Case = 'NO-JOB-JEST'; Job = 'root-typescript-tests / Root TypeScript Tests ('; Edit = 'remove' }
        @{ Case = 'NO-JOB-JEST-EXTENSION'; Job = 'drm-copilot-extension-tests / drm-copilot Extension Tests ('; Edit = 'remove' }
        @{ Case = 'JOB-NOT-SUCCESS-PYTEST'; Job = 'quality-checks7 / Python 3.13 coverage shard 2'; Edit = 'failure' }
        @{ Case = 'JOB-NOT-SUCCESS-JEST'; Job = 'root-typescript-tests / Root TypeScript Tests (windows-latest)'; Edit = 'failure' }
        @{ Case = 'JOB-NOT-SUCCESS-JEST-EXTENSION'; Job = 'drm-copilot-extension-tests / drm-copilot Extension Tests (windows-latest)'; Edit = 'failure' }
    ) {
        # Arrange: run A (newer) carries the defect; run B (older) qualifies.
        $a = Get-ItcRun -Id 200 -Created '2026-11-28T10:00:00Z'; $b = Get-ItcRun -Id 100 -Created '2026-11-27T10:00:00Z'
        switch ($Edit) {
            'remove' { $a.jobs = @($a.jobs | Where-Object { -not $_.name.StartsWith($Job) }) }
            default {
                $target = @($a.jobs | Where-Object { $_.name -eq $Job })[0]
                if ($Edit -eq 'negative') { $target.completedAt = '2026-11-28T09:59:00Z' } elseif ($Edit -eq 'nostart') { $target.Remove('startedAt') } elseif ($Edit -eq 'noend') { $target.Remove('completedAt') } else { $target.conclusion = 'failure' }
            }
        }
        Initialize-ItcGitHub -Run @($a, $b)

        # Act
        $result = Invoke-TestCadenceRefresh -RecordPath 'artifacts/test-cadence/ci-timings.json' -ConfigPath 'config/test-cadence.json' -NowProvider $script:Now

        # Assert
        $result.reason | Should -BeExactly 'REFRESH_OK'
        $result.exit_code | Should -Be 0
        $result.run_id | Should -Be 100
        Should -Invoke Write-TestCadenceText -Times 1 -Exactly
    }

    It 'ITC-REFRESH-RECORD writes the TR-2 fields and no path, host, user, or session value' {
        Initialize-ItcGitHub -Run @((Get-ItcRun -Id 7 -Created '2026-11-28T11:00:00Z'))
        $null = Invoke-TestCadenceRefresh -RecordPath 'artifacts/test-cadence/ci-timings.json' -ConfigPath 'config/test-cadence.json' -NowProvider $script:Now
        $record = ConvertFrom-Json -InputObject $script:Files['artifacts/test-cadence/ci-timings.json'] -AsHashtable
        @($record.Keys) | Should -Be @('schema_version', 'workflow', 'run_id', 'event', 'branch', 'head_sha', 'run_created_at', 'recorded_at', 'suites')
        $script:Files['artifacts/test-cadence/ci-timings.json'] | Should -Match '"recorded_at": "2026-11-28T12:00:00Z"'
        $script:Files['artifacts/test-cadence/ci-timings.json'] | Should -Not -Match '[A-Za-z]:[\\/]|Users|home/|session'
    }

    It 'ITC-REFRESH-DEFAULT-PATH writes artifacts/test-cadence/ci-timings.json when no path is given' {
        Initialize-ItcGitHub -Run @((Get-ItcRun -Id 7 -Created '2026-11-28T11:00:00Z'))
        $null = Invoke-TestCadenceCommand -Argument @{ Command = 'refresh'; RecordPath = 'artifacts/test-cadence/ci-timings.json'; ConfigPath = 'config/test-cadence.json' } -NowProvider $script:Now
        Should -Invoke Write-TestCadenceText -Times 1 -Exactly -ParameterFilter { $Path -eq 'artifacts/test-cadence/ci-timings.json' }
    }

    It 'ITC-REFRESH-RUN-LIMIT reads at most 20 runs from gh run list' {
        Initialize-ItcGitHub -Run @((Get-ItcRun -Id 7 -Created '2026-11-28T11:00:00Z'))
        $null = Invoke-TestCadenceRefresh -RecordPath 'artifacts/test-cadence/ci-timings.json' -ConfigPath 'config/test-cadence.json' -NowProvider $script:Now
        Should -Invoke Invoke-TestCadenceGhExe -Times 1 -Exactly -ParameterFilter { ($GhArgs -join ' ') -match '^run list .*--limit 20' }
    }
}

Describe 'Invoke-TestCadence command results and exit codes' {
    BeforeEach {
        $script:Files = @{}; $script:Directory = @{}
        $record = (Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'data/timing-record-fields.json') | ConvertFrom-Json -AsHashtable)['base']
        $script:Files['artifacts/test-cadence/ci-timings.json'] = $record
        Initialize-ItcGitHub -Run @((Get-ItcRun -Id 46196706404 -Created '2026-11-28T11:00:00Z'))
        foreach ($n in 1..2) { $script:Directory["artifacts/test-cadence/46196706404/pester/poshqc-test-results-shard-$n"] = @([pscustomobject]@{ Name = 'pester-junit.xml'; Text = $script:PesterShard }) }
        $script:Base = @{ RecordPath = 'artifacts/test-cadence/ci-timings.json'; ConfigPath = 'config/test-cadence.json' }
    }

    It 'ITC-RESULT-FIELDS-<Command> carries the common fields' -ForEach @(
        @{ Command = 'refresh'; Extra = @{} }, @{ Command = 'resolve'; Extra = @{ Suite = @('jest'); Runtime = 'claude' } }, @{ Command = 'diagnose'; Extra = @{ Suite = @('jest'); RunId = 46196706404 } }
        @{ Command = 'baseline'; Extra = @{ Suite = @('jest') } }, @{ Command = 'compare'; Extra = @{ Suite = @('jest'); BaselineEvidence = 'b.md'; HeadLocal = $true } }, @{ Command = 'restart-decision'; Extra = @{ ChangedPath = @('a.ps1') } }
    ) {
        $script:Files['b.md'] = 'Result JSON: {"suites":[]}'
        $result = Invoke-TestCadenceCommand -Argument (Join-ItcArgument @{ Command = $Command }, $script:Base, $Extra) -NowProvider $script:Now
        $result.schema_version | Should -Be 1
        $result.command | Should -BeExactly $Command
        $result.Contains('exit_code') | Should -BeTrue
        @($result.errors).Count | Should -Be 0
    }

    It 'ITC-EXIT-<Command>-<Code> returns exit <Code>' -ForEach @(
        @{ Command = 'refresh'; Code = 0; Extra = @{} }, @{ Command = 'refresh'; Code = 2; Extra = @{ ConfigPath = '../x.json' } }
        @{ Command = 'resolve'; Code = 0; Extra = @{ Suite = @('jest'); Runtime = 'claude' } }, @{ Command = 'resolve'; Code = 2; Extra = @{ Suite = @('jest'); Runtime = 'other' } }, @{ Command = 'resolve'; Code = 3; Extra = @{ Suite = @('bats'); Runtime = 'claude' } }
        @{ Command = 'diagnose'; Code = 0; Extra = @{ Suite = @('pester'); RunId = 46196706404 } }, @{ Command = 'diagnose'; Code = 1; Extra = @{ Suite = @('jest'); RunId = 46196706404 } }, @{ Command = 'diagnose'; Code = 2; Extra = @{ Suite = @('jest') } }
        @{ Command = 'baseline'; Code = 3; Extra = @{ Suite = @('jest') } }, @{ Command = 'baseline'; Code = 2; Extra = @{} }
        @{ Command = 'compare'; Code = 3; Extra = @{ Suite = @('jest'); BaselineEvidence = 'b.md'; HeadLocal = $true } }, @{ Command = 'compare'; Code = 2; Extra = @{ Suite = @('jest'); BaselineEvidence = 'missing.md'; HeadLocal = $true } }
        @{ Command = 'restart-decision'; Code = 0; Extra = @{ ChangedPath = @('a.ps1') } }, @{ Command = 'restart-decision'; Code = 2; Extra = @{ ChangedPath = @('/a.ps1') } }
    ) {
        $script:Files['b.md'] = 'Result JSON: {"suites":[]}'
        (Invoke-TestCadenceCommand -Argument (Join-ItcArgument @{ Command = $Command }, $script:Base, $Extra) -NowProvider $script:Now).exit_code | Should -Be $Code
    }

    It 'ITC-EXIT-PRECEDENCE-<Case>' -ForEach @(@{ Case = '2-over-1'; Codes = @(1, 2); Want = 2 }, @{ Case = '1-over-3'; Codes = @(3, 1); Want = 1 }, @{ Case = '3-over-0'; Codes = @(0, 3); Want = 3 }) {
        Get-TestCadenceExitCode -Code $Codes | Should -Be $Want
    }

    It 'ITC-RESOLVE-DIAGNOSE-SAME-RUN downloads the artifacts of the timing record run' {
        $result = Invoke-TestCadenceCommand -Argument (@{ Command = 'resolve'; Suite = @('pester'); Runtime = 'claude' } + $script:Base) -NowProvider $script:Now
        $result.suites[0].diagnostic | Should -BeExactly 'pass'
        Should -Invoke Invoke-TestCadenceGhExe -ParameterFilter { ($GhArgs -join ' ').StartsWith('run download 46196706404 ') }
    }

    It 'ITC-RESOLVE-DOWNLOAD-FAILURE gives DIAGNOSTIC_NOT_RUN and CURRENT' {
        $script:DownloadExit = 1; $script:Directory = @{}
        $result = Invoke-TestCadenceCommand -Argument (@{ Command = 'resolve'; Suite = @('pester'); Runtime = 'claude' } + $script:Base) -NowProvider $script:Now
        $result.suites[0].reason | Should -BeExactly 'DIAGNOSTIC_NOT_RUN'
        $result.suites[0].effective_cadence | Should -BeExactly 'CURRENT'
        $result.exit_code | Should -Be 3
    }

    It 'ITC-DOWNLOAD-TARGET passes the configured artifact names and a repository-relative folder' {
        $script:Directory = @{}
        $null = Invoke-TestCadenceCommand -Argument (@{ Command = 'diagnose'; Suite = @('pester'); RunId = 46196706404 } + $script:Base) -NowProvider $script:Now
        foreach ($n in 1..6) { Should -Invoke Invoke-TestCadenceGhExe -Times 1 -Exactly -ParameterFilter { ($GhArgs -join ' ') -eq "run download 46196706404 -n poshqc-test-results-shard-$n -D artifacts/test-cadence/46196706404/pester/poshqc-test-results-shard-$n" } }
    }
}

Describe 'Invoke-TestCadence baseline and compare' {
    BeforeEach {
        $script:Files = @{}; $script:Directory = @{}
        $run = Get-ItcRun -Id 9 -Created '2026-11-28T11:00:00Z'
        Initialize-ItcGitHub -Run @($run)
        $script:Directory['artifacts/test-cadence/9/pester/poshqc-test-results'] = @([pscustomobject]@{ Name = 'pester-junit-shard-1.xml'; Text = $script:PesterShard }, [pscustomobject]@{ Name = 'powershell-coverage.koverage.xml'; Text = $script:Koverage })
    }

    It 'ITC-BASELINE-MERGE-BASE reads the green push run on the merge base' {
        $result = Invoke-TestCadenceBaseline -Suite @('pester') -Config $script:Config
        $result.merge_base | Should -BeExactly ('a' * 40)
        $result.suites[0].source | Should -BeExactly 'ci-merge-base'
        $result.suites[0].run_id | Should -Be 9
        Should -Invoke Invoke-TestCadenceGitExe -ParameterFilter { ($GitArgs -join ' ') -eq 'merge-base origin/main HEAD' }
    }

    It 'ITC-BASELINE-NEWEST-OF-TWO selects the newer of two qualifying merge-base runs' {
        Initialize-ItcGitHub -Run @((Get-ItcRun -Id 8 -Created '2026-11-28T09:00:00Z'), (Get-ItcRun -Id 9 -Created '2026-11-28T11:00:00Z'))
        (Invoke-TestCadenceBaseline -Suite @('pester') -Config $script:Config).suites[0].run_id | Should -Be 9
    }

    It 'ITC-BASELINE-REJECT-<Case> gives BASELINE_NO_GREEN_RUN' -ForEach @(
        @{ Case = 'pull_request'; Field = 'event'; Value = 'pull_request' }, @{ Case = 'failure'; Field = 'conclusion'; Value = 'failure' }
        @{ Case = 'in_progress'; Field = 'status'; Value = 'in_progress' }, @{ Case = 'other-headSha'; Field = 'headSha'; Value = ('c' * 40) }
        @{ Case = 'no-full-run'; Field = 'fullRun'; Value = 'skipped' }
    ) {
        $run = Get-ItcRun -Id 9 -Created '2026-11-28T11:00:00Z'
        if ($Field -eq 'fullRun') { @($run.jobs | Where-Object { $_.name -eq 'CI full run' })[0].conclusion = $Value } else { $run[$Field] = $Value }
        Initialize-ItcGitHub -Run @($run)
        $result = Invoke-TestCadenceBaseline -Suite @('pester') -Config $script:Config
        $result.suites[0].detail | Should -BeExactly 'BASELINE_NO_GREEN_RUN'
        $result.exit_code | Should -Be 3
    }

    It 'ITC-BASELINE-FALLBACK-<Code>' -ForEach @(@{ Code = 'BASELINE_ARTIFACT_EXPIRED'; Edit = 'expired' }, @{ Code = 'BASELINE_ARTIFACT_MISSING'; Edit = 'absent' }, @{ Code = 'BASELINE_COVERAGE_ABSENT'; Edit = 'nocoverage' }, @{ Code = 'BASELINE_UNPARSEABLE'; Edit = 'bad' }) {
        $run = Get-ItcRun -Id 9 -Created '2026-11-28T11:00:00Z'
        if ($Edit -eq 'expired') { $run.artifacts[0].expired = $true } elseif ($Edit -eq 'absent') { $run.artifacts = @($run.artifacts[1]) }
        Initialize-ItcGitHub -Run @($run)
        if ($Edit -eq 'nocoverage') { $script:Directory['artifacts/test-cadence/9/pester/poshqc-test-results'] = @([pscustomobject]@{ Name = 'pester-junit-shard-1.xml'; Text = $script:PesterShard }) }
        if ($Edit -eq 'bad') { $script:Directory['artifacts/test-cadence/9/pester/poshqc-test-results'] = @([pscustomobject]@{ Name = 'pester-junit-shard-1.xml'; Text = $script:PesterShard }, [pscustomobject]@{ Name = 'powershell-coverage.koverage.xml'; Text = 'not xml' }) }
        (Invoke-TestCadenceBaseline -Suite @('pester') -Config $script:Config).suites[0].detail | Should -BeExactly $Code
    }

    It 'ITC-BASELINE-JEST-FALLBACK always falls back for a Jest suite' {
        (Invoke-TestCadenceBaseline -Suite @('jest') -Config $script:Config).suites[0].source | Should -BeExactly 'local-fallback'
    }

    It 'ITC-BASELINE-ARTIFACTS-<Suite> downloads <Artifact>' -ForEach @(@{ Suite = 'pester'; Artifact = 'poshqc-test-results' }, @{ Suite = 'pytest'; Artifact = 'python-coverage' }) {
        $script:Directory = @{}
        $null = Invoke-TestCadenceBaseline -Suite @($Suite) -Config $script:Config
        Should -Invoke Invoke-TestCadenceGhExe -ParameterFilter { ($GhArgs -join ' ') -match " -n $Artifact -D " }
    }

    It 'ITC-COMPARE-HEAD-RUN compares the PR-head run with the baseline evidence' {
        $baseline = Invoke-TestCadenceBaseline -Suite @('pester') -Config $script:Config
        $script:Files['b.md'] = ConvertTo-TestCadenceEvidenceText -Result $baseline -CommandLine 'baseline' -Now $script:Clock
        $result = Invoke-TestCadenceCompare -Suite @('pester') -BaselineEvidence 'b.md' -HeadRunId 9 -Config $script:Config
        $result.head_source | Should -BeExactly 'ci-run'
        $result.suites[0].status | Should -BeExactly 'pass'
        $result.exit_code | Should -Be 0
    }

    It 'ITC-COMPARE-HEAD-LOCAL compares the local coverage outputs' {
        $baseline = Invoke-TestCadenceBaseline -Suite @('pester') -Config $script:Config
        $script:Files['b.md'] = ConvertTo-TestCadenceEvidenceText -Result $baseline -CommandLine 'baseline' -Now $script:Clock
        $script:Files['artifacts/pester/pester-junit.xml'] = $script:PesterShard
        $script:Files['artifacts/pester/powershell-coverage.xml'] = $script:Koverage.Replace('missed="1" covered="9"', 'missed="5" covered="5"')
        $result = Invoke-TestCadenceCompare -Suite @('pester') -BaselineEvidence 'b.md' -HeadLocal -Config $script:Config
        $result.head_source | Should -BeExactly 'local'
        @($result.suites[0].reasons) | Should -Contain 'COMPARE_FILE_COVERAGE_DROP'
        $result.exit_code | Should -Be 1
    }
}

Describe 'Invoke-TestCadence evidence, paths, and dot-sourcing' {
    BeforeEach { $script:Files = @{}; $script:Directory = @{}; Initialize-ItcGitHub -Run @((Get-ItcRun -Id 9 -Created '2026-11-28T11:00:00Z')) }

    It 'ITC-EVIDENCE-RESOLVE renders the FR-2 fields' {
        $script:Files['artifacts/test-cadence/ci-timings.json'] = (Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'data/timing-record-fields.json') | ConvertFrom-Json -AsHashtable)['base']
        $result = Invoke-TestCadenceCommand -Argument @{ Command = 'resolve'; Suite = @('jest'); Runtime = 'claude'; RecordPath = 'artifacts/test-cadence/ci-timings.json'; ConfigPath = 'config/test-cadence.json' } -NowProvider $script:Now
        $text = ConvertTo-TestCadenceEvidenceText -Result $result -CommandLine 'Invoke-TestCadence.ps1 resolve' -Now $script:Clock -RequestedSuite @('jest')
        foreach ($token in 'Timestamp: 2026-11-28T12-00', 'Command: Invoke-TestCadence.ps1 resolve', 'EXIT_CODE: ', 'Output Summary:', 'run id: 46196706404', 'jest: seconds 360', 'measured tier T6', 'effective cadence', 'reason ', 'Result JSON: ') { $text | Should -Match ([regex]::Escape($token)) }
    }

    It 'ITC-EVIDENCE-RESOLVE-INVALID records each error and CURRENT for every requested suite' {
        $result = Invoke-TestCadenceCommand -Argument @{ Command = 'resolve'; Suite = @('pester', 'pytest'); Runtime = 'nope'; RecordPath = 'x.json'; ConfigPath = 'config/test-cadence.json' } -NowProvider $script:Now
        $text = ConvertTo-TestCadenceEvidenceText -Result $result -CommandLine 'resolve' -Now $script:Clock -RequestedSuite @('pester', 'pytest')
        $text | Should -Match 'EXIT_CODE: 2'
        $text | Should -Match 'error: parameter -Runtime'
        foreach ($suite in 'pester', 'pytest') { $text | Should -Match "- ${suite}: effective cadence CURRENT" }
    }

    It 'ITC-EVIDENCE-BASELINE renders the BL-4 fields and the Result JSON line' {
        $script:Directory['artifacts/test-cadence/9/pester/poshqc-test-results'] = @([pscustomobject]@{ Name = 'pester-junit-shard-1.xml'; Text = $script:PesterShard }, [pscustomobject]@{ Name = 'powershell-coverage.koverage.xml'; Text = $script:Koverage })
        $text = ConvertTo-TestCadenceEvidenceText -Result (Invoke-TestCadenceBaseline -Suite @('pester') -Config $script:Config) -CommandLine 'Invoke-TestCadence.ps1 baseline' -Now $script:Clock
        foreach ($token in 'merge base: ', 'run id 9', 'passed 2', 'failed 0', 'repository line 90', 'scripts/ci/c.psm1: line 90') { $text | Should -Match ([regex]::Escape($token)) }
        @(ConvertFrom-TestCadenceBaselineEvidence -Text $text).Count | Should -Be 1
    }

    It 'ITC-EVIDENCE-BASELINE-FALLBACK records the fallback reason' {
        $text = ConvertTo-TestCadenceEvidenceText -Result (Invoke-TestCadenceBaseline -Suite @('jest') -Config $script:Config) -CommandLine 'baseline' -Now $script:Clock
        $text | Should -Match 'source local-fallback; reason CI_BASELINE_UNAVAILABLE; detail BASELINE_ARTIFACT_MISSING'
    }

    It 'ITC-PATH-PARAM-INVALID-<Command> rejects an absolute path without echoing it' -ForEach @(
        @{ Command = 'refresh'; Extra = @{} }, @{ Command = 'resolve'; Extra = @{ Suite = @('pester'); Runtime = 'claude' } }, @{ Command = 'diagnose'; Extra = @{ Suite = @('pester'); RunId = 9 } }
        @{ Command = 'baseline'; Extra = @{ Suite = @('pester') } }, @{ Command = 'compare'; Extra = @{ Suite = @('pester'); HeadLocal = $true; BaselineEvidence = 'b.md' } }, @{ Command = 'restart-decision'; Extra = @{ ChangedPath = @('a.ps1') } }
    ) {
        $argument = @{ Command = $Command; RecordPath = 'artifacts/test-cadence/ci-timings.json'; ConfigPath = 'C:/work/test-cadence.json' }
        $argument += $Extra
        $result = Invoke-TestCadenceCommand -Argument $argument -NowProvider $script:Now
        $result.exit_code | Should -Be 2
        ($result.errors -join ' ') | Should -Not -Match 'C:/work'
    }

    It 'ITC-DOT-SOURCE-NO-MAIN defines the functions and runs no command when dot-sourced' {
        @($script:DotSourceOutput).Count | Should -Be 0
        Get-Command Invoke-TestCadenceCommand -CommandType Function | Should -Not -BeNullOrEmpty
    }

    It 'ITC-NO-HOST-PATH holds no host path in the entry script' {
        Get-Content -Raw -LiteralPath $script:EntryScript | Should -Not -Match '[A-Za-z]:[\\/][A-Za-z]|\\Users\\|/home/[a-z]'
    }
}

Describe 'Invoke-TestCadence main block and read seams' {
    It 'ITC-MAIN-JSON splits comma-joined values and returns the JSON text and the command exit code' {
        # Arrange
        Mock Invoke-TestCadenceCommand { @{ command = 'resolve'; exit_code = 3; suites = @() } }

        # Act
        $main = Invoke-TestCadenceMain -BoundParameters @{ Command = 'resolve'; Suite = @('pester,pytest'); ChangedPath = @('a.ps1,b.py') } -NowProvider $script:Now

        # Assert
        $main.ExitCode | Should -Be 3
        ($main.Text | ConvertFrom-Json).exit_code | Should -Be 3
        Should -Invoke Invoke-TestCadenceCommand -Times 1 -Exactly -ParameterFilter { ($Argument['Suite'] -join '|') -eq 'pester|pytest' -and ($Argument['ChangedPath'] -join '|') -eq 'a.ps1|b.py' }
    }

    It 'ITC-MAIN-EVIDENCE renders the evidence body with the command line of the bound parameters' {
        # Arrange
        Mock Invoke-TestCadenceCommand { @{ command = 'resolve'; exit_code = 0; suites = @() } }
        Mock ConvertTo-TestCadenceEvidenceText { 'EVIDENCE-BODY' }

        # Act
        $main = Invoke-TestCadenceMain -BoundParameters @{ Command = 'resolve'; Format = 'evidence'; Suite = @('pester'); FastMode = [switch]::new($true) } -NowProvider $script:Now

        # Assert
        $main.Text | Should -BeExactly 'EVIDENCE-BODY'
        $main.ExitCode | Should -Be 0
        Should -Invoke ConvertTo-TestCadenceEvidenceText -Times 1 -Exactly -ParameterFilter { $CommandLine.StartsWith('Invoke-TestCadence.ps1 resolve ') -and $CommandLine.Contains('-FastMode') -and $CommandLine.Contains('-Suite pester') -and ($RequestedSuite -join '|') -eq 'pester' }
    }

    It 'ITC-SEAM-READ-TEXT reads a committed file and returns nothing for an absent one' {
        # Act
        $present = Read-TestCadenceText -Path 'config/test-cadence.json'
        $absent = Read-TestCadenceText -Path 'config/test-cadence.absent.json'

        # Assert
        $present | Should -Match '"schema_version"'
        $absent | Should -BeNullOrEmpty
    }

    It 'ITC-SEAM-READ-DIRECTORY lists committed files with forward-slash names and nothing for an absent folder' {
        # Act
        $items = Read-TestCadenceDirectory -Path 'tests/scripts/claude-skills/test-execution-policy/data'
        $absent = Read-TestCadenceDirectory -Path 'tests/scripts/claude-skills/test-execution-policy/absent-data'

        # Assert
        @($items | ForEach-Object { $_.Name }) | Should -Contain 'refresh-job-mapping.json'
        @($items | Where-Object { $_.Text.Contains('Normative Refresh Job-Mapping Table') } | ForEach-Object { $_.Name }) | Should -Be @('refresh-job-mapping.json')
        $absent.Count | Should -Be 0
    }

    It 'ITC-UNKNOWN-COMMAND returns exit 2 and names the allowed commands' {
        # Act
        $result = Invoke-TestCadenceCommand -Argument @{ Command = 'unknown' } -NowProvider $script:Now

        # Assert
        $result.exit_code | Should -Be 2
        ($result.errors -join ' ') | Should -Match 'refresh, resolve, diagnose, baseline, compare, or restart-decision'
    }
}
