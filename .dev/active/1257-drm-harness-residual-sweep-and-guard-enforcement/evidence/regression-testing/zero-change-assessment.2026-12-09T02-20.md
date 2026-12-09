# Zero-Change Run Assessment, Cycle 1 [P2-T1]

Timestamp: 2026-12-09T02-20
Command: sh SCRATCH/issue-1257-cycle1-zero-change.sh, which runs scripts/product-rename/Invoke-ProductRename.ps1 -DryRun with no -Surface and -ReportPath evidence/regression-testing/zero-change-run.2026-12-09T02-18.md, on commit 4ffe5203375445f4b2477ba9bf7621ffa6a84579
EXIT_CODE: 0
Output Summary: The whole-tree dry run reports Files changed 0, Occurrences 0, Path renames 0. No row is LOOKUP_FAILED. Before the run, `gh` answered both a rate-limit call and a read of issue #1257.

## Summary values of the report

| Metric | Value |
| --- | --- |
| Files changed | 0 |
| Occurrences | 0 |
| Path renames | 0 |
| .dev/active folders included | 3 |
| .dev/active folders excluded | 122 |
| Skipped files | 3 (2 NOT_UTF8, 1 BINARY) |

## Folder decisions

| State | Decision and reason | This run | 2026-12-07T17-16 run |
| --- | --- | --- | --- |
| OPEN | include, open (#977, #1069, #1082) | 3 | 3 |
| CLOSED | exclude, closed | 109 | 48 |
| OPEN | exclude, epic-child (#1250 to #1257) | 8 | 0 |
| UNRESOLVED | exclude, unresolved | 5 | 5 |
| LOOKUP_FAILED | exclude, lookup-failed | 0 | 61 |
| LOOKUP_FAILED | exclude, epic-child | 0 | 8 |
| Total | | 125 | 125 |

UNRESOLVED is not a lookup failure: the tool found no issue binding for the folder, so it made no lookup, and the spec excludes such a folder. The five folders are 0004-epic-1019-main-sync, 0723-release-npm-gate-in-ci, 1048-pytest-xdist-parallel-test-cycle, 2026-11-06-docs-tokenizer-scaling-1019, and 2026-11-06-execution-env-test-worktree-filter-1019. The pre-apply report also excluded five unresolved folders. Excluded folders are not scanned, so this result says nothing about old tokens inside them.

## The 2026-12-07T17-16 report does not establish the zero-change result

That report also shows 0, 0, 0, but the network dropped while it ran. 69 of its 125 folders could not be looked up. Of these, 61 were excluded only because the lookup failed, so an open folder with old tokens among them would have been left out of the totals. In this run those 61 folders all resolve to CLOSED, so none of them joins the included set and no remediation is needed. The zero-change result rests on this run alone.
