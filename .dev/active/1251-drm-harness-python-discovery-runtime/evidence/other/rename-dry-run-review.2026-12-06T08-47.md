# Rename Dry-Run Review (P1-T3)

Timestamp: 2026-12-06T08-47
Command: sh SCRATCH/issue-1251-review.sh issue-1251-dry-run-report.md; sh SCRATCH/issue-1251-da-check.sh
EXIT_CODE: 0
Output Summary: all four checks PASS (check (d) restated per executor decision ED-2). No row failed, so the fail-closed rows hold and the run proceeds to apply.
Report reviewed: evidence/other/rename-dry-run.2026-12-06T08-46.md

| Check | Result | Observation |
| --- | --- | --- |
| (a) directory rename listed | PASS | `## Path Renames` holds exactly one row: `packages/discovery-runtime/src/drm_copilot_discovery` -> `packages/discovery-runtime/src/drm_harness_discovery`, unit `directory`, status `planned`. |
| (b) every listed path lies in the python surface | PASS | 493 rows in `## Files`, every `Surface` cell is `python`; zero rows outside `packages/discovery-runtime/`, `tests/discovery_runtime/`, `scripts/dev_tools/`, `tests/scripts/dev_tools/`, `tests/schemas/discovery/` (python surface include, ED-5), or `pyproject.toml`. None of the python-surface `exclude` files is listed. `## Cross-Surface References` is `None.` |
| (c) `poetry.lock` not rewritten | PASS | `poetry.lock` is not in `## Files` (exclusion X6, `lock_files`); Poetry regenerates it in P1-T6. |
| (d) D-A identifiers excluded; D-C literals preserved | PASS | The report has no exclusion table, so the delivered pin mechanism was exercised directly: the tool's own `Invoke-ProductRenameRewrite` with the committed mapping and protected spans was run over all 57 python-surface files holding a D-A identifier; per-identifier counts before and after are equal in every file (0 mismatches; occurrences `urn:drm-copilot:discovery:` 729, `drm-copilot/discovery` 6, `drm-copilot.generation` 1, `drm-copilot.migration-v1` 2). No `_resources/**` file is listed. D-C (restated per ED-2): `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` is owned by the extension surface, is listed in the python surface `exclude`, and is not in the report, so its three historical literals stay unchanged by this child. |

Source distribution of the 2998 occurrences (from the `Detail` column): `drm_copilot` in 365 files, `drm-copilot` in 132 files, `drmCopilotExtension` in 8, `mcp__drm-copilot__` in 4, `drmcopilotextension` in 3, `@danmoisan/drm-copilot-mcp` in 1. The hash-coupled advisory for `packages/discovery-runtime/src/*/_build_manifest.json` is handled by P1-T8.
