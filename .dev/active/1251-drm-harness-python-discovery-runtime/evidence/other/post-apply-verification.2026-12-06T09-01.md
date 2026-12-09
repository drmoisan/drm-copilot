# Post-Apply Verification (P1-T5)

Timestamp: 2026-12-06T09-01
Command: sh SCRATCH/issue-1251-p1t5.sh (merge base of origin/epic/drm-harness-rename-integration and HEAD derived inside the script)
EXIT_CODE: 0
Output Summary: (a) to (d) hold; (b) restated per executor decision ED-2.

| Check | Result | Observation |
| --- | --- | --- |
| (a) old directory absent | PASS | `packages/discovery-runtime/src/drm_copilot_discovery` is absent on the file system (shell `-e` test, no import); `git ls-files` lists 0 paths under it. |
| (b) no old package text in the swept surface | PASS (restated) | `git grep -n -e drm_copilot_discovery -e drm-copilot-discovery` over the surface pathspecs (`packages/discovery-runtime`, `tests/discovery_runtime`, `tests/schemas/discovery`, `scripts/dev_tools`, `tests/scripts/dev_tools`, `pyproject.toml`) returns 3 lines, all in `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` (extension-owned, excluded from the python surface); 0 matches elsewhere. That file has 0 diff lines against the merge base and is absent from the apply report. It keeps the D-C literals (`drm_copilot_discovery-2.0.0-py3-none-any.whl` x2, `drm-copilot.vsix` x1, `danmoisan-drm-copilot-mcp-1.1.22.tgz` x1) and the package path asserted by `test_gateway_operations_and_modes_match_the_service_contract`; the second wheel occurrence (in `test_separated_example_is_the_only_consumer_specific_page`) and the package path follow with the extension child. |
| (c) D-A identifiers unchanged | PASS | `git grep -F` for `urn:drm-harness:discovery`, `drm-harness/discovery`, `drm-harness.generation`, `drm-harness.migration-v1` over the surface exits 1 (no match); `urn:drm-copilot:discovery:` is present in 42 files under `packages/discovery-runtime`. |
| (d) every changed path is in the apply report | PASS | `git diff --name-status -M <merge base>` gives 562 rows and `git status --porcelain` 0 rows; of the 734 distinct old and new paths outside the feature folder, every one maps to a `## Files` row of the apply report or lies under the renamed directory (the `## Path Renames` row); 0 uncovered. |
