# Pester tests for the task-title and next-step functions of .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 (issue #1245).
# The Logic hub is dot-sourced; every function under test is pure, so each test supplies in-memory
# plan texts and step records and asserts the returned values (spec cases X10 to X25 and Table B).

BeforeAll {
    $script:logicPath = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1'
    . $script:logicPath

    # The Table B plan fixtures (test data strings, not repository files).
    $script:planText = @(
        '- [x] [P0-T1] Record the baseline.'
        '- [ ] [P1-T1] Add the `New-EpicProgressEasternZone` rule. Acceptance: tests pass.'
        '- [ ] [P1-T2] Write the zone resolver.'
        '- [ ] [P1-T3] Render the `| Feature | Next step |` table.'
        '- [ ] [P1-T4] [phase-gate] Run the phase gate.'
    ) -join "`n"
    $script:cyclePlanText = '- [ ] [P1-T1] Fix the label.'
}

Describe 'Task titles (issue #1245, decision D9)' {
    It 'X10: reads titles from CRLF plan text without a carriage return' {
        $titles = Get-EpicProgressPlanTaskTitle -PlanText "- [ ] [P1-T1] Add the zone.`r`n- [ ] [P1-T2] Write the resolver.`r`n"

        $titles['P1-T1'] | Should -BeExactly 'Add the zone'
        $titles['P1-T2'] | Should -BeExactly 'Write the resolver'
        ($titles.Values -join '').Contains("`r") | Should -BeFalse
    }

    It 'X11: keeps the first occurrence of a duplicated task id' {
        $titles = Get-EpicProgressPlanTaskTitle -PlanText "- [ ] [P1-T2] First text.`n- [ ] [P1-T2] Second text."

        $titles.Count | Should -Be 1
        $titles['P1-T2'] | Should -BeExactly 'First text'
    }

    It 'X12: removes backticks' {
        ConvertTo-EpicProgressTaskTitle -Text 'Add the `ConvertTo-EpicProgressEasternTime` tests.' | Should -BeExactly 'Add the ConvertTo-EpicProgressEasternTime tests'
    }

    It 'X13: replaces every pipe with a slash' {
        ConvertTo-EpicProgressTaskTitle -Text 'Render the `| Feature | Next step |` table.' | Should -BeExactly 'Render the / Feature / Next step / table'
    }

    It 'X14: keeps a leading tag' {
        ConvertTo-EpicProgressTaskTitle -Text '[phase-gate] Run the phase gate.' | Should -BeExactly '[phase-gate] Run the phase gate'
    }

    It 'X15: reads an empty title' {
        $titles = Get-EpicProgressPlanTaskTitle -PlanText "- [ ] [P1-T5]`n- [ ] [P1-T6]   "

        $titles['P1-T5'] | Should -BeExactly ''
        $titles['P1-T6'] | Should -BeExactly ''
        # The execution step of a task with an empty title is labelled with its task id alone.
        $step = Get-EpicProgressStepRecord -Issue '101' -Type 'execution' -Key '101|exec|plan.md|P1-T5'
        @(Get-EpicProgressNextStep -Step @($step) -TitleOf @{ 'plan.md|P1-T5' = $titles['P1-T5'] })[0].Label | Should -BeExactly 'P1-T5'
    }

    It 'X16: cuts a title longer than 60 characters to 57 characters and an ellipsis' {
        $title = ConvertTo-EpicProgressTaskTitle -Text 'Resolve the Eastern zone from the system zone data and fall back to the built-in rule'

        $title | Should -BeExactly 'Resolve the Eastern zone from the system zone data and fa...'
        $title.Length | Should -Be 60
    }

    It 'X17: keeps a title of exactly 60 characters' {
        $text = 'Resolve the Eastern zone from the system zone data and falls'

        $text.Length | Should -Be 60
        ConvertTo-EpicProgressTaskTitle -Text $text | Should -BeExactly $text
    }

    It 'X18: removes the trailing period before the length cap' {
        ConvertTo-EpicProgressTaskTitle -Text 'Resolve the Eastern zone from the system zone data and falls.' | Should -BeExactly 'Resolve the Eastern zone from the system zone data and falls'
    }

    It 'X19: cuts at the first sentence end' {
        ConvertTo-EpicProgressTaskTitle -Text 'Write the zone function. Acceptance: tests pass.' | Should -BeExactly 'Write the zone function'
    }

    It 'X20: collapses whitespace runs' {
        ConvertTo-EpicProgressTaskTitle -Text "Write   the`tzone resolver." | Should -BeExactly 'Write the zone resolver'
    }

    It 'maps the Table B plan fixture to its five titles' {
        $titles = Get-EpicProgressPlanTaskTitle -PlanText $script:planText
        $cycleTitles = Get-EpicProgressPlanTaskTitle -PlanText $script:cyclePlanText

        $titles.Count | Should -Be 5
        $titles['P0-T1'] | Should -BeExactly 'Record the baseline'
        $titles['P1-T1'] | Should -BeExactly 'Add the New-EpicProgressEasternZone rule'
        $titles['P1-T2'] | Should -BeExactly 'Write the zone resolver'
        $titles['P1-T3'] | Should -BeExactly 'Render the / Feature / Next step / table'
        $titles['P1-T4'] | Should -BeExactly '[phase-gate] Run the phase gate'
        $cycleTitles['P1-T1'] | Should -BeExactly 'Fix the label'
    }

    It 'returns an empty map for empty plan text' {
        (Get-EpicProgressPlanTaskTitle -PlanText '').Count | Should -Be 0
    }
}

