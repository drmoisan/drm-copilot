# Preflight Fixes (remediation cycle 1)

Timestamp: 2026-12-10T20-32
Plan: .dev/active/1296-records-only-changes-blocked-by-gates/remediation-plan.2026-12-10T20-02.md

Combined preflight-and-execute run of a proportionate cycle. Each entry is an in-place correction of task text or preamble. No task was added, removed, or reordered, and no acceptance condition changed.

1. RD-1 and [P1-T1] | incomplete statement of changed behavior | A scratch prototype of RD-1 as written (the 73 preimplementation-gate suites of both hook trees and legacy-codex-hook-contracts) failed 37 existing rows that assert exact call counts of Get-CheckpointContent, because the leg reads the checkpoint before its text-only checks and so adds a second call to every denied command. The text now states the read order: after the text-only checks, before any git read. With that order the same selection passes with no edit to those suites. The seam, the adapter contract, and the files are unchanged. This is the one entry with a design aspect; it was fixed in place because the correction stays inside the function that the task already edits and changes no assertion.
2. [P1-T1] | missing row for a stated boundary | RD-1 states that a path that is not absolute throws; the row list did not name it. Added.
3. [P2-T1] | selection against its own rule (Jest) | Dropped claude-customizations-release-allowance.test.ts (in-memory tree), legacy-identity-coverage.test.ts (reads the extension's threshold map and source folder), and push-down-integration-skill.test.ts (reads only the push-down-integration skill), because none reads a file this branch changes. Added push-down-ci-contract.test.ts and push-down-integration-brief.test.ts, which read the execution-environment brief.
4. [P2-T1] | selection against its own rule (pytest) | Added test_orchestrator_state_blocked_reason.py, which reads the orchestrator-state rule and matches none of the listed patterns.
5. [P2-T1] | unexecutable literal form | The whole-folder Pester selection holds 743 files and exceeds the Windows command-line limit when the launcher hands it to a shard. The text now states consecutive launcher runs.

Verified without a change:

- C3 positions: an in-memory run of Invoke-ProcessReductionChain over the live ledger input gives 4 errors on the current tree and 0 errors with the moves of [P1-T3] and the CR-2 text of [P1-T5] applied, for the full chain and for the six stored-patch sub-chains, including 0006.
- C2: neither hook imports the module; both name the file only in .NOTES.
- All eleven Pester folders, the named pytest files, and the kept Jest suites exist.
