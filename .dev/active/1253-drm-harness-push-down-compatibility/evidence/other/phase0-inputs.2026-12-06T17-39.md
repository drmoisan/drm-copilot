# Phase 0 Inputs - #1253 [P0-T1]

Timestamp: 2026-12-06T17-39
Command: sh SCRATCH/issue-1253-dryrun.sh (pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface push-down -DryRun); sh SCRATCH/issue-1253-p0probe.sh (surface map, table order, exclusions, guard, hash)
EXIT_CODE: 0
Head: 4a3e5c9bcb3875b4cb96c0a0120e7b8232d01cfa
Output Summary: every Phase 0 input resolved; no BLOCKING item; dry run 47 files, 251 occurrences, 1 path rename; guard PASS (enforced=extension,harness,python,release).

## Resolved Inputs

| Item | Value | Source |
| --- | --- | --- |
| `<ext>` | `extensions/drm-harness` (only folder under `extensions/`; `extensions/drm-copilot` absent) | `ls extensions/` |
| Tool child merged | yes: `e866c466f` is an ancestor of HEAD | `git merge-base --is-ancestor` |
| Extension-identity child merged | yes: `9c174e78a` is an ancestor of HEAD | `git merge-base --is-ancestor` |
| Harness-regeneration child merged (PD2) | yes: HEAD `4a3e5c9bc` is the #1252 merge into `epic/drm-harness-rename-integration` | `git log` |
| `TOOL` | `scripts/product-rename/Invoke-ProductRename.ps1` (`-Surface push-down`, `-DryRun` / `-Apply`) | delivered tool |
| `TABLE` | `scripts/product-rename/rename-mapping.json` (`entries[]` of `{ from, to }`, 17 pairs) | delivered data |
| `SURFACES` | `scripts/product-rename/rename-surfaces.json` row `push-down` | delivered data |
| `EXCLUSIONS` | `permanent_exclusions` of `rename-surfaces.json` and `protected_spans` of `rename-mapping.json` | delivered data |
| `GUARD` | `scripts/product-rename/Invoke-ProductRenameGuard.ps1` | delivered tool |
| `MARKER` | `scripts/product-rename/enforced/push-down.json` (`push-down` is in `$script:MarkerSurface` of `ProductRename.Surface.psm1`) | delivered tool |
| `ALIASES` | `[]` (hard cutover) | `.dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md` `## MCP Server-Key Transition (Planner Decision P4)`; epic row X-7 |

## Checks

- `TABLE` parses as JSON: `TABLE_JSON_PARSED: entries=17 longest_first=True` (the `from` lengths are non-increasing).
- `SURFACES`: surface map collisions 0; every PD1 path resolves to `push-down` (19 PD1 rows, `non_push_down=0` for each); the push-down surface holds 172 tracked files.
- `EXCLUSIONS`: `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts` and `extensions/drm-harness/test/lib/push-down/legacy-name-mapping.test.ts` are permanent exclusions (rule returned for both); `drmoisan/drm-copilot` is a protected span; the PD5a literal `drm-copilot CI Required Gate` is a protected span limited to the three PD5a files and to lines containing `Legacy` (epic row X-5a).
- PD5a scope from the dry run: `scripts/ci/Set-CiRequiredChecks.ps1` and its bundle copy report 5 `drm-copilot` rewrites each, which include both `RulesetName` defaults (script `param` block and `Invoke-SetCiRequiredChecks` `param` block); `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1` reports 4 rewrites, which include the same-name fixtures of "reports an existing ruleset of the same name and issues no write", "issues no PUT, PATCH or DELETE in any case", and "finds a same-name ruleset on the second page and issues no write" (the fourth is the data-file path in `$script:ValidData`). None of these lines contains `Legacy`, so the span does not stop their rename; the legacy literal that P2-T6 adds goes on a line containing `Legacy`.
- Guard: `PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness,python,release; full=false`, exit 0 (harness surface bundle clean).
- `config/test-execution-policy.json` `jest-extension.workingDirectory` = `extensions/drm-harness` = `<ext>`.
- `quality-tiers.yml`: `extensions/drm-harness` tier T3 (no property-test obligation).
- `git hash-object extensions/drm-harness/src/lib/push-down-integration/workflow-yaml-reader.ts` = `0b19f2030349d010916b112b58735f7f02d92bee`.
- Data-file path form in `extensions/drm-harness/test/mcp-server.push-down-integration-tools.test.ts` and `extensions/drm-harness/test/repo-automation-service-push-down-integration-tools.test.ts`: legacy form (one `drm-copilot` occurrence each). Not BLOCKING: the delivered surface glob `extensions/*/test/*push-down*` places both files in the push-down surface, so P1-T1 sweeps them with the production files (decision D2 in `executor-decisions.*.md`).

## Dry-Run Summary (probe; P1-T1 records its own)

| Metric | Value |
| --- | --- |
| Files changed | 47 |
| Occurrences | 251 |
| Path renames | 1 (`extensions/drm-harness/resources/ci-workflows/caller/drm-copilot-ci.template.yml` to `.../drm-harness-ci.template.yml`) |
| Skipped files | 0 |
| Cross-surface references | none |

BLOCKING: none.
