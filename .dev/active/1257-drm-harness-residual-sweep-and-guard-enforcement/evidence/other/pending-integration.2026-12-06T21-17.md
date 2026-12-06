# Pending Integration - #1257

Timestamp: 2026-12-06T21-17
Command: classification of the nodes that still fail or were not run after the residual apply, from evidence/regression-testing/pending-integration-closure.2026-12-06T21-17.md and evidence/qa-gates/phase-gate.P2.2026-12-06T21-17.md
EXIT_CODE: 0
Output Summary: 4 nodes. 2 Pester nodes fail on a ledger replay mismatch caused by the harness child's (#1252) hash re-baseline (finding F-1257-2, returned to the orchestrator for the remediation loop). 2 bats nodes are a CI-only Linux suite and are pending integration CI.

| Runner | Node id | Owning surface | Reason |
| --- | --- | --- | --- |
| pester | tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-CHAIN-HOLDS reverts every entry newest-first with no error | harness (cause: #1252 re-baselined `PINNED_FROZEN_SURFACE_HASHES` in tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py); ledger files residual | F-1257-2; remediation decision for the orchestrator; integration PR CI otherwise decides |
| pester | tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-SUBCHAIN-HOLDS reverts the newer entries and later landings before each stored patch with no error | same | same |
| bats | tests/shell/test_codex_web_setup_source_safety.bats :: codex-web-setup.sh naming banner uses drm-harness | residual (test), harness (script) | CI-only Linux suite (`shell-coverage / Shell Coverage (Bats + kcov)`) |
| bats | tests/shell/test_codex_web_setup_pypi_connectivity.bats :: codex-web-maintenance.sh naming banner uses drm-harness | residual (test), harness (script) | CI-only Linux suite |

Workflow change note: this child renames `.github/workflows/_drm-copilot-extension-tests.yml` to `_drm-harness-extension-tests.yml` and rewrites `.github/workflows/ci.yml` and `.github/workflows/README.md`. The modified-workflow-needs-green-run rule is pending integration CI under the coordinator deferral already recorded for #1254; no CI was dispatched (fast mode, `child_ci: integration_only`).
