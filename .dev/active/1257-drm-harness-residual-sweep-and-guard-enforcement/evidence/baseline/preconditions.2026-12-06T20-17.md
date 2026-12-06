# Preconditions - Issue #1257 [P0-T1]

Timestamp: 2026-12-06T20-17
Command: git branch --show-current; git status --porcelain; git merge-base origin/epic/drm-harness-rename-integration HEAD; git rev-parse HEAD; directory listings of scripts/product-rename/, scripts/product-rename/enforced/, tests/scripts/product-rename/, .dev/active/, docs/; reads of rename-surfaces.json, Invoke-ProductRename.ps1, Invoke-ProductRenameGuard.ps1, ProductRename.Report.psm1, scripts/dev_tools/build_discovery_runtime.py
EXIT_CODE: 0
Output Summary: All preconditions hold. Branch deviation recorded (child branch created from the integration tip, not the integration branch itself; see executor-decisions). Tree clean; HEAD equals the integration tip and the merge base; all seven sibling folders present; tool, guard, data, and five surface markers present.

## Checks

| Check | Result |
| --- | --- |
| Branch | `feature/drm-harness-residual-sweep-and-guard-enforcement-1257`, created from the tip of `epic/drm-harness-rename-integration`; HEAD equals `git merge-base origin/epic/drm-harness-rename-integration HEAD` (deviation from "the branch is the integration branch", recorded in executor-decisions) |
| `git status --porcelain` | empty |
| Sibling folders under `.dev/active/` | `1250-drm-harness-rename-tool-and-guard`, `1251-drm-harness-python-discovery-runtime`, `1252-drm-harness-harness-sources-regeneration`, `1253-drm-harness-push-down-compatibility`, `1254-drm-harness-release-and-deprecation`, `1255-drm-harness-rename-runbook`, `1256-drm-harness-extension-and-mcp-identity`: all present |
| `scripts/product-rename/Invoke-ProductRename.ps1` | present |
| `scripts/product-rename/Invoke-ProductRenameGuard.ps1` | present |
| `scripts/product-rename/rename-mapping.json` | present (schema_version 1, mapping_version 1) |
| `scripts/product-rename/rename-surfaces.json` | present (schema_version 1) |
| Markers in `scripts/product-rename/enforced/` | `extension.json`, `harness.json`, `python.json`, `push-down.json`, `release.json` present (release carries `exclude: ["extensions/*/CHANGELOG.md"]`); no `residual.json`, no `full.json` |
| Extension folder | `extensions/drm-harness/` (renamed by #1256) |

## Recorded Tool Contract (as delivered)

- Tool parameters: `-Surface`, `-DryRun`, `-Apply`, `-ReferenceScope`, `-ReportPath`, `-Repository` (`-Repository` is an addition to the plan's list; not used by this child). `-Apply` honors `-WhatIf`/`-Confirm`. `-DryRun` is the default mode; `-Apply` and `-ReferenceScope` require `-Surface`.
- Invocable surfaces: `extension`, `harness`, `python`, `push-down`, `release`, `residual` (`residual` is the fallback surface). Non-invocable: `tool`, `runbook`.
- Guard: `Invoke-ProductRenameGuard.ps1` has an empty `param()` block: no mode switch. Marker files under `scripts/product-rename/enforced/` select enforcement; `full.json` enforces every tracked path. The guard drops permanent exclusions, every `.dev/**` path, and marker exclude globs.
- Report section titles (from `Format-ProductRenameReport` in `ProductRename.Report.psm1`): `## Summary` (rows `Files changed`, `Occurrences`, `Path renames`, `.dev/active folders included`, `.dev/active folders excluded`, `Skipped files`), `## Files`, `## Path Renames`, `## .dev/active Folders`, `## Skipped Files`, `## Cross-Surface References`, `## Hash-Coupled Advisories`, `## .dev Areas Outside D1a`.
- Apply precondition: `-Apply` refuses a dirty tree with `PRODUCT_RENAME_TREE_DIRTY`.
- Runbook path (`runbook_path` in `rename-surfaces.json`): `docs/drm-harness-rename-runbook.md` (present).
- Discovery build script: `scripts/dev_tools/build_discovery_runtime.py`; stage mode `--stage-only`, check mode `--check` (run in module form through Poetry).
- Guard and marker suites: `tests/scripts/product-rename/` (`Invoke-ProductRename.Apply.Tests.ps1`, `Invoke-ProductRename.Tests.ps1`, `Invoke-ProductRenameGuard.Tests.ps1`, `ProductRename.Mapping.Tests.ps1`, `ProductRename.RepoGate.Tests.ps1`, `ProductRename.Report.Tests.ps1`, `ProductRename.Surface.Tests.ps1`; helper `ProductRename.SpecTables.ps1`) and `tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1`.
