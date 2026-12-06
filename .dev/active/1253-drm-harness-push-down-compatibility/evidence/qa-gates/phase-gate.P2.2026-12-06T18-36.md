Timestamp: 2026-12-06T18-36
Command: sh SCRATCH/issue-1253-gatestatic.sh p2gate (stages 1 to 3 and 6); unit stage through the launcher (jest-extension, pester -TestPath)
EXIT_CODE: 0
Head: 534008fb2
Output Summary: P2 phase gate clean. Static: TypeScript format/lint/type 0 findings; PowerShell formatter check over every tracked .ps1/.psm1 outside tests/fixtures 0 files needing change, PSScriptAnalyzer 0 findings (one intermittent analyzer-internal exception on an untouched file re-run clean, see below); Python black/ruff/pyright 0 findings; Codex generator --check exit 0; harness generation -Check exit 0. Architecture stage N/A (D8). Unit stage: Jest 14 suites / 189 tests passed; Pester 79 tests, 0 failures; pytest: no selected tests.

## Stages

| Stage | Command | Exit | Findings |
| --- | --- | --- | --- |
| 1 format (TS) | npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs" (extensions/drm-harness) | 0 | 0 |
| 1 format (PS) | Invoke-Formatter check over every tracked .ps1/.psm1 outside tests/fixtures | 0 | 0 |
| 1 format (Py) | poetry run black --check . | 0 | 0 |
| 2 lint (TS) | npx eslint --no-error-on-unmatched-pattern src test | 0 | 0 |
| 2 lint (PS) | Invoke-ScriptAnalyzer per file with pssa.settings.psd1 | 0 | 0 |
| 2 lint (Py) | poetry run ruff check . | 0 | 0 |
| 3 type (TS) | npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit | 0/0 | 0 |
| 3 type (Py) | poetry run pyright | 0 | 0 |
| 4 architecture | none configured (D8); legacy-name-mapping.ts imports nothing, so the new imports add no cycle | N/A | 0 |
| 5 unit (Jest) | run-test-suite.sh jest-extension with the 14 files below | 0 | 189 passed |
| 5 unit (Pester) | run-test-suite.sh pester -TestPath tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1 tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 | 0 | 79 passed |
| 5 unit (pytest) | no selected tests (no Python file changed in P2) | N/A | - |
| 6 contract | generate_codex_agent_variants --check; Invoke-HarnessGeneration.ps1 -Check | 0/0 | 0 |

## Union and Derivation

Union of the P2-T1 to P2-T6 task-check selections:

- P2-T1: test/lib/push-down/legacy-name-mapping.test.ts; tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1
- P2-T2: test/lib/push-down/push-down-ci-legacy-paths.test.ts, push-down-ci-workflows.test.ts, push-down-ci-layer.test.ts, push-down-harness.ci-workflows.test.ts
- P2-T3: test/lib/push-down/push-down-apply.test.ts, push-down-apply-hash-invariant.test.ts, push-down-harness.ci-workflows.test.ts, push-down-integration-needed.test.ts
- P2-T4: test/lib/push-down/claude-gitignore-merge.test.ts, claude-gitignore-merge-parity.test.ts, claude-gitignore-delivery.test.ts
- P2-T5: test/lib/push-down-integration/integration-validate-artifacts.test.ts, integration-validate.test.ts; test/lib/push-down/push-down-ci-contract.test.ts
- P2-T6: tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1; test/lib/push-down/push-down-ci-contract.test.ts

## Analyzer Note

In the repository-wide pass, Invoke-ScriptAnalyzer raised `Object reference not set to an instance of an object` inside the analyzer for `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1`, a file this child does not change (last changed by #1256). A re-run over that file and its repository twin reported 0 tool errors and 0 findings. The same intermittent exception occurred once in the P1 gate on an unchanged tree. It is an analyzer-internal fault, not a finding (executor decision D11).
