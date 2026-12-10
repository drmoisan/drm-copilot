# Task Check: P1-T5

Timestamp: 2026-12-10T16-48
Command: git grep -l -F '@danmoisan/drm-harness-mcp' -- ':!.dev' and an rg search with .gitignore honored excluding .dev/**; sh artifacts/issue-1286/ts-files.sh src/migrate-development-docs-cli.ts; pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_discovery_documentation_contracts.py; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension "--testPathPatterns=(packaging/discovery-resources|migrate-development-docs-cli)\.test\.ts"
EXIT_CODE: 0
Output Summary:
- Changed files: `packages/mcp-server/package.json` (`name`), `packages/mcp-server/package-lock.json` (top-level `name` and `packages[""].name`, literal edit, no `npm install`), `packages/mcp-server/README.md`, `README.md`, `extensions/drm-harness/README.md`, `extensions/drm-harness/PUBLISHING.md` (package name and PD-5: `## First Release of the Renamed Listings` names `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`), `extensions/drm-harness/CHANGELOG.md` (the Unreleased #1249 entry updated in place), `extensions/drm-harness/src/migrate-development-docs-cli.ts` (usage comment). The unscoped `bin` name `drm-harness-mcp` is unchanged.
- Search for `@danmoisan/drm-harness-mcp` outside `.dev/` (both git grep and rg with .gitignore honored): only `docs/drm-harness-rename-runbook.md` (changed in P2-T2).
- `PUBLISHING.md` contains no rename-mapping `from` token (case-insensitive search for `drm-copilot`, `drmcopilot`, `drm copilot`: 0 matches).
- TypeScript static on `migrate-development-docs-cli.ts`: Prettier EXIT_CODE 0, ESLint EXIT_CODE 0, tsc production and test projects EXIT_CODE 0.
- Product rename guard: EXIT_CODE 0, `PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness,push-down,python,release,residual; full=true`.
- pytest selection: EXIT_CODE 0, `32 passed`.
- Jest selection: EXIT_CODE 0, `Test Suites: 2 passed, 2 total`, `Tests: 20 passed, 20 total`.
- The task check measures no coverage; it is not gate evidence.
