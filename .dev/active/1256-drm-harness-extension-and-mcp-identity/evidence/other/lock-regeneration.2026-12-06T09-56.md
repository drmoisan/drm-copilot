# Lock Regeneration ([P1-T4], AC-12)

Timestamp: 2026-12-06T09-56
Command: npm --prefix extensions/drm-harness install --package-lock-only; npm --prefix packages/mcp-server install --package-lock-only; npm install --package-lock-only; npm --prefix extensions/drm-harness ci
EXIT_CODE: 0
Output Summary:
- `extensions/drm-harness/package-lock.json`: root `name` and `packages[""].name` `drm-copilot` to `drm-harness` (2 lines changed).
- `packages/mcp-server/package-lock.json`: root `name` and `packages[""].name` `@danmoisan/drm-copilot-mcp` to `@danmoisan/drm-harness-mcp`, and the root `bin` key `drm-copilot-mcp` to `drm-harness-mcp` (3 lines changed).
- Root `package-lock.json`: root `name` and `packages[""].name` `drm-copilot` to `drm-harness` (2 lines changed).
- Each lock's root `name` equals its new package name. The diff of each lock against the merge base changes no dependency version: the only changed lines are the root names and the mcp-server root bin key (7 insertions, 7 deletions in total).
- Extension dependencies installed with `npm ci` in `extensions/drm-harness` (exit 0; npm printed the install-scripts approval notice for `unrs-resolver` and `esbuild`, as at Phase 0).
- Test selection: the D-18 readers of the three lock files (table below, 36 test files); they run in the [P1-T5] unit stage (ED-11).

## Lock Diff

```diff
-  "name": "drm-copilot",            (extensions/drm-harness/package-lock.json, twice)
+  "name": "drm-harness",
-  "name": "drm-copilot",            (package-lock.json, twice)
+  "name": "drm-harness",
-  "name": "@danmoisan/drm-copilot-mcp",   (packages/mcp-server/package-lock.json, twice)
+  "name": "@danmoisan/drm-harness-mcp",
-        "drm-copilot-mcp": "out/mcp-server.js"
+        "drm-harness-mcp": "out/mcp-server.js"
```

## D-18 Readers

| Test or support file | Form | Matched path P | Disposition |
|---|---|---|---|
| extensions/drm-harness/test/lib/push-down/claude-blast-radius-overlay-demote.test.ts | importer | extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-blast-radius-overlay.test.ts | importer | extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-config-carriage.test.ts | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-exclusion-filter.test.ts | importer | extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-gitignore-delivery.test.ts | importer | extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-gitignore-merge-parity.test.ts | importer | extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-routing-merge-parity.test.ts | importer | extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | package-relative | extensions/drm-harness/package-lock.json | support module |
| extensions/drm-harness/test/lib/push-down/push-down-ci-harness-inputs.test.ts | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/discovery_runtime/analyzer/test_dependencies.py | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/fixtures/blast_radius_overlay/shared-surfaces-demote-already-append-only.json | package-relative | extensions/drm-harness/package-lock.json | support module |
| tests/fixtures/blast_radius/conflict-none-disjoint.json | package-relative | extensions/drm-harness/package-lock.json | support module |
| tests/fixtures/blast_radius/historical-runs/backlog-2026-09-26.json | package-relative | extensions/drm-harness/package-lock.json | support module |
| tests/fixtures/blast_radius/historical-runs/epic-655-followups.json | package-relative | extensions/drm-harness/package-lock.json | support module |
| tests/fixtures/blast_radius/historical-runs/followups-2026-09-27.json | joined | extensions/drm-harness/package-lock.json | support module |
| tests/fixtures/blast_radius/regression-452/under-reporting-corpus.json | package-relative | extensions/drm-harness/package-lock.json | support module |
| tests/fixtures/blast_radius/verification-integrity/verification-integrity-485-486-487.json | package-relative | extensions/drm-harness/package-lock.json | support module |
| tests/scripts/claude-hooks/enforce-model-routing-receipt.Release.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release-receipt.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.Release.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-release-pull-request-context.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-human-exception-runbook-output.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1 | importer | tests/fixtures/blast_radius/historical-runs/backlog-2026-09-26.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadius.KeyPartition.Tests.ps1 | importer | tests/scripts/dev_tools/blast_radius_parity_test_support.py | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Parity.Tests.ps1 | importer | tests/fixtures/blast_radius/verification-integrity/verification-integrity-485-486-487.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Regression452.Tests.ps1 | importer | tests/fixtures/blast_radius/regression-452/under-reporting-corpus.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadiusConfig.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadiusExtraction.Path.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/runbook/RunbookCommandVersion.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 | joined | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/blast_radius_parity_test_support.py | package-relative | extensions/drm-harness/package-lock.json | support module |
| tests/scripts/dev_tools/test_blast_radius_config_parity.py | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_config_tolerance_keys.py | importer | tests/scripts/dev_tools/blast_radius_parity_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_extraction.py | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_generic_contracts.py | importer | tests/scripts/dev_tools/blast_radius_parity_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_historical_runs.py | importer | tests/fixtures/blast_radius/historical-runs/backlog-2026-09-26.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_regression_452.py | importer | tests/fixtures/blast_radius/regression-452/under-reporting-corpus.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_verification_integrity.py | importer | tests/fixtures/blast_radius/verification-integrity/verification-integrity-485-486-487.json | unchanged: reads rewritten data |
| tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1 | importer | tests/scripts/product-rename/ProductRename.SpecTables.ps1 | unchanged: reads rewritten data |
| tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1 | importer | tests/scripts/product-rename/ProductRename.SpecTables.ps1 | unchanged: reads rewritten data |
| tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1 | importer | tests/scripts/product-rename/ProductRename.SpecTables.ps1 | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.Report.Tests.ps1 | importer | tests/scripts/product-rename/ProductRename.SpecTables.ps1 | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.SpecTables.ps1 | package-relative | extensions/drm-harness/package-lock.json | support module |
| tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 | package-relative | extensions/drm-harness/package-lock.json | unchanged: reads rewritten data |
