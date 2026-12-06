# drm-harness-push-down-compatibility — Spec

- **Issue:** #1253
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-11-28T21-24
- **Status:** Draft
- **Version:** 0.1

## Overview

Destination repositories that received a push-down under the old name carry `.mcp.json` server keys, hook matchers, and permission rules that name `drm-copilot` and `mcp__drm-copilot__*`. After the rename, a fresh push-down writes new names, but destination-owned files (for example `.claude/settings.json` permission rules or a destination-modified hook) keep old names, and hooks then fail to match.

This feature is child `drm-harness-push-down-compatibility` of epic #1249 (`drm-harness-rename`, `.dev/epics/drm-harness-rename/epic.md`), wave 2, complexity C3, work mode `full-feature`. The authoritative design is `.dev/active/1253-drm-harness-push-down-compatibility/research/research.md`; this spec follows its Summary of Decisions and Recommended Approach.

Path notation: paths are repository-relative. `<ext>` stands for the extension folder. At planning time it is `extensions/drm-copilot`; at execution time it is `extensions/drm-harness`, moved by the `drm-harness-extension-and-mcp-identity` child. Every rule below that names `<ext>` applies to whichever of the two folders exists when the plan runs, and Phase 0 confirms which one it is.

The feature has three parts:

1. A mechanical sweep of the push-down surface by the rename tool (`-Surface push-down`), with no hand edit of swept content.
2. Legacy recognition at each place where the push-down reads a destination by name (CI paths, the CI workflow-name collision check, orphaned legacy manifest entries, the `.gitignore` managed block, and the CI required-checks ruleset name).
3. A read-only scanner that reports every remaining old-name token and every present legacy CI path as an item in `.push-down-integration-needed.json`, so `push-down-integration` can convert destination-owned and destination-modified content.

No new write path is added. Manifest-owned unchanged files are converted by the existing `update` action once the payload is renamed.

## Decisions

Orchestrator decisions (autonomous mode, recommended options):

- **PD1 — Push-down surface.** The push-down surface is the list in research section 1.4, including the CI payload bundle and its repository twins and the `.gitignore` parity group moved into it:

  ```text
  <ext>/src/lib/push-down/**
  <ext>/src/lib/push-down-integration/**
  <ext>/test/lib/push-down/**
  <ext>/test/lib/push-down-integration/**
  <ext>/test/mcp-tool-inputs.push-down-ci-workflows.test.ts
  <ext>/test/packaging/push-down-integration-skill.test.ts
  <ext>/jest.push-down-coverage.json
  <ext>/resources/ci-workflows/**
  .github/workflows/harness-python.yml
  .github/workflows/harness-powershell.yml
  .github/workflows/harness-typescript.yml
  .github/workflows/harness-dotnet.yml
  scripts/ci/Set-CiRequiredChecks.ps1
  tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1
  tests/fixtures/push_down/**
  scripts/dev_tools/push_down_claude_gitignore_merge.py
  tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py
  tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py
  tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py
  ```

  This is a Surface Table amendment that the epic planner records (the moves out of the extension, harness, python, and residual surfaces). The plan verifies at Phase 0 that the rename tool's merged surface table contains exactly these paths under `push-down`; a missing or double-claimed path is a blocking Phase 0 finding.
- **PD2 — Additional dependency.** This child also depends on `drm-harness-harness-sources-regeneration` (research section 8.2), because the push-down tests run against the real bundle and the scanner would report the bundle's old names as items. Recorded for the epic planner as a new `depends_on` edge. The plan verifies at Phase 0 that the harness regeneration child is merged into the integration branch.
- **PD3 — P4 server-key transition.** P4 is assumed to be a hard cutover. The data switch is `MCP_SERVER_KEY_ALIASES` in `legacy-name-mapping.ts`: the empty list for a hard cutover, `["drm-copilot"]` for a transition alias. Phase 0 of execution reads the decision recorded by the `drm-harness-extension-and-mcp-identity` child and sets the list; when no decision is recorded, the plan uses the empty list and records the assumption under `evidence/other/`.
- **PD4 — Schema and validation.** No new validate rule; `VALIDATE_RULE_IDS` (V1 to V5) and `VALIDATE_NOT_CHECKED` are unchanged. `schema_version` stays `1.0.0`. Two item kinds, `legacy-name` and `legacy-path`, are added as specified in research section 4.2.
- **PD5 — Compatibility data location.** The TypeScript compatibility data lives only in `<ext>/src/lib/push-down/legacy-name-mapping.ts`, mirrored from the rename tool's mapping table and pinned by a Jest parity test. The module and its test are declared exclusions from the sweep and the guard.

