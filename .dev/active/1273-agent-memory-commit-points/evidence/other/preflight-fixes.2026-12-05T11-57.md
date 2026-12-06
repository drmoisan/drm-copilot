# preflight-fixes

Timestamp: 2026-12-05T11-57
Plan: remediation-plan.2026-12-05T11-29.md
Command: single-pass preflight of the remediation plan (proportionate cycle 1), with branch-current plan validation through scripts/dev_tools/validate_orchestration_artifacts.py plan (exit 0 before and after the fixes)
EXIT_CODE: 0
Output Summary:
- Signal: PREFLIGHT: ALL CLEAR; three trivial defects fixed in place; no substantive defect.
- Design check: R1 maps to P1-T1 (check_quality_tiers exit 0); R2 item 1 to P1-T4 (default git seam row asserting StandardOutputEncoding utf-8) and P1-T5 (real-process probe); R2 item 2 to P1-T3 and P1-T4 (RD2 and RD3 rows); R2 item 3 to P1-T3 and P1-T4; R2 item 4 to P1-T5; R2 item 5 to P1-T3, P1-T4, P1-T8, and P1-T9; F3 to P1-T7; the brief fact to P1-T6; AC-12 and AC-13 keep their existing tests and are re-checked in P1-T9.

## Fixes

1. [P0-T1] | literal formatting (validator-blind: no check mode exists) | "PoshQC check-only format" restated as an `Invoke-Formatter` run with the PoshQC settings whose result is compared with the file text and never written, with the drift count as the finding count. The PoshQC formatter has no check switch; the assertion (a static baseline with a numeric finding count and no tracked change) is unchanged.
2. [P1-T2] and [P1-T5] | observation clarification (validator-blind) | both streams are recorded decoded with the console output encoding in force when they were written (code page 437). A scratch prototype under SCRATCH showed that a Bash-launched pwsh with code page 437 output writes U+00E9 to redirected stderr as the single byte 0x82, so a UTF-8 reading of the stream could never show the asserted `café.md` line. The asserted P1-T5 line is unchanged.
3. [P1-T2] and [P1-T5] | unsatisfiable literal whose correction keeps the meaning | "git status --porcelain lists only the evidence file as new" restated as "the probe adds no worktree path: git status --porcelain after the probe equals the status before it apart from the new evidence file". At these tasks the worktree also holds the untracked plan, the Phase 0 evidence, and earlier task changes, so the literal wording could not hold; the asserted property (the probe writes nothing into the worktree) is unchanged.
