#Requires -Version 7.0
<#
.SYNOPSIS
    Data-driven tests of TestCadenceTier.psm1 (issue #1244): the timing-record field table (TRF), the
    tier-resolution table (TRS), the restart path-normalization table (SRN), the committed configuration,
    configuration overrides, and the SR-4 restart triggers.
.DESCRIPTION
    Each normative table is read from its committed data file under data/; every case pins its expanded
    case-ID list. File reads, the clock, the ancestry check, and the diagnostic reach the module only
    through in-memory script-block seams, so no test reads a record from disk or writes a file.
#>

BeforeDiscovery {
    $dataRoot = Join-Path -Path $PSScriptRoot -ChildPath 'data'
    $script:TrfCases = @((Get-Content -Raw -LiteralPath (Join-Path $dataRoot 'timing-record-fields.json') | ConvertFrom-Json -AsHashtable)['cases'])
    $trs = Get-Content -Raw -LiteralPath (Join-Path $dataRoot 'tier-resolution.json') | ConvertFrom-Json -AsHashtable
    # Expand each TRS row whose suites cell names a set (or more than one suite with one expected result) into one case per suite.
    $script:TrsCases = foreach ($row in $trs['rows']) {
        $members = if ($row['suites'] -is [string]) { @($trs['sets'][$row['suites']]) } else { @($row['suites']) }
        $expand = $row.Contains('expected') -and $members.Count -gt 1
        if ($expand) { foreach ($member in $members) { @{ CaseId = "$($row['id'])@$member"; Row = $row; Suite = @($member) } } }
        else { @{ CaseId = $row['id']; Row = $row; Suite = $members } }
    }
    $srn = Get-Content -Raw -LiteralPath (Join-Path $dataRoot 'restart-path-normalization.json') | ConvertFrom-Json -AsHashtable
    $script:SrnCases = @($srn['rows'] | ForEach-Object { @{ CaseId = $_['id']; Row = $_; DefaultFolder = $srn['default_feature_folder'] } })
}

BeforeAll {
    $repositoryRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../../..')).ProviderPath
    Import-Module (Join-Path -Path $repositoryRoot -ChildPath '.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1') -Force
    $dataRoot = Join-Path -Path $PSScriptRoot -ChildPath 'data'
    $script:ConfigText = Get-Content -Raw -LiteralPath (Join-Path -Path $repositoryRoot -ChildPath 'config/test-cadence.json')
    $script:Config = (ConvertFrom-TestCadenceConfig -Text $script:ConfigText).Config
    $trfDocument = Get-Content -Raw -LiteralPath (Join-Path $dataRoot 'timing-record-fields.json') | ConvertFrom-Json -AsHashtable
    $script:BaseText = $trfDocument['base']
    $script:TrfById = @{}
    foreach ($case in $trfDocument['cases']) { $script:TrfById[$case['id']] = $case }
    $script:Clock = [datetime]::new(2026, 11, 28, 12, 0, 0, [System.DateTimeKind]::Utc)
    $script:CadenceRow = @{ CURRENT = @('local-full', 'local-full'); T4 = @('ci-merge-base', 'local-full-scoped-restart'); T6 = @('ci-merge-base', 'local-selection-ci-gate') }

    function Get-TctRecordText {
        # Returns BASE with each named suite's seconds set (first job s, second job min(s, 60)) and optional per_file_coverage false.
        param([hashtable] $Seconds, [string[]] $NoCoverage = @())
        $record = ConvertFrom-Json -InputObject $script:BaseText -AsHashtable
        foreach ($suite in $Seconds.Keys) {
            $record['suites'][$suite]['seconds'] = [long] $Seconds[$suite]
            $record['suites'][$suite]['jobs'][0]['seconds'] = [long] $Seconds[$suite]
            $record['suites'][$suite]['jobs'][1]['seconds'] = [long] [math]::Min([long] $Seconds[$suite], 60)
        }
        foreach ($suite in $NoCoverage) { $record['suites'][$suite]['per_file_coverage'] = $false }
        return (ConvertTo-Json -InputObject $record -Depth 8 -Compress)
    }

    function Invoke-TctResolve {
        # Runs Resolve-TestCadence with in-memory seams and returns the result with seam call counts.
        param([AllowNull()][object] $RecordText, [AllowNull()][object] $ConfigText = $script:ConfigText, [hashtable] $Parameters, [object] $Diagnostic = 'pass', [int] $AncestryExit = 0)
        $counter = @{ Ancestry = 0; Diagnostic = 0; Reads = 0 }
        $seam = @{ Record = $RecordText; Config = $ConfigText; Diagnostic = $Diagnostic; AncestryExit = $AncestryExit }
        $readText = { param([string] $Path) $counter.Reads++; if ($Path -ceq 'config/test-cadence.json') { $seam.Config } else { $seam.Record } }.GetNewClosure()
        $ancestry = { $counter.Ancestry++; $seam.AncestryExit }.GetNewClosure()
        $diagnosticSeam = { param([string] $Suite) $counter.Diagnostic++; $status = if ($seam.Diagnostic -is [System.Collections.IDictionary]) { $seam.Diagnostic[$Suite] } else { $seam.Diagnostic }; [pscustomobject]@{ status = $status; reasons = @("SEAM_$status") } }.GetNewClosure()
        $clock = $script:Clock
        $result = Resolve-TestCadence @Parameters -ReadText $readText -NowProvider { $clock }.GetNewClosure() -AncestryProvider $ancestry -DiagnosticProvider $diagnosticSeam
        return [pscustomobject]@{ Result = $result; Calls = $counter }
    }

    function Get-TctExpandedId {
        # Returns the case IDs prefix-01 to prefix-N.
        param([string] $Prefix, [int] $Count)
        return @(1..$Count | ForEach-Object { '{0}-{1:D2}' -f $Prefix, $_ })
    }
}

Describe 'TestCadenceTier timing-record field table (TRF)' {
    It 'TCT-TRF-CASE <id> gives the table record state, detail, reasons, and seconds' -ForEach $script:TrfCases {
        # Arrange
        $parameters = @{ Suite = [string[]] $_['suites']; Runtime = 'claude' }

        # Act
        $run = Invoke-TctResolve -RecordText $_['record'] -Parameters $parameters -AncestryExit ([int] $_['ancestry_exit'])
        $expected = $_['expected']

        # Assert
        $run.Result.record_state | Should -BeExactly $expected['record_state'] -Because "$($_['id']) record_state"
        $run.Result.record_detail | Should -Be $expected['record_detail'] -Because "$($_['id']) record_detail"
        foreach ($suite in $expected['reasons'].Keys) { (@($run.Result.suites | Where-Object { $_.suite -ceq $suite })[0]).reason | Should -BeExactly $expected['reasons'][$suite] -Because "$suite reason" }
        if ($expected['record_state'] -eq 'present-fresh') { $run.Result.suites[0].seconds | Should -Be $expected['seconds'] -Because 'present-fresh seconds' }
        if ($null -ne $expected['ancestry_calls']) { $run.Calls.Ancestry | Should -Be $expected['ancestry_calls'] -Because 'ancestry seam calls' }
    }

    It 'TCT-TRF-IDS-PINNED holds exactly TRF-01 to TRF-134' -ForEach @(@{ Ids = @($script:TrfCases | ForEach-Object { $_['id'] }) }) {
        $Ids | Should -Be (Get-TctExpandedId -Prefix 'TRF' -Count 134)
    }
}

Describe 'TestCadenceTier tier-resolution table (TRS)' {
    It 'TCT-TRS-CASE <CaseId> resolves every suite field and the exit code' -ForEach $script:TrsCases {
        # Arrange: the record, configuration, caps, and seams of the row.
        $row = $Row
        $config = $script:ConfigText
        if ($row.Contains('config') -and $row['config'] -ceq 'absent') { $config = $null }
        elseif ($row.Contains('config') -and $row['config'] -is [System.Collections.IDictionary]) {
            $override = ConvertFrom-Json -InputObject $script:ConfigText -AsHashtable
            $override['boundaries']['t4MinSeconds'] = $row['config']['override']['boundaries.t4MinSeconds']
            $config = ConvertTo-Json -InputObject $override -Depth 8
        }
        $caps = if ($row.Contains('caps')) { $row['caps'] } else { @{} }
        $recordText = $null; $ancestryExit = 0
        if ($row.Contains('record') -and $row['record']['kind'] -eq 'trf') { $trf = $script:TrfById[$row['record']['case']]; $recordText = $trf['record']; $ancestryExit = [int] $trf['ancestry_exit'] }
        elseif ($row.Contains('record')) {
            $seconds = @{}
            if ($row['record']['seconds'] -is [System.Collections.IDictionary]) { foreach ($key in $row['record']['seconds'].Keys) { $seconds[$key] = $row['record']['seconds'][$key] } }
            else { foreach ($suite in @($Suite | Where-Object { $_ -and $script:Config['suites'].Contains($_) })) { $seconds[$suite] = $row['record']['seconds'] } }
            $noCoverage = if ($caps['per_file_coverage'] -eq $false) { @($seconds.Keys) } else { @() }
            $recordText = Get-TctRecordText -Seconds $seconds -NoCoverage $noCoverage
        }
        $parameters = if ($row.Contains('params')) { @{} + $row['params'] } else { @{ Suite = [string[]] $Suite; Runtime = 'claude' } }
        if ($caps['runtime']) { $parameters.Runtime = $caps['runtime'] }
        if ($caps['child_ci']) { $parameters.ChildCi = $caps['child_ci'] }
        if ($caps['fast_mode']) { $parameters.FastMode = $true }
        $diag = if ($row['diag'] -is [System.Collections.IDictionary]) { $row['diag'] } elseif ($row['diag'] -eq 'not-invoked-configured-fail') { 'fail' } elseif ($row['diag'] -eq 'not-invoked') { 'pass' } else { $row['diag'] }

        # Act
        $run = Invoke-TctResolve -RecordText $recordText -ConfigText $config -Parameters $parameters -Diagnostic $diag -AncestryExit $ancestryExit

        # Assert
        $run.Result.exit_code | Should -Be $row['exit'] -Because "$CaseId exit code"
        if ($row['diag'] -like 'not-invoked*') { $run.Calls.Diagnostic | Should -Be 0 -Because 'the diagnostic seam is not invoked' }
        if ($row['exit'] -eq 2) {
            @($run.Result.suites).Count | Should -Be 0
            @($run.Result.errors).Count | Should -BeGreaterThan 0
            @($run.Result.errors | Where-Object { $_ -match '[A-Za-z]:[\\/]|(^|\s)/etc' }).Count | Should -Be 0 -Because 'errors hold no absolute path'
            if (-not $row.Contains('config')) { $run.Calls.Reads | Should -Be 0 -Because 'neither file is read' }
            return
        }
        if ($row.Contains('expected_suites')) {
            for ($i = 0; $i -lt $row['expected_suites'].Count; $i++) {
                $want = $row['expected_suites'][$i]; $got = $run.Result.suites[$i]
                $got.suite | Should -BeExactly $want['suite']
                $got.seconds | Should -Be $want['seconds']
                $got.diagnostic_required | Should -Be $want['diagnostic_required']
                $got.effective_cadence | Should -BeExactly $want['effective_cadence']
                $got.reason | Should -BeExactly $want['reason']
            }
            return
        }
        $want = $row['expected']; $got = $run.Result.suites[0]
        $got.seconds | Should -Be $want['seconds']
        $got.diagnostic_required | Should -Be $want['diagnostic_required']
        $got.measured_tier | Should -BeExactly $want['measured_tier']
        $got.diagnostic | Should -BeExactly $want['diagnostic']
        @($got.caps_applied) | Should -Be @($want['caps_applied'])
        $got.effective_cadence | Should -BeExactly $want['effective_cadence']
        $got.cadence.phase_gates | Should -BeExactly 'selection'
        $got.cadence.phase0_baseline | Should -BeExactly $script:CadenceRow[$want['effective_cadence']][0]
        $got.cadence.final_qa | Should -BeExactly $script:CadenceRow[$want['effective_cadence']][1]
        $got.reason | Should -BeExactly $want['reason']
    }

    It 'TCT-TRS-IDS-PINNED holds the 251 expanded case IDs' -ForEach @(@{ Ids = @($script:TrsCases | ForEach-Object { $_.CaseId }) }) {
        # Arrange: TRS-01 to TRS-09 over L6, TRS-10 over U2, TRS-11 to TRS-43 over M4, TRS-44, TRS-45 over the two Jest suites, TRS-46 to TRS-56 over M4, TRS-57 to TRS-72.
        $sets = @{ L6 = @('pester', 'pytest', 'jest', 'jest-extension', 'mstest', 'bats'); U2 = @('mstest', 'bats'); M4 = @('pester', 'pytest', 'jest', 'jest-extension') }
        $expected = [System.Collections.Generic.List[string]]::new()
        foreach ($n in 1..72) {
            $id = 'TRS-{0:D2}' -f $n
            $members = if ($n -le 9) { $sets.L6 } elseif ($n -eq 10) { $sets.U2 } elseif ($n -le 43 -or ($n -ge 46 -and $n -le 56)) { $sets.M4 } elseif ($n -eq 45) { @('jest', 'jest-extension') } else { @() }
            if ($members.Count -eq 0) { $expected.Add($id) } else { foreach ($m in $members) { $expected.Add("$id@$m") } }
        }

        # Act and Assert
        $expected.Count | Should -Be 251
        $Ids | Should -Be $expected.ToArray()
    }
}

Describe 'TestCadenceTier restart path normalization (SRN)' {
    It 'TCT-SRN-CASE <CaseId> gives the decision, triggers, count, and exit' -ForEach $script:SrnCases {
        # Arrange
        $folder = if ($Row['other'].Contains('FeatureFolder')) { $Row['other']['FeatureFolder'] } else { $DefaultFolder }

        # Act
        $result = Get-TestCadenceRestartDecision -ChangedPath ([string[]] @($Row['changed_path'])) -FeatureFolder $folder -Config $script:Config

        # Assert
        $result.exit_code | Should -Be $Row['exit']
        if ($Row['exit'] -eq 2) {
            @($result.errors).Count | Should -BeGreaterThan 0
            @($result.errors | Where-Object { $_ -match '[A-Za-z]:[\\/]|\\\\|(^|\s)/repo' }).Count | Should -Be 0 -Because 'errors hold no rooted path'
            return
        }
        $result.decision | Should -BeExactly $Row['decision']
        $result.changed_file_count | Should -Be $Row['changed_file_count']
        @($result.triggers | ForEach-Object { $_.trigger }) | Should -Be @($Row['triggers'] | ForEach-Object { $_['trigger'] })
        for ($i = 0; $i -lt @($Row['triggers']).Count; $i++) { @($result.triggers[$i].files) | Should -BeExactly @($Row['triggers'][$i]['files']) }
    }

    It 'TCT-SRN-IDS-PINNED holds exactly SRN-01 to SRN-30' -ForEach @(@{ Ids = @($script:SrnCases | ForEach-Object { $_.CaseId }) }) {
        $Ids | Should -Be (Get-TctExpandedId -Prefix 'SRN' -Count 30)
    }
}

Describe 'TestCadenceTier configuration' {
    It 'TCT-CONFIG-COMMITTED declares every default, the four prefixes, and the coverage artifacts' {
        # Act
        $parsed = ConvertFrom-TestCadenceConfig -Text $script:ConfigText
        $config = $parsed.Config

        # Assert
        $parsed.Valid | Should -BeTrue
        $config['schema_version'] | Should -Be 1
        $config['boundaries']['t0MaxSeconds'] | Should -Be 120
        $config['boundaries']['diagnosticMinSeconds'] | Should -Be 180
        $config['boundaries']['t4MinSeconds'] | Should -Be 240
        $config['boundaries']['t6MinSeconds'] | Should -Be 360
        $config['maxRuntimeSeconds'] | Should -Be 86400
        $config['staleAfterSeconds'] | Should -Be 604800
        $config['outlier']['medianMultiplier'] | Should -Be 10
        $config['outlier']['floorSeconds'] | Should -Be 60
        $config['scopedRestart']['maxChangedFiles'] | Should -Be 10
        @($config['suites'].Keys | Sort-Object) | Should -Be @('jest', 'jest-extension', 'pester', 'pytest')
        @($config['suites']['pester']['jobNamePrefixes']) | Should -BeExactly @('poshqc / PowerShell QC shard ')
        @($config['suites']['pytest']['jobNamePrefixes']) | Should -BeExactly @('quality-checks7 / Python 3.13 coverage shard ')
        @($config['suites']['jest']['jobNamePrefixes']) | Should -BeExactly @('root-typescript-tests / Root TypeScript Tests (')
        @($config['suites']['jest-extension']['jobNamePrefixes']) | Should -BeExactly @('drm-copilot-extension-tests / drm-copilot Extension Tests (')
        $config['suites']['pester']['perFileCoverageArtifact'] | Should -BeExactly 'poshqc-test-results'
        $config['suites']['pytest']['perFileCoverageArtifact'] | Should -BeExactly 'python-coverage'
        $config['suites']['jest']['perFileCoverageArtifact'] | Should -BeNullOrEmpty
        $config['suites']['jest-extension']['perFileCoverageArtifact'] | Should -BeNullOrEmpty
    }

    It 'TCT-CONFIG-SCHEMA-<Case> rejects the configuration with exit 2' -ForEach @(
        @{ Case = 'MissingSchemaVersion'; Edit = { param($c) $c.Remove('schema_version') } }
        @{ Case = 'StringBoundary'; Edit = { param($c) $c['boundaries']['t4MinSeconds'] = '240' } }
        @{ Case = 'MissingJobNamePrefixes'; Edit = { param($c) $c['suites']['pester'].Remove('jobNamePrefixes') } }
        @{ Case = 'TwoPrefixes'; Edit = { param($c) $c['suites']['pytest']['jobNamePrefixes'] = @('a ', 'b ') } }
        @{ Case = 'NumericCoverageArtifact'; Edit = { param($c) $c['suites']['pester']['perFileCoverageArtifact'] = 1 } }
    ) {
        # Arrange
        $config = ConvertFrom-Json -InputObject $script:ConfigText -AsHashtable
        & $Edit $config
        $text = ConvertTo-Json -InputObject $config -Depth 8

        # Act
        $parsed = ConvertFrom-TestCadenceConfig -Text $text
        $run = Invoke-TctResolve -RecordText (Get-TctRecordText -Seconds @{}) -ConfigText $text -Parameters @{ Suite = @('pester'); Runtime = 'claude' }

        # Assert
        $parsed.Valid | Should -BeFalse
        $run.Result.exit_code | Should -Be 2
        @($run.Result.errors).Count | Should -BeGreaterThan 0
    }

    It 'TCT-CONFIG-OVERRIDE-<Key> changes the decision at the shifted boundary' -ForEach @(
        @{ Key = 't0MaxSeconds'; Path = @('boundaries', 't0MaxSeconds'); Value = 100; Seconds = 110; Diag = 'pass'; Reason = 'TIER_T2' }
        @{ Key = 'diagnosticMinSeconds'; Path = @('boundaries', 'diagnosticMinSeconds'); Value = 100; Seconds = 150; Diag = 'fail'; Reason = 'DIAGNOSTIC_FAILED' }
        @{ Key = 't4MinSeconds'; Path = @('boundaries', 't4MinSeconds'); Value = 200; Seconds = 210; Diag = 'pass'; Reason = 'TIER_T4' }
        @{ Key = 't6MinSeconds'; Path = @('boundaries', 't6MinSeconds'); Value = 300; Seconds = 310; Diag = 'pass'; Reason = 'TIER_T6' }
        @{ Key = 'staleAfterSeconds'; Path = @('staleAfterSeconds'); Value = 3599; Seconds = 360; Diag = 'pass'; Reason = 'TIMING_RECORD_STALE' }
        @{ Key = 'maxRuntimeSeconds'; Path = @('maxRuntimeSeconds'); Value = 500; Seconds = 600; Diag = 'pass'; Reason = 'TIMING_RECORD_UNPARSEABLE' }
    ) {
        # Arrange: the default configuration gives a different reason for the same seconds.
        $config = ConvertFrom-Json -InputObject $script:ConfigText -AsHashtable
        if ($Path.Count -eq 2) { $config[$Path[0]][$Path[1]] = $Value } else { $config[$Path[0]] = $Value }
        $record = Get-TctRecordText -Seconds @{ pester = $Seconds }
        $parameters = @{ Suite = @('pester'); Runtime = 'claude' }

        # Act
        $shifted = Invoke-TctResolve -RecordText $record -ConfigText (ConvertTo-Json -InputObject $config -Depth 8) -Parameters $parameters -Diagnostic $Diag
        $default = Invoke-TctResolve -RecordText $record -Parameters $parameters -Diagnostic $Diag

        # Assert
        $shifted.Result.suites[0].reason | Should -BeExactly $Reason
        $default.Result.suites[0].reason | Should -Not -BeExactly $Reason
    }

    It 'TCT-CONFIG-OVERRIDE-scopedRestart.maxChangedFiles changes the decision at the shifted boundary' {
        # Arrange
        $config = ConvertFrom-Json -InputObject $script:ConfigText -AsHashtable
        $config['scopedRestart']['maxChangedFiles'] = 1
        $paths = @('src/a.ts', 'src/b.ts')

        # Act
        $shifted = Get-TestCadenceRestartDecision -ChangedPath $paths -FeatureFolder '.dev/active/example-item' -Config $config
        $default = Get-TestCadenceRestartDecision -ChangedPath $paths -FeatureFolder '.dev/active/example-item' -Config $script:Config

        # Assert
        $shifted.decision | Should -BeExactly 'full'
        @($shifted.triggers | ForEach-Object { $_.trigger }) | Should -Be @('FILE_COUNT')
        $default.decision | Should -BeExactly 'scoped'
    }
}

Describe 'TestCadenceTier restart triggers (SR-4)' {
    It 'TCT-RESTART-TRIGGER-<Case> gives a full decision with trigger <Trigger>' -ForEach @(
        @{ Case = 'MergeOccurred'; Paths = @('src/a.ts'); Switch = 'MergeOccurred'; Trigger = 'MERGE_OR_REBASE'; Files = @() }
        @{ Case = 'Doubt'; Paths = @('src/a.ts'); Switch = 'Doubt'; Trigger = 'EXECUTOR_DOUBT'; Files = @() }
        @{ Case = 'PyprojectToml'; Paths = @('pyproject.toml'); Trigger = 'MANIFEST'; Files = @('pyproject.toml') }
        @{ Case = 'Psd1'; Paths = @('scripts/powershell/Example/Example.psd1'); Trigger = 'MANIFEST'; Files = @('scripts/powershell/Example/Example.psd1') }
        @{ Case = 'PackageLockJson'; Paths = @('extensions/drm-copilot/package-lock.json'); Trigger = 'LOCKFILE'; Files = @('extensions/drm-copilot/package-lock.json') }
        @{ Case = 'JestConfigCjs'; Paths = @('extensions/drm-copilot/jest.config.cjs'); Trigger = 'TOOL_CONFIG'; Files = @('extensions/drm-copilot/jest.config.cjs') }
        @{ Case = 'PoshQCSettings'; Paths = @('scripts/powershell/PoshQC/settings/rules.txt'); Trigger = 'TOOL_CONFIG'; Files = @('scripts/powershell/PoshQC/settings/rules.txt') }
        @{ Case = 'TestSupport'; Paths = @('extensions/drm-copilot/src/test-support/fake-clock.ts'); Trigger = 'SHARED_TEST_SUPPORT'; Files = @('extensions/drm-copilot/src/test-support/fake-clock.ts') }
        @{ Case = 'HelperModule'; Paths = @('tests/scripts/shared/Shared.Helpers.ps1'); Helper = 'path:tests/scripts/shared/Shared.Helpers.ps1'; Trigger = 'SHARED_TEST_SUPPORT'; Files = @('tests/scripts/shared/Shared.Helpers.ps1') }
        @{ Case = 'TsxWithPs1'; Paths = @('src/view.tsx', 'scripts/a.ps1'); Trigger = 'MULTI_LANGUAGE'; Files = @('src/view.tsx', 'scripts/a.ps1') }
        @{ Case = 'MtsWithPs1'; Paths = @('src/mod.mts', 'scripts/a.ps1'); Trigger = 'MULTI_LANGUAGE'; Files = @('src/mod.mts', 'scripts/a.ps1') }
        @{ Case = 'CtsWithPs1'; Paths = @('src/mod.cts', 'scripts/a.ps1'); Trigger = 'MULTI_LANGUAGE'; Files = @('src/mod.cts', 'scripts/a.ps1') }
    ) {
        # Arrange
        $config = ConvertFrom-Json -InputObject $script:ConfigText -AsHashtable
        if ($Helper) { $config['scopedRestart']['fullPassTriggers']['SHARED_TEST_SUPPORT'] = @($config['scopedRestart']['fullPassTriggers']['SHARED_TEST_SUPPORT']) + $Helper }
        $splat = @{ ChangedPath = [string[]] $Paths; FeatureFolder = '.dev/active/example-item'; Config = $config }
        if ($Switch) { $splat[$Switch] = $true }

        # Act
        $result = Get-TestCadenceRestartDecision @splat

        # Assert
        $result.decision | Should -BeExactly 'full'
        @($result.triggers | ForEach-Object { $_.trigger }) | Should -Be @($Trigger)
        @($result.triggers[0].files) | Should -BeExactly @($Files)
    }

    It 'TCT-RESTART-MULTI-TRIGGER lists every trigger with its files in the fixed order' {
        # Act
        $result = Get-TestCadenceRestartDecision -ChangedPath @('.github/workflows/ci.yml', 'pyproject.toml', 'poetry.lock') -MergeOccurred -Doubt -FeatureFolder '.dev/active/example-item' -Config $script:Config

        # Assert
        $result.decision | Should -BeExactly 'full'
        @($result.triggers | ForEach-Object { $_.trigger }) | Should -Be @('MERGE_OR_REBASE', 'MANIFEST', 'LOCKFILE', 'WORKFLOW', 'EXECUTOR_DOUBT')
        @($result.triggers[1].files) | Should -BeExactly @('pyproject.toml')
        @($result.triggers[3].files) | Should -BeExactly @('.github/workflows/ci.yml')
    }
}
