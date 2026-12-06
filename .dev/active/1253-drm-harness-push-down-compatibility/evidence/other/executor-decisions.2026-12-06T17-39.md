# Executor Decisions - #1253

Timestamp: 2026-12-06T17-39
Plan: .dev/active/1253-drm-harness-push-down-compatibility/plan.2026-11-28T21-24.md

Append-only record of plan-to-delivery deviations. Each entry follows the delivered tool, data, and tree.

- D1 [P0-T1, P2-T1, P3-T2]: `TABLE` (`scripts/product-rename/rename-mapping.json`) holds 17 `{ from, to }` pairs, not the 8 or 9 pairs the spec lists; it includes case and spacing variants such as `DRM-COPILOT`, `DRM Copilot`, `danmoisan.drm-copilot`, and `drmcopilot`. `LEGACY_NAME_TOKENS` mirrors all 17 pairs as `{ old, new }` in table order. Because `DRM-COPILOT` is now a table entry, the "case variant not matched" tests use `Drm-Copilot`, a variant that is not in the table (spec B3 example superseded by the delivered table).
- D2 [P0-T1, P1-T1, P1-T2]: the delivered push-down surface includes `extensions/*/src/**/*push-down*`, `extensions/*/src/*push-down*`, `extensions/*/test/**/*push-down*`, and `extensions/*/test/*push-down*` (epic row X-6). The two extension tests named in P0-T1 and the glue files such as `extensions/drm-harness/src/push-down-command-support.ts` are therefore swept by P1-T1 rather than read as outside the surface. Their legacy form at P0-T1 is expected, not BLOCKING.
- D3 [P0-T1, P2-T6]: the PD5a exclusion is a protected span qualified by `paths` and `line_contains: Legacy` (epic row X-5a). The legacy ruleset-name literal added in P2-T6 is placed on a line containing `Legacy`.
- D4 [P1-T1]: the tool's apply mode refuses a dirty tree (`PRODUCT_RENAME_TREE_DIRTY`), so every evidence file is committed before apply runs.
- D5 [P0-T1]: `ALIASES` is `[]` from the #1256 spec P4 decision and epic row X-7; no assumption was needed.
- D6 [P0-T1]: the push-down guard marker is `scripts/product-rename/enforced/push-down.json` with `{ "schema_version": 1, "surface": "push-down" }`, matching the delivered marker shape.
- D7 [P0-T2] (appended 2026-12-06T17-43): the worktree had no `node_modules` under `extensions/drm-harness`, so no TypeScript step could run. `npm ci` was run once in `extensions/drm-harness` from the committed lockfile; it changes no tracked file and adds no dependency. This is a dependency restore, not a package installation or publication in the sense of the delegation's environment note.
- D8 [P0-T2, phase gates, P4-T2] (appended 2026-12-06T17-43): the repository has no dependency-cruiser configuration or package (no `.dependency-cruiser.*` file and no `depcruise` script in the root or `extensions/drm-harness`). The dependency-cruiser step is recorded as N/A with 0 findings; the architecture-boundary stage has no tool to run.
- D9 [P1-T1] (appended 2026-12-06T18-10): the sweep changes `.github/workflows/harness-dotnet.yml`, `harness-powershell.yml`, `harness-python.yml`, and `harness-typescript.yml`. Under `child_ci: integration_only` and the coordinator deferral recorded for #1254, modified-workflow-needs-green-run is pending integration CI; no CI is dispatched.
- D10 [P1-T1] (appended 2026-12-06T18-10): prettier reports `extensions/drm-harness/resources/ci-workflows/ci-required-checks.json`. The finding is pre-existing (the HEAD version fails the same check), the file is outside the extension `format` globs, and it is swept content that is not edited by hand. It is recorded and not fixed.
