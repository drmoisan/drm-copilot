# Pester data-driven test of the issue #1245 normative behavior tables (spec Tables A, B, and C) for
# .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1. The Logic hub is
# dot-sourced; every function under test is pure. Each row builds the summary with the built-in US
# Eastern zone and the next-step map of its fixture, composes the TL;DR and Full output, and asserts
# the row's cells. Instants are [datetime] literals of kind Utc; no test reads the clock or the host zone.

BeforeAll {
    $script:logicPath = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1'
    . $script:logicPath

    $script:defaults = Resolve-EpicProgressStepDefault
    $script:planText = @(
        '- [x] [P0-T1] Record the baseline.'
        '- [ ] [P1-T1] Add the `New-EpicProgressEasternZone` rule. Acceptance: tests pass.'
        '- [ ] [P1-T2] Write the zone resolver.'
        '- [ ] [P1-T3] Render the `| Feature | Next step |` table.'
        '- [ ] [P1-T4] [phase-gate] Run the phase gate.'
    ) -join "`n"
    $script:cycleText = @{ 'remediation-1.md' = '- [ ] [P1-T1] Fix the label.' }

    function Get-TestStepRecord {
        # Step records from the spec notation 'type:status', 'exec <plan file>/<task id>:status', and a 'c1 ' cycle prefix.
        param([string] $Issue, [string[]] $Entry)
        foreach ($text in $Entry) {
            $cycle = 0
            if ($text.StartsWith('c1 ')) { $cycle = 1; $text = $text.Substring(3) }
            $body, $status = $text -split ':'
            if ($body.StartsWith('exec ')) {
                $file, $task = $body.Substring(5) -split '/'
                Get-EpicProgressStepRecord -Issue $Issue -Type 'execution' -Cycle $cycle -Status $status -Key "$Issue|exec|$file|$task"
            } else {
                Get-EpicProgressStepRecord -Issue $Issue -Type $body -Cycle $cycle -Status $status
            }
        }
    }

    function Get-TestFixtureEntry {
        # The step-list notation of step fixtures S1 to S11 (spec Table B), in Get-EpicProgressItemStep order.
        param([string] $Name)
        $typed = { param([string[]] $Type, [string] $Status) foreach ($name in $Type) { "$($name):$Status" } }
        $exec = { param([string[]] $Status) $ids = @('P0-T1', 'P1-T1', 'P1-T2', 'P1-T3', 'P1-T4'); for ($i = 0; $i -lt 5; $i++) { "exec plan.md/$($ids[$i]):$($Status[$i])" } }
        $pre = @('research', 'spec', 'plan', 'preflight')
        $post = @('review', 'pr', 'ci', 'merge')
        switch ($Name) {
            'S1' { & $typed $pre 'done'; & $exec (@('done') * 5); 'review:in_progress'; & $typed @('pr', 'ci', 'merge') 'remaining' }
            'S2' { & $typed $pre 'done'; & $exec @('done', 'done', 'done', 'done', 'in_progress'); & $typed $post 'remaining' }
            'S3' { & $typed $pre 'done'; & $exec @('done', 'done', 'done', 'in_progress', 'remaining'); & $typed $post 'remaining' }
            'S4' { & $typed $pre 'done'; & $exec @('done', 'in_progress', 'remaining', 'remaining', 'remaining'); & $typed $post 'remaining' }
            'S5' { 'research:done'; 'spec:in_progress'; & $typed @('plan', 'preflight') 'remaining'; & $typed $post 'remaining' }
            'S6' { & $typed @('research', 'spec', 'plan') 'done'; 'preflight:in_progress'; & $typed $post 'remaining' }
            'S7' { & $typed $pre 'done'; & $exec (@('done') * 5); 'review:done'; & $typed @('pr', 'ci', 'merge') 'remaining'; 'c1 plan:remaining'; 'c1 preflight:remaining'; 'c1 exec remediation-1.md/P1-T1:remaining'; 'c1 review:remaining' }
            'S8' { & $typed $pre 'done'; & $exec (@('done') * 5); 'review:done'; & $typed @('pr', 'ci', 'merge') 'remaining'; 'c1 exec remediation-1.md/P1-T1:in_progress'; 'c1 review:remaining' }
            'S9' { & $typed $pre 'done'; & $exec (@('done') * 5); & $typed @('review', 'pr', 'ci') 'done'; 'merge:remaining'; 'c1 exec remediation-1.md/P1-T1:done'; 'c1 review:done'; 'c1 ci:remaining' }
            'S10' { & $typed $pre 'done'; & $exec @('done', 'blocked', 'remaining', 'remaining', 'remaining'); & $typed $post 'remaining' }
            'S11' { & $typed $pre 'done'; & $exec (@('done') * 5); & $typed @('review', 'pr', 'ci') 'done'; 'merge:remaining' }
        }
    }

    function Get-TestFeatureRecord {
        # A feature record with its step list (Total and Done count steps) and the matching item record.
        param([string] $Issue, [string] $State, [string] $Fixture = '')
        $entries = @('merge:done')
        if ($State -eq 'Blocked') { $entries = @('merge:blocked') }
        if ($State -eq 'Pending') { $entries = @('merge:remaining') }
        if ($Fixture) { $entries = @(Get-TestFixtureEntry -Name $Fixture) }
        $steps = @(Get-TestStepRecord -Issue $Issue -Entry $entries)
        $execution = @($steps | Where-Object { $_.Type -eq 'execution' -and $_.Cycle -eq 0 })
        $planText = $script:planText
        if ($Fixture -eq 'S6') { $planText = '' }
        [pscustomobject]@{
            Feature = [pscustomobject]@{
                Issue = $Issue; Wave = 1; Band = ''; Total = $steps.Count; Done = @($steps | Where-Object { $_.Status -eq 'done' }).Count; State = $State
                Phase = ''; Pr = ''; BlockedReason = 'halt'; TasksDone = @($execution | Where-Object { $_.Status -eq 'done' }).Count; TasksTotal = $execution.Count; Step = [object[]] $steps
            }
            Item    = [pscustomobject]@{ Issue = $Issue; PlanFile = 'plan.md'; PlanText = $planText; CycleText = $script:cycleText }
        }
    }

    function Get-TestOutput {
        # The TL;DR and Full output of one row: Records from Get-TestFeatureRecord, the subject, the issue, and the instants.
        param([object[]] $Record, [string] $Subject, [datetime] $NowUtc, [datetime] $StartUtc = ([datetime]::new(2026, 1, 5, 9, 0, 0, [System.DateTimeKind]::Utc)))
        $feature = @($Record | ForEach-Object { $_.Feature })
        $steps = @($feature | ForEach-Object { $_.Step })
        $nowUnix = [DateTimeOffset]::new($NowUtc).ToUnixTimeSeconds()
        $estimate = Get-EpicProgressTypeEstimate -Step $steps -Ledger @{} -Default $script:defaults -NowUnixSeconds $nowUnix
        $path = [pscustomobject]@{
            Feature = @(); Excluded = @(); DefaultRate = 12.0; Pooled = [pscustomobject]@{ Median = [double]::NaN; StandardDeviation = [double]::NaN; Count = 0; Rate = @() }
            Cap = 4; CapSource = 'built-in'; DependencySource = 'waves'; GraphMessage = ''; Tail = [pscustomobject]@{ TailSeconds = 0.0; PredictedSync = $false; Step = @() }
            FinishSeconds = 0.0; HeadlineSeconds = 0.0; Chain = '#1 -> tail'; SerialSumSeconds = 0.0
            Range = [pscustomobject]@{ FastSeconds = [double]::NaN; SlowSeconds = [double]::NaN; NoUpperBound = $false; StandardDeviation = [double]::NaN; SdSource = 'n/a'; Reason = 'none' }
        }
        $issue = '42'
        if ($Subject -eq 'Item') { $issue = '1118' }
        $nextStep = Get-EpicProgressNextStepMap -Item @($Record | ForEach-Object { $_.Item }) -Feature $feature
        $summary = Get-EpicProgressSummary -Feature $feature -Estimate $estimate -CriticalPath $path -Subject $Subject -StartUtc $StartUtc -NowUtc $NowUtc -WeeklyPct 10 -BaselineWeeklyPct 0 -EpicIssue $issue -EpicName '' -EasternZone (New-EpicProgressEasternZone) -NextStep $nextStep
        [pscustomobject]@{
            Tldr = [string[]] @(Get-EpicProgressReportLine -Summary $summary -Mode 'TLDR')
            Full = [string[]] @(Get-EpicProgressReportLine -Summary $summary -Mode 'Full')
        }
    }

    function Get-TestNextTableRow {
        # The rows of the Full next-steps table, or $null when the table is absent.
        param([string[]] $Line)
        $index = [array]::IndexOf($Line, '| Feature | Next step | Step after |')
        if ($index -lt 0) { return $null }
        $rows = [System.Collections.Generic.List[string]]::new()
        for ($cursor = $index + 2; $cursor -lt $Line.Count -and $Line[$cursor] -ne ''; $cursor++) { $rows.Add($Line[$cursor]) }
        , $rows.ToArray()
    }
}