Decision recorded by prd-feature for orchestrator review:

- **PD5a — PowerShell ruleset-name compatibility literal.** `scripts/ci/Set-CiRequiredChecks.ps1` runs in destinations and cannot import the TypeScript module, so recognizing the legacy ruleset name requires one old-name literal outside `legacy-name-mapping.ts`. The recommended option is a literal-scoped exclusion registered with the rename tool for the exact legacy ruleset name string in `scripts/ci/Set-CiRequiredChecks.ps1`, its bundle copy under `<ext>/resources/ci-workflows/`, and `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1`, recorded by the epic planner with PD1. The rest of each file stays swept and guarded.

## Behavior

### B1. Rename tool sweep

- The rename tool runs with `-Surface push-down`: first in dry-run mode, with its report recorded under `evidence/other/`, then in apply mode.
- No swept content is edited by hand. A change that the tool would make is made only by the tool.
- After the apply run and the code changes of this feature, a second dry run of `-Surface push-down` reports zero changes; the report is recorded under `evidence/other/`.
- Permanent exclusions inside the surface: `<ext>/src/lib/push-down/legacy-name-mapping.ts`, its parity test `<ext>/test/lib/push-down/legacy-name-mapping.test.ts`, the literal `drmoisan/drm-copilot` (external repository reference, until D3), and the PD5a literal.
- Once the surface is clean, this child adds the push-down surface's guard marker file (per P3) and the guard passes for the push-down surface.

### B2. Compatibility data module

`<ext>/src/lib/push-down/legacy-name-mapping.ts` is data plus pure helpers and exports:

- `LEGACY_NAME_TOKENS`: ordered `{ old, new }` pairs equal, pair for pair and in order, to the rename tool's mapping table. At planning time the table is the epic Shared Design mapping: `@danmoisan/drm-copilot-mcp` to `@danmoisan/drm-harness-mcp`, `DanMoisan.drm-copilot` to `DanMoisan.drm-harness`, `drmCopilotExtension` to `drmHarnessExtension`, `mcp__drm-copilot__` to `mcp__drm-harness__`, `drm-copilot` to `drm-harness`, `drm_copilot` to `drm_harness`, `drmCopilot` to `drmHarness`, `DrmCopilot` to `DrmHarness`, plus `DRM_COPILOT` to `DRM_HARNESS` if the tool child adds it. The pair list is ordered longest `old` first; pairs with equal `old` length keep the tool table's order.
- `toLegacyName(text)`: reverse mapping (each `new` to its `old`, longest `new` first, case-sensitive) used to derive legacy paths and legacy sentinels from the renamed constants. No legacy path or sentinel literal exists outside this module.
- `MCP_SERVER_KEY_ALIASES`: old server keys accepted as already handled (PD3).
- `EXTERNAL_REFERENCE_EXEMPTIONS`: `drmoisan/drm-copilot` until D3.

The parity test reads the rename tool's mapping table from the repository read-only and asserts equal pairs in equal order. The table path is read from the tool child's merged output at Phase 0; a table that is not JSON is a blocking Phase 0 finding.

### B3. Token matching

- Matching is case-sensitive and uses one alternation ordered longest-first, built from `EXTERNAL_REFERENCE_EXEMPTIONS` followed by the `old` side of `LEGACY_NAME_TOKENS`, both in longest-first order across the combined list.
- Each character of the text belongs to at most one match. `mcp__drm-copilot__run_poshqc_test` counts once under `mcp__drm-copilot__` and not again under `drm-copilot`; `@danmoisan/drm-copilot-mcp` counts once under that token.
- A match of an exemption (`drmoisan/drm-copilot`) is consumed and not reported, so its embedded `drm-copilot` is not counted.
- A token that differs only in case from a table entry (for example `DRM-COPILOT`) is not a match.

### B4. Scan set

