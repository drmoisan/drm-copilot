# Preflight Fixes: remediation plan R2 (design cycle 2)

Timestamp: 2026-12-05T07-53
Plan: remediation-plan.2026-12-05T07-21.md
Command: single-pass preflight review of the plan against the tree at HEAD; plan validation through the installed MCP validator and the branch-current Python CLI (plan subcommand)
EXIT_CODE: 0
Output Summary:
- Both validators passed the plan before and after the fixes below (15 canonical tasks; seven Pre-Mortem labels present).
- Three trivial defects were fixed in task text only; no task was added, removed, or reordered.
- Substantive defects are returned to the planner in the preflight return, not recorded here.

## Fixes

1. [P1-T1] Literal formatting (porcelain assertion). The acceptance "`git status --porcelain` lists only the evidence file as new" cannot hold while the worktree carries the uncommitted review artifacts, the plan, the spec edit, and this record. Changed to "the evidence file is the only path the task adds to `git status --porcelain`", which keeps the asserted footprint of the task.
2. [P1-T1] Validator-blind defect (download handling unspecified). Added: downloads go to their own new directories under SCRATCH and are never committed; the age source is read as data only; the Node 20 and Node 18.0.0 binaries are the official nodejs.org Windows x64 zips, each checked against the release's `SHASUMS256.txt` before use, with the hash recorded in the probe record. The assertion of the task is unchanged.
3. [P1-T11] Stale anchor. "one row per AC-INVENTORY ID of this plan" names an inventory the plan does not contain. Changed to "one row per remediation input (F3, the `\z` note, the AC-3 note)", the form used by `[P1-T9]` of `remediation-plan.2026-12-05T04-34.md`; the AC rows stay.

## Verification Performed During Preflight (no task executed)

- Expect-fail claims of P1-T2 were reproduced through the shipped functions at HEAD (an esbuild bundle of the guard under Node 26.13.0 and the module under PowerShell 7.6.10 on .NET 10.0.15): Jest-side failures for pd5-u16-composition-nfc-skipped, pd5-kirat-rai-composition-nfc-skipped, pd5-skip-list-character-with-ordinary-text, pd2-nel-in-segment, and the four normalization vectors; Pester-side failures for pd5-skip-list-character-with-ordinary-text, pd3-bom-in-segment, and unassigned-code-point-skips-nfc; the remaining new vectors pass before the fix on the side that does not list them.
- The age source `https://www.unicode.org/Public/17.0.0/ucd/DerivedAge.txt` is reachable; its first line is `# DerivedAge-17.0.0.txt` with LF line endings. A scratch prototype of the RD4 listed-set check reported zero mismatches against Node 26.13.0, and the RD1 set S at B 15.1 holds 746 merged ranges containing every P1-T5 inclusion and no P1-T5 exclusion, with no range touching U+D800 to U+DFFF.
- The Node 20 (latest 20.x) and Node 18.0.0 Windows x64 zips and the 20.x `SHASUMS256.txt` are reachable from nodejs.org. No Node 18 or 20 is installed on the host, and the WSL distribution has neither Node nor PowerShell.
