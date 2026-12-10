# Phase Gate: P1 (P1-T6)

Timestamp: 2026-12-10T16-53
Command: sh artifacts/issue-1286/p1-gate-static.sh "<10 changed PowerShell files>"; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <Pester union>; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <pytest union>; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension "--testPathPatterns=(legacy-name-mapping|integration-legacy-names|push-down-legacy-conversion|readme-deprecation-note|packaging/discovery-resources|migrate-development-docs-cli)\.test\.ts"
EXIT_CODE: 0
Pass type: scoped (phase gate; unit stage over the union of the phase's task selections)
Output Summary:
- Union rule: the unit stage runs the union of the test selections of P1-T1 to P1-T5, as listed in the P1-T6 task text.
  - Pester: `tests/scripts/product-rename/`, `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1`, `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1`, `tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1`, `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1`, `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1`, `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`.
  - pytest: `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`, `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `tests/scripts/dev_tools/test_workflow_npm_token_guard.py`, `tests/scripts/dev_tools/test_discovery_documentation_contracts.py`.
  - Jest: `legacy-name-mapping.test.ts`, `integration-legacy-names.test.ts`, `push-down-legacy-conversion.test.ts`, `readme-deprecation-note.test.ts`, `packaging/discovery-resources.test.ts`, `migrate-development-docs-cli.test.ts` under `extensions/drm-harness/test/`.
- Stage 1 Formatting: Black EXIT_CODE 0 (1072 files unchanged); Prettier check of `extensions/drm-harness` EXIT_CODE 0; PowerShell Invoke-Formatter comparison over the 10 PowerShell files the branch changed EXIT_CODE 0, 0 drift.
- Stage 2 Linting: Ruff EXIT_CODE 0 (`All checks passed!`); ESLint EXIT_CODE 0 (0 findings); PSScriptAnalyzer EXIT_CODE 0 (0 findings); actionlint 1.7.12 on `publish-mcp-npm.yml`, `verify-published-releases.yml`, `publish-extension.yml` EXIT_CODE 0 (0 findings).
- Stage 3 Type checking: Pyright EXIT_CODE 0 (0 errors); tsc production project EXIT_CODE 0 (0 errors); tsc test project EXIT_CODE 0 (0 errors). PowerShell: not applicable.
- Stage 4 Architecture and contract checks: harness generator `-Check` EXIT_CODE 0 (`harness-generation: no drift`); product rename guard EXIT_CODE 0 (`PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness,push-down,python,release,residual; full=true`).
- Stage 5 Unit (union): Pester EXIT_CODE 0, tests=564, failures=0, errors=0, skipped=0 (8 workers, 202.31 s); pytest EXIT_CODE 0, `125 passed`; Jest EXIT_CODE 0, `Test Suites: 6 passed, 6 total`, `Tests: 81 passed, 81 total`.
- Stage 6 Contract and schema: covered by the generator `-Check` and the guard in stage 4; no other schema snapshot is in scope.
- Stage 7 Integration: runs in CI.
- Informational line coverage from the Pester union (not the gate comparison): `ProductRename.Mapping.psm1` 221 of 221; `Wait-PinnedMcpServerVersion.ps1` 51 of 55; `Invoke-FullRelease.ps1` 95 of 104; `Invoke-ReleaseVerification.ps1` 32 of 32 (the last three equal the Phase 0 baseline counts).
