# Task Check: P7-T6

Timestamp: 2026-11-29T17-09
Command: sh SCRATCH/issue-1244-ts-check.sh p7t6 and p7t6b (Prettier --write on the changed files, extension ESLint, extension typecheck, launcher jest-extension over the selection)
EXIT_CODE: 0
Output Summary:
- Changed files: `extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts` (created: `readCiBundleResource` maps a `CI_DERIVED_BUNDLE_FILES` bundle path to its `.github/workflows/` source and reads every other path under `resources/`; read-only); readers switched to it in `push-down-ci-contract.test.ts` (`readBundle` and the fragment reader), `push-down-harness.ci-workflows.test.ts`, `push-down-integration-needed.test.ts`, `push-down-integration/integration-test-helpers.ts` (`bundledResource`, used by `seedHarnessWorkflows`), `integration-end-to-end.test.ts`, and `workflow-yaml-reader-templates.test.ts`. The case `CI bundle is complete and copies match` now lists the committed bundle files outside the derived `workflows/` folder and keeps the `Set-CiRequiredChecks.ps1` identity (D2); its byte-identity loop is the P7-T2 contract case.
- Selection rule: the six edited test files, every test that imports `integration-test-helpers.ts` (`integration-detect`, `integration-ecosystems`, `integration-validate`, `integration-validate-artifacts`, `mcp-server.push-down-integration-tools`, `repo-automation-service-push-down-integration-tools`), the unchanged `push-down-ci-layer.test.ts` and `mcp-tool-inputs.push-down-ci-workflows.test.ts`, and `push-down-ci-bundle-sync.test.ts`.
- First pass: Prettier rewrote five files (layout only), the rest passed; the check was restarted from formatting.
- Second pass: Prettier unchanged, ESLint exit 0, typecheck exit 0; Jest 14 suites, 171 tests passed.
