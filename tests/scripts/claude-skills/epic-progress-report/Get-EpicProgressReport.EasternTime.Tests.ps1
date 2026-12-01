# Pester tests for the US Eastern time functions of .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 (issue #1245).
# The Logic hub is dot-sourced; every function under test is pure. Instants are [datetime] literals of
# kind Utc (or the kind under test), and zones come from New-EpicProgressEasternZone or a stub resolver
# scriptblock, so no test reads the clock or the host time zone.

BeforeAll {
    $script:logicPath = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1'
    . $script:logicPath

    function Get-TestStamp {
        # The Stamp of a UTC instant converted with the given zone (default: the built-in zone).
        param([datetime] $Instant, [System.TimeZoneInfo] $Zone = (New-EpicProgressEasternZone))
        (ConvertTo-EpicProgressEasternTime -UtcInstant (ConvertTo-EpicProgressUtcInstant -Value $Instant) -Zone $Zone).Stamp
    }
}

Describe 'US Eastern time conversion (issue #1245)' {
    It 'X1: reads an Unspecified kind as UTC' {
        $value = [datetime]::new(2026, 3, 8, 7, 0, 0, [System.DateTimeKind]::Unspecified)

        $eastern = ConvertTo-EpicProgressEasternTime -UtcInstant (ConvertTo-EpicProgressUtcInstant -Value $value) -Zone (New-EpicProgressEasternZone)

        $eastern.Stamp | Should -BeExactly '2026-03-08 03:00 ET (EDT)'
    }

    It 'X2: throws an ArgumentException naming Value and Local for a Local kind' {
        $value = [datetime]::new(2026, 3, 8, 7, 0, 0, [System.DateTimeKind]::Local)

        $caught = $null
        try { $null = ConvertTo-EpicProgressUtcInstant -Value $value } catch { $caught = $_.Exception }

        $caught | Should -BeOfType [System.ArgumentException]
        $caught.Message | Should -BeLike '*Value*'
        $caught.Message | Should -BeLike '*Local*'
    }

    It 'X3: returns a zero-offset DateTimeOffset for a Utc kind' {
        $value = [datetime]::new(2026, 3, 8, 7, 0, 0, [System.DateTimeKind]::Utc)

        $instant = ConvertTo-EpicProgressUtcInstant -Value $value

        $instant | Should -BeOfType [DateTimeOffset]
        $instant.Offset | Should -Be ([timespan]::Zero)
        $instant.UtcDateTime | Should -Be $value
    }

    It 'X4: returns the zone the resolver gives for America/New_York after one call' {
        $zone = [System.TimeZoneInfo]::CreateCustomTimeZone('X4 zone', [timespan]::FromHours(-5), 'X4 zone', 'X4 zone')
        $calls = [System.Collections.Generic.List[string]]::new()

        $result = Resolve-EpicProgressEasternZone -ZoneResolver { param([string] $Id) $calls.Add($Id); return $zone }.GetNewClosure()

        $result.Id | Should -Be 'X4 zone'
        ($calls -join ',') | Should -Be 'America/New_York'
    }

    It 'X5: moves to Eastern Standard Time after a TimeZoneNotFoundException' {
        $zone = [System.TimeZoneInfo]::CreateCustomTimeZone('X5 zone', [timespan]::FromHours(-5), 'X5 zone', 'X5 zone')
        $calls = [System.Collections.Generic.List[string]]::new()
        $resolver = {
            param([string] $Id)
            $calls.Add($Id)
            if ($Id -eq 'America/New_York') { throw [System.TimeZoneNotFoundException]::new('not found') }
            return $zone
        }.GetNewClosure()

        $result = Resolve-EpicProgressEasternZone -ZoneResolver $resolver

        $result.Id | Should -Be 'X5 zone'
        ($calls -join ',') | Should -Be 'America/New_York,Eastern Standard Time'
    }

    It 'X6: moves to Eastern Standard Time after an InvalidTimeZoneException' {
        $zone = [System.TimeZoneInfo]::CreateCustomTimeZone('X6 zone', [timespan]::FromHours(-5), 'X6 zone', 'X6 zone')
        $resolver = {
            param([string] $Id)
            if ($Id -eq 'America/New_York') { throw [System.InvalidTimeZoneException]::new('invalid') }
            return $zone
        }.GetNewClosure()

        (Resolve-EpicProgressEasternZone -ZoneResolver $resolver).Id | Should -Be 'X6 zone'
    }

    It 'X7: returns the built-in zone when both ids fail' {
        $resolver = {
            param([string] $Id)
            if ($Id -eq 'America/New_York') { throw [System.TimeZoneNotFoundException]::new('not found') }
            throw [System.InvalidTimeZoneException]::new('invalid')
        }

        $zone = Resolve-EpicProgressEasternZone -ZoneResolver $resolver

        $zone.BaseUtcOffset | Should -Be ([timespan]::FromHours(-5))
        Get-TestStamp -Instant ([datetime]::new(2026, 3, 8, 7, 0, 0, [System.DateTimeKind]::Utc)) -Zone $zone | Should -BeExactly '2026-03-08 03:00 ET (EDT)'
        Get-TestStamp -Instant ([datetime]::new(2026, 11, 1, 6, 30, 0, [System.DateTimeKind]::Utc)) -Zone $zone | Should -BeExactly '2026-11-01 01:30 ET (EST)'
    }

    It 'X8: returns the built-in zone when the resolver returns null for both ids' {
        $calls = [System.Collections.Generic.List[string]]::new()

        $zone = Resolve-EpicProgressEasternZone -ZoneResolver { param([string] $Id) $calls.Add($Id); return $null }.GetNewClosure()

        $zone.BaseUtcOffset | Should -Be ([timespan]::FromHours(-5))
        ($calls -join ',') | Should -Be 'America/New_York,Eastern Standard Time'
    }

    It 'X9: lets an InvalidOperationException propagate with no fallback' {
        $resolver = { param([string] $Id) throw [System.InvalidOperationException]::new("resolver failed for $Id") }

        { Resolve-EpicProgressEasternZone -ZoneResolver $resolver } | Should -Throw -ExceptionType ([System.InvalidOperationException])
    }

    It 'treats a wrapped zone exception from a method call as a missing zone' {
        # A .NET method that throws inside the resolver surfaces as a method-invocation exception.
        $resolver = { param([string] $Id) throw [System.Management.Automation.MethodInvocationException]::new("lookup of $Id failed", [System.TimeZoneNotFoundException]::new('not found')) }

        (Resolve-EpicProgressEasternZone -ZoneResolver $resolver).BaseUtcOffset | Should -Be ([timespan]::FromHours(-5))
    }

    It 'lets a wrapped exception of another type propagate with no fallback' {
        $resolver = { param([string] $Id) throw [System.Management.Automation.MethodInvocationException]::new("lookup of $Id failed", [System.InvalidOperationException]::new('resolver failed')) }

        { Resolve-EpicProgressEasternZone -ZoneResolver $resolver } | Should -Throw -ExpectedMessage '*failed*'
    }

    It 'converts every Table A instant with the built-in zone' {
        $rows = @(
            , @([datetime]::new(2026, 3, 8, 6, 59, 0, [System.DateTimeKind]::Utc), '2026-03-08 01:59 ET (EST)')
            , @([datetime]::new(2026, 3, 8, 7, 0, 0, [System.DateTimeKind]::Utc), '2026-03-08 03:00 ET (EDT)')
            , @([datetime]::new(2026, 11, 1, 5, 59, 0, [System.DateTimeKind]::Utc), '2026-11-01 01:59 ET (EDT)')
            , @([datetime]::new(2026, 11, 1, 6, 0, 0, [System.DateTimeKind]::Utc), '2026-11-01 01:00 ET (EST)')
            , @([datetime]::new(2026, 11, 1, 5, 30, 0, [System.DateTimeKind]::Utc), '2026-11-01 01:30 ET (EDT)')
            , @([datetime]::new(2026, 11, 1, 6, 30, 0, [System.DateTimeKind]::Utc), '2026-11-01 01:30 ET (EST)')
            , @([datetime]::new(2027, 3, 14, 6, 59, 0, [System.DateTimeKind]::Utc), '2027-03-14 01:59 ET (EST)')
            , @([datetime]::new(2027, 3, 14, 7, 0, 0, [System.DateTimeKind]::Utc), '2027-03-14 03:00 ET (EDT)')
            , @([datetime]::new(2027, 11, 7, 5, 59, 0, [System.DateTimeKind]::Utc), '2027-11-07 01:59 ET (EDT)')
            , @([datetime]::new(2027, 11, 7, 6, 0, 0, [System.DateTimeKind]::Utc), '2027-11-07 01:00 ET (EST)')
            , @([datetime]::new(2026, 11, 29, 3, 30, 0, [System.DateTimeKind]::Utc), '2026-11-28 22:30 ET (EST)')
            , @([datetime]::new(2026, 7, 1, 2, 0, 0, [System.DateTimeKind]::Utc), '2026-06-30 22:00 ET (EDT)')
            , @([datetime]::new(2027, 1, 1, 4, 59, 0, [System.DateTimeKind]::Utc), '2026-12-31 23:59 ET (EST)')
            , @([datetime]::new(2026, 7, 15, 16, 0, 0, [System.DateTimeKind]::Utc), '2026-07-15 12:00 ET (EDT)')
            , @([datetime]::new(2027, 1, 15, 17, 0, 0, [System.DateTimeKind]::Utc), '2027-01-15 12:00 ET (EST)')
        )

        $rows.Count | Should -Be 15
        foreach ($row in $rows) {
            Get-TestStamp -Instant $row[0] | Should -BeExactly $row[1] -Because "$($row[0].ToString('o')) converts to $($row[1])"
        }
    }

    It 'builds the built-in rule with base offset -05:00 from 2007-01-01' {
        $zone = New-EpicProgressEasternZone

        $rules = @($zone.GetAdjustmentRules())

        $zone.BaseUtcOffset | Should -Be ([timespan]::FromHours(-5))
        $rules.Count | Should -Be 1
        $rules[0].DateStart | Should -Be ([datetime]::new(2007, 1, 1))
        $rules[0].DaylightDelta | Should -Be ([timespan]::FromHours(1))
        $rules[0].DaylightTransitionStart.Month | Should -Be 3
        $rules[0].DaylightTransitionStart.Week | Should -Be 2
        $rules[0].DaylightTransitionEnd.Month | Should -Be 11
        $rules[0].DaylightTransitionEnd.Week | Should -Be 1
        $rules[0].DaylightTransitionStart.DayOfWeek | Should -Be ([System.DayOfWeek]::Sunday)
        $rules[0].DaylightTransitionStart.TimeOfDay.Hour | Should -Be 2
    }

    It 'formats Stamp, Clock and Day with the invariant culture under fr-FR (D4)' {
        $saved = [System.Globalization.CultureInfo]::CurrentCulture
        try {
            [System.Globalization.CultureInfo]::CurrentCulture = [System.Globalization.CultureInfo]::GetCultureInfo('fr-FR')

            $eastern = ConvertTo-EpicProgressEasternTime -UtcInstant (ConvertTo-EpicProgressUtcInstant -Value ([datetime]::new(2027, 1, 15, 17, 0, 0, [System.DateTimeKind]::Utc))) -Zone (New-EpicProgressEasternZone)

            $eastern.Stamp | Should -BeExactly '2027-01-15 12:00 ET (EST)'
            $eastern.Clock | Should -BeExactly '12:00 ET (EST)'
            $eastern.Day | Should -BeExactly 'Jan 15'
        } finally {
            [System.Globalization.CultureInfo]::CurrentCulture = $saved
        }
    }
}

