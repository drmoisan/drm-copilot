# Remediation Gate, Cycle 1 [P1-T8]

Timestamp: 2026-12-07T17-14
Command: the stage commands in the table below, on commit 2049a840523a79b628fbefc78afa02a3cdb4175d
EXIT_CODE: 1
Output Summary: NOT PASSED. Every command that ran exited 0: static stages clean, Pester 1134 tests with 0 failures, pytest 37 passed, no generator drift. One acceptance condition is not met: scripts/dev-tools/Enter-DrmHarnessShell.ps1 has 4 of 6 lines covered (66.67%), below the 85% threshold and the 6 of 6 target. The baseline was 0 of 6. scripts/product-rename/ProductRename.Mapping.psm1 is at 199 of 199 (100%), with no drop. EXIT_CODE 1 records the unmet coverage condition, not a command failure.

| Stage | Command | Exit code | Result |
| --- | --- | --- | --- |
| 1 Format | PoshQC format check (non-writing) | 0 | 0 files with drift |
| 1 Format | poetry run black --check . | 0 | 1072 files would be left unchanged |
| 1 Format | Prettier check, root and extensions/drm-harness | 0, 0 | all matched files formatted |
| 1 Format | shfmt -d .devcontainer/post-create.sh | 0 | 0 diff lines |
| 2 Lint | Invoke-PoshQCAnalyze | 0 | 0 findings |
| 2 Lint | Invoke-PoshQCLeakScan | 0 | 979 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures |
| 2 Lint | poetry run ruff check . | 0 | 0 findings |
| 2 Lint | ESLint, root and extensions/drm-harness | 0, 0 | 0 findings |
| 2 Lint | shellcheck -x .devcontainer/post-create.sh | 0 | 0 findings |
| 3 Types | poetry run pyright | 0 | 0 errors |
| 3 Types | tsc, root and extensions/drm-harness | 0, 0 | 0 errors |
| 4 Architecture | dependency-cruiser | not run | Not configured in this repository (D-RC1-1). This is not a pass. |
| 5 Unit | launcher pester over the union, coverage mode | 0 | 1134 tests, 0 failures, 0 skipped |
| 5 Unit | launcher pytest, test_host_environment_contracts.py | 0 | 37 passed, 24 workers. Coverage N/A: no Python production file changed |
| 5 Unit | Jest | not run | no selected tests |
| 6 Contract | Invoke-HarnessGeneration.ps1 -Check | 0 | harness-generation: no drift |
| 6 Contract | generate_codex_agent_variants --check | 0 | no drift |

PRC-LEDGER-CHAIN-HOLDS and PRC-LEDGER-SUBCHAIN-HOLDS both pass in this run.

## Unit-stage union

Rule: the union of the test selections of P1-T1 to P1-T6. P1-T6 and P1-T7 select no tests.
- tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionChain.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionLedger.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionLedger.Index.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionLedger.Replay.Tests.ps1
- tests/scripts/product-rename/
- tests/scripts/dev-tools/Enter-DrmHarnessShell.Tests.ps1
- tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1
- tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1
- tests/scripts/dev_tools/test_host_environment_contracts.py

## Per-file line coverage (artifacts/pester/powershell-coverage.xml)

| File | Baseline | Now | 85% threshold |
| --- | --- | --- | --- |
| scripts/product-rename/ProductRename.Mapping.psm1 | 199/199 | 199/199 (100%); changed line 353 covered | met |
| scripts/dev-tools/Enter-DrmHarnessShell.ps1 | 0/6 | 4/6 (66.67%); lines 15, 16, 18, 20 covered, lines 5 and 8 missed | NOT met |

## Cause of the unmet condition

Lines 5 and 8 are the default values of the script parameters RepoRootPath and VirtualEnvironmentPath. The no-argument case runs them: it passes and asserts both resolved values. Pester's tracer-based coverage (`UseBreakpoints = $false`) credits a nested command to its enclosing statement (`Get-TracerHitLocation` in Pester 6.2.0), and a script parameter default has no enclosing statement, so the hit is not recorded. On that reading no added test case can raise the figure. The CR-2 premise that a mocked-session test covers all six lines does not hold.

## Not done, and the decision needed

The script was not edited: the plan states that it stays unchanged, and the delegation restricts hand edits of swept files. The CR-2 text in remediation-inputs.2026-12-06T22-00.md allows a change if a seam proves necessary. Options:
1. Recommended: authorize an edit of Enter-DrmHarnessShell.ps1 that resolves the two path defaults in the script body when the parameter is not supplied. The two existing cases would then cover it without change.
2. Change the repository coverage settings to breakpoint mode. This affects every PowerShell suite.
No coverage exclusion was added and no threshold was changed. CR-2 remains open.
