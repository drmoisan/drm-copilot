# Remediation Gate, Cycle 1, Second Run [P1-T8]

Timestamp: 2026-12-09T02-18
Command: the stage commands in the table below, on commit 5ecd533279add96a07e7f07745b05402cdd0728e with a clean worktree
EXIT_CODE: 0
Output Summary: PASSED, with one stage not run. Every configured stage exited 0 in one pass and no step changed a file: static stages clean, Pester 1137 tests with 0 failures and 0 skipped, pytest 37 passed, no generator drift. Enter-DrmHarnessShell.ps1 is at 9 of 9 lines (100%, baseline 0 of 6) and ProductRename.Mapping.psm1 at 199 of 199 (100%, no drop). Stage 4 (dependency-cruiser) is not configured in this repository and was not run, so it has no exit code and is not counted as passed (D-RC1-1).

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
| 3 Types | poetry run pyright | 0 | 0 errors, 0 warnings |
| 3 Types | tsc, root and extensions/drm-harness | 0, 0 | 0 errors |
| 4 Architecture | dependency-cruiser | not run | Not configured in this repository (D-RC1-1). This is not a pass. |
| 5 Unit | launcher pester over the union, coverage mode | 0 | 1137 tests, 0 failures, 0 skipped, 8 workers, 199 s |
| 5 Unit | launcher pytest, test_host_environment_contracts.py | 0 | 37 passed, 24 workers. Coverage N/A: no Python production file changed |
| 5 Unit | Jest | not run | no selected tests |
| 6 Contract | Invoke-HarnessGeneration.ps1 -Check | 0 | harness-generation: no drift |
| 6 Contract | generate_codex_agent_variants --check | 0 | no drift |

PRC-LEDGER-CHAIN-HOLDS and PRC-LEDGER-SUBCHAIN-HOLDS both pass in this run.

Execution order: the pytest module and the two stage 6 checks ran while the PowerShell format, analyzer, and leak-scan step was still running. The Pester run started after that step had finished. All ran on the same unchanged commit, so the overlap does not affect a result.

## Unit-stage union

Rule: the union of the test selections of P1-T1 to P1-T6, plus the selection for the Enter-DrmHarnessShell.ps1 change, which is already in it. P1-T6 and P1-T7 select no tests.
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
| scripts/dev-tools/Enter-DrmHarnessShell.ps1 | 0/6 | 9/9 (100%); every changed executable line covered | met |

The plan's target for the second file was 6 of 6 lines. The file now has 9 measured lines, because the two defaults moved into the script body (coordinator-decision-enter-shell.2026-12-09T02-08.md). No coverage setting, exclusion, or threshold was changed.
