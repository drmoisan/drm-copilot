# Final Static QC: PowerShell

Timestamp: 2026-12-10T19-21
Command: sh SCRATCH/issue-1296-final-static.sh -> pwsh -NoProfile -File SCRATCH/issue-1296-static.ps1 over the 52 added or modified `.ps1` and `.psm1` files of `git diff --name-only --diff-filter=AM $(git merge-base origin/main HEAD) HEAD` (Invoke-Formatter compared in memory with the file text, no write; Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1); pwsh -NoProfile -File SCRATCH/issue-1296-leak.ps1 (imports the branch-current scripts/powershell/PoshQC/PoshQC.psd1 and runs Invoke-PoshQCLeakScan -Root <worktree>); pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
EXIT_CODE: 0
Head: 4d95b2af2 (after the merge of origin/main at 4e7371dab, #1297)
Output Summary: format check 0 files whose formatted text differs, and `git status --porcelain` is identical before and after; Invoke-ScriptAnalyzer 0 findings; Invoke-PoshQCLeakScan "Leak scan: 987 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures." (one configuration warning: scan folder tests/powershell does not exist and is skipped); harness generation check "no drift"; Codex generator check exit 0.

| Step | Exit code | Findings |
| --- | --- | --- |
| Format check (Invoke-Formatter, check mode, 52 files) | 0 | 0 |
| Invoke-ScriptAnalyzer (repo settings, 52 files) | 0 | 0 |
| Invoke-PoshQCLeakScan -Root | 0 | 0 failures |
| Invoke-HarnessGeneration.ps1 -Check | 0 | 0 drift |
| generate_codex_agent_variants --check | 0 | 0 drift |

- Merge note: origin/main advanced to 4e7371dab (#1297, issue #1286) during Phase 4. It was merged into the branch as 4d95b2af2 before this loop; the two branches change no common path.