Describe 'issue #1245 seam and repository constraints' {
    BeforeAll {
        # The entry script is dot-sourced with its mandatory parameters bound, so the entry-point block is skipped.
        $script:scriptPath = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1'
        . $script:scriptPath -EpicFolder 'example-epic' -StartUtc ([datetime]::new(2026, 1, 5, 9, 0, 0, [System.DateTimeKind]::Utc))
        $script:scriptFolder = Split-Path -Path $script:scriptPath -Parent
    }

    It 'returns a zone with base offset zero for the id UTC' {
        $zone = Get-EpicProgressTimeZone -Id 'UTC'

        $zone | Should -BeOfType [System.TimeZoneInfo]
        $zone.BaseUtcOffset | Should -Be ([timespan]::Zero)
    }

    It 'calls FindSystemTimeZoneById only inside Get-EpicProgressTimeZone' {
        $paths = @(Get-ChildItem -LiteralPath $script:scriptFolder -Filter '*.ps1' -File | ForEach-Object { $_.FullName })
        $calls = [System.Collections.Generic.List[object]]::new()

        foreach ($path in $paths) {
            $tokens = $null
            $parseErrors = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($path, [ref] $tokens, [ref] $parseErrors)
            $members = $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and "$($node.Member)" -eq 'FindSystemTimeZoneById' }, $true)
            foreach ($member in $members) {
                $parent = $member.Parent
                while ($null -ne $parent -and $parent -isnot [System.Management.Automation.Language.FunctionDefinitionAst]) { $parent = $parent.Parent }
                $calls.Add([pscustomobject]@{ File = (Split-Path -Path $path -Leaf); Function = $(if ($null -ne $parent) { $parent.Name } else { '' }) })
            }
        }

        $paths.Count | Should -Be 13
        $calls.Count | Should -Be 1
        $calls[0].File | Should -Be 'Get-EpicProgressReport.ps1'
        $calls[0].Function | Should -Be 'Get-EpicProgressTimeZone'
    }

    It 'mocks the clock and the zone seam in every entry-level test file (AC-14)' {
        $folder = $PSScriptRoot
        $entryFiles = @('Get-EpicProgressReport.Tests.ps1', 'Get-EpicProgressReport.ItemMode.Tests.ps1', 'Get-EpicProgressReport.CriticalPath.Tests.ps1')
        $forbiddenText = @('FindSystemTimeZoneById', 'TimeZoneInfo]::Local', ']::UtcNow', ']::Now')

        foreach ($name in $entryFiles) {
            $tokens = $null
            $parseErrors = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path -Path $folder -ChildPath $name), [ref] $tokens, [ref] $parseErrors)
            $blocks = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] -and $node.GetCommandName() -eq 'BeforeEach' }, $true))
            $clockBlocks = @($blocks | Where-Object { $_.Extent.Text.Contains('Mock Get-EpicProgressUtcNow') })

            $clockBlocks.Count | Should -BeGreaterThan 0 -Because "$name registers the clock mock"
            foreach ($block in $clockBlocks) {
                $block.Extent.Text.Contains('Mock Get-EpicProgressTimeZone') | Should -BeTrue -Because "every BeforeEach of $name that mocks the clock also mocks the zone seam"
            }
        }
        foreach ($file in @(Get-ChildItem -LiteralPath $folder -Filter '*.Tests.ps1' -File | Where-Object { $_.Name -ne 'Get-EpicProgressReport.EasternTime.Tests.ps1' })) {
            $tokens = $null
            $parseErrors = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref] $tokens, [ref] $parseErrors)
            $text = Get-Content -LiteralPath $file.FullName -Raw

            @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] -and $node.GetCommandName() -eq 'Get-Date' }, $true)).Count | Should -Be 0 -Because "$($file.Name) reads no wall clock"
            foreach ($token in $forbiddenText) {
                $text.Contains($token) | Should -BeFalse -Because "$($file.Name) must not contain '$token'"
            }
        }
    }

    It 'keeps each changed production script below 700 lines (AC-15)' {
        foreach ($name in @('Get-EpicProgressReport.ps1', 'Get-EpicProgressReport.Logic.ps1', 'Get-EpicProgressReport.Render.ps1')) {
            $count = @(Get-Content -LiteralPath (Join-Path -Path $script:scriptFolder -ChildPath $name)).Count

            $count | Should -BeLessThan 700 -Because "$name must stay below the 700-line advisory tier"
        }
    }
}

