# Feature Audit: drm-harness push-down compatibility (#1253)

---

**Audit Date:** 2026-12-06
**Feature Folder:** `.dev/active/1253-drm-harness-push-down-compatibility`
**Base Branch:** `epic/drm-harness-rename-integration`
**Head Branch:** `feature/drm-harness-push-down-compatibility-1253`
**Work Mode:** `full-feature`
**Audit Type:** Re-review (supersedes the 2026-12-06T19-45 audit at `0c5cd3c92`)

---

## Scope and Baseline

- **Base branch:** `epic/drm-harness-rename-integration` (commit `4a3e5c9bcb3875b4cb96c0a0120e7b8232d01cfa`)
- **Head branch/commit:** `feature/drm-harness-push-down-compatibility-1253` (commit `d1e42989a8672b153d1b1db38a456aa08f35f1cc`)
- **Merge base:** `4a3e5c9bcb3875b4cb96c0a0120e7b8232d01cfa`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2026-12-06 19:58 UTC at the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1253-drm-harness-push-down-compatibility/evidence/**`
  - Additional evidence: reviewer re-runs of the rename guard, the `-Surface push-down` dry run, `Get-ProductRenameSurfaceMap`, and targeted launcher test runs
- **Feature folder used:** `.dev/active/1253-drm-harness-push-down-compatibility`
- **Requirements source:** `spec.md` and `user-story.md` (`## Acceptance Criteria` of each)
- **Work mode resolution note:** `issue.md` line 10 reads `- Work Mode: full-feature`.
- **Scope note:** epic child with `child_ci: integration_only` in fast mode; no pull request and no CI run exist for this head. CI-dependent criteria are evaluated as pending integration CI. The four commits after the final-QC head `a824b30e7` change only feature-folder Markdown files. Under `child_ci: integration_only` and epic fast mode, CI-dependent criteria are listed as pending integration CI and do not block the child.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1253-drm-harness-push-down-compatibility/spec.md` — primary (25 items)
- `.dev/active/1253-drm-harness-push-down-compatibility/user-story.md` — secondary (18 items)

### From spec.md

1. Phase 0 evidence under `evidence/other/` records the resolved `<ext>` folder, the merged state of `drm-harness-harness-sources-regeneration`, the rename tool's mapping-table path and JSON format, the tool's surface table containing every PD1 path under `push-down` with no double claim, and the P4 value used for `MCP_SERVER_KEY_ALIASES` (with the hard-cutover assumption recorded when no decision exists).
2. The rename tool runs with `-Surface push-down` as a dry run (report recorded under `evidence/other/`) and then as apply; no swept content is edited by hand, and a final dry run reports zero changes.
3. No old-name token remains in the push-down surface outside the exclusion list and compatibility mapping data; the push-down surface's guard marker file exists and the guard passes for the push-down surface (pending integration CI).
4. `legacy-name-mapping.ts` exports `LEGACY_NAME_TOKENS`, `toLegacyName`, `MCP_SERVER_KEY_ALIASES`, and `EXTERNAL_REFERENCE_EXEMPTIONS`, and a Jest parity test fails when `LEGACY_NAME_TOKENS` differs from the tool's mapping table in any pair or in order.
5. `legacy-name-mapping.ts` and its parity test are declared exclusions in the rename tool, and no other push-down production or test file holds an old-name literal except the `drmoisan/drm-copilot` exemption and the PD5a ruleset-name literal.
6. Token matching is case-sensitive and longest-first: tests show `mcp__drm-copilot__<tool>` counted once under `mcp__drm-copilot__`, `@danmoisan/drm-copilot-mcp` counted once under itself, a case variant not in the table not matched, and `drmoisan/drm-copilot` not reported.
7. The scanner reads exactly the B4 scan set: tests show each fixed configuration file scanned when present, manifest-listed files and files under `HOOK_PATH_PREFIXES` scanned, absent files yielding no item, and `.push-down-manifest.json`, `.push-down-integration-needed.json`, and `.push-down-exclusions` never scanned.
8. `.push-down-integration-needed.json` names each destination file still using old names with the exact old and new tokens: one `legacy-name` item per (path, old token) with id `legacy-name:<path>#<old_token>`, detail keys `new_token`, `occurrences`, `old_token`, and options `convert-to-new-name`, `keep-legacy-name`, with `occurrences` equal to the token's match count.
9. A present, manifest-recorded legacy CI path yields one `legacy-path` item with id `legacy-path:<path>`, detail key `new_path`, and options `remove-legacy-file`, `keep-legacy-file`, and no `legacy-name` item for the same path; an absent or unrecorded legacy path yields none.
10. `INTEGRATION_ITEM_KINDS`, `DETAIL_KEYS_BY_KIND`, `RESOLUTION_OPTIONS_BY_KIND`, and `PUSH_DOWN_CONFLICT_CORE_KINDS` include `legacy-name` and `legacy-path`, `schema_version` stays `1.0.0`, and `integration-items.test.ts` covers one item of each new kind built from the compatibility module.
11. With `MCP_SERVER_KEY_ALIASES` empty, an old server key in `.mcp.json` or `.codex/config.toml` is reported; with `["drm-copilot"]`, the alias key is not reported when its server names `@danmoisan/drm-harness-mcp` and is reported when it names the old package; both settings run in one parameterized test.
12. `inferCiWorkflowsMode` infers the CI mode from a legacy data-file or legacy copy manifest entry instead of `off`, and `findCiWorkflowNameCollisions` does not withhold the new caller because of the legacy caller.
13. `PUSHED_WORKFLOW_PATHS` and the `workflow-name-collision` loop in `integration-detect.ts` treat the legacy caller and copies as pushed workflows, raising `legacy-path` items and no `workflow-name-collision`, `job-name-overlap`, or `version-matrix-difference` item for them.
14. `buildNextManifest` drops an orphaned manifest entry only when its path is a legacy CI path and the destination file is absent; tests show a legacy orphan with the file present kept, a non-legacy orphan kept, and no destination file deleted.
15. `mergeClaudeGitignore` replaces a legacy managed block in place when the renamed opener is absent, appends no second block, leaves existing renamed-block behavior unchanged, and is idempotent; the legacy cases are in `claude-gitignore-merge.test.ts` and not in the shared parity fixture.
16. `Set-CiRequiredChecks.ps1` treats an existing ruleset with the legacy name as existing, so `-Apply` creates no second ruleset; a Pester test covers the legacy-name, renamed-name, and absent cases, and the bundle copy stays byte-identical.
17. A fixture destination with an old push-down converts to the new names through push-down plus `push-down-integration`; tests cover manifest-owned files rewritten through the existing `update` action, destination-modified files reported, destination-owned files reported and not written, and an already-converted destination left unchanged with no item and no file change.
18. For the same destination, a dry run and an apply run produce the same item list, and `detectPushDownIntegration` returns the same item ids with `source: detect`.
19. `VALIDATE_RULE_IDS` and `VALIDATE_NOT_CHECKED` are unchanged, and the V4 regex accepts both `drmoisan/drm-copilot` and `drmoisan/drm-harness` reference forms, each covered by a test.
20. The `push-down-ci-contract.test.ts` brief assertion derives the CI data-file token from `CI_DATA_FILE_RELATIVE_PATH` and accepts its legacy form.
21. The `legacy-name` and `legacy-path` rows are added to `.agents/skills/push-down-integration/SKILL.md`, the generated copies are produced by `Invoke-HarnessGeneration.ps1`, and `push-down-integration-skill.test.ts` and the harness-generation `-Check` pass with no drift.
22. `<ext>/jest.push-down-coverage.json` contains entries for `./src/lib/push-down/legacy-name-mapping.ts` and `./src/lib/push-down-integration/integration-legacy-names.ts` with lines 85 and branches 75, and both modules meet line >= 85% and branch >= 75% coverage; changed modules do not fall below their Phase 0 baseline.
23. No Python logic is added: the Python gitignore twin and its tests change only through the rename tool sweep.
24. Every touched file stays at or below 800 logical lines, and `workflow-yaml-reader.ts` is not modified.
25. The final QA loop (format, lint, type check, architecture checks, unit tests with parallel workers) passes locally with evidence under `evidence/qa-gates/`, and the full CI run on the epic integration PR is green (pending integration CI).

### From user-story.md

26. A fixture destination with an old push-down converts to the new names through push-down plus `push-down-integration`; tests cover manifest-owned files rewritten through the existing `update` action, destination-modified files reported, destination-owned files reported and not written, and an already-converted destination left unchanged with no item and no file change.
27. `.push-down-integration-needed.json` names each destination file still using old names with the exact old and new tokens: one `legacy-name` item per (path, old token) with id `legacy-name:<path>#<old_token>`, detail keys `new_token`, `occurrences`, `old_token`, and options `convert-to-new-name`, `keep-legacy-name`.
28. Old-name tokens are matched case-sensitively and longest-first, so `mcp__drm-copilot__<tool>` is counted once under `mcp__drm-copilot__`, and the external repository reference `drmoisan/drm-copilot` is not reported until D3.
29. The scanner reads the fixed configuration files when present, every manifest-listed file, and every file under `HOOK_PATH_PREFIXES`, and never reads `.push-down-manifest.json`, `.push-down-integration-needed.json`, or `.push-down-exclusions`.
30. A present, manifest-recorded legacy CI path is reported as one `legacy-path` item with detail key `new_path` and options `remove-legacy-file`, `keep-legacy-file`, and is not also reported as `legacy-name`.
31. The server-key transition follows `MCP_SERVER_KEY_ALIASES`: with the empty list an old server key is reported; with `["drm-copilot"]` the alias key is accepted only when its server starts `@danmoisan/drm-harness-mcp`.
32. An old destination keeps its CI refresh: the CI mode is inferred from legacy manifest entries, the legacy caller does not withhold the new caller, and the legacy caller and copies raise `legacy-path` items rather than collision, job-overlap, or version items.
33. After a legacy CI file is removed, the next push-down drops its orphaned manifest entry, and the push-down deletes no file; orphaned entries whose file is present, or whose path is not a legacy path, are kept.
34. The `.gitignore` legacy managed block is replaced in place with no second block, idempotently, and no logic is added to the Python gitignore twin.
35. `Set-CiRequiredChecks.ps1` recognizes an existing ruleset with the legacy name, so `-Apply` creates no second ruleset.
36. A dry run and an apply run produce the same item list, and detect reports the same items with `source: detect`.
37. No new validate rule is added, `schema_version` stays `1.0.0`, and the V4 check accepts both `drmoisan/drm-copilot` and `drmoisan/drm-harness` reference forms.
38. The `push-down-integration` skill lists `legacy-name` and `legacy-path` with their resolution options, through its source and `Invoke-HarnessGeneration.ps1` only.
39. The compatibility data lives only in `<ext>/src/lib/push-down/legacy-name-mapping.ts`, matches the rename tool's mapping table pair for pair and in order under a Jest parity test, and is a declared exclusion from the sweep and the guard.
40. The push-down surface is swept only by the rename tool run with `-Surface push-down` (dry run, then apply, then a zero-change dry run), and no swept content is edited by hand.
41. No old-name token remains in the push-down surface outside the exclusion list and compatibility mapping data; the surface's guard marker exists and the guard passes for it (pending integration CI).
42. Line >= 85% and branch >= 75% coverage on new TypeScript, with entries for both new modules in `<ext>/jest.push-down-coverage.json`.
43. The final QA loop passes locally and the full CI run on the epic integration PR is green (pending integration CI).

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | Phase 0 inputs recorded | PASS | `evidence/other/phase0-inputs.2026-12-06T17-39.md`: `<ext>` = `extensions/drm-harness`, #1252 merged, TABLE JSON with 17 pairs, PD1 paths resolve to `push-down` with 0 collisions, `ALIASES` = `[]` from the #1256 P4 decision | `Read` of the artifact | — |
| 2 | Sweep dry run, apply, zero-change final dry run | PASS | `rename-dry-run.push-down.2026-12-06T18-03.md`, `rename-apply.push-down.2026-12-06T18-03.md`, `rename-dry-run.push-down.2026-12-06T18-57.md` (0 changes); reviewer dry run at the reviewed head: 0 files, 0 occurrences, 0 path renames | `pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface push-down -DryRun` | — |
| 3 | No old-name token; guard marker; guard passes | UNVERIFIED | Marker `scripts/product-rename/enforced/push-down.json` present; reviewer local guard run passes with `push-down` enforced; the CI guard job has not run | `pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1` | Pending integration CI (non-blocking for the child) |
| 4 | Mapping exports and parity test | PASS | `legacy-name-mapping.ts` exports the four symbols; `legacy-name-mapping.test.ts` reads `rename-mapping.json` and compares pairs in order | file inspection; final-QC Jest pass | — |
| 5 | Exclusions and no other old-name literal | PASS | Phase 0 confirms both files are permanent exclusions; reviewer guard pass at head; PD5a literals on `Legacy` lines | guard run; `grep` of changed files | — |
| 6 | Case-sensitive, longest-first matching tests | PASS | `integration-legacy-names.test.ts` lines 100-130 | final-QC Jest pass | Case variant uses `Drm-Copilot` (D1: `DRM-COPILOT` is a table entry) |
| 7 | B4 scan set tests | PASS | `it.each(LEGACY_SCAN_CONFIGURATION_PATHS)`, absent files, manifest and hook files, state files never read | final-QC Jest pass | — |
| 8 | `legacy-name` item shape and counts | PASS | "builds one legacy-name item per path and old token"; `createIntegrationItem` with sorted detail keys | final-QC Jest pass | — |
| 9 | `legacy-path` item, no double report | PASS | "reports a present recorded legacy CI path as legacy-path only"; "reports no legacy-path item for an absent or unrecorded legacy path" | final-QC Jest pass | — |
| 10 | Kind tables and `schema_version` | PASS | `integration-items.ts` diff; `PUSH_DOWN_CONFLICT_CORE_KINDS` diff; `integration-items.test.ts` new-kind cases | diff inspection | — |
| 11 | Alias parameterized test | PASS | `it.each` over `[]` and `["drm-copilot"]` (line 295) plus TOML and JSON cases | final-QC Jest pass | — |
| 12 | CI mode inference and collision skip | PASS | `push-down-ci-legacy-paths.test.ts` mode and collision cases; `inferCiWorkflowsMode` and `findCiWorkflowNameCollisions` diffs | final-QC Jest pass | — |
| 13 | Detect treats legacy workflows as pushed | PASS | `integration-detect-legacy.test.ts` first case; `LEGACY_PUSHED_WORKFLOW_PATHS` in `integration-detect.ts` | final-QC Jest pass | — |
| 14 | Orphaned legacy record drop | PASS | `buildNextManifest` predicate diff; `push-down-apply.test.ts` cases | final-QC Jest pass | — |
| 15 | Legacy `.gitignore` block | PASS | `claude-gitignore-merge.ts` diff; legacy cases in `claude-gitignore-merge.test.ts`; parity fixture changed only by the sweep | final-QC Jest pass | — |
| 16 | Legacy ruleset name and byte-identical copy | PASS | Three `It` blocks; reviewer targeted run 33 passed; `cmp` of the two script copies reports identical | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1` | — |
| 17 | End-to-end conversion of an old destination | PASS | `push-down-legacy-conversion.test.ts` cases at lines 188-301 | final-QC Jest pass | — |
| 18 | Dry run equals apply; detect ids | PASS | `push-down-legacy-conversion.test.ts` lines 320 and 328 | final-QC Jest pass | — |
| 19 | Validate rules unchanged; V4 both forms | PASS | `HARNESS_REPOSITORY_FORMS` diff; tests in `integration-validate-artifacts.test.ts` | final-QC Jest pass | — |
| 20 | Contract brief assertion derived | PASS | `push-down-ci-contract.test.ts` diff (P2-T5) | final-QC Jest pass | — |
| 21 | Skill rows through generation | PASS | `.agents/skills/push-down-integration/SKILL.md` diff; generator `-Check` exit 0 (final-QC Python static); D12 explains the codex-and-agents bundle copy | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | — |
| 22 | Coverage entries and thresholds | PASS | `jest.push-down-coverage.json` diff; reviewer read of `coverage-summary.json`: new modules 100% lines, 94.11% and 98.36% branches; changed modules at or above baseline | coverage-summary read | — |
| 23 | No Python logic added | PASS | Python diff is sentinels and comments only; hashes equal P1-T1 apply values | `git diff` of the four Python files | — |
| 24 | File sizes; reader untouched | PASS | Largest 573 logical lines; `workflow-yaml-reader.ts` not in the diff | `awk` logical line count of changed files | — |
| 25 | Local final QA and integration CI green | UNVERIFIED | Local final QA passes (`local-qc.2026-12-06T19-30.md`); integration CI has not run | n/a | Pending integration CI (non-blocking for the child) |
| 26 | (user-story) old destination converts | PASS | Same as 17 | final-QC Jest pass | — |
| 27 | (user-story) `legacy-name` items | PASS | Same as 8 | final-QC Jest pass | — |
| 28 | (user-story) matching rules | PASS | Same as 6 | final-QC Jest pass | — |
| 29 | (user-story) scan set | PASS | Same as 7 | final-QC Jest pass | — |
| 30 | (user-story) `legacy-path` items | PASS | Same as 9 | final-QC Jest pass | — |
| 31 | (user-story) alias transition | PASS | Same as 11 | final-QC Jest pass | — |
| 32 | (user-story) CI refresh kept | PASS | Same as 12 and 13 | final-QC Jest pass | — |
| 33 | (user-story) orphaned record drop | PASS | Same as 14 and the second-run case of 17 | final-QC Jest pass | — |
| 34 | (user-story) `.gitignore` block, no Python logic | PASS | Same as 15 and 23 | final-QC Jest pass | — |
| 35 | (user-story) legacy ruleset | PASS | Same as 16 | targeted Pester run | — |
| 36 | (user-story) dry run equals apply; detect | PASS | Same as 18 | final-QC Jest pass | — |
| 37 | (user-story) no new rule; V4 forms | PASS | Same as 10 and 19 | final-QC Jest pass | — |
| 38 | (user-story) skill rows | PASS | Same as 21 | generator `-Check` | — |
| 39 | (user-story) compatibility data location and parity | PASS | Same as 4 and 5 | guard run | — |
| 40 | (user-story) sweep only by the tool | PASS | Same as 2 | dry run at head | — |
| 41 | (user-story) no old-name token; guard | UNVERIFIED | Same as 3 | guard run | Pending integration CI (non-blocking for the child) |
| 42 | (user-story) new TypeScript coverage | PASS | Same as 22 | coverage-summary read | — |
| 43 | (user-story) local QA and integration CI | UNVERIFIED | Same as 25 | n/a | Pending integration CI (non-blocking for the child) |

---

## Summary

**Overall Feature Readiness:** READY for merge into the integration branch (review verdict PASS); four CI-dependent criteria pending integration CI

**Criteria summary:**
- **PASS:** 39 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 4 criteria (spec 3 and 25, user-story 41 and 43; all CI-dependent and listed as pending integration CI, non-blocking for the child)
- **FAIL:** 0 criteria

**Pending integration CI (non-blocking for this child):**

1. The CI product-rename guard job for the push-down surface (local guard passes at `d1e42989a`; `-Surface push-down` dry run reports 0 files changed). Exit condition: guard job green on the epic integration pull request.
2. The full CI run on the epic integration pull request, which also covers the modified-workflow-needs-green-run rule for the four harness workflows under the #1254 deferral. Exit condition: integration CI green after #1257 lands, with the 302 nodes in `evidence/other/pending-integration.2026-12-06T19-56.md` passing.

**Re-review delta:** the by-id addendum `evidence/other/pending-integration.2026-12-06T19-56.md` was verified against the coordinator rule (counts 2 Jest, 2 pytest, 298 Pester; every test or data file owned by a surface other than push-down; each failure caused by a pre-rename token present in the owning file at this head). Details are in the policy audit `## Pending-Integration Verification`.

**Recommended follow-up verification steps:**

1. On the epic integration pull request, confirm the product-rename guard job, the four harness workflows, and the full CI run are green.
2. After #1257 merges into the integration branch, re-run the 302 pending-integration nodes listed by id in `evidence/other/pending-integration.2026-12-06T19-56.md` and confirm they pass.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.

No source-file change was made by this review: every PASS criterion was already checked by the executor (spec.md 23 checked, user-story.md 16 checked at `d1e42989a`), and the four UNVERIFIED criteria are already unchecked and listed as pending integration CI. The CI-dependent criteria are checked off by the item's own orchestrator run after the integration CI gate.

### AC Status Summary

- Source: `.dev/active/1253-drm-harness-push-down-compatibility/spec.md`, `.dev/active/1253-drm-harness-push-down-compatibility/user-story.md`
- Total AC items: 43
- Checked off (delivered): 39
- Remaining (unchecked): 4
- Items remaining: spec "No old-name token remains in the push-down surface ... (pending integration CI)"; spec "The final QA loop ... and the full CI run on the epic integration PR is green (pending integration CI)"; user-story "No old-name token remains in the push-down surface ... (pending integration CI)"; user-story "The final QA loop passes locally and the full CI run on the epic integration PR is green (pending integration CI)"

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 25 | 23 | 2 | Checkbox-backed; both unchecked items are CI-dependent |
| `user-story.md` | 18 | 16 | 2 | Checkbox-backed; both unchecked items are CI-dependent |
