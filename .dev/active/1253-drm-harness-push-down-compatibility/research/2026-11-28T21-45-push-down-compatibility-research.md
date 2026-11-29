# Research: drm-harness-push-down-compatibility (Issue #1253)

- Epic: #1249 (`.dev/epics/drm-harness-rename/epic.md`), child feature `drm-harness-push-down-compatibility`, wave 2, C3.
- Mode: full-feature. Research only; no source change was made.
- Paths below are repository-relative. At planning time the extension folder is `extensions/drm-copilot`; at execution time it is `extensions/drm-harness` (moved by the extension-and-mcp-identity child). `<ext>` below stands for whichever of the two exists when the plan runs.
- Every finding was verified by reading the named file or by a Grep/Glob search of the tree in this worktree. Facts that need `git` or `gh` are marked for the orchestrator.
- This file supersedes `research.md` in the same folder, which has identical content and was written before the filename convention was applied; the orchestrator should remove `research.md`.

## Summary of Decisions

1. Surface: the push-down surface is the two library folders and their test folders, plus a small set of coupled counterparts (the CI payload bundle, its two repository twins, the gitignore parity group, the push-down coverage JSON, and the skill contract test). The top-level push-down glue files under `<ext>/src/` stay in the extension surface.
2. Conversion design: no new write path. Manifest-owned unchanged files are already converted by the existing `update` action once the payload is renamed. The new work is (a) legacy recognition where the push-down reads a destination by name (CI paths, the `.gitignore` sentinel block, the CI workflow-name collision check, and orphaned legacy manifest entries) and (b) a read-only scanner that reports every remaining old-name token as an integration item.
3. Schema: two new item kinds, `legacy-name` and `legacy-path`, inside `schema_version` `1.0.0` (additive; the file shape is unchanged). No new validate rule; V1 to V5 stay as stated in the execution-environment brief.
4. Compatibility data: one TypeScript data module, `<ext>/src/lib/push-down/legacy-name-mapping.ts`, mirrored from the tool's mapping table and pinned by a Jest parity test that reads the table. It is the only push-down file that holds old tokens literally; every test builds its legacy fixtures from it.
5. P4: plan for a hard cutover (payload `.mcp.json` carries only `drm-harness`; an old key in a destination is reported), with a single data switch, `MCP_SERVER_KEY_ALIASES`, that keeps every task valid if the identity child chose a transition alias.
6. Ordering: the push-down child must run after the harness-sources-regeneration child (new epic edge), because the push-down tests run against the real bundle and the scanner would report the bundle's old names as items.

## 1. Current State and the Surface Path Set

### 1.1 Production modules

`<ext>/src/lib/push-down/` (36 files): `claude-blast-radius-derive-core.ts`, `claude-blast-radius-derive-manifests.ts`, `claude-blast-radius-derive.ts`, `claude-blast-radius-overlay-demote.ts`, `claude-blast-radius-overlay.ts`, `claude-customizations.ts`, `claude-exclusion-filter.ts`, `claude-exclusion-manifest.ts`, `claude-filesystem-adapter.ts`, `claude-gitignore-merge.ts`, `claude-layer.ts`, `claude-memory-scope.ts`, `claude-pack-name-translation.ts`, `claude-pack-selection.ts`, `claude-routing-merge.ts`, `codex-agents-customizations.ts`, `codex-pack-selection.ts`, `copilot-customizations-engine.ts`, `copilot-customizations.ts`, `filesystem-adapter.ts`, `push-down-apply.ts`, `push-down-ci-layer.ts`, `push-down-ci-workflows.ts`, `push-down-destination-manifest.ts`, `push-down-ecosystem-registry.ts`, `push-down-harness.ts`, `push-down-integration-needed.ts`, `push-down-layer.ts`, `push-down-pack-resolver.ts`, `push-down-pipeline.ts`, `push-down-plan-comparator.ts`, `push-down-report.ts`, `push-down-service-call.ts`, `push-down-shared-layer.ts`, `push-down-write-if-changed.ts`, `reference-rewrites.ts`.

`<ext>/src/lib/push-down-integration/` (6 files): `integration-detect.ts`, `integration-ecosystems.ts`, `integration-items.ts`, `integration-validate-artifacts.ts`, `integration-validate.ts`, `workflow-yaml-reader.ts`.

### 1.2 Test files

`<ext>/test/lib/push-down/` (60 files, including the `*.test-helpers.ts` helpers) and `<ext>/test/lib/push-down-integration/` (9 files, including `integration-test-helpers.ts`). The full member lists are in `## Numeric Derivation Evidence`.

### 1.3 Other push-down entry points and the decision for each

| Path | Surface | Reason |
|---|---|---|
| `<ext>/src/push-down-command-support.ts`, `<ext>/src/repo-automation-service-push-down.ts`, `<ext>/src/repo-automation-service-push-down-integration.ts`, `<ext>/src/mcp-push-down-integration-tool-definitions.ts`, `<ext>/src/mcp-push-down-schema-properties.ts`, `<ext>/src/mcp-tool-inputs-push-down.ts`, `<ext>/src/mcp-tool-inputs-push-down-integration.ts`, `<ext>/src/mcp-handlers/push-down-handlers.ts`, `<ext>/src/mcp-handlers/push-down-integration-handlers.ts`, and their tests under `<ext>/test/` (top level, `mcp-handlers/`, `packaging/push-down-integration-brief.test.ts`, `packaging/push-down-integration-exposure.test.ts`) | extension | They are command, service, and MCP tool registration glue. They carry command ids and MCP tool identity, which the identity child renames, and no destination conversion logic. The epic Surface Table assigns `extensions/drm-copilot/**` to the extension surface except the push-down modules; "push-down modules" is read as the two library folders. |
| `packages/mcp-server/**` | extension | The Surface Table assigns it to the extension surface. The `detect_push_down_integration` and `validate_push_down_integration` tool names carry no old token (verified by Grep of the push-down glue files above: no match). |
| `<ext>/test/mcp-tool-inputs.push-down-ci-workflows.test.ts` | push-down (recommended move) | It holds the four `__DRM_COPILOT_CI_*__` template markers that `push-down-ci-workflows.ts` defines; the markers must change in one run with their definition. |
| `<ext>/test/packaging/push-down-integration-skill.test.ts` | push-down (recommended move) | It pins the skill table to `INTEGRATION_ITEM_KINDS`; this child adds kinds, so the test changes with `integration-items.ts`. |
| `<ext>/jest.push-down-coverage.json` | push-down (recommended move) | It holds the per-file thresholds of the push-down modules and is where the new files' entries go. It carries no old token. |
| `<ext>/resources/ci-workflows/**` (11 files) | push-down (recommended move from harness) | The CI payload bundle is not generated by `scripts/harness-generation/` (Grep: the generator sources name `ci-workflows` only as the rule `ci-workflows`). Its file name `caller/drm-copilot-ci.template.yml` and its markers are pinned by `push-down-ci-workflows.ts` constants. |
| `.github/workflows/harness-python.yml`, `harness-powershell.yml`, `harness-typescript.yml`, `harness-dotnet.yml`; `scripts/ci/Set-CiRequiredChecks.ps1`; `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1` | push-down (recommended move from residual) | `push-down-ci-contract.test.ts` ("CI bundle is complete and copies match") requires each bundle copy to equal its repository twin byte for byte, and both carry old tokens. They must be swept in the same run as the bundle. |
| `tests/fixtures/push_down/**`; `scripts/dev_tools/push_down_claude_gitignore_merge.py`; `tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py`, `test_push_down_claude_gitignore_parity.py`, `test_push_down_claude_gitignore_delivery.py` | push-down (recommended move from residual and python) | The `.gitignore` sentinel `# BEGIN drm-copilot managed ignores` is shared by the TypeScript module, its Python twin, and the shared parity fixture `tests/fixtures/push_down/gitignore-merge-parity.json`. Sweeping the three in different waves fails the parity tests in between. The sweep of the Python files is mechanical through the tool; no Python is authored. |

