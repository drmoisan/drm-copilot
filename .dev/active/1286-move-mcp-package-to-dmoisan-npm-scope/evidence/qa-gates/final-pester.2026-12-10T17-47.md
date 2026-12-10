# Final QA Gate: Pester (P3-T2)

Timestamp: 2026-12-10T17-47
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one Invoke-PoshQCParallelTest run with coverage over the configured scan folders)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none (first pass of the final QA loop)
Trigger files: none (not a restart)
Duration seconds: 732.04 (8 workers; started 2026-12-10T17-34-38, finished 2026-12-10T17-47-05)
Output Summary:
- JUnit totals: tests=34041, failures=0, errors=0, skipped=18. Baseline (`pester-baseline.2026-12-10T16-23.md`): tests=34014, failures=0, errors=0, skipped=18. The 27 added tests are the new scope-move cases and `OwnerRunbookStartHere.Tests.ps1`. No new failure against the baseline.
- Repository line coverage: 51453 of 53018 = 97.05%. Baseline: 51431 of 52996 = 97.05%. Uncovered lines: 1565 in both runs. No repo-wide drop.
- Per-file line coverage of the four production PowerShell files, against the baseline:
  - `scripts/product-rename/ProductRename.Mapping.psm1`: 221 of 221 = 100% (baseline 199 of 199 = 100%). Every M7 and scope-move line is covered (0 uncovered lines), above the 85% floor.
  - `scripts/ci/Wait-PinnedMcpServerVersion.ps1`: 51 of 55 = 92.73% (baseline 51 of 55 = 92.73%).
  - `scripts/dev-tools/Invoke-FullRelease.ps1`: 95 of 104 = 91.35% (baseline 95 of 104 = 91.35%).
  - `scripts/dev-tools/Invoke-ReleaseVerification.ps1`: 32 of 32 = 100% (baseline 32 of 32 = 100%).
- `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`: 5 tests, 0 failures, 0 errors.
- Coverage report copy: SCRATCH/issue-1286-final-powershell-coverage.xml.
