# ac-verification.R1

Timestamp: 2026-12-05T12-29
Plan: remediation-plan.2026-12-05T11-29.md
Command: pwsh -NoProfile -File SCRATCH/r1/issue-1273-r1-hostscan.ps1 -Root <this worktree> (the baseline patterns of Get-AgentMemoryBaselinePattern applied to every line added by git diff HEAD -U0 and to every untracked file; a match ending in example.invalid is synthetic)
EXIT_CODE: 0
Output Summary:
- Host-token scan: 652 added lines scanned; 4 synthetic matches (user@example.invalid); 0 non-synthetic matches.
- Rows below name the task, the passing tests, and the evidence file. Test results are from evidence/qa-gates/phase-gate.R1-P1.2026-12-05T12-28.md (Pester 1604 of 1604, pytest 172 of 172).

| Item | Task | Passing tests | Evidence |
|---|---|---|---|
| R1 (tier entry for .claude/lib/agent-memory) | P1-T1 | check_quality_tiers exit 0 (39 entries, 39 projects); test_quality_tiers_contract_classification.py, test_quality_tiers_contract.py, test_check_quality_tiers.py | evidence/qa-gates/quality-tiers.R1.2026-12-05T11-59.md |
| R2 item 1 (UTF-8 decoding of git output) | P1-T4, P1-T5 | Invoke-AgentMemoryCommitCheck.Tests.ps1 Describe "default git seam (review finding R2)": StandardOutputEncoding.WebName utf-8 without BOM, no shell, both streams redirected, non-ASCII status reaches the scan; real-process probe exit 3 under code page 437; no process-wide setting is changed | evidence/qa-gates/probe-non-ascii-note.R1.2026-12-05T12-10.md, evidence/regression-testing/fail-before.R1-P1-T2.2026-12-05T12-00.md |
| R2 item 2 (unreadable non-deletion exits 1; deletion skipped) | P1-T3, P1-T4 | AgentMemoryCommit.Tests.ps1 Describe ConvertFrom-AgentMemoryStatusRecord (RD2 rows); Invoke-AgentMemoryCommitCheck.Tests.ps1 rows "exits 1 with exactly one failure line when an untracked note cannot be read", "skips an unreadable staged deletion and lists it", "reports only the failure line when an unreadable note follows a note with a finding" | evidence/other/task-check.R1-P1-T3.2026-12-05T12-04.md, evidence/other/task-check.R1-P1-T4.2026-12-05T12-10.md |
| R2 item 3 (unit tests, no temporary files) | P1-T3, P1-T4 | the rows above and "scans and reports a note whose name holds a non-ASCII character"; every row uses in-memory seams or a fake process | evidence/other/task-check.R1-P1-T4.2026-12-05T12-10.md |
| R2 item 4 (real-process probe) | P1-T5 | probe: EXIT_CODE 3, stderr AGENT_MEMORY_PRIVACY_FINDING: .claude/agent-memory/ex/café.md HT5, no stdout, no synthetic address in output, no host path | evidence/qa-gates/probe-non-ascii-note.R1.2026-12-05T12-10.md |
| R2 item 5 (bundle identity, coverage, AC re-check) | P1-T3, P1-T4, P1-T8, P1-T9 | bundle SHA-256 equal for both lib files; test_push_down_claude_resource_contracts.py; line coverage AgentMemoryCommit.psm1 100.00%, Invoke-AgentMemoryCommitCheck.ps1 97.30% | evidence/qa-gates/phase-gate.R1-P1.2026-12-05T12-28.md |
| F3 (CHANGELOG disposition sentence) | P1-T7 | copilot-layer-retirement.Tests.ps1; "instead of discarding" occurs 0 times | evidence/other/task-check.R1-P1-T7.2026-12-05T12-17.md |
| AC-12 (baseline always applied; pointed patterns when configured) | existing tests, re-verified after P1-T3/P1-T4 | AgentMemoryCommit.Tests.ps1 Get-AgentMemoryBaselinePattern and Find-AgentMemoryPrivacyFinding rows (with and without a pointer, preserve_scan_host_tokens id parity); Invoke-AgentMemoryCommitCheck.Tests.ps1 "applies the pointed pattern file named by config/agent-memory.json" | evidence/qa-gates/phase-gate.R1-P1.2026-12-05T12-28.md |
| AC-13 (exit 3, finding lines, no matched text, no staging) | existing tests plus P1-T4 rows | Invoke-AgentMemoryCommitCheck.Tests.ps1 "exits 3 with one finding line per finding and never prints the matched text or stages", the non-ASCII finding row, and the default git seam row; real-process probe | evidence/qa-gates/phase-gate.R1-P1.2026-12-05T12-28.md, evidence/qa-gates/probe-non-ascii-note.R1.2026-12-05T12-10.md |

- Check-off: AC-12 and AC-13 in spec.md changed from unchecked to checked after this verification; AC-42 stays unchecked (pending CI at S9).