Describe 'Normative behavior tables (issue #1245)' {
    It 'prints the normative ET line, Next line and Full heading for every row (issue #1245)' {
        $none = '**Next:** no feature is running.'
        $epicS0 = @((Get-TestFeatureRecord -Issue '101' -State 'Completed'), (Get-TestFeatureRecord -Issue '150' -State 'Blocked'), (Get-TestFeatureRecord -Issue '300' -State 'Pending'))
        $itemDone = @(Get-TestFeatureRecord -Issue '1118' -State 'Completed' -Fixture 'S11')
        $cases = [System.Collections.Generic.List[object]]::new()

        # Table A: each instant in epic mode (fixture S0) and item mode (#1118 Completed).
        $tableA = @(
            , @('A1', ([datetime]::new(2026, 3, 8, 6, 59, 0, [System.DateTimeKind]::Utc)), '2026-03-08 01:59 ET (EST)', '01:59 ET (EST), Mar 8')
            , @('A2', ([datetime]::new(2026, 3, 8, 7, 0, 0, [System.DateTimeKind]::Utc)), '2026-03-08 03:00 ET (EDT)', '03:00 ET (EDT), Mar 8')
            , @('A3', ([datetime]::new(2026, 11, 1, 5, 59, 0, [System.DateTimeKind]::Utc)), '2026-11-01 01:59 ET (EDT)', '01:59 ET (EDT), Nov 1')
            , @('A4', ([datetime]::new(2026, 11, 1, 6, 0, 0, [System.DateTimeKind]::Utc)), '2026-11-01 01:00 ET (EST)', '01:00 ET (EST), Nov 1')
            , @('A5', ([datetime]::new(2026, 11, 1, 5, 30, 0, [System.DateTimeKind]::Utc)), '2026-11-01 01:30 ET (EDT)', '01:30 ET (EDT), Nov 1')
            , @('A6', ([datetime]::new(2026, 11, 1, 6, 30, 0, [System.DateTimeKind]::Utc)), '2026-11-01 01:30 ET (EST)', '01:30 ET (EST), Nov 1')
            , @('A7', ([datetime]::new(2027, 3, 14, 6, 59, 0, [System.DateTimeKind]::Utc)), '2027-03-14 01:59 ET (EST)', '01:59 ET (EST), Mar 14')
            , @('A8', ([datetime]::new(2027, 3, 14, 7, 0, 0, [System.DateTimeKind]::Utc)), '2027-03-14 03:00 ET (EDT)', '03:00 ET (EDT), Mar 14')
            , @('A9', ([datetime]::new(2027, 11, 7, 5, 59, 0, [System.DateTimeKind]::Utc)), '2027-11-07 01:59 ET (EDT)', '01:59 ET (EDT), Nov 7')
            , @('A10', ([datetime]::new(2027, 11, 7, 6, 0, 0, [System.DateTimeKind]::Utc)), '2027-11-07 01:00 ET (EST)', '01:00 ET (EST), Nov 7')
            , @('A11', ([datetime]::new(2026, 11, 29, 3, 30, 0, [System.DateTimeKind]::Utc)), '2026-11-28 22:30 ET (EST)', '22:30 ET (EST), Nov 28')
            , @('A12', ([datetime]::new(2026, 7, 1, 2, 0, 0, [System.DateTimeKind]::Utc)), '2026-06-30 22:00 ET (EDT)', '22:00 ET (EDT), Jun 30')
            , @('A13', ([datetime]::new(2027, 1, 1, 4, 59, 0, [System.DateTimeKind]::Utc)), '2026-12-31 23:59 ET (EST)', '23:59 ET (EST), Dec 31')
            , @('A14', ([datetime]::new(2026, 7, 15, 16, 0, 0, [System.DateTimeKind]::Utc)), '2026-07-15 12:00 ET (EDT)', '12:00 ET (EDT), Jul 15')
            , @('A15', ([datetime]::new(2027, 1, 15, 17, 0, 0, [System.DateTimeKind]::Utc)), '2027-01-15 12:00 ET (EST)', '12:00 ET (EST), Jan 15')
        )
        foreach ($row in $tableA) {
            $cases.Add([pscustomobject]@{ Row = "$($row[0]) epic"; Record = $epicS0; Subject = 'Epic'; Now = $row[1]; Start = ([datetime]::new(2026, 1, 5, 9, 0, 0, [System.DateTimeKind]::Utc)); Line1 = $row[2]; Next = $none; Heading = "## Epic #42: status at $($row[3])"; Table = 'skip'; Elapsed = '' })
            $cases.Add([pscustomobject]@{ Row = "$($row[0]) item"; Record = $itemDone; Subject = 'Item'; Now = $row[1]; Start = ([datetime]::new(2026, 1, 5, 9, 0, 0, [System.DateTimeKind]::Utc)); Line1 = $row[2]; Next = $none; Heading = "## Item #1118: status at $($row[3])"; Table = 'skip'; Elapsed = '' })
        }

        # Table B: next-step rows at 2026-01-05T12:00:00Z.
        $t1 = 'P1-T1 Add the New-EpicProgressEasternZone rule'
        $t2 = 'P1-T2 Write the zone resolver'
        $t3 = 'P1-T3 Render the / Feature / Next step / table'
        $t4 = 'P1-T4 [phase-gate] Run the phase gate'
        $tableB = @(
            , @('B1', 'Epic', $epicS0, $none, $null)
            , @('B2', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S1'), '**Next:** #101: review; pr.', @('| #101 | review | pr |'))
            , @('B3', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S2'), "**Next:** #101: $t4; review.", @("| #101 | $t4 | review |"))
            , @('B4', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S3'), "**Next:** #101: $t3; $t4.", @("| #101 | $t3 | $t4 |"))
            , @('B5', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S4'), "**Next:** #101: $t1; $t2.", @("| #101 | $t1 | $t2 |"))
            , @('B6', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S5'), '**Next:** #101: spec; plan.', @('| #101 | spec | plan |'))
            , @('B7', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S6'), '**Next:** #101: preflight; review.', @('| #101 | preflight | review |'))
            , @('B8', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S7'), '**Next:** #101: plan (cycle 1); preflight (cycle 1).', @('| #101 | plan (cycle 1) | preflight (cycle 1) |'))
            , @('B9', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S8'), '**Next:** #101: P1-T1 Fix the label (cycle 1); review (cycle 1).', @('| #101 | P1-T1 Fix the label (cycle 1) | review (cycle 1) |'))
            , @('B10', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S9'), '**Next:** #101: ci (cycle 1); merge.', @('| #101 | ci (cycle 1) | merge |'))
            , @('B11', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S10'), "**Next:** #101: $t2; $t3.", @("| #101 | $t2 | $t3 |"))
            , @('B12', 'Epic', @(Get-TestFeatureRecord -Issue '101' -State 'Running' -Fixture 'S11'), '**Next:** #101: merge.', @('| #101 | merge | none |'))
            , @('B13', 'Epic', @((Get-TestFeatureRecord -Issue '205' -State 'Running' -Fixture 'S4'), (Get-TestFeatureRecord -Issue '101' -State 'Completed'), (Get-TestFeatureRecord -Issue '150' -State 'Blocked'), (Get-TestFeatureRecord -Issue '300' -State 'Pending'), (Get-TestFeatureRecord -Issue '120' -State 'Running' -Fixture 'S11')), "**Next:** #205: $t1; $t2. #120: merge.", @("| #205 | $t1 | $t2 |", '| #120 | merge | none |'))
            , @('B14', 'Item', @(Get-TestFeatureRecord -Issue '1118' -State 'Running' -Fixture 'S1'), '**Next:** #1118: review; pr.', @('| #1118 | review | pr |'))
            , @('B15', 'Item', @(Get-TestFeatureRecord -Issue '1118' -State 'Running' -Fixture 'S4'), "**Next:** #1118: $t1; $t2.", @("| #1118 | $t1 | $t2 |"))
            , @('B16', 'Item', @(Get-TestFeatureRecord -Issue '1118' -State 'Running' -Fixture 'S11'), '**Next:** #1118: merge.', @('| #1118 | merge | none |'))
            , @('B17', 'Item', $itemDone, $none, $null)
        )
        foreach ($row in $tableB) {
            $subjectText = "Epic #42"
            if ($row[1] -eq 'Item') { $subjectText = 'Item #1118' }
            $cases.Add([pscustomobject]@{ Row = $row[0]; Record = $row[2]; Subject = $row[1]; Now = ([datetime]::new(2026, 1, 5, 12, 0, 0, [System.DateTimeKind]::Utc)); Start = ([datetime]::new(2026, 1, 5, 9, 0, 0, [System.DateTimeKind]::Utc)); Line1 = '2026-01-05 07:00 ET (EST)'; Next = $row[3]; Heading = "## $($subjectText): status at 07:00 ET (EST), Jan 5"; Table = $row[4]; Elapsed = '' })
        }

        # Table C: the start and the now instant labelled independently (epic mode, fixture S0).
        $tableC = @(
            , @('C1', ([datetime]::new(2026, 11, 1, 5, 30, 0, [System.DateTimeKind]::Utc)), ([datetime]::new(2026, 11, 1, 6, 30, 0, [System.DateTimeKind]::Utc)), '2026-11-01 01:30 ET (EST)', '01:30 ET (EST), Nov 1', 'since 01:30 ET (EDT).')
            , @('C2', ([datetime]::new(2026, 3, 8, 6, 30, 0, [System.DateTimeKind]::Utc)), ([datetime]::new(2026, 3, 8, 7, 30, 0, [System.DateTimeKind]::Utc)), '2026-03-08 03:30 ET (EDT)', '03:30 ET (EDT), Mar 8', 'since 01:30 ET (EST).')
            , @('C3', ([datetime]::new(2026, 1, 5, 9, 0, 0, [System.DateTimeKind]::Utc)), ([datetime]::new(2026, 1, 5, 12, 0, 0, [System.DateTimeKind]::Utc)), '2026-01-05 07:00 ET (EST)', '07:00 ET (EST), Jan 5', 'since 04:00 ET (EST).')
        )
        foreach ($row in $tableC) {
            $cases.Add([pscustomobject]@{ Row = $row[0]; Record = $epicS0; Subject = 'Epic'; Now = $row[2]; Start = $row[1]; Line1 = $row[3]; Next = $none; Heading = "## Epic #42: status at $($row[4])"; Table = 'skip'; Elapsed = $row[5] })
        }

        $cases.Count | Should -Be 50
        foreach ($case in $cases) {
            $output = Get-TestOutput -Record $case.Record -Subject $case.Subject -NowUtc $case.Now -StartUtc $case.Start
            $because = "row $($case.Row)"

            $output.Tldr[0] | Should -BeExactly $case.Line1 -Because $because
            $output.Full[0] | Should -BeExactly $case.Line1 -Because $because
            $output.Tldr[6] | Should -BeExactly $case.Next -Because $because
            $output.Full[6] | Should -BeExactly $case.Next -Because $because
            $output.Tldr.Count | Should -Be 7 -Because $because
            ($output.Full[0..6] -join "`n") | Should -BeExactly ($output.Tldr -join "`n") -Because $because
            $output.Full[8] | Should -BeExactly $case.Heading -Because $because
            if ($case.Table -isnot [string]) {
                $rows = Get-TestNextTableRow -Line $output.Full
                if ($null -eq $case.Table) {
                    $rows | Should -BeNullOrEmpty -Because "$because has no next-steps table"
                } else {
                    ($rows -join "`n") | Should -BeExactly ($case.Table -join "`n") -Because $because
                }
            }
            if ($case.Elapsed) { $output.Full[10].Contains($case.Elapsed) | Should -BeTrue -Because "$because elapsed line '$($output.Full[10])'" }
            @(@($output.Tldr) + @($output.Full) | Where-Object { $_.Contains(' UTC') }).Count | Should -Be 0 -Because "$because prints no UTC time"
        }
    }
}