Describe 'Next steps (issue #1245, decisions D6 to D8)' {
    BeforeAll {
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

        # The title map of the Table B plans, keyed by '<plan file>|<task id>'.
        $script:titleOf = @{}
        $planTitles = Get-EpicProgressPlanTaskTitle -PlanText $script:planText
        foreach ($id in $planTitles.Keys) { $script:titleOf["plan.md|$id"] = $planTitles[$id] }
        $script:titleOf['remediation-1.md|P1-T1'] = (Get-EpicProgressPlanTaskTitle -PlanText $script:cyclePlanText)['P1-T1']
    }

    It 'X21: labels execution steps without a title entry with their task ids' {
        $step = @(Get-TestStepRecord -Issue '101' -Entry @('exec plan.md/P9-T1:remaining', 'exec plan.md/P9-T2:remaining'))

        $next = @(Get-EpicProgressNextStep -Step $step -TitleOf @{})

        (@($next.Label) -join ',') | Should -BeExactly 'P9-T1,P9-T2'
    }

    It 'X22: takes each title from the step''s own plan file' {
        $step = @(Get-TestStepRecord -Issue '101' -Entry @('exec plan.md/P1-T1:remaining', 'c1 exec remediation-1.md/P1-T1:remaining'))

        $next = @(Get-EpicProgressNextStep -Step $step -TitleOf $script:titleOf)

        $next[0].Title | Should -BeExactly 'Add the New-EpicProgressEasternZone rule'
        $next[1].Title | Should -BeExactly 'Fix the label'
        $next[1].Label | Should -BeExactly 'P1-T1 Fix the label (cycle 1)'
        $next[1].Cycle | Should -Be 1
    }

    It 'X23: prints typed steps only for a running feature with no plan text (fixture S6)' {
        $item = [pscustomobject]@{ Issue = '101'; PlanFile = 'plan.md'; PlanText = ''; CycleText = @{} }
        $feature = [pscustomobject]@{ Issue = '101'; State = 'Running'; Step = [object[]] @(Get-TestStepRecord -Issue '101' -Entry @(Get-TestFixtureEntry -Name 'S6')) }

        $map = Get-EpicProgressNextStepMap -Item @($item) -Feature @($feature)

        (@($map['101'].Label) -join ',') | Should -BeExactly 'preflight,review'
        (@($map['101'].Type) -join ',') | Should -BeExactly 'preflight,review'
    }

    It 'orders fixtures S1 to S11 as Table B states' {
        $expected = [ordered]@{
            S1  = 'review; pr'
            S2  = 'P1-T4 [phase-gate] Run the phase gate; review'
            S3  = 'P1-T3 Render the / Feature / Next step / table; P1-T4 [phase-gate] Run the phase gate'
            S4  = 'P1-T1 Add the New-EpicProgressEasternZone rule; P1-T2 Write the zone resolver'
            S5  = 'spec; plan'
            S6  = 'preflight; review'
            S7  = 'plan (cycle 1); preflight (cycle 1)'
            S8  = 'P1-T1 Fix the label (cycle 1); review (cycle 1)'
            S9  = 'ci (cycle 1); merge'
            S10 = 'P1-T2 Write the zone resolver; P1-T3 Render the / Feature / Next step / table'
            S11 = 'merge'
        }

        foreach ($name in $expected.Keys) {
            $next = @(Get-EpicProgressNextStep -Step @(Get-TestStepRecord -Issue '101' -Entry @(Get-TestFixtureEntry -Name $name)) -TitleOf $script:titleOf)

            (@($next.Label) -join '; ') | Should -BeExactly $expected[$name] -Because "fixture $name orders its candidates by rank, cycle, and list index"
        }
    }

    It 'returns the first Count candidates' {
        $step = @(Get-TestStepRecord -Issue '101' -Entry @(Get-TestFixtureEntry -Name 'S4'))

        @(Get-EpicProgressNextStep -Step $step -TitleOf $script:titleOf -Count 3).Count | Should -Be 3
    }

    It 'maps only running features of fixture S12' {
        $items = @('205', '101', '150', '300', '120' | ForEach-Object { [pscustomobject]@{ Issue = $_; PlanFile = 'plan.md'; PlanText = $script:planText; CycleText = @{ '.dev/x/remediation-1.md' = $script:cyclePlanText } } })
        $features = @(
            [pscustomobject]@{ Issue = '205'; State = 'Running'; Step = [object[]] @(Get-TestStepRecord -Issue '205' -Entry @(Get-TestFixtureEntry -Name 'S4')) }
            [pscustomobject]@{ Issue = '101'; State = 'Completed'; Step = [object[]] @(Get-TestStepRecord -Issue '101' -Entry @('merge:done')) }
            [pscustomobject]@{ Issue = '150'; State = 'Blocked'; Step = [object[]] @(Get-TestStepRecord -Issue '150' -Entry @('merge:blocked')) }
            [pscustomobject]@{ Issue = '300'; State = 'Pending'; Step = [object[]] @(Get-TestStepRecord -Issue '300' -Entry @('merge:remaining')) }
            [pscustomobject]@{ Issue = '120'; State = 'Running'; Step = [object[]] @(Get-TestStepRecord -Issue '120' -Entry @(Get-TestFixtureEntry -Name 'S11')) }
        )

        $map = Get-EpicProgressNextStepMap -Item $items -Feature $features

        (@($map.Keys | Sort-Object) -join ',') | Should -BeExactly '120,205'
        (@($map['205'].Label) -join '; ') | Should -BeExactly 'P1-T1 Add the New-EpicProgressEasternZone rule; P1-T2 Write the zone resolver'
        (@($map['120'].Label) -join '; ') | Should -BeExactly 'merge'
    }
}

