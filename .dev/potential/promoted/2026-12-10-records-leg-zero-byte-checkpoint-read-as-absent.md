# records-leg-zero-byte-checkpoint-read-as-absent (Issue #1301)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/ (Issue #1301)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1301
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1301
- Last Updated: 2026-12-10
## Summary

The records-only leg of the model-routing gate, added by #1296 (PR #1300), reads a zero-byte orchestration checkpoint as an absent one. The gate then allows delegations that it should deny.

## Environment

- OS/version: Windows 11; the cause is in PowerShell 7 and is not specific to one operating system
- Python version: not applicable
- Command/flags used: the `Agent` PreToolUse gate `.claude/hooks/enforce-model-routing-receipt.ps1`
- Data source or fixture: PR #1300 at head `9561e6358`, finding D1 of `.dev/active/1296-records-only-changes-blocked-by-gates/remediation-inputs.2026-12-10T21-47.md`

## Steps to Reproduce

1. In a clone with no checkpoint, commit one file under `.dev/potential/` on the branch `records/probe`.
2. Create a zero-byte `artifacts/orchestration/orchestrator-state.json` at the worktree root.
3. Send the gate an `Agent` payload for `pr-author` with the lines `branch: records/probe` and `base: main`.

## Expected Behavior

The gate denies the delegation with `RECORDS_ONLY_DELEGATION_CHECKPOINT_PRESENT`, as it does when the checkpoint holds one space. A zero-byte checkpoint in another live worktree counts as open work and gives `RECORDS_ONLY_FOLDER_OPEN`.

## Actual Behavior

- A zero-byte checkpoint at the worktree root: the gate allows `Agent(pr-author)`. The gate before PR #1300 denies it.
- A zero-byte checkpoint in another live worktree: it is skipped, so a follow-up in a finished folder is allowed. The preimplementation receipt leg gives `RECORDS_ONLY_FOLDER_OPEN` for the same state.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: none; the finding was recorded by the cycle 1 reaudit of #1296.

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Suspected Cause / Notes

`Get-ModelRoutingRecordsOnlyFileText` in `.claude/hooks/enforce-model-routing-receipt-records.ps1` uses `Get-Content -Raw`, which emits nothing for a zero-byte file. The `[string]` cast of that empty result gives `$null`. The function documents `$null` as "does not exist", and both callers rely on that meaning.

The finding was blocking in the #1296 review. The owner chose to merge PR #1300 and to correct this in a follow-up.

## Proposed Fix / Validation Ideas

- [ ] `Get-ModelRoutingRecordsOnlyFileText` returns an empty string for an existing empty file and `$null` only for an absent file. A read error still throws.
- [ ] The copy under `extensions/drm-harness/resources/claude-customizations/.claude/hooks/` is byte-identical.
- [ ] Test rows in `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1`: the reader itself over a present file whose read emits nothing; a root checkpoint with empty text, giving CHECKPOINT_PRESENT; another live worktree with an empty checkpoint, giving FOLDER_OPEN. A row that only injects an empty string through the reader mock does not reproduce the defect. Tests create no temporary file.
- [ ] Check the other records-only readers added by #1296 for the same pattern.
- [ ] Re-verify AC-7 and AC-10 of the #1296 spec.
- [ ] Optional documentation correction (CR-5 of the same review): the records-only text in the orchestrator-state rule source, the execution-environment brief, and the pr-author delegation section omits the R5 research notes from the admitted records. Keep the edit outside the regions recorded by ledger entry 0017 and run the generator.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
