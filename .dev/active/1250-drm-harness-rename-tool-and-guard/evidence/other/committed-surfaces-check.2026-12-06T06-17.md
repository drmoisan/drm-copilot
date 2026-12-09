# Committed Surfaces Check (TG-D18)

Timestamp: 2026-12-06T06-17
Command: sh SCRATCH/issue-1250-committed-check.sh surfaces (pwsh 7 helper under SCRATCH: loads scripts/product-rename/rename-surfaces.json through the module loader and compares it exactly with the spec tables transcribed in tests/scripts/product-rename/ProductRename.SpecTables.ps1)
EXIT_CODE: 0
Output Summary: 80 rows, 80 PASS, 0 FAIL.

| Item | Result | Detail |
| --- | --- | --- |
| surface tool present | PASS |  |
| surface tool owner_child | PASS | drm-harness-rename-tool-and-guard |
| surface tool invocable | PASS | False |
| surface tool fallback | PASS | False |
| surface tool include | PASS | 4 globs |
| surface tool exclude | PASS | 0 globs |
| surface tool directory_renames | PASS |  |
| surface tool reference_follow_through | PASS | False |
| surface tool reference_rewrites | PASS | 0 pairs |
| surface runbook present | PASS |  |
| surface runbook owner_child | PASS | drm-harness-rename-runbook |
| surface runbook invocable | PASS | False |
| surface runbook fallback | PASS | False |
| surface runbook include | PASS | 1 globs |
| surface runbook exclude | PASS | 0 globs |
| surface runbook directory_renames | PASS |  |
| surface runbook reference_follow_through | PASS | False |
| surface runbook reference_rewrites | PASS | 0 pairs |
| surface extension present | PASS |  |
| surface extension owner_child | PASS | drm-harness-extension-and-mcp-identity |
| surface extension invocable | PASS | True |
| surface extension fallback | PASS | False |
| surface extension include | PASS | 14 globs |
| surface extension exclude | PASS | 10 globs |
| surface extension directory_renames | PASS | extensions/drm-copilot |
| surface extension reference_follow_through | PASS | True |
| surface extension reference_rewrites | PASS | 8 pairs |
| surface harness present | PASS |  |
| surface harness owner_child | PASS | drm-harness-harness-sources-regeneration |
| surface harness invocable | PASS | True |
| surface harness fallback | PASS | False |
| surface harness include | PASS | 36 globs |
| surface harness exclude | PASS | 1 globs |
| surface harness directory_renames | PASS |  |
| surface harness reference_follow_through | PASS | False |
| surface harness reference_rewrites | PASS | 0 pairs |
| surface python present | PASS |  |
| surface python owner_child | PASS | drm-harness-python-discovery-runtime |
| surface python invocable | PASS | True |
| surface python fallback | PASS | False |
| surface python include | PASS | 7 globs |
| surface python exclude | PASS | 9 globs |
| surface python directory_renames | PASS | packages/discovery-runtime/src/drm_copilot_discovery |
| surface python reference_follow_through | PASS | False |
| surface python reference_rewrites | PASS | 1 pairs |
| surface push-down present | PASS |  |
| surface push-down owner_child | PASS | drm-harness-push-down-compatibility |
| surface push-down invocable | PASS | True |
| surface push-down fallback | PASS | False |
| surface push-down include | PASS | 16 globs |
| surface push-down exclude | PASS | 0 globs |
| surface push-down directory_renames | PASS |  |
| surface push-down reference_follow_through | PASS | False |
| surface push-down reference_rewrites | PASS | 0 pairs |
| surface release present | PASS |  |
| surface release owner_child | PASS | drm-harness-release-and-deprecation |
| surface release invocable | PASS | True |
| surface release fallback | PASS | False |
| surface release include | PASS | 22 globs |
| surface release exclude | PASS | 0 globs |
| surface release directory_renames | PASS |  |
| surface release reference_follow_through | PASS | False |
| surface release reference_rewrites | PASS | 0 pairs |
| surface residual present | PASS |  |
| surface residual owner_child | PASS | drm-harness-residual-sweep-and-guard-enforcement |
| surface residual invocable | PASS | True |
| surface residual fallback | PASS | True |
| surface residual include | PASS | 0 globs |
| surface residual exclude | PASS | 0 globs |
| surface residual directory_renames | PASS |  |
| surface residual reference_follow_through | PASS | False |
| surface residual reference_rewrites | PASS | 0 pairs |
| surface order | PASS |  |
| lock_files | PASS | 4 values |
| permanent_exclusions | PASS | 10 values |
| epic_child_slugs | PASS | 8 values |
| dev_areas_outside_d1a | PASS | 5 values |
| runbook_path | PASS | docs/drm-harness-rename-runbook.md |
| folder_issue_overrides | PASS | 0 entries |
| hash_coupled_advisories | PASS | 3 entries |
