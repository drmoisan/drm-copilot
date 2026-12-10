# owner-directive-ledger-no-recovery-for-malformed-line (Issue #1291)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/ (Issue #1291)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1291
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1291
- Last Updated: 2026-12-10
## Summary

The owner-directive ledger `artifacts/orchestration/owner-directives.jsonl` is append-only, but the orchestrator stop hook rejects every malformed line, so a malformed line blocks the stop hook permanently. The append-only rule leaves no way to clear it.

## Environment

- OS/version: any
- Python version: not applicable
- Command/flags used: a coordinator recording owner directives during a parallel run, in a destination repository
- Data source or fixture: a ledger line whose id does not match `OD-<positive integer>`

## Steps to Reproduce

1. Append ledger lines with ids `OD-PDF-1` and `OD-PDF-2`.
2. Append valid lines with ids `OD-1` and `OD-2`.
3. Let a child orchestrator stop.

## Expected Behavior

One of these:

- the stop hook ignores lines that fail entry rules B2-B8, consistent with the skill's statement that such a line "is never selected", and reports them as a warning;
- or a supported supersede or void record clears the malformed line.

## Actual Behavior

- The skill states that "an existing line is never edited or removed" and that a line failing entry rules B2-B8 "is never selected".
- The stop hook validates every line and reports `OWNER_DIRECTIVE_LEDGER_INVALID` for the malformed ones. Appending corrected entries does not clear the error.
- The child's stop hook kept failing. The only fix was to archive the ledger and rewrite it, which breaks the append-only rule.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: `OWNER_DIRECTIVE_LEDGER_INVALID` for ids `OD-PDF-1` and `OD-PDF-2`.

## Impact / Severity

- [ ] Blocker
- [ ] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

The skill's selection rule and the stop hook's validation rule disagree about lines that fail the entry rules. Nothing validates the id format at write time.

## Proposed Fix / Validation Ideas

- [ ] Make the stop hook skip, and warn about, lines that fail the entry rules; or add a supersede or void record.
- [ ] Validate the id format at write time.
- [ ] Add a helper or MCP tool that appends ledger entries, so a malformed id cannot be written.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
