# `drm-harness-push-down-compatibility` — User Story

- Issue: #1253
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-28T21-24

## Story Statement

- As a maintainer of a destination repository that received a push-down under the old name, I want the next push-down to convert every file the push-down owns to the `drm-harness` names, so that hook matchers, permission rules, and the MCP server key match the renamed tools without manual edits.
- As a maintainer of a destination repository with destination-owned or destination-modified files, I want each remaining old-name token reported in `.push-down-integration-needed.json` with the exact old and new tokens, so that `push-down-integration` can convert my content and nothing I own is rewritten without a report.
- As the harness owner, I want the push-down surface swept by the rename tool and held by the guard, so that the old name cannot reappear in the push-down code outside the compatibility data.

Path notation: `<ext>` is the extension folder, `extensions/drm-copilot` at planning time and `extensions/drm-harness` at execution time. The rules behind each criterion are stated in `spec.md` (sections B1 to B13 and `## Decisions`).

## Problem / Why

Destination repositories that received a push-down under the old name carry `.mcp.json` server keys, hook matchers, and permission rules that name `drm-copilot` and `mcp__drm-copilot__*`. After the rename, a fresh push-down writes new names, but destination-owned files (for example `.claude/settings.json` permission rules or a destination-modified hook) keep old names, and hooks then fail to match.

Without legacy recognition, an old destination also loses its CI refresh (the CI mode infers `off` from the old data-file path), has the new CI caller withheld because the old caller declares the same workflow name, gets a second `.gitignore` managed block, keeps manifest records of removed legacy files that fail V5, and gets a second CI required-checks ruleset on `-Apply`.

## Personas & Scenarios

- Persona: destination maintainer
  - Maintains a repository that consumes the harness through push-down.
  - Cares that hooks keep matching MCP tools and that CI keeps running after the rename.
  - Has customized some pushed files (for example added an MCP server to `.mcp.json` or permissions to `.claude/settings.local.json`).
  - Expects the push-down not to overwrite or delete their content.
  - Runs push-down and then `push-down-integration` from the installed extension.
- Persona: harness owner
  - Owns the push-down code in `<ext>/src/lib/push-down/` and `<ext>/src/lib/push-down-integration/`.
  - Cares that the rename is mechanical, reproducible, and guarded.
  - Works under the epic constraints: no new Python, parallel-only tests, in-memory fixtures, append-only evidence, generated files changed only through the generator.
- Scenario: refresh of an unmodified old destination
  - The destination maintainer installs the renamed extension and runs push-down.
  - Pushed files whose destination copy equals the manifest copy are updated with the new names through the existing `update` action.
  - The `.gitignore` legacy managed block is replaced in place; the CI mode is inferred from the legacy manifest entries; the new CI caller is written.
  - The old CI caller and copies are present and recorded in the manifest, so each is reported as a `legacy-path` item.
  - The maintainer runs `push-down-integration`, removes the legacy files, and the next push-down drops their manifest records. Validation then passes.
- Scenario: destination with modified and owned files
  - The destination has a modified `.mcp.json` and a `.claude/settings.local.json` with `mcp__drm-copilot__` permissions.
  - Push-down does not write either file. The modified file keeps its `destination-edited-file` item, and both files get `legacy-name` items with `old_token`, `new_token`, and `occurrences`.
  - `push-down-integration` converts the tokens with the maintainer's choice of `convert-to-new-name` or `keep-legacy-name`.
- Scenario: already-converted destination
  - The destination already uses only the new names.
  - Push-down reports no `legacy-name` or `legacy-path` item and makes no file change because of this feature; an absent `.push-down-integration-needed.json` stays absent.

## Acceptance Criteria

- [ ] A fixture destination with an old push-down converts to the new names through push-down plus `push-down-integration`; tests cover manifest-owned files rewritten through the existing `update` action, destination-modified files reported, destination-owned files reported and not written, and an already-converted destination left unchanged with no item and no file change.
- [ ] `.push-down-integration-needed.json` names each destination file still using old names with the exact old and new tokens: one `legacy-name` item per (path, old token) with id `legacy-name:<path>#<old_token>`, detail keys `new_token`, `occurrences`, `old_token`, and options `convert-to-new-name`, `keep-legacy-name`.
- [ ] Old-name tokens are matched case-sensitively and longest-first, so `mcp__drm-copilot__<tool>` is counted once under `mcp__drm-copilot__`, and the external repository reference `drmoisan/drm-copilot` is not reported until D3.
- [ ] The scanner reads the fixed configuration files when present, every manifest-listed file, and every file under `HOOK_PATH_PREFIXES`, and never reads `.push-down-manifest.json`, `.push-down-integration-needed.json`, or `.push-down-exclusions`.
- [ ] A present, manifest-recorded legacy CI path is reported as one `legacy-path` item with detail key `new_path` and options `remove-legacy-file`, `keep-legacy-file`, and is not also reported as `legacy-name`.
- [ ] The server-key transition follows `MCP_SERVER_KEY_ALIASES`: with the empty list an old server key is reported; with `["drm-copilot"]` the alias key is accepted only when its server starts `@danmoisan/drm-harness-mcp`.
- [ ] An old destination keeps its CI refresh: the CI mode is inferred from legacy manifest entries, the legacy caller does not withhold the new caller, and the legacy caller and copies raise `legacy-path` items rather than collision, job-overlap, or version items.
- [x] After a legacy CI file is removed, the next push-down drops its orphaned manifest entry, and the push-down deletes no file; orphaned entries whose file is present, or whose path is not a legacy path, are kept.
- [ ] The `.gitignore` legacy managed block is replaced in place with no second block, idempotently, and no logic is added to the Python gitignore twin.
- [x] `Set-CiRequiredChecks.ps1` recognizes an existing ruleset with the legacy name, so `-Apply` creates no second ruleset.
- [ ] A dry run and an apply run produce the same item list, and detect reports the same items with `source: detect`.
- [ ] No new validate rule is added, `schema_version` stays `1.0.0`, and the V4 check accepts both `drmoisan/drm-copilot` and `drmoisan/drm-harness` reference forms.
- [x] The `push-down-integration` skill lists `legacy-name` and `legacy-path` with their resolution options, through its source and `Invoke-HarnessGeneration.ps1` only.
- [ ] The compatibility data lives only in `<ext>/src/lib/push-down/legacy-name-mapping.ts`, matches the rename tool's mapping table pair for pair and in order under a Jest parity test, and is a declared exclusion from the sweep and the guard.
- [ ] The push-down surface is swept only by the rename tool run with `-Surface push-down` (dry run, then apply, then a zero-change dry run), and no swept content is edited by hand.
- [ ] No old-name token remains in the push-down surface outside the exclusion list and compatibility mapping data; the surface's guard marker exists and the guard passes for it (pending integration CI).
- [ ] Line >= 85% and branch >= 75% coverage on new TypeScript, with entries for both new modules in `<ext>/jest.push-down-coverage.json`.
- [ ] The final QA loop passes locally and the full CI run on the epic integration PR is green (pending integration CI).

## Non-Goals

- No Python logic added to the Python gitignore twin `scripts/dev_tools/push_down_claude_gitignore_merge.py`.
- No structured merge of destination `.mcp.json`, `.claude/settings.json`, `.codex/config.toml`, or other settings files.
- No deletion of legacy files by the push-down; removal is a `push-down-integration` resolution.
- No GitHub repository rename (D3, owner action after the code rename merges).
- No new validate rule and no `schema_version` change.