The scanner reads the post-run view of the destination that `recordIntegrationNeeded` already builds (`PostRunOverlayFileSystem` with `plannedWriteSet` in a dry run; the destination adapter after apply). The scan set is the union of:

- the fixed configuration files, each only when present: `.mcp.json`, `.claude/settings.json`, `.claude/settings.local.json`, `.claude/hooks/pretooluse-dispatch.json`, `.codex/config.toml`, `.codex/hooks/pretooluse-dispatch.json`, `.vscode/mcp.json`;
- every path listed in the post-run `.push-down-manifest.json` whose file is present;
- every present file under `HOOK_PATH_PREFIXES`.

Boundaries:

- `.push-down-manifest.json`, `.push-down-integration-needed.json`, and `.push-down-exclusions` are never scanned.
- A legacy CI path (B6) is reported only as `legacy-path`, never also as `legacy-name`.
- An absent file in the scan set yields no item and no error. A read error on a present file propagates; it is not suppressed.
- Paths are destination-relative POSIX paths.

### B5. `legacy-name` items

- One item per (path, old token) with at least one reported match.
- `id`: `legacy-name:<path>#<old_token>` (through `formatIntegrationItemId` with `old_token` as the discriminator).
- `detail` keys, sorted: `new_token`, `occurrences`, `old_token`. `occurrences` is the count of that token's matches (B3) in the post-run text. `new_token` is the paired `new` value from `LEGACY_NAME_TOKENS`.
- `resolution_options`: `convert-to-new-name`, `keep-legacy-name`.
- MCP alias exemption: a server key listed in `MCP_SERVER_KEY_ALIASES` is not reported only where it is a server key, inside `mcpServers` of `.mcp.json` or in a `[mcp_servers.<key>]` table header of `.codex/config.toml`, and only when that server's command arguments name `@danmoisan/drm-harness-mcp`. An alias key whose server still starts the old package is reported. Every other occurrence of the alias token is reported.

### B6. `legacy-path` items and legacy CI recognition

Legacy CI paths are derived with `toLegacyName` from the renamed constants in `push-down-ci-workflows.ts`: the legacy forms of `CI_CALLER_RELATIVE_PATH`, `CI_DATA_FILE_RELATIVE_PATH`, `CI_COMMAND_RELATIVE_PATH`, and `ciCopyRelativePath(<stem>)` for every pushed stem.

- `legacy-path` item: one per legacy CI path that is recorded in the post-run manifest and present in the destination. `id`: `legacy-path:<path>` (no discriminator). `detail` key: `new_path` (the renamed path). `resolution_options`: `remove-legacy-file`, `keep-legacy-file`.
- A legacy path that is absent, or present but not recorded in the manifest, yields no `legacy-path` item.
- `legacy-path` items are not offered to `overwrite_unmanaged`, and no path is written outside the existing plan.
- `inferCiWorkflowsMode` treats a manifest entry for the legacy data-file path or a legacy copy path the same as the renamed entry, so an old destination does not infer `off`.
- `findCiWorkflowNameCollisions` skips the legacy caller path the same way it skips `CI_CALLER_RELATIVE_PATH`, so the new caller is not withheld because of the old caller.
- In `integration-detect.ts`, `PUSHED_WORKFLOW_PATHS` and the `workflow-name-collision` loop of `dataFileItems` treat the legacy caller and legacy copies as pushed workflows; they raise `legacy-path` items and no `workflow-name-collision`, `job-name-overlap`, or `version-matrix-difference` item.
- While a legacy caller remains, V3 fails (two workflows named `CI`); this is the intended, reported outcome and no rule change is made for it.

### B7. Orphaned legacy manifest entries

`buildNextManifest` in `push-down-apply.ts` drops an orphaned manifest entry only when both hold: its path is a legacy CI path (B6), and the destination file at that path is absent. Every other orphaned entry is kept exactly as today. The change removes a manifest record, not a file; the "Nothing is deleted" invariant of `applyPushDownPlan` is preserved. After `push-down-integration` removes a legacy file, the next push-down run drops the entry and V5 stops reporting it missing.

### B8. `.gitignore` managed block

`mergeClaudeGitignore` in `claude-gitignore-merge.ts`:

- When the renamed opener (`CLAUDE_GITIGNORE_BEGIN_SENTINEL`) is absent and the legacy opener (derived with `toLegacyName`, `# BEGIN drm-copilot managed ignores`) is present with its legacy end sentinel, the legacy block is replaced in place, at the same position, by the renamed block. No second block is appended.
- When the renamed block is present, the existing behavior applies unchanged.
- A legacy opener without a legacy end sentinel is handled exactly as an unterminated renamed block is handled today.
- The merge is idempotent: a second run over its own output changes nothing.
- This is push-down-owned merged content, so it is rewritten, not reported.
- The legacy-block cases are tested in `claude-gitignore-merge.test.ts` only. They are not added to `tests/fixtures/push_down/gitignore-merge-parity.json`, so the Python twin `scripts/dev_tools/push_down_claude_gitignore_merge.py` gets the swept sentinel and no new logic.

### B9. CI required-checks ruleset name

`scripts/ci/Set-CiRequiredChecks.ps1` treats an existing ruleset whose name equals the legacy ruleset name as the existing ruleset, the same as one with the renamed name, so `-Apply` on a destination that applied the old ruleset does not create a second ruleset. Exact, case-sensitive name comparison is kept. The bundle copy under `<ext>/resources/ci-workflows/` stays byte-identical to the repository script.

### B10. Ownership outcomes

- Manifest-owned unchanged file (destination hash equals manifest hash): rewritten with new names through the existing `update` action. No new write code.
- Destination-modified file (`conflict`): not written. The existing `destination-edited-file` item is kept, and the scanner adds `legacy-name` items for its old tokens.
- Destination-owned file (no manifest entry, or never a payload path such as `.claude/settings.local.json` and `.vscode/mcp.json`): never written by this feature; old tokens are reported as `legacy-name` items.
- Already-converted destination: no `legacy-name` or `legacy-path` item, no file change caused by this feature, and an absent `.push-down-integration-needed.json` stays absent.

### B11. Dry run, apply, and detect

- For the same destination, the item list produced by a dry run equals the item list produced by an apply run.
- `evaluateDestinationConflicts` calls the scanner, so `detectPushDownIntegration` returns the same ids with `source: detect`. `PUSH_DOWN_CONFLICT_CORE_KINDS` includes `legacy-name` and `legacy-path`, so a push-down run records them with `source: push-down`.
- `mergeIntegrationItems` ordering and first-wins rules are unchanged.

### B12. Validation

- `VALIDATE_RULE_IDS` and `VALIDATE_NOT_CHECKED` are unchanged.
- The V4 reference regex in `integration-validate-artifacts.ts` accepts both `drmoisan/drm-copilot` and `drmoisan/drm-harness`, so destinations pass V4 before and after D3. `CI_HARNESS_REPOSITORY` stays `drmoisan/drm-copilot` until D3.
- The `push-down-ci-contract.test.ts` brief assertion derives the CI data-file token from `CI_DATA_FILE_RELATIVE_PATH` and also accepts its legacy form from `toLegacyName`, so it passes whichever of the harness and push-down children merges first.

### B13. Skill table