Describe 'Eastern summary fields and Full heading (issue #1245, decisions D1 and D14)' {
    BeforeAll {
        function Get-TestEasternSummary {
            # A summary with no feature, a stub critical path, and the given instants; -EasternZone is omitted.
            param([datetime] $NowUtc, [datetime] $StartUtc)
            $estimate = Get-EpicProgressTypeEstimate -Step @() -Ledger @{} -Default (Resolve-EpicProgressStepDefault) -NowUnixSeconds ([DateTimeOffset]::new($NowUtc).ToUnixTimeSeconds())
            $path = [pscustomobject]@{
                Feature = @(); Excluded = @(); DefaultRate = 12.0; Pooled = [pscustomobject]@{ Median = [double]::NaN; StandardDeviation = [double]::NaN; Count = 0; Rate = @() }
                Cap = 4; CapSource = 'built-in'; DependencySource = 'waves'; GraphMessage = ''; Tail = [pscustomobject]@{ TailSeconds = 0.0; PredictedSync = $false; Step = @() }
                FinishSeconds = 0.0; HeadlineSeconds = 0.0; Chain = '#1 -> tail'; SerialSumSeconds = 0.0
                Range = [pscustomobject]@{ FastSeconds = [double]::NaN; SlowSeconds = [double]::NaN; NoUpperBound = $false; StandardDeviation = [double]::NaN; SdSource = 'n/a'; Reason = 'none' }
            }
            Get-EpicProgressSummary -Feature @() -Estimate $estimate -CriticalPath $path -StartUtc $StartUtc -NowUtc $NowUtc -WeeklyPct 10 -BaselineWeeklyPct 0 -EpicIssue '42'
        }
    }

    It 'uses the built-in zone when Get-EpicProgressSummary receives no zone (D14)' {
        $summary = Get-TestEasternSummary -NowUtc ([datetime]::new(2026, 3, 8, 7, 0, 0, [System.DateTimeKind]::Utc)) -StartUtc ([datetime]::new(2026, 3, 8, 6, 30, 0, [System.DateTimeKind]::Utc))

        $summary.Timestamp.Stamp | Should -BeExactly '2026-03-08 03:00 ET (EDT)'
        $summary.StartEastern.Clock | Should -BeExactly '01:30 ET (EST)'
        $summary.NextStep | Should -BeOfType [hashtable]
        $summary.NextStep.Count | Should -Be 0
    }

    It 'prints the Full heading and elapsed text with the invariant culture under fr-FR (D4)' {
        $saved = [System.Globalization.CultureInfo]::CurrentCulture
        try {
            [System.Globalization.CultureInfo]::CurrentCulture = [System.Globalization.CultureInfo]::GetCultureInfo('fr-FR')
            $summary = Get-TestEasternSummary -NowUtc ([datetime]::new(2027, 1, 15, 17, 0, 0, [System.DateTimeKind]::Utc)) -StartUtc ([datetime]::new(2027, 1, 15, 14, 0, 0, [System.DateTimeKind]::Utc))

            $full = @(Get-EpicProgressFullLine -Summary $summary)

            $full[1] | Should -BeLike '*status at 12:00 ET (EST), Jan 15'
            $full[3].Contains('since 09:00 ET (EST).') | Should -BeTrue -Because "the elapsed line '$($full[3])' states the Eastern start"
        } finally {
            [System.Globalization.CultureInfo]::CurrentCulture = $saved
        }
    }
}
