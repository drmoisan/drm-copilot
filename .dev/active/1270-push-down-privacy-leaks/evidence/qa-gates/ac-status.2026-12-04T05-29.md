# Acceptance Criteria Status

Timestamp: 2026-12-04T05-29
Command: grep -c of checked and unchecked "AC-" checkbox lines in .dev/active/1270-push-down-privacy-leaks/spec.md after the one-at-a-time check-offs of this run
EXIT_CODE: 0
Output Summary:
- Source: .dev/active/1270-push-down-privacy-leaks/spec.md (Work Mode full-bug; spec.md is the only AC source)
- Total AC items: 39
- Checked off (delivered): 37
- Remaining (unchecked): 2
- Items remaining (pending-CI):
  - AC-31: tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1 runs in the existing PowerShell QC shards with no change under .github/workflows and reads no git config value. Local parts verified (0 workflow changes, 0 "git config" occurrences, the gate passes in the final Pester run); the CI part is the PR run of poshqc / PowerShell QC.
  - AC-38: the full seven-stage toolchain in one clean pass. Local stages 1 to 6 are clean for TypeScript, PowerShell, and Python, and the final gates show no new failing test and no coverage drop against the Phase 0 baseline; stage 7 (integration) runs in CI, and the one local Jest failure is the Phase 0 baseline failure that depends on the local worktree folder name, so the clean pass is confirmed by the PR CI run.
- Check-off timing: AC-2 after P1-T1; AC-26 after P2-T2; AC-1, AC-4, AC-5 after P2-T3; AC-25, AC-27, AC-30 after P2-T4; AC-28, AC-29 after P2-T5; AC-15, AC-16, AC-17 after P3-T1; AC-8, AC-14 after P3-T2; AC-11, AC-12 after P3-T3; AC-9, AC-13 after P3-T4; AC-10 after P3-T5; AC-21 to AC-24 after P4-T3; AC-35 after P4-T5; AC-3, AC-18, AC-19, AC-20, AC-33, AC-34 after P4-T6; AC-32 after P5-T5; AC-6, AC-7, AC-36, AC-37, AC-39 after P5-T6