### 1.4 List for the tool child's surface table

Push-down surface (globs relative to the repository root, with `<ext>` resolved at run time):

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

These paths are excluded from the extension surface (the first seven), from the harness surface (`<ext>/resources/ci-workflows/**`, which `extensions/*/resources/**` otherwise claims), from the python surface (the four `scripts/dev_tools`/`tests/scripts/dev_tools` gitignore files), and from the residual surface (the workflows, `scripts/ci`, `tests/scripts/ci`, and `tests/fixtures/push_down/**`). The tool's collision check rejects a double claim, so the tool child must encode the moves; the epic note "the tool child encodes it and may only move unclaimed paths to residual" means the moves out of python, harness, and residual are an amendment the epic planner records. Permanent exclusions inside the surface: `<ext>/src/lib/push-down/legacy-name-mapping.ts` (compatibility data) and the literal `drmoisan/drm-copilot` (external repository reference kept until D3; see section 5).

If the amendment is not accepted, the fallback is to keep `<ext>/resources/ci-workflows/**` and its twins out of the push-down sweep and run the push-down child after the residual sweep of those files; that reorders the epic and is the weaker option.

## 2. Push-Down Refresh Pipeline

### 2.1 Structure

- Entry: every service call reaches `pushDownHarness` in `push-down-harness.ts` through `push-down-service-call.ts` (the only caller of `pushDownHarness`; the per-ecosystem `pushDownCustomizations` functions in `claude-customizations.ts`, `codex-agents-customizations.ts`, and `copilot-customizations.ts` are single-layer adapters that do not record integration items).
- `pushDownHarness` resolves `payload_version` (`resolvePayloadVersion`), builds the shared layer (`buildSharedLayer`), adds the CI contribution (`inferCiWorkflowsMode`, `buildCiWorkflowsContribution`, `withCiWorkflows`), builds the ecosystem layers (`ECOSYSTEM_LAYER_BUILDERS`), plans (`runPushDownPipeline`), applies unless dry run (`applyPushDownPlan`), then calls `recordIntegrationNeeded` and `attachIntegrationNeeded`.
- `runPushDownPipeline` (`push-down-pipeline.ts`) reads `.push-down-exclusions` and `.push-down-manifest.json`, enumerates each layer (`planLayer`: root folders, root files from `LAYER_ROOT_FILES`, merged deliveries), classifies each payload file with `classifyPayloadFile`, reports orphans (`planOrphans`), and writes nothing.
- `classifyPayloadFile` (`push-down-plan-comparator.ts`) decides from three LF-normalized SHA-256 hashes (destination, manifest, payload): `create`, `deleted-locally`, `adopt`, `unmanaged-conflict`, `unchanged`, `update`, `converged`, `conflict`.
- `applyPushDownPlan` (`push-down-apply.ts`) writes only entries whose classification has `write: true` (plus merged paths and merged deliveries), writes the next manifest from `buildNextManifest`, and never deletes ("Nothing is deleted").
- `PushDownLayer` (`push-down-layer.ts`) carries `rewrite: RewriteFunction`, `mergedPaths`, `mergedDeliveries` (`MergedDelivery.merge(currentText)`), and `unmanagedProtectedPaths`. The Claude layer (`composeClaudeLayer` in `claude-layer.ts`) folds `DESTINATION_WRITE_DECORATORS` (routing merge, blast-radius overlay, blast-radius derive) over `WriteIfChangedFileSystem` and adds the `.gitignore` merged delivery `mergeClaudeGitignore`.
- `WriteIfChangedFileSystem` (`push-down-write-if-changed.ts`) suppresses byte-identical writes; `reference-rewrites.ts` rewrites script references to VS Code command ids in Copilot payload text (`buildRewriteCatalog`, `rewriteTextReferences`).
- `push-down-report.ts` builds the report and the `push-down conflict:` lines.

### 2.2 How the manifest identifies ownership

`.push-down-manifest.json` (`push-down-destination-manifest.ts`) records per destination-relative path the `layer`, the owning `pack`, and `sha256` of the LF-normalized text last written or adopted (`hashPayloadText`). The comparator therefore sees:

- Unchanged pushed-down copy: destination hash equals manifest hash. With a renamed payload, the payload hash differs, so the action is `update` and the apply run overwrites the file with the new names. This is the "rewrite manifest-owned files" half of the issue, and it needs no new code once the payload is renamed.
- Destination-modified copy: destination hash differs from the manifest hash and from the payload hash, so the action is `conflict`, the file is not written, and `collectReportItems` already emits a `destination-edited-file` item.
- Destination-owned file: no manifest entry. A file that differs from the payload is `unmanaged-conflict` (not written unless `overwrite_unmanaged`), and a file that is not a payload path at all (for example `.claude/settings.local.json`, excluded by `EXCLUDED_RELATIVE_PATHS` in `claude-customizations.ts`) is never seen by the comparator.
- Orphan: a manifest entry of an in-run layer with no payload counterpart is reported `orphaned` and kept in the next manifest (`planOrphans`, `buildNextManifest`).

### 2.3 Where the conversion step fits

The conversion is split into the places where the pipeline reads a destination by name, plus one read-only scanner:

1. CI legacy paths (`push-down-ci-workflows.ts`, `push-down-ci-layer.ts`): after the sweep the destination paths become `.github/workflows/drm-harness-ci.yml`, `.github/workflows/drm-harness-<stem>.yml`, and `.github/drm-harness/{ci-required-checks.json,Set-CiRequiredChecks.ps1}`. Without legacy recognition:
   - `inferCiWorkflowsMode` keys on `CI_DATA_FILE_RELATIVE_PATH`, so an old destination whose manifest records `.github/drm-copilot/ci-required-checks.json` infers `off` and silently stops refreshing CI. It must also accept the legacy data-file and copy entries.
   - `findCiWorkflowNameCollisions` skips only `CI_CALLER_RELATIVE_PATH`, so the old caller `.github/workflows/drm-copilot-ci.yml` (which declares `name: CI`) becomes a collision and the new caller is withheld. The legacy caller path must be skipped the same way.
   - In `integration-detect.ts`, `PUSHED_WORKFLOW_PATHS` and the `workflow-name-collision` loop of `dataFileItems` must treat the legacy caller and copies as pushed workflows, so they raise `legacy-path` items and not collision, job-overlap, or version items.