Describe 'Next line and next-steps table (issue #1245, decisions D8 and D18)' {
    BeforeAll {
        function Get-TestNextSummary {
            # A summary over the given features (Issue, State) and next-step map, with a stub estimate and critical path.
            param([object[]] $Feature, [hashtable] $NextStep, [string] $EpicIssue = '42')
            $nowUtc = [datetime]::new(2026, 1, 5, 12, 0, 0, [System.DateTimeKind]::Utc)
            $records = @($Feature | ForEach-Object { [pscustomobject]@{ Issue = $_.Issue; Wave = 1; Band = ''; Total = 1; Done = 0; State = $_.State; Phase = ''; Pr = ''; BlockedReason = 'halt'; TasksDone = 0; TasksTotal = 0 } })
            $estimate = Get-EpicProgressTypeEstimate -Step @() -Ledger @{} -Default (Resolve-EpicProgressStepDefault) -NowUnixSeconds ([DateTimeOffset]::new($nowUtc).ToUnixTimeSeconds())
            $path = [pscustomobject]@{
                Feature = @(); Excluded = @(); DefaultRate = 12.0; Pooled = [pscustomobject]@{ Median = [double]::NaN; StandardDeviation = [double]::NaN; Count = 0; Rate = @() }
                Cap = 4; CapSource = 'built-in'; DependencySource = 'waves'; GraphMessage = ''; Tail = [pscustomobject]@{ TailSeconds = 0.0; PredictedSync = $false; Step = @() }
                FinishSeconds = 0.0; HeadlineSeconds = 0.0; Chain = '#1 -> tail'; SerialSumSeconds = 0.0
                Range = [pscustomobject]@{ FastSeconds = [double]::NaN; SlowSeconds = [double]::NaN; NoUpperBound = $false; StandardDeviation = [double]::NaN; SdSource = 'n/a'; Reason = 'none' }
            }
            Get-EpicProgressSummary -Feature $records -Estimate $estimate -CriticalPath $path -StartUtc $nowUtc.AddHours(-3) -NowUtc $nowUtc -WeeklyPct 10 -BaselineWeeklyPct 0 -EpicIssue $EpicIssue -NextStep $NextStep
        }

        function Get-TestLabelRecord {
            param([string[]] $Label)
            [object[]] @($Label | ForEach-Object { [pscustomobject]@{ Type = $_; Cycle = 0; TaskId = ''; Title = ''; Label = $_ } })
        }
    }

    It 'prints the Next line for one, several, and no running feature' {
        $one = Get-TestNextSummary -Feature @([pscustomobject]@{ Issue = '101'; State = 'Running' }) -NextStep @{ '101' = (Get-TestLabelRecord -Label 'review', 'pr') }
        $several = Get-TestNextSummary -Feature @([pscustomobject]@{ Issue = '205'; State = 'Running' }, [pscustomobject]@{ Issue = '101'; State = 'Completed' }, [pscustomobject]@{ Issue = '120'; State = 'Running' }) -NextStep @{ '205' = (Get-TestLabelRecord -Label 'spec', 'plan'); '120' = (Get-TestLabelRecord -Label 'merge') }
        $none = Get-TestNextSummary -Feature @([pscustomobject]@{ Issue = '101'; State = 'Completed' }) -NextStep @{}

        Get-EpicProgressNextLine -Summary $one | Should -BeExactly '**Next:** #101: review; pr.'
        Get-EpicProgressNextLine -Summary $several | Should -BeExactly '**Next:** #205: spec; plan. #120: merge.'
        Get-EpicProgressNextLine -Summary $none | Should -BeExactly '**Next:** no feature is running.'
    }

    It 'omits the next-steps table without a qualifying feature' {
        # #101 runs but has no next step, so no feature qualifies; #205 qualifies in the second summary.
        $empty = Get-TestNextSummary -Feature @([pscustomobject]@{ Issue = '101'; State = 'Running' }) -NextStep @{ '101' = [object[]] @() }
        $filled = Get-TestNextSummary -Feature @([pscustomobject]@{ Issue = '205'; State = 'Running' }) -NextStep @{ '205' = (Get-TestLabelRecord -Label 'merge') }

        $emptyFull = @(Get-EpicProgressFullLine -Summary $empty)
        $filledFull = @(Get-EpicProgressFullLine -Summary $filled)

        $emptyFull | Should -Not -Contain '| Feature | Next step | Step after |'
        Get-EpicProgressNextLine -Summary $empty | Should -BeExactly '**Next:** no feature is running.'
        $index = [array]::IndexOf($filledFull, '| Feature | Next step | Step after |')
        $index | Should -BeGreaterThan 0
        $filledFull[$index - 2] | Should -BeExactly '| Blocked | None |'
        $filledFull[$index + 1] | Should -BeExactly '|---|---|---|'
        $filledFull[$index + 2] | Should -BeExactly '| #205 | merge | none |'
        $filledFull[$index + 3] | Should -BeExactly ''
        $filledFull[$index + 4] | Should -BeExactly '| Wave | Children | Steps | Done |'
    }

    Context 'push-notification text (decision D10)' {
        BeforeAll {
            # One running feature; the epic issue text pads the whole push text, timestamp included, to a chosen length.
            $script:pushFeature = @([pscustomobject]@{ Issue = '12345'; State = 'Running' })
            $script:pushStamp = '2026-01-05 07:00 ET (EST) '
            $script:pushBase = (Get-EpicProgressPushText -Summary (Get-TestNextSummary -Feature $script:pushFeature -NextStep @{} -EpicIssue '1')).Length
        }

        It 'X24: keeps the running sentence at 199 characters' {
            $summary = Get-TestNextSummary -Feature $script:pushFeature -NextStep @{} -EpicIssue ('1' + ('0' * (199 - $script:pushBase)))
            $whole = $script:pushStamp + (Get-EpicProgressTldrLine -Summary $summary)[0].Replace('**', '')

            $push = Get-EpicProgressPushText -Summary $summary

            $whole.Length | Should -Be 199
            $push | Should -BeExactly $whole
            $push.StartsWith($script:pushStamp) | Should -BeTrue
            $push | Should -BeLike '*#12345 is running (0 of 1 steps).'
            $push.Contains('**') | Should -BeFalse
        }

        It 'X25: drops the running sentence at 200 characters' {
            $summary = Get-TestNextSummary -Feature $script:pushFeature -NextStep @{} -EpicIssue ('1' + ('0' * (200 - $script:pushBase)))
            $whole = $script:pushStamp + (Get-EpicProgressTldrLine -Summary $summary)[0].Replace('**', '')

            $push = Get-EpicProgressPushText -Summary $summary

            $whole.Length | Should -Be 200
            $push | Should -BeExactly $whole.Replace(' #12345 is running (0 of 1 steps).', '')
            $push.StartsWith($script:pushStamp) | Should -BeTrue
            $push.Contains('**') | Should -BeFalse
        }
    }
}
