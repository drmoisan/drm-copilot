# Scope and Size Check (P2-T4)

Timestamp: 2026-12-06T09-30
Command: sh SCRATCH/issue-1251-scope.sh (BASE = `git merge-base origin/epic/drm-harness-rename-integration HEAD`; `git diff --name-status -M "$BASE"`, `git diff --numstat -M "$BASE"`, `git status --porcelain`)
EXIT_CODE: 0
Output Summary: acceptance met. 584 name-status rows (368 M, 184 R, 31 A, 1 D) and 584 numstat rows at HEAD 711616d74; `git status --porcelain` lists 0 rows (everything committed). 768 distinct old and new paths; 0 lie outside the allowed set (`packages/discovery-runtime/`, `tests/discovery_runtime/`, `scripts/dev_tools/`, `tests/scripts/dev_tools/`, `tests/schemas/discovery/` per ED-5 and ED-7, the feature folder, `pyproject.toml`, `poetry.lock`, and the P1-T9 marker `scripts/product-rename/enforced/python.json`). 500 changed `.py` rows; 0 have unequal added and deleted counts, so no `.py` file changes size and no file-size tier is crossed.

## Added files outside the feature folder

| Path | Disposition |
| --- | --- |
| scripts/product-rename/enforced/python.json | the P1-T9 surface marker (the one hand-authored file) |
| packages/discovery-runtime/src/drm_harness_discovery/_build_manifest.json | paired with the single `D` row `packages/discovery-runtime/src/drm_copilot_discovery/_build_manifest.json`: the regenerated build manifest at the renamed package path (ED-13) |

- ED-13 (rename detection of the build manifest): `_build_manifest.json` is a one-line JSON file (numstat `0 1` on the old path, `1 0` on the new path) whose single line changed when P1-T8 regenerated it (new package name and `policy_sha256`), so `git diff -M` cannot pair the two paths and reports them as `D` plus `A`. It is the renamed and regenerated manifest that P1-T8 requires, not a new file; evidence/other/build-manifest.2026-12-06T09-07.md records it as the only regenerated file. The marker is therefore the only file added outside the feature folder in substance; no other `A` row lies outside the feature folder (the remaining 29 `A` rows are feature-folder evidence and records).

## Size

- Changed `.py` rows: 500; rows with added count not equal to deleted count: 0.
- The `D` and `A` rows above are JSON, not Python; the regenerated manifest stays one line.

## Spec and user-story criteria verified here

- spec S8: dry-run and apply reports stored (evidence/other/rename-dry-run.2026-12-06T08-46.md, rename-apply.2026-12-06T08-54.md); P1-T5 (d) showed every changed path in the apply report; this check shows no path outside the python surface.
- spec S12 and user story U9: the spec section `## Callers Outside the Surface` lists the callers outside the surface; this check shows no changed path outside the surface, so none of them is changed.