2. Orphaned legacy manifest entries (`buildNextManifest` in `push-down-apply.ts`): once `push-down-integration` removes a legacy file, V5 (`evaluateManifestHashRule`) reports "missing: the manifest lists the file but the destination has none" because orphaned entries are kept forever. `buildNextManifest` must drop an orphaned entry whose path is a legacy path and whose destination file is absent. This removes a record, not a file, so the "Nothing is deleted" invariant holds.
3. `.gitignore` managed block (`mergeClaudeGitignore` in `claude-gitignore-merge.ts`): after the sentinel rename, an old destination has `# BEGIN drm-copilot managed ignores`; the merge finds no new opener and appends a second block. The merge must locate the legacy opener when the new one is absent and replace that block. This is push-down-owned content (a merged delivery), so it is rewritten, not reported.
4. Scanner (new): after the run, over the post-run view that `recordIntegrationNeeded` already builds (`PostRunOverlayFileSystem` with `plannedWriteSet` in a dry run; the raw adapter after apply), report every old-name token left in the scan set as a `legacy-name` item, and every present legacy CI path recorded in the manifest as a `legacy-path` item. The scanner lives in `push-down-integration` so the detect tool reuses it through `evaluateDestinationConflicts`.

### 2.4 Test seams

- `PushDownFileSystem` (`filesystem-adapter.ts`) is the I/O seam; `RealPushDownFileSystem` is the only real implementation.
- In-memory fakes exist: `InMemoryPushDownFileSystem` and `buildInMemoryFileSystem` (`test/lib/push-down/push-down.test-helpers.ts`), `LineUnionFileSystem`, `makeTestLayer`, `seedThreeBundles`, `seedSharedLayerManifest`, `snapshotTree` (`push-down-pipeline.test-helpers.ts`), `ReadThroughPushDownFileSystem` (real bundle reads, in-memory destination writes; `real-bundle-filesystem.test-helpers.ts`), and `fixedClock`.
- The integration tools take `IntegrationReadFileSystem` (`integration-ecosystems.ts`), a read-only subset; `PostRunOverlayFileSystem` is already exported and tested.
- Every new test can run with in-memory destinations and no temporary file.

## 3. Destination Configuration Files Today

| File | How it reaches a destination | Ownership |
|---|---|---|
| `.mcp.json` | Claude layer root file (`LAYER_ROOT_FILES.claude`: `[".mcp.json", "claude-dir-customizations/.mcp.json"]`), plain copy through the comparator. Bundle content: one server key `drm-copilot` with `npx -y @danmoisan/drm-copilot-mcp`. | Push-down-owned while unchanged; destination-modified once a destination adds its own server (then `conflict`, not written). |
| `.claude/settings.json` (hook registrations, `permissions.allow`/`deny`) | Payload file under the `.claude` root folder; plain copy. It is not in `MERGED_RELATIVE_PATHS` and has no write decorator. The bundle copy carries 13 `mcp__drm-copilot__*` permission lines (Grep, matching lines). | Push-down-owned while unchanged; any destination edit makes it `conflict`. |
| `.claude/hooks/pretooluse-dispatch.json` (hook matchers) | Payload file; plain copy. One bundle matcher names `mcp__drm-copilot__run_poshqc_test|mcp__drm-copilot__run_poshqc_suite`. | Same as above. |
| `.claude/settings.local.json` | Never pushed (`EXCLUDED_RELATIVE_PATHS`). | Destination-owned. It can hold `mcp__drm-copilot__*` permissions and `enabledMcpjsonServers` entries; only the scanner can report them. |
| `.codex/config.toml` | Payload file under the `.codex` root folder (`ROOT_FOLDERS` in `codex-agents-customizations.ts`); plain copy. Bundle content: `[mcp_servers.drm-copilot]`, `@danmoisan/drm-copilot-mcp@2.0.1`, and per-tool `[mcp_servers.drm-copilot.tools.*]` tables (18 matching lines). | Push-down-owned while unchanged. |
| `.codex/hooks/pretooluse-dispatch.json` | Payload file; plain copy; one matching line in the bundle. | Push-down-owned while unchanged. |
| `.vscode/mcp.json` | Not pushed. | Destination-owned; a Copilot destination may name the server `drm-copilot`. |

Existing merge logic: `claude-routing-merge.ts` (`mergeRoutingDocuments`, `RoutingMergeFileSystem`) merges only `config/orchestration-routing.json`; the blast-radius decorators shape only `config/blast-radius.json`; `mergeClaudeGitignore` merges only `.gitignore`. No merge exists for `.claude/settings.json`, `.mcp.json`, or `.codex/config.toml`, and this feature should not add one: a structured rewrite of a destination-modified file would rewrite destination-owned content, which the issue forbids without a report.

Observed outside this surface: the bundled `<ext>/resources/claude-customizations/.claude/settings.json` holds an absolute host path (`c:\\Users\\...\\drm-copilot\\.claude\\skills\\execute-hard-lock`). A token sweep would turn it into another non-existent absolute path. It belongs to the harness child (its source is `.claude/settings.json`); it is recorded here so the harness plan can remove it rather than rename it.

## 4. Integration-Needed Schema, Reader, and Validator

### 4.1 Current schema and writer

