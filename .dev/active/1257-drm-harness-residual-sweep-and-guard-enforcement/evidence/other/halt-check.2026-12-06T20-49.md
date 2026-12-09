# Halt Check [P1-T2]

Timestamp: 2026-12-06T20-49
Command: sh SCRATCH/issue-1257-x1-check.sh Check .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/evidence/other/rename-dry-run.2026-12-06T20-44.md .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/evidence/other/rename-dry-run-extension-reference.2026-12-06T20-44.md (PowerShell helper SCRATCH/issue-1257-x1-check.ps1, read-only)
EXIT_CODE: 0
Output Summary: OUTCOME PASS. All seven conditions pass. One tool report-count defect found and recorded below (a reporting defect, not an X-1 rewrite and not a tool-data defect); it does not meet the STOP criteria and is passed to the orchestrator as a finding for the tool child.

## Inputs (P1-T1 dry runs)

| Run | Command | Exit code | Summary |
| --- | --- | --- | --- |
| Residual whole-tree dry run | sh SCRATCH/issue-1257-tool.sh -Surface residual -DryRun -ReportPath <FEATURE>/evidence/other/rename-dry-run.2026-12-06T20-44.md | 0 | Files changed 116, Occurrences 871, Path renames 4, .dev/active folders included 3 and excluded 122, Skipped files 2; `git status --porcelain` afterwards lists only the report |
| Extension reference dry run | sh SCRATCH/issue-1257-tool.sh -Surface extension -ReferenceScope -DryRun -ReportPath <FEATURE>/evidence/other/rename-dry-run-extension-reference.2026-12-06T20-44.md | 0 | Files changed 0, Occurrences 0, Path renames 0, `## Cross-Surface References` None.; `git status --porcelain` afterwards lists only the two reports |

The residual report holds the sections `## Files`, `## Path Renames`, `## .dev/active Folders`, `## Cross-Surface References`, and `## .dev Areas Outside D1a`. Its `## .dev/active Folders` table has 125 rows, equal to the 125 tracked directories under `.dev/active/`: 3 include (OPEN: #977, #1069, #1082), 109 exclude closed, 8 exclude epic-child (issues 1250 to 1257), 5 exclude unresolved (no `Issue: #N` binding).

## Conditions

| # | Condition | Result |
| --- | --- | --- |
| 1 | `rename-mapping.json` carries the X-2 `from` values and every X-1 protected span | PASS |
| 2 | `permanent_exclusions` carry `.dev/active/*/evidence/**`, `.dev/epics/drm-harness-rename/**`, and `runbook_path` (`docs/drm-harness-rename-runbook.md`) | PASS |
| 3 | No X-1 rewrite: for each of the 225 residual, non-excluded files that hold a span value, the independent token count after removing span values (longest first) equals the report count, and every X-1 value count is unchanged by the tool rewrite | PASS (one report-count mismatch, explained below) |
| 4 | No `## Files` row under an excluded path; each epic-child folder excluded with reason `epic-child`; every `include` row has state `OPEN`; folder rows equal the `.dev/active/` directory count | PASS (116 file rows; 125 folder rows = 125 directories) |
| 5 | Extension reference report `## Cross-Surface References` is `None.` (X-3 follow-through complete) | PASS |
| 6 | `## Path Renames` holds `.github/workflows/_drm-copilot-extension-tests.yml` -> `.github/workflows/_drm-harness-extension-tests.yml` (planned) | PASS |
| 7 | `config/orchestration-handoff-registry.json` `transport_aliases` carry no `drm-copilot` alias | PASS |

## Finding F-1257-1 (tool report count, for the tool child #1250)

- File: `scripts/product-rename/ProductRename.Mapping.psm1`, function `Invoke-ProductRenameRewrite`. Its `Counts` result is built with `[ordered]@{}`, which compares keys without case sensitivity, so the case-variant `from` keys `drmCopilotExtension` and `drmcopilotextension` collapse into one entry and the later key's count overwrites the earlier one.
- Effect observed: the `## Files` row of `.dev/research/20260417-github-bundled-customization-divergence-audit-research.md` reports 2 occurrences (`drmcopilotextension` x2), while the tool's own `Find-ProductRenameOccurrence` returns 4 unmasked occurrences (2 `drmcopilotextension`, 2 `drmCopilotExtension`), and the rewritten text replaces all 4. The Summary `Occurrences` value (871) is therefore 2 lower than the occurrences rewritten. No other row is affected (every other `## Files` row equals the tool's own occurrence count).
- Why it is not a STOP: the STOP criteria are a missing X-2 row, a missing X-1 span or exclusion, and an X-1 identifier reported as an occurrence to rewrite. This defect undercounts; it does not rewrite a protected span (condition 3 shows every X-1 value count is unchanged by the rewrite), and the rewritten bytes are correct. The defect is in tool code, which this child does not change.
