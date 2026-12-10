# Task Check: P1-T2

Timestamp: 2026-12-10T16-39
Command: sh artifacts/issue-1286/ts-files.sh <three TypeScript files>; pwsh -NoProfile -File artifacts/issue-1286/issue-1286-ps-static.ps1 -PathList tests/scripts/product-rename/ProductRename.SpecTables.ps1; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension "--testPathPatterns=(legacy-name-mapping|integration-legacy-names|push-down-legacy-conversion|readme-deprecation-note)\.test\.ts"
EXIT_CODE: 0
Output Summary:
- Changed files: `scripts/product-rename/rename-mapping.json` (entry `to` `@dmoisan/drm-harness-mcp`; top-level `scope_moves` `[{"from": "@danmoisan/", "to": "@dmoisan/"}]`; `mapping_version` stays 1 per PD-1), `tests/scripts/product-rename/ProductRename.SpecTables.ps1` (`Get-ProductRenameSpecEntry` pair and `scope_moves` in `Get-ProductRenameSpecMappingObject`), `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts` (first `LEGACY_NAME_TOKENS` pair `new`), `extensions/drm-harness/src/lib/push-down-integration/integration-legacy-names.ts` (`RENAMED_MCP_PACKAGE`), `extensions/drm-harness/test/lib/push-down/push-down-legacy-conversion.test.ts` (`PACKAGE`).
- Selection rule: the plan's selection for the mapping sources (`tests/scripts/product-rename/`) and the Jest files that read the mapping or the constants.
- TypeScript static: Prettier check EXIT_CODE 0 (0 files); ESLint EXIT_CODE 0 (0 findings); tsc production and test projects EXIT_CODE 0 (0 errors).
- PowerShell static on `ProductRename.SpecTables.ps1`: 0 format drift, 0 PSScriptAnalyzer findings. `rename-mapping.json` parses as JSON.
- Pester selection: EXIT_CODE 0; tests=474, failures=0 (includes `contains the spec entry <From> -> <To>` and `passes the guard on the current tree (rule R10)`).
- Jest selection: EXIT_CODE 0; `Test Suites: 4 passed, 4 total`, `Tests: 61 passed, 61 total` (legacy-name-mapping, integration-legacy-names, push-down-legacy-conversion, readme-deprecation-note).
- The task check measures no coverage; it is not gate evidence.