- Constants and model (`integration-items.ts`): `INTEGRATION_NEEDED_RELATIVE_PATH` `.push-down-integration-needed.json`, `INTEGRATION_NEEDED_SCHEMA_VERSION` `1.0.0`, `INTEGRATION_ITEM_KINDS` (9 kinds), `RESOLUTION_OPTIONS_BY_KIND`, `DETAIL_KEYS_BY_KIND`, `HOOK_PATH_PREFIXES`, `formatIntegrationItemId` (`<kind>:<path>` plus optional `#<discriminator>`), `discriminatorOf`, `createIntegrationItem` (rejects non-relative paths and detail keys that differ from the kind's list), `mergeIntegrationItems` (first item per id wins, code-point order), `renderIntegrationNeeded` (sorted keys, two-space JSON, trailing LF; top-level keys `items`, `payload_version`, `schema_version`).
- Item shape: `detail`, `id`, `kind`, `path`, `resolution_options`, `source` (`push-down` or `detect`).
- Writer (`push-down-integration-needed.ts`): `recordIntegrationNeeded` merges `collectReportItems` (conflict, unmanaged-conflict, deleted-locally), `collectCollisionItems`, and `evaluateDestinationConflicts` filtered to `PUSH_DOWN_CONFLICT_CORE_KINDS`; an apply run writes the file through `WriteIfChangedFileSystem` when there is an item or the file already exists.
- Reader: `detectPushDownIntegration` (`integration-detect.ts`) returns ecosystems, workflows, `conflicts` from `evaluateDestinationConflicts` with source `detect`, and `summarizeIntegrationNeeded` (count only; items are not interpreted).
- Validator: `validatePushDownIntegration` (`integration-validate.ts`) evaluates `VALIDATE_RULE_IDS` V1-workflow-read, V2-data-file, V3-required-check (`evaluateRequiredCheck`: exactly one workflow named as the data file's `workflow`), V4-coverage-artifact-path and V5-manifest-hash (`integration-validate-artifacts.ts`), and returns `VALIDATE_NOT_CHECKED` (12 entries).
- Skill: `.claude/skills/push-down-integration/SKILL.md` is generated from `.agents/skills/push-down-integration/SKILL.md` (`config/harness-parity-matrix.json` entry `claude:skill:push-down-integration`, generator `harness-generation/skills`); its `## Resolution by Kind` table lists every kind. Four copies (`.agents`, `.claude`, and both bundle copies) must stay byte-identical (`push-down-integration-skill.test.ts` S51). `.agents/skills/push-down-integration/references/standard.md` states the outcomes and does not list kinds.

### 4.2 Minimal schema extension

Keep `schema_version` `1.0.0`: the document keys and the item keys are unchanged, and `summarizeIntegrationNeeded` and the skill read kinds as open data. Add two kinds at the end of `INTEGRATION_ITEM_KINDS`:

| Kind | `path` | `detail` keys (sorted) | Discriminator | `resolution_options` |
|---|---|---|---|---|
| `legacy-name` | destination file still holding an old token | `new_token`, `occurrences`, `old_token` | `old_token` (id `legacy-name:<path>#<old_token>`) | `convert-to-new-name`, `keep-legacy-name` |
| `legacy-path` | legacy CI path recorded in the manifest and present in the destination | `new_path` | none | `remove-legacy-file`, `keep-legacy-file` |

Rules:

- Tokens are matched case-sensitively and longest-first with one alternation, so `mcp__drm-copilot__run_poshqc_test` counts once under `mcp__drm-copilot__` and not again under `drm-copilot`. One item per (path, old token); `occurrences` is the count of that token in the post-run text.
- Scan set: the fixed configuration files of section 3 (`.mcp.json`, `.claude/settings.json`, `.claude/settings.local.json`, `.claude/hooks/pretooluse-dispatch.json`, `.codex/config.toml`, `.codex/hooks/pretooluse-dispatch.json`, `.vscode/mcp.json`) when present, every path listed in the post-run manifest, and every file under `HOOK_PATH_PREFIXES` (destination-added hooks carry matchers too). Legacy-path files are reported as `legacy-path` only, not also as `legacy-name`.
- The literal `drmoisan/drm-copilot` is not reported until D3 (it is the external repository reference; see section 5).
- An already-converted destination yields no item, so a run over it writes no new item and leaves an absent file absent; this is the "left unchanged" case.
- `legacy-path` items are not offered to `overwrite_unmanaged`, and no new path is written outside the existing plan.
- `keep-legacy-name` and `keep-legacy-file` leave the item in the file on every run, like `keep-both-workflows`; the skill already states that the stop condition is the validate verdict.
- No new validate rule. The execution-environment brief states "validate rules V1 to V5"; a V6 would change a fact of that brief and its four copies. A removed legacy file stops failing V5 because of the `buildNextManifest` change in 2.3; a legacy caller that is still present fails V3 (two workflows named `CI`), which is the intended pressure to resolve the `legacy-path` item.
- Detect: `evaluateDestinationConflicts` calls the scanner, so `conflicts` carries the same ids with `source: detect`; `PUSH_DOWN_CONFLICT_CORE_KINDS` gains both kinds.

### 4.3 Existing tests that assert the current schema or output

| Test | What it asserts | Disposition |
|---|---|---|
| `test/lib/push-down-integration/integration-items.test.ts` | `INTEGRATION_ITEM_KINDS` has length 9; `itemOfEveryKind` covers every kind; option and detail-key maps | Update: length 11, add one item of each new kind (built from the compatibility module), add S5 discriminator cases for `legacy-name`. |
| `test/packaging/push-down-integration-skill.test.ts` | S53: every kind and option has a row in the bundled Claude copy; S51: four copies byte-identical | Unchanged test; satisfied by adding two rows to `.agents/skills/push-down-integration/SKILL.md` and running `scripts/harness-generation/Invoke-HarnessGeneration.ps1` (never a hand edit of a generated copy). |
| `test/lib/push-down/push-down-integration-needed.test.ts` | exact item lists, `integration_needed` undefined for a clean run, dry-run equals apply | Unchanged if the bundle and fixtures carry no old token after the harness regeneration and the sweep; add cases for the new collector. Run it in the task check. |
| `test/lib/push-down-integration/integration-detect.test.ts`, `integration-end-to-end.test.ts`, `integration-validate.test.ts`, `integration-validate-artifacts.test.ts` | exact `conflicts`, verdicts, V4 regex and copy-path acceptance | Unchanged in assertions after the sweep (they use new names); add legacy cases. `integration-validate.test.ts` pins `VALIDATE_RULE_IDS` and 12 `not_checked` entries, which stay unchanged. |
| `test/lib/push-down/push-down-ci-workflows.test.ts`, `push-down-ci-layer.test.ts`, `push-down-harness.ci-workflows.test.ts`, `push-down-ci-contract.test.ts` | CI paths, mode inference, collision withholding, bundle completeness and twin equality | Swept by the tool; add legacy-path inference and collision-skip cases. |
| `test/lib/push-down/push-down-ci-contract.test.ts` ("every brief copy names the CI data file after the refresh rule") | the literal `.github/drm-copilot/ci-required-checks.json` in the four execution-environment brief copies (harness surface) | Update: derive the token from `CI_DATA_FILE_RELATIVE_PATH` and accept its legacy form from the compatibility module. Reason: the brief is swept by the harness child and the constant by this child, so a literal in either form fails one child's gate; the guard in full enforcement later fails on any remaining legacy form in the brief. |
| `test/lib/push-down/push-down-apply.test.ts`, `push-down-apply-hash-invariant.test.ts` | next-manifest contents | Add the dropped-legacy-orphan case; existing orphan cases stay valid (the drop is limited to legacy paths with an absent file). |
| `test/lib/push-down/claude-gitignore-merge.test.ts`, `claude-gitignore-delivery.test.ts`, `claude-gitignore-merge-parity.test.ts` | sentinel text and merge fixed points; shared fixture parity | Swept with the fixture and the Python twin in one run; legacy-block cases go into `claude-gitignore-merge.test.ts` only (TypeScript), not into the shared fixture, so the Python twin needs no new logic. |
| `test/mcp-handlers/push-down-integration-handlers.test.ts` | `VALIDATE_NOT_CHECKED` passthrough | Unchanged (no validate change). |

## 5. Old-Name Tokens in the Push-Down Surface

Search: Grep, pattern `drm[-_]?copilot`, case-insensitive (covers `drm-copilot`, `drm_copilot`, `drmCopilot`, `DrmCopilot`, `DRM_COPILOT`, `DRM-COPILOT`, `mcp__drm-copilot__`, `@danmoisan/drm-copilot-mcp`, `DanMoisan.drm-copilot`), over each path. Counts are matching lines (Grep count mode), not occurrences.

Production:

- `push-down-ci-workflows.ts` (13): destination paths `CI_CALLER_RELATIVE_PATH`, `CI_DATA_FILE_RELATIVE_PATH`, `CI_COMMAND_RELATIVE_PATH`, `ciCopyRelativePath`; `CI_CALLER_TEMPLATE_SOURCE`; `CI_HARNESS_REPOSITORY` `drmoisan/drm-copilot`; markers `CI_JOBS_MARKER`, `CI_GATE_NEEDS_MARKER`, `CI_USES_MARKER`, `CI_WITH_MARKER` (`__DRM_COPILOT_CI_*__`); comments.
- `reference-rewrites.ts` (12): six `drmCopilotExtension.*` command ids and six `drm-copilot:` titles in `buildRewriteCatalog`; they must match the extension's renamed command ids.
- `claude-gitignore-merge.ts` (6): `CLAUDE_GITIGNORE_BEGIN_SENTINEL`, `CLAUDE_GITIGNORE_END_SENTINEL`, comments.
- `claude-customizations.ts` (1): `BUNDLE_ROOT_RELATIVE_DIR` `extensions/drm-copilot/resources/claude-customizations` (folder path).
- `claude-blast-radius-derive.ts`, `claude-blast-radius-derive-core.ts` (1 each): comments.
- `integration-validate-artifacts.ts` (3): V4 reference regex `^drmoisan/drm-copilot/...`, legacy copy path `./.github/workflows/drm-copilot-<stem>.yml`, failure message.
- No match in the other 35 production files.

Tests: 89 matching lines in 19 files under `test/lib/push-down/` and 26 in 6 files under `test/lib/push-down-integration/` (largest: `push-down-ci-layer.test.ts` and `push-down-harness.ci-workflows.test.ts` with 17 each, `push-down-ci-workflows.test.ts` 11, `integration-validate-artifacts.test.ts` 9). Most are folder paths (`extensions/drm-copilot/...`), CI destination paths, markers, and command ids. Moved counterparts: `<ext>/resources/ci-workflows/**` (template name, markers in the template and four fragments, `workflow_file` in `ci-required-checks.json`, `.drm-copilot-harness` checkout path, comments, and the `Set-CiRequiredChecks.ps1` ruleset name `drm-copilot CI Required Gate`), `tests/fixtures/push_down/gitignore-merge-parity.json` (15), the Python gitignore twin (5) and its tests (28). `test/mcp-tool-inputs.push-down-ci-workflows.test.ts` holds 5.

Upper case: the only `DRM_COPILOT` tokens in the tree outside `.dev/` are the four CI markers (in `push-down-ci-workflows.ts`, the template, the four fragments, `push-down-ci-layer.test.ts`, `mcp-tool-inputs.push-down-ci-workflows.test.ts`) and the Python constant `DRM_COPILOT_TOOLS` in `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` (python surface). The epic mapping table has no `DRM_COPILOT` entry; recommend the tool child add `DRM_COPILOT` to `DRM_HARNESS` (the markers never reach a destination, because `renderCiCaller` replaces them, so either choice is safe, but without the entry the guard cannot see them). One mixed-case occurrence, `mcp__DRM-COPILOT__` in `test/lib/validate/semantic-mcp-identity.test.ts`, is an extension-surface alias test.

Compatibility data and exclusions:

- Compatibility data: only `legacy-name-mapping.ts` (new). Tests build legacy fixtures from its exports, so no test file holds a literal old token after the sweep.
- External URL (D3 exclusion): `drmoisan/drm-copilot` in `CI_HARNESS_REPOSITORY`, the V4 regex, and the test literals that assert them. Reference-mode callers pin `uses: drmoisan/drm-copilot/.github/workflows/harness-<stem>.yml@v<version>`; whether GitHub Actions follows a repository rename for reusable-workflow references was not verified here and belongs to the runbook and release children. The V4 regex should accept both `drmoisan/drm-copilot` and `drmoisan/drm-harness` so destinations pass validate before and after D3; the new form is a new string and does not need an exclusion.
- Legacy destination paths are derived by reverse-mapping the new constants (`drm-harness` to `drm-copilot`), so no old path literal is needed outside the compatibility module.

Cross-surface notes for other children (not this child's edits): the `Set-CiRequiredChecks.ps1` existence check matches the ruleset by exact name (`-ceq $RulesetName`), so after the rename a destination that applied the old ruleset gets a second ruleset on `-Apply`; recommend that the script also treat the legacy name as existing (this child owns the file under the amended table, so it can carry that change; it is PowerShell, not Python). Folder-path references such as `BUNDLE_ROOT_RELATIVE_DIR` and test paths `extensions/drm-copilot/resources/...` break when the extension child runs `git mv`; recommend that the tool rewrite references to a renamed path in every surface in the same run as the move, otherwise push-down tests fail between the wave 1 and wave 2 merges.

## 6. Location of the Compatibility Mapping Data

Options:

1. TypeScript data module mirrored from the tool table, with a Jest parity test (selected).
2. The extension imports the tool's JSON table directly. Rejected: the table lives outside the extension package root and is not part of the installed extension, which is what runs the push-down in a destination.
3. A JSON file under `<ext>/resources/`. Rejected: resources are push-down payload sources and bundle mirrors; a mapping file there risks publication and needs pack-manifest handling.
4. Generate the TypeScript module from the table with a PowerShell generator. Rejected: a second generator for eight pairs adds more than the parity test it replaces.

Recommendation: `<ext>/src/lib/push-down/legacy-name-mapping.ts`, data only:

- `LEGACY_NAME_TOKENS`: ordered `{ old, new }` pairs, longest first, equal to the tool's mapping table (including `DRM_COPILOT` if the tool child adds it).
- `toLegacyName(text)`: reverse mapping used to derive legacy paths and legacy sentinels from the new constants.
- `MCP_SERVER_KEY_ALIASES`: old server keys accepted as already handled; empty for the hard cutover (section 8).
- `EXTERNAL_REFERENCE_EXEMPTIONS`: `drmoisan/drm-copilot` until D3.

The parity test (`test/lib/push-down/legacy-name-mapping.test.ts`) reads the tool's table from the repository read-only, as existing tests already read repository files, and asserts equal pairs in equal order. This requires the tool child to store the table as JSON (PowerShell reads it with `ConvertFrom-Json`); a `.psd1` table cannot be read reliably from TypeScript. The plan must read the table path from the tool child's merged output at Phase 0 and treat a non-JSON table as a blocking finding. The module and its test are listed in the tool's exclusion list as compatibility data (P2 lists the tool's own mapping table; this is its mirror).

## 7. Coverage Configuration

- `<ext>/jest.config.cjs` `coverageThreshold` has per-file entries only and no `global` key; it spreads `jest.push-down-coverage.json` (issue #1029 modules) and `jest.discovery-coverage.json`.
- Current push-down entries: in `jest.push-down-coverage.json`: `push-down-destination-manifest.ts`, `push-down-plan-comparator.ts`, `push-down-report.ts`, `push-down-write-if-changed.ts`, `push-down-layer.ts`, `push-down-pack-resolver.ts`, `push-down-pipeline.ts`, `push-down-apply.ts`, `push-down-shared-layer.ts`, `claude-layer.ts`, `push-down-ecosystem-registry.ts`, `push-down-harness.ts`, `src/push-down-command-support.ts`; in `jest.config.cjs`: `claude-blast-radius-derive-core.ts`, `claude-blast-radius-derive-manifests.ts`, `claude-gitignore-merge.ts`, `claude-exclusion-manifest.ts`, `claude-exclusion-filter.ts`, `claude-customizations.ts`, `claude-filesystem-adapter.ts`, `push-down-service-call.ts`, `copilot-customizations-engine.ts`, `claude-blast-radius-overlay.ts`, `claude-blast-radius-overlay-demote.ts`, `codex-agents-customizations.ts`, `push-down-ci-workflows.ts`, `push-down-ci-layer.ts`, the six `push-down-integration/*` modules, and `push-down-integration-needed.ts`. All are 85 lines / 75 branches.
- A new production file needs its own entry; without it, it is ungated. Add `./src/lib/push-down/legacy-name-mapping.ts` and `./src/lib/push-down-integration/integration-legacy-names.ts` to `jest.push-down-coverage.json` (lines 85, branches 75). Editing the JSON keeps `jest.config.cjs` (extension surface) untouched. The keys are `./src/...` relative and do not change with the folder move.
- The data module has no branches; the existing comment in `jest.config.cjs` records that zero-branch modules report 100% branch coverage.
- Changed existing modules (`push-down-ci-workflows.ts`, `push-down-ci-layer.ts`, `push-down-apply.ts`, `claude-gitignore-merge.ts`, `integration-items.ts`, `integration-detect.ts`, `integration-validate-artifacts.ts`) keep their entries; their per-file figures are compared with the Phase 0 baseline.
- File sizes (logical lines, from Grep count of `^`): `workflow-yaml-reader.ts` 712 (advisory tier; do not touch), `integration-detect.ts` 541, `push-down-pipeline.ts` 512, `integration-detect.test.ts` 511, `push-down-integration-needed.test.ts` 430, `push-down-harness.ci-workflows.test.ts` 400. New logic goes into the two new modules and new test files (`legacy-name-mapping.test.ts`, `integration-legacy-names.test.ts`, and a legacy-CI test file such as `push-down-ci-legacy-paths.test.ts`), with only call-site lines in the existing files.

## 8. Risks and the P4 Decision

### 8.1 P4 (MCP server-key transition), autonomous-mode decision

The identity child records P4; it is not merged, and no research for it exists yet in this worktree (Glob of `.dev/active/*drm-harness*/**` found only this feature's folder).

The `mcp__<key>__` tool prefix that hook matchers and permission rules use is derived from the server key in the client configuration (`.mcp.json`, `.codex/config.toml`), not from the name the server reports. A "transition" therefore means the payload configuration carries a second key `drm-copilot` that starts the same package.

Recommended option: hard cutover. The payload configuration carries only `drm-harness`; the push-down converts every hook matcher and permission rule it owns in the same run (`update`), and the scanner reports the rest with exact tokens. Reasons: a second key registers every tool twice in a session; it keeps `mcp__drm-copilot__*` names live, which the guard is meant to remove; and the push-down already converts the matchers that would need the alias.

Keeping tasks valid either way:

- The scanner exempts a server key listed in `MCP_SERVER_KEY_ALIASES` only inside `mcpServers` of `.mcp.json` and `[mcp_servers.<key>]` of `.codex/config.toml`, and only when its command arguments name the new package `@danmoisan/drm-harness-mcp`. An alias that still starts the old package is reported.
- Hard cutover: the list is empty. Transition alias: the list is `["drm-copilot"]`, and the tests run both settings through a parameterized case. Only the data value changes; no task changes.
- Phase 0 of the plan reads the identity child's recorded P4 decision from its merged spec and sets the list; if no decision is recorded at execution time, the plan uses the empty list and records the assumption under `evidence/other/`.
- An already-converted destination (only `drm-harness`, or `drm-harness` plus an exempted alias) yields no item.

### 8.2 Other risks

- Epic ordering (blocking): the push-down tests run the pipeline against the real bundle (`push-down-harness.real-bundle.test.ts`, `push-down-integration-needed.test.ts`, `integration-end-to-end.test.ts`, `workflow-yaml-reader-templates.test.ts`). If the bundle still carries old names, the scanner reports them as items and those tests fail. Recommend adding `drm-harness-harness-sources-regeneration` to this child's `depends_on`. The remaining harness-to-push-down coupling, the brief assertion in `push-down-ci-contract.test.ts`, is handled by the tolerant assertion in 4.3.
- Surface-table amendment (blocking for a clean sweep): without the moves in 1.4, the CI bundle twins and the gitignore parity group fail their equality tests between waves.
- Folder-move gap: references to `extensions/drm-copilot/` in push-down files break between the extension child's `git mv` and this child's sweep unless the tool rewrites path references with the move (section 5).
- Python twin divergence: the Python gitignore twin gets the swept sentinel but not the legacy-block recognition, so a Python-driven push-down into an old destination appends a second block. The MCP and command paths use the TypeScript pipeline (`push-down-service-call.ts`); whether any live workflow still runs `scripts/dev_tools/push_down_claude_customizations.py` against destinations was not verified and is for the orchestrator to confirm. Adding the logic to Python would be new Python and is not recommended.
- Duplicate CI runs: while a legacy caller remains, the destination runs two workflows named `CI` and V3 fails until the `legacy-path` item is resolved. This is reported, not silent.
- Installed-extension timing: destinations get the conversion only after an extension release that carries it is installed (execution-environment brief, `## MCP Surfaces Run the Installed Extension`).
- External repository reference: `drmoisan/drm-copilot` stays until D3; after D3 the release or residual child changes `CI_HARNESS_REPOSITORY`, and the V4 regex already accepts both.

## Automation Feasibility

Fully automatable. The tool sweep, the TypeScript changes, the skill source edit and regeneration, the coverage entries, and the guard marker are file edits and commands an executor can run. Tests use in-memory destinations; the parity test reads repository files read-only. No step needs a human. Two inputs come from upstream children and are read at Phase 0 rather than decided by a person: the tool's mapping-table path and format, and the identity child's P4 record (with the documented default when absent). The surface-table amendment and the new `depends_on` edge are epic-planner records, not human actions.

## Recommended Approach

1. Phase 0: confirm the folder is `extensions/drm-harness`, the harness regeneration is merged, the tool's mapping table is JSON and its surface table carries the 1.4 list, and read the P4 record. Record the baseline (one Jest coverage run) under `evidence/baseline/`.
2. Run the tool with `-Surface push-down` in dry-run mode, record the report under `evidence/other/`, then apply. No hand edit of swept content.
3. Add `legacy-name-mapping.ts` and its parity test.
4. Add legacy recognition: `inferCiWorkflowsMode`, `findCiWorkflowNameCollisions`, `PUSHED_WORKFLOW_PATHS` and the collision loop in `integration-detect.ts`, `buildNextManifest` legacy-orphan drop, `mergeClaudeGitignore` legacy block, the V4 repository regex, and the `Set-CiRequiredChecks.ps1` legacy ruleset name.
5. Add the two item kinds to `integration-items.ts`, the scanner module `integration-legacy-names.ts`, its call from `evaluateDestinationConflicts`, and the two kinds in `PUSH_DOWN_CONFLICT_CORE_KINDS`.
6. Add the two skill rows to `.agents/skills/push-down-integration/SKILL.md` and run `scripts/harness-generation/Invoke-HarnessGeneration.ps1`.
7. Add the coverage entries to `jest.push-down-coverage.json`.
8. Tests: an end-to-end fixture destination with an old push-down (built from the compatibility module) that converts through the push-down plus a simulated `push-down-integration` resolution, covering manifest-owned files rewritten, destination-modified and destination-owned files reported with exact tokens, legacy CI paths reported and their manifest entries dropped after removal, the `.gitignore` legacy block replaced, an already-converted destination left unchanged, and both P4 settings.
9. Re-run the tool dry run (zero changes), add the push-down guard marker, run the guard for the surface, then the final QA loop.

Rejected alternatives (brief): keeping the old destination CI paths and sentinel unchanged (leaves the old name in destination files contrary to D1 and needs exclusions); a structured rewrite of destination-modified `.mcp.json` and settings files (rewrites destination-owned content); a V6 validate rule (changes a fact of the execution-environment brief and the handler outputs); deleting legacy files in the push-down (breaks the "Nothing is deleted" invariant).

## Testing Implications

- Jest only, parallel workers through the test-execution launcher; no serial or single-process runs as gates.
- In-memory destinations through `InMemoryPushDownFileSystem` / `buildInMemoryFileSystem` and `PostRunOverlayFileSystem`; no temporary files.
- Scenario coverage for the scanner: each token form, longest-first counting, multiple tokens in one file, absent scan-set files, alias exemption on and off, external-reference exemption, legacy path present and absent, dry-run equals apply.
- Property tests are not required (no `quality-tiers.yml` was assumed; the plan confirms at Phase 0).
- Task checks run each task's selection; the phase gate runs the union; the full suite runs only at the Phase 0 baseline and the final QA loop.

## Numeric Derivation Evidence

### Claim N1: `INTEGRATION_ITEM_KINDS` has 9 members today and 11 after this feature

- Complete Family: the item kinds of `.push-down-integration-needed.json` in `integration-items.ts`.
- Exhaustive Search Scope: `<ext>/src/lib/push-down-integration/integration-items.ts`, the three per-kind declarations `INTEGRATION_ITEM_KINDS`, `RESOLUTION_OPTIONS_BY_KIND`, and `DETAIL_KEYS_BY_KIND`.
- Inclusion Rules: each string literal element of the `INTEGRATION_ITEM_KINDS` array.
- Exclusion Rules: resolution option strings and detail key strings.
- Primary Search Strategy or Query Expression: read the `INTEGRATION_ITEM_KINDS` array literal in `integration-items.ts`.
- Primary Member Set: `workflow-name-collision`, `existing-ci-workflow`, `job-name-overlap`, `missing-required-check`, `version-matrix-difference`, `destination-edited-file`, `unmanaged-conflict`, `deleted-locally`, `yaml-unsupported`.
- Primary Count: 9.
- Cross-check Search Strategy or Query Expression: enumerate the object keys of `RESOLUTION_OPTIONS_BY_KIND` and of `DETAIL_KEYS_BY_KIND` (both typed `Record<IntegrationItemKind, ...>`, so the compiler requires one key per kind), and the test assertion `expect(INTEGRATION_ITEM_KINDS).toHaveLength(9)` in `integration-items.test.ts`.
- Cross-check Member Set: the same nine keys in both maps.
- Cross-check Count: 9.
- Member-set Comparison: the normalized sets are equal. After the feature: 9 plus `legacy-name` and `legacy-path` equals 11.

### Claim N2: production module count of the two library folders (36 + 6)

- Complete Family: TypeScript production files under `<ext>/src/lib/push-down/` and `<ext>/src/lib/push-down-integration/`.
- Exhaustive Search Scope: both folders, all files, recursively.
- Inclusion Rules: every file.
- Exclusion Rules: none (both folders contain only `.ts` production files).
- Primary Search Strategy or Query Expression: Glob `extensions/drm-copilot/src/lib/push-down*/**`.
- Primary Member Set: the 36 and 6 file names listed in 1.1.
- Primary Count: 36 and 6.
- Cross-check Search Strategy or Query Expression: Grep pattern `^`, count mode, path set to each folder separately.
- Cross-check Member Set: the same 36 and 6 file names (each reported with its line count).
- Cross-check Count: 36 and 6.
- Member-set Comparison: equal.

### Claim N3: test file count of the two test folders (60 + 9)

- Complete Family: files under `<ext>/test/lib/push-down/` and `<ext>/test/lib/push-down-integration/`.
- Exhaustive Search Scope: both folders, all files, recursively.
- Inclusion Rules: every file, including `*.test-helpers.ts` and `integration-test-helpers.ts`.
- Exclusion Rules: none.
- Primary Search Strategy or Query Expression: Glob `extensions/drm-copilot/test/lib/push-down*/**`.
- Primary Member Set: the 60 files from `blast-radius-default-tolerance.test.ts` to `seeded-random.test-helpers.ts`, and the 9 files from `integration-detect.test.ts` to `workflow-yaml-reader.test.ts`.
- Primary Count: 60 and 9.
- Cross-check Search Strategy or Query Expression: Grep pattern `^`, count mode, path set to each folder separately.
- Cross-check Member Set: the same 60 and 9 file names.
- Cross-check Count: 60 and 9.
- Member-set Comparison: equal.

No other numeric acceptance criterion is proposed. Token counts in section 5 are informational line counts for the dry-run comparison, not acceptance assertions; the acceptance check for tokens is the guard (zero findings in the enforced surface).

## Pre-Mortem

- Review checklists: a reviewer finds a hand edit of swept content or an old token outside the compatibility module. Mitigation: the plan applies the sweep only through the tool, records the dry-run report before and the zero-change dry run after, and builds every legacy fixture from `legacy-name-mapping.ts`, so the guard sees old tokens in one excluded file only.
- Coverage: a new module lacks a threshold entry, or the scanner's branches are under-tested. Mitigation: a task adds both entries to `jest.push-down-coverage.json`; the scanner test file covers each token form, the alias switch on and off, and the absent-file branches; per-file figures are compared with the Phase 0 baseline.
- Mirror parity: the skill's four copies diverge, or the brief changes without its four copies. Mitigation: the skill rows are added in `.agents/skills/push-down-integration/SKILL.md` and regenerated with `Invoke-HarnessGeneration.ps1`, then `push-down-integration-skill.test.ts` (S51, S53) and `HarnessGeneration.RepoGate.Tests.ps1` run; no brief fact changes because no validate rule, CI job, or tool route is added.
- File size: `integration-detect.ts` (541) and `push-down-pipeline.ts` (512) grow past the guidance tier, or `workflow-yaml-reader.ts` (712) is touched. Mitigation: new logic goes into `integration-legacy-names.ts` and a new legacy-CI test file; existing files gain call-site lines only, and the plan states each touched file's projected size.
- Test isolation: a test writes a temporary file or depends on gitignored state, or the parity test fails on a machine without the tool table. Mitigation: in-memory adapters only; the parity test reads a tracked file; no test reads `artifacts/`.
- CI-only behavior: case-sensitive paths and LF normalization differ on Linux, and child CI runs only on the integration PR (`child_ci: integration_only`). Mitigation: forward-slash relative paths, no drive letters in fixtures, LF fixtures; CI-dependent acceptance is marked pending integration CI, and local final QC evidence is committed for the merge gate.
- Evidence: evidence is overwritten, back-dated, or records absolute paths. Mitigation: every artifact goes under `<FEATURE>/evidence/<kind>/` with a write-time UTC stamp, append-only, with `SCRATCH` as the only scratch token and no host path.

## Citations

- `.dev/epics/drm-harness-rename/epic.md` (Owner Decisions D1 to D4 and D1a; Planner Decisions P1 to P5; Shared Design; Surface Table; Decomposition and Waves).
- `.dev/active/1253-drm-harness-push-down-compatibility/issue.md`, `spec.md`.
- `.dev/potential/2026-11-29-drm-harness-extension-and-mcp-identity.md`, `.dev/potential/2026-11-29-drm-harness-rename-tool-and-guard.md`.
- `.claude/skills/execution-environment/SKILL.md` (`## MCP Surfaces Run the Installed Extension`, `## Contract Tests That Pin Mirrored Files`, `## Preflight Defect Classes the Validator Cannot See`, `## Coverage and File-Size Gates`).
- `<ext>/src/lib/push-down/push-down-harness.ts` (`pushDownHarness`, `resolvePayloadVersion`, `ciSelectionUnion`).
- `<ext>/src/lib/push-down/push-down-service-call.ts` (sole caller of `pushDownHarness`).
- `<ext>/src/lib/push-down/push-down-pipeline.ts` (`runPushDownPipeline`, `planLayer`, `planPayloadFile`, `planOrphans`, `joinPosix`).
- `<ext>/src/lib/push-down/push-down-apply.ts` (`applyPushDownPlan`, `buildNextManifest`, `UNKNOWN_PAYLOAD_VERSION`).
- `<ext>/src/lib/push-down/push-down-plan-comparator.ts` (`classifyPayloadFile`, `PUSH_DOWN_ACTION_REASONS`).
- `<ext>/src/lib/push-down/push-down-destination-manifest.ts` (`DESTINATION_MANIFEST_RELATIVE_PATH`, `hashPayloadText`, `normalizeLineEndings`, `readDestinationManifest`, `renderDestinationManifest`, `describeInvalidRelativePath`).
- `<ext>/src/lib/push-down/push-down-layer.ts` (`PushDownLayer`, `MergedDelivery`, `LAYER_ROOT_FILES`).
- `<ext>/src/lib/push-down/claude-layer.ts` (`composeClaudeLayer`).
- `<ext>/src/lib/push-down/claude-customizations.ts` (`ROOT_FOLDERS`, `EXCLUDED_RELATIVE_PATHS`, `DESTINATION_WRITE_DECORATORS`, `MERGED_RELATIVE_PATHS`, `BUNDLE_ROOT_RELATIVE_DIR`, `pushDownCustomizations`).
- `<ext>/src/lib/push-down/claude-routing-merge.ts` (`mergeRoutingDocuments`, `RoutingMergeFileSystem`).
- `<ext>/src/lib/push-down/claude-gitignore-merge.ts` (`CLAUDE_GITIGNORE_BEGIN_SENTINEL`, `CLAUDE_GITIGNORE_END_SENTINEL`, `mergeClaudeGitignore`).
- `<ext>/src/lib/push-down/push-down-ci-workflows.ts` (`CI_CALLER_RELATIVE_PATH`, `CI_DATA_FILE_RELATIVE_PATH`, `CI_COMMAND_RELATIVE_PATH`, `CI_CALLER_TEMPLATE_SOURCE`, `CI_HARNESS_REPOSITORY`, the four markers, `ciCopyRelativePath`, `inferCiWorkflowsMode`, `renderCiCaller`).
- `<ext>/src/lib/push-down/push-down-ci-layer.ts` (`findCiWorkflowNameCollisions`, `buildCiWorkflowsContribution`, `withCiWorkflows`).
- `<ext>/src/lib/push-down/push-down-integration-needed.ts` (`recordIntegrationNeeded`, `PostRunOverlayFileSystem`, `plannedWriteSet`, `collectReportItems`, `PUSH_DOWN_CONFLICT_CORE_KINDS`).
- `<ext>/src/lib/push-down/reference-rewrites.ts` (`buildRewriteCatalog`).
- `<ext>/src/lib/push-down/codex-agents-customizations.ts` (`ROOT_FOLDERS`).
- `<ext>/src/lib/push-down/filesystem-adapter.ts` (`PushDownFileSystem`, `RealPushDownFileSystem`, `toPosixPath`).
- `<ext>/src/lib/push-down-integration/integration-items.ts`, `integration-detect.ts` (`evaluateDestinationConflicts`, `PUSHED_WORKFLOW_PATHS`, `dataFileItems`, `readCiDataFile`, `detectPushDownIntegration`), `integration-validate.ts` (`VALIDATE_RULE_IDS`, `VALIDATE_NOT_CHECKED`, `evaluateRequiredCheck`), `integration-validate-artifacts.ts` (`evaluateCoverageArtifactRule`, `evaluateManifestHashRule`).
- `<ext>/resources/claude-dir-customizations/.mcp.json`; `<ext>/resources/claude-customizations/.claude/settings.json`; `<ext>/resources/claude-customizations/.claude/hooks/pretooluse-dispatch.json`; `<ext>/resources/codex-and-agents-customizations/.codex/config.toml`; `<ext>/resources/ci-workflows/**`.
- `.claude/skills/push-down-integration/SKILL.md`, `.agents/skills/push-down-integration/SKILL.md`, `.agents/skills/push-down-integration/references/standard.md`, `config/harness-parity-matrix.json` (entries `claude:skill:push-down-integration`, `codex:skill:push-down-integration`).
- `<ext>/jest.config.cjs`, `<ext>/jest.push-down-coverage.json`.
- Tests: `<ext>/test/lib/push-down-integration/integration-items.test.ts`, `<ext>/test/packaging/push-down-integration-skill.test.ts`, `<ext>/test/lib/push-down/push-down-ci-contract.test.ts` and `push-down-ci-contract.test-helpers.ts`, `push-down-integration-needed.test.ts`, `claude-config-carriage.test.ts`, `config-carriage.test-helpers.ts`, `claude-gitignore-merge-parity.test.ts`, `push-down.test-helpers.ts`, `push-down-pipeline.test-helpers.ts`, `real-bundle-filesystem.test-helpers.ts`.
- `scripts/dev_tools/push_down_claude_gitignore_merge.py`, `tests/fixtures/push_down/gitignore-merge-parity.json`, `scripts/ci/Set-CiRequiredChecks.ps1`, `.github/workflows/harness-<stem>.yml`, `config/blast-radius.json`.
