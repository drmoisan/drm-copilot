# Final QC: PowerShell Static ([P4-T1])

Timestamp: 2026-12-06T07-25
Command: the four steps below, in order, on the committed head of the branch
EXIT_CODE: 0
Output Summary: format 0 differing files (1080 files); analyzer 0 findings and 0 analyzer errors; leak scan 0 failures with no new allowlist entry; actionlint 0 findings. No step rewrote a file, so the loop completed in one pass. Phase 0 baseline (evidence/baseline/powershell-static.2026-12-06T05-29.md): 0 differing files and 0 findings over 1066 files, so there is no increase.

| Step | Command | EXIT_CODE | Finding count |
| --- | --- | --- | --- |
| Format | sh SCRATCH/issue-1250-static.sh (in-memory `Invoke-Formatter` comparison with `scripts/powershell/PoshQC/settings/pssa.settings.psd1` over every tracked and new `.ps1`/`.psm1` under `scripts/` and `tests/`, writing nothing) | 0 | 0 differing files of 1080 |
| Analyzer | the same run's `Invoke-ScriptAnalyzer` pass with the PoshQC settings (each file retried up to three times on a transient analyzer exception) | 0 | 0 findings; 0 analyzer errors |
| Leak scan | sh SCRATCH/issue-1250-leakscan.sh (imports the branch-current `scripts/powershell/PoshQC/PoshQC.psd1` and runs `Invoke-PoshQCLeakScan -Root <worktree>`) | 0 | "Leak scan: 978 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures."; `config/poshqc-leak-allowlist.json` has no change on the branch (empty `git diff --stat` from the baseline commit to HEAD) |
| actionlint | sh SCRATCH/issue-1250-actionlint.sh (scripts/dev-tools/run-actionlint.ps1 .github/workflows/ci.yml .github/workflows/_product-rename-guard.yml) | 0 | 0 findings |

The leak scan printed one configuration warning that `tests/powershell` (listed in `config/poshqc-scan.json`) does not exist in the tree; it is a pre-existing condition unrelated to this change.