`.agents/skills/push-down-integration/SKILL.md` gains one `## Resolution by Kind` row each for `legacy-name` and `legacy-path`, naming their resolution options. The generated copies (`.claude/skills/push-down-integration/SKILL.md` and both bundle copies) are produced only by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`; no generated copy is edited by hand. `push-down-integration-skill.test.ts` (S51 byte-identical copies, S53 every kind and option has a row) passes unchanged.

## Inputs / Outputs

- Inputs:
  - Destination files read through `PushDownFileSystem` / `IntegrationReadFileSystem`: the scan set (B4), `.push-down-manifest.json`, the `.gitignore` managed block.
  - The rename tool's mapping table (read only by the parity test) and its surface table and exclusion list (read at Phase 0).
  - The P4 decision recorded by the `drm-harness-extension-and-mcp-identity` child (read at Phase 0).
- Outputs:
  - `.push-down-integration-needed.json` with `legacy-name` and `legacy-path` items (apply runs; dry runs return the items without writing).
  - `.push-down-manifest.json` without orphaned legacy entries whose file is absent.
  - Destination `.gitignore` with the legacy managed block replaced in place.
  - Detect results with the same items under `source: detect`.
- Config keys and defaults: `MCP_SERVER_KEY_ALIASES` defaults to the empty list (hard cutover). No new user setting, flag, or environment variable.
- Versioning: `schema_version` `1.0.0`; the change is additive (two kinds; document and item keys unchanged).

## API / CLI Surface

- No new command, MCP tool, flag, or parameter. `push_down_harness`, `detect_push_down_integration`, and `validate_push_down_integration` keep their inputs and output shapes.
- New exported TypeScript symbols: `LEGACY_NAME_TOKENS`, `toLegacyName`, `MCP_SERVER_KEY_ALIASES`, `EXTERNAL_REFERENCE_EXEMPTIONS` (`legacy-name-mapping.ts`); the scanner entry point in `<ext>/src/lib/push-down-integration/integration-legacy-names.ts` taking an `IntegrationReadFileSystem` and the post-run manifest and returning `IntegrationItem[]`.
- Example `legacy-name` item for a destination-owned `.claude/settings.local.json` holding two `mcp__drm-copilot__` permission lines:

  ```json
  {
    "detail": { "new_token": "mcp__drm-harness__", "occurrences": 2, "old_token": "mcp__drm-copilot__" },
    "id": "legacy-name:.claude/settings.local.json#mcp__drm-copilot__",
    "kind": "legacy-name",
    "path": ".claude/settings.local.json",
    "resolution_options": ["convert-to-new-name", "keep-legacy-name"],
    "source": "push-down"
  }
  ```

- `createIntegrationItem` continues to reject non-relative paths and detail keys that differ from the kind's list; `DETAIL_KEYS_BY_KIND` and `RESOLUTION_OPTIONS_BY_KIND` gain entries for both kinds.

## Data & State

- Invariants:
  - Nothing is deleted by the push-down; B7 removes manifest records only.
  - No destination-owned or destination-modified content is rewritten; it is reported.
  - The scanner is read-only.
  - Old tokens exist in production code only in `legacy-name-mapping.ts` and the PD5a literal; tests build legacy fixtures from the module's exports.
- Caching or persistence: none added.
- Migration: an existing destination migrates on its next push-down after an extension release carrying this feature is installed; remaining items are resolved through `push-down-integration`.

## Constraints & Risks

Constraints:

- The compatibility mapping data necessarily contains old names; it is listed in the tool's exclusion list.
- Must not rewrite destination-owned content without reporting it.
- No new Python. Extension code is TypeScript; the legacy ruleset-name change in `Set-CiRequiredChecks.ps1` is PowerShell. The Python gitignore twin and its tests change only through the rename tool sweep.
- Parallel-only test runs; no serial, single-process, shuffled, or reversed runs as gates.
- The full test suite runs only at the Phase 0 baseline and in the final QA loop; task checks run their selection and phase gates run the union of their tasks' selections.
- Tests use in-memory fixtures (`InMemoryPushDownFileSystem`, `buildInMemoryFileSystem`, `PostRunOverlayFileSystem`) and create no temporary files. The parity test reads a tracked repository file read-only.
- Evidence is append-only under `.dev/active/1253-drm-harness-push-down-compatibility/evidence/<kind>/`, with write-time UTC stamps.
- No absolute paths in artifacts, fixtures, or evidence.
- Generated harness files change only through their sources and `scripts/harness-generation/Invoke-HarnessGeneration.ps1`.
- Never bypass hooks or gates.
- File sizes stay within the 500/700/800 logical-line tiers. New logic goes into the two new modules and new test files; existing files gain call-site lines only; `workflow-yaml-reader.ts` is not touched. The plan states each touched file's projected size.

Risks:

- Folder-move gap: references to `extensions/drm-copilot/` in push-down files break between the extension child's `git mv` and this sweep unless the tool rewrites path references with the move.
- Python twin divergence: a Python-driven push-down into an old destination would append a second `.gitignore` block; the TypeScript pipeline is the path used by the MCP and command entry points.
- Installed-extension timing: destinations receive the conversion only after a release carrying it is installed.
- Duplicate CI runs while a legacy caller remains; reported through `legacy-path` and V3.

## Implementation Strategy

- Scope: the sweep (B1); `legacy-name-mapping.ts` and its parity test (B2); legacy recognition in `push-down-ci-workflows.ts`, `push-down-ci-layer.ts`, `integration-detect.ts`, `push-down-apply.ts`, `claude-gitignore-merge.ts`, `integration-validate-artifacts.ts`, and `Set-CiRequiredChecks.ps1` (B6 to B9, B12); the two kinds in `integration-items.ts`; the scanner `integration-legacy-names.ts` and its call from `evaluateDestinationConflicts` (B3 to B5, B11); the skill rows and regeneration (B13); coverage entries.
- Phase 0: confirm `<ext>`, confirm the harness regeneration child is merged (PD2), confirm the tool's mapping table is JSON and read its path, confirm the merged surface table contains the PD1 list and the exclusions of B1, read the P4 record (PD3), check for `quality-tiers.yml`, and record one Jest coverage baseline under `evidence/baseline/`.
- New test files: `legacy-name-mapping.test.ts`, `integration-legacy-names.test.ts`, a legacy-CI test file such as `push-down-ci-legacy-paths.test.ts`, and an end-to-end fixture test of an old destination converting through push-down plus a simulated `push-down-integration` resolution.
- Coverage: add `./src/lib/push-down/legacy-name-mapping.ts` and `./src/lib/push-down-integration/integration-legacy-names.ts` to `<ext>/jest.push-down-coverage.json` with lines 85 and branches 75. `<ext>/jest.config.cjs` is not edited. Changed existing modules keep their entries and are compared with the Phase 0 baseline.
- Dependency changes: none.
- Logging: none added; items are the reporting channel.
- Rollout: ships with the epic integration PR; takes effect in a destination after the new extension release is installed.

## Non-Goals

- No Python logic added to the Python gitignore twin.
- No structured merge of destination `.mcp.json`, `.claude/settings.json`, `.codex/config.toml`, or other settings files.
- No deletion of legacy files by the push-down.
- No GitHub repository rename (D3, owner action after merge).
- No new validate rule and no `schema_version` change.
- No change to the push-down glue files under `<ext>/src/` outside the two library folders (extension surface).

## Acceptance Criteria

- [x] Phase 0 evidence under `evidence/other/` records the resolved `<ext>` folder, the merged state of `drm-harness-harness-sources-regeneration`, the rename tool's mapping-table path and JSON format, the tool's surface table containing every PD1 path under `push-down` with no double claim, and the P4 value used for `MCP_SERVER_KEY_ALIASES` (with the hard-cutover assumption recorded when no decision exists).
- [ ] The rename tool runs with `-Surface push-down` as a dry run (report recorded under `evidence/other/`) and then as apply; no swept content is edited by hand, and a final dry run reports zero changes.
- [ ] No old-name token remains in the push-down surface outside the exclusion list and compatibility mapping data; the push-down surface's guard marker file exists and the guard passes for the push-down surface (pending integration CI).
- [x] `legacy-name-mapping.ts` exports `LEGACY_NAME_TOKENS`, `toLegacyName`, `MCP_SERVER_KEY_ALIASES`, and `EXTERNAL_REFERENCE_EXEMPTIONS`, and a Jest parity test fails when `LEGACY_NAME_TOKENS` differs from the tool's mapping table in any pair or in order.
- [ ] `legacy-name-mapping.ts` and its parity test are declared exclusions in the rename tool, and no other push-down production or test file holds an old-name literal except the `drmoisan/drm-copilot` exemption and the PD5a ruleset-name literal.
- [x] Token matching is case-sensitive and longest-first: tests show `mcp__drm-copilot__<tool>` counted once under `mcp__drm-copilot__`, `@danmoisan/drm-copilot-mcp` counted once under itself, a case variant not in the table not matched, and `drmoisan/drm-copilot` not reported.
- [x] The scanner reads exactly the B4 scan set: tests show each fixed configuration file scanned when present, manifest-listed files and files under `HOOK_PATH_PREFIXES` scanned, absent files yielding no item, and `.push-down-manifest.json`, `.push-down-integration-needed.json`, and `.push-down-exclusions` never scanned.
- [x] `.push-down-integration-needed.json` names each destination file still using old names with the exact old and new tokens: one `legacy-name` item per (path, old token) with id `legacy-name:<path>#<old_token>`, detail keys `new_token`, `occurrences`, `old_token`, and options `convert-to-new-name`, `keep-legacy-name`, with `occurrences` equal to the token's match count.
- [x] A present, manifest-recorded legacy CI path yields one `legacy-path` item with id `legacy-path:<path>`, detail key `new_path`, and options `remove-legacy-file`, `keep-legacy-file`, and no `legacy-name` item for the same path; an absent or unrecorded legacy path yields none.
- [x] `INTEGRATION_ITEM_KINDS`, `DETAIL_KEYS_BY_KIND`, `RESOLUTION_OPTIONS_BY_KIND`, and `PUSH_DOWN_CONFLICT_CORE_KINDS` include `legacy-name` and `legacy-path`, `schema_version` stays `1.0.0`, and `integration-items.test.ts` covers one item of each new kind built from the compatibility module.
- [x] With `MCP_SERVER_KEY_ALIASES` empty, an old server key in `.mcp.json` or `.codex/config.toml` is reported; with `["drm-copilot"]`, the alias key is not reported when its server names `@danmoisan/drm-harness-mcp` and is reported when it names the old package; both settings run in one parameterized test.
- [x] `inferCiWorkflowsMode` infers the CI mode from a legacy data-file or legacy copy manifest entry instead of `off`, and `findCiWorkflowNameCollisions` does not withhold the new caller because of the legacy caller.
- [x] `PUSHED_WORKFLOW_PATHS` and the `workflow-name-collision` loop in `integration-detect.ts` treat the legacy caller and copies as pushed workflows, raising `legacy-path` items and no `workflow-name-collision`, `job-name-overlap`, or `version-matrix-difference` item for them.
- [x] `buildNextManifest` drops an orphaned manifest entry only when its path is a legacy CI path and the destination file is absent; tests show a legacy orphan with the file present kept, a non-legacy orphan kept, and no destination file deleted.
- [x] `mergeClaudeGitignore` replaces a legacy managed block in place when the renamed opener is absent, appends no second block, leaves existing renamed-block behavior unchanged, and is idempotent; the legacy cases are in `claude-gitignore-merge.test.ts` and not in the shared parity fixture.
- [x] `Set-CiRequiredChecks.ps1` treats an existing ruleset with the legacy name as existing, so `-Apply` creates no second ruleset; a Pester test covers the legacy-name, renamed-name, and absent cases, and the bundle copy stays byte-identical.
- [x] A fixture destination with an old push-down converts to the new names through push-down plus `push-down-integration`; tests cover manifest-owned files rewritten through the existing `update` action, destination-modified files reported, destination-owned files reported and not written, and an already-converted destination left unchanged with no item and no file change.
- [x] For the same destination, a dry run and an apply run produce the same item list, and `detectPushDownIntegration` returns the same item ids with `source: detect`.
- [x] `VALIDATE_RULE_IDS` and `VALIDATE_NOT_CHECKED` are unchanged, and the V4 regex accepts both `drmoisan/drm-copilot` and `drmoisan/drm-harness` reference forms, each covered by a test.
- [x] The `push-down-ci-contract.test.ts` brief assertion derives the CI data-file token from `CI_DATA_FILE_RELATIVE_PATH` and accepts its legacy form.
- [x] The `legacy-name` and `legacy-path` rows are added to `.agents/skills/push-down-integration/SKILL.md`, the generated copies are produced by `Invoke-HarnessGeneration.ps1`, and `push-down-integration-skill.test.ts` and the harness-generation `-Check` pass with no drift.
- [ ] `<ext>/jest.push-down-coverage.json` contains entries for `./src/lib/push-down/legacy-name-mapping.ts` and `./src/lib/push-down-integration/integration-legacy-names.ts` with lines 85 and branches 75, and both modules meet line >= 85% and branch >= 75% coverage; changed modules do not fall below their Phase 0 baseline.
- [ ] No Python logic is added: the Python gitignore twin and its tests change only through the rename tool sweep.
- [ ] Every touched file stays at or below 800 logical lines, and `workflow-yaml-reader.ts` is not modified.
- [ ] The final QA loop (format, lint, type check, architecture checks, unit tests with parallel workers) passes locally with evidence under `evidence/qa-gates/`, and the full CI run on the epic integration PR is green (pending integration CI).
