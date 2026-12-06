# Pending Integration Tests (CI run 47661901917)

Timestamp: 2026-12-06T14-59
Command: gh run view 47661901917 --log-failed; ownership resolved with Get-ProductRenameSurfaceMap over scripts/product-rename/rename-surfaces.json; git grep of the failing test files for release-surface paths; git diff --name-only against merge base 9c174e78a545781ddd76a1835ca65cd977c701ab
EXIT_CODE: 0
Head: 6082967994cb416b04a4c331604405644e25a2d9
Output Summary: the coordinator-dispatched CI run 47661901917 (workflow_dispatch of ci.yml on the reviewed head) concluded failure. Every failing job is in a test file owned by another rename surface; no failing test reads a file changed by this branch. All PowerShell QC shards, the static job, the Linux hook suites, shell coverage, build, security scan, and docs validation succeeded. This record is new and appends to pending-integration.2026-12-06T14-34.md, which covered local gates only.

## Failing nodes

| Job | Test node | Owning surface | Cause |
| --- | --- | --- | --- |
| quality-checks7 (3.12, 3.13 shard 2) | tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract | extension (reads packages/discovery-runtime/src/drm_harness_discovery/service_contracts.py, owned by python) | path absent until the python surface child (#1251) lands; same cross-child row recorded by #1256 |
| root-typescript-tests, drm-copilot-extension-tests (ubuntu) | extensions/drm-harness/test/packaging/additive-index-wiring.test.ts (AC-47 to AC-50) | extension (reads skill and agent text owned by harness) | skill and agent text still carries pre-rename tool names until the harness child (#1252) lands |
| root-typescript-tests, drm-copilot-extension-tests (ubuntu) | extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts (4 cases) | push-down | command handler ids carry the pre-rename prefix until the push-down child (#1253) lands |
| root-typescript-tests, drm-copilot-extension-tests (ubuntu) | extensions/drm-harness/test/repo-automation-command-registration-admin.push-down.test.ts (issue #1029 cases) | push-down | same as above |
| root-typescript-tests, drm-copilot-extension-tests (ubuntu) | extensions/drm-harness/test/lib/validate/semantic-mcp-identity.test.ts (8 parity fixture cases) | extension (reads Python parity fixtures owned by python) | fixtures carry pre-rename MCP tool identities until #1251 lands |
| root-typescript-tests, drm-copilot-extension-tests (ubuntu) | extensions/drm-harness/test/lib/validate/orchestration-handoff-authority-service-binding.test.ts (2 cases) | extension | not a release-surface file; the branch changes no file this test reads; attributed to the integration-tip content outside this child |

Totals: TypeScript 5 suites, 23 tests; Python 1 test. Windows legs and Python 3.11 were cancelled after the ubuntu failures.

## Attribution check

- Files changed by this branch outside the feature folder: the three release workflows, config/release-reconciliation-floor.json, extensions/drm-harness/CHANGELOG.md and PUBLISHING.md, the release scripts under scripts/dev-tools and scripts/powershell, scripts/product-rename/enforced/release.json, and their Pester tests.
- git grep of the six failing test files for PUBLISHING, CHANGELOG, publish-extension, verify-published, release-reconciliation, Publish-Drm, and product-rename returned no match (exit 1).
- Conclusion: no failing node is attributable to this branch; the failures are cleared by the owning children before the integration pull request into main.
