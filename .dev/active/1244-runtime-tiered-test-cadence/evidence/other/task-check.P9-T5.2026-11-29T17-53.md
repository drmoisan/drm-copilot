# Task Check: P9-T5

Timestamp: 2026-11-29T17-53
Command: sh SCRATCH/issue-1244-leak.sh (Invoke-PoshQCLeakScan before the fixture files were written); sh SCRATCH/issue-1244-static-files.sh over both fixture files (non-writing Invoke-Formatter comparison and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1); sh SCRATCH/issue-1244-sel.sh over the fixture test and tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1 (launcher pester -TestPath); sh SCRATCH/issue-1244-leak.sh again
EXIT_CODE: 0
Output Summary:
- Leak scan before the fixture: "Leak scan: 945 files, 80 findings, 78 exempt, 2 allowlisted, 0 failures." (exit 0).
- Created `tests/fixtures/harness-ci/powershell/scripts/HarnessFixture.psm1` (one advanced function, `Get-HarnessFixtureGreeting`) and `tests/fixtures/harness-ci/powershell/tests/scripts/HarnessFixture.Tests.ps1` (imports the module from `$PSScriptRoot` two levels up in `BeforeAll`, removes it in `AfterAll`; `Describe` and `It` names distinct under case folding), per #1247 D14.
- Format: 0 files would change. Analyzer: 0 findings over both fixture files.
- Launcher pester selection exit 0: fixture test 2/2 passed; `test-name-uniqueness.Tests.ps1` 5/5 passed, including `reports zero folded adapter-ID collisions across all tests/**/*.Tests.ps1`.
- Leak scan after the fixture: "Leak scan: 945 files, ..., 0 failures." (exit 0); the file count equals the count before, so the leak scan does not read the fixture.
- `config/poshqc-coverage.json` roots do not include `tests/`, so the fixture module is outside the coverage population; no exclusion entry was added.
