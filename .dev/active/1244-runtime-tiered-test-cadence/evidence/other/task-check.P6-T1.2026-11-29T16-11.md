# Task Check: P6-T1

Timestamp: 2026-11-29T16-11
Command: sh SCRATCH/issue-1244-p6t1-ledger.sh (launcher pester -TestPath over ProcessReductionChain.Ledger.Tests.ps1, ProcessReductionChain.Tests.ps1, ProcessReductionLedger.Tests.ps1, ProcessReductionLedger.Index.Tests.ps1, ProcessReductionLedger.Replay.Tests.ps1)
EXIT_CODE: 0
Output Summary:
- Changed files: `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` (created, 37 revert blocks, 101 `## Files Changed` paths), `.dev/engineering/process-reductions/0017-epic-fast-mode.md` (created, 88 revert blocks, 91 paths), `.dev/engineering/process-reductions/README.md` (the 0016 and 0017 index rows inserted directly after the 0015 row; added lines only).
- Selection rule: changed Markdown paths under the ledger folder select the contract tests that read that folder, which are the five ledger tests the task names.
- Format, lint, and type check: not applicable (Markdown only).
- Results: launcher exit 0; 149 tests passed, 0 failed (5, 56, 69, 15, 4). The four CD-2 chain tests now pass, so the expected-failure window is closed.
- Block derivation and disjointness: `FEATURE/evidence/other/ledger-blocks.2026-11-29T16-09.md`.
- Acceptance criteria checked off: #1244 spec AC-22 and AC-27, #1244 user-story ledger criterion, #1246 spec AC-26, #1246 user-story US-9.
