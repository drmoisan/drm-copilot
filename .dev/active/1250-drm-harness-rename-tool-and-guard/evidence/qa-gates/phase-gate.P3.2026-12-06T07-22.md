# Phase Gate P3

Timestamp: 2026-12-06T07-22
Command: stages 1 to 6 of the toolchain loop per `## Test Cadence (Mandatory)`, plus actionlint; commands listed below
EXIT_CODE: 0
Output Summary: format 0 differing files and analyzer 0 findings across 1080 PowerShell files; actionlint 0 findings; Pester union 1668 passed, 0 failed; pytest union 106 passed; Jest union 2 suites, 13 tests passed; harness generation check no drift.

Union and rule: the union of the test selections of [P3-T1] and [P3-T2]:
- Pester: `tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1`, `CiRequiredGateWorkflow.Tests.ps1`, `CiWorkflow.Tests.ps1`, `CiChangeScopeWorkflow.Tests.ps1`, `tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1`, `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, and the 24 Pester files under `tests/` that name `execution-environment/SKILL.md` (listed in evidence/other/task-check.P3-T2.2026-12-06T07-16.md).
- pytest: `test_execution_environment_brief_contracts.py`, `test_discovery_documentation_contracts.py`, `test_bash_command_shape_surfaces.py`, `test_single_pass_preflight_contracts.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py` (all under `tests/scripts/dev_tools/`).
- Jest: `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts`, `extensions/drm-copilot/test/packaging/push-down-integration-brief.test.ts`.

Stages:
1. Format: sh SCRATCH/issue-1250-static.sh over every tracked and new `.ps1`/`.psm1` under `scripts/` and `tests/` (in-memory comparison, writing nothing): EXIT_CODE 0; 1080 files; 0 differing.
2. Lint: the same run's analyzer pass with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`: EXIT_CODE 0; 0 findings; 0 analyzer errors. sh SCRATCH/issue-1250-actionlint.sh (scripts/dev-tools/run-actionlint.ps1 .github/workflows/ci.yml .github/workflows/_product-rename-guard.yml): EXIT_CODE 0; 0 findings.
3. Type check: not applicable (no Python or TypeScript file changed).
4. Architecture-boundary tests: not applicable (no TypeScript or .NET source changed).
5. Unit: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the 30 Pester files> (one Invoke-PoshQCParallelTest run, 8 workers, 189 s): EXIT_CODE 0; 1668 passed, 0 failed. env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <the 6 files>: EXIT_CODE 0; 106 passed. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <the 2 files>: EXIT_CODE 0; 13 passed. No coverage is measured at a phase gate.
6. Contract checks: the mirror contracts are in the unit stage above (`test_brief_copies_are_byte_identical`, `HarnessGeneration.RepoGate.Tests.ps1`, the push-down resource contracts); `Invoke-HarnessGeneration.ps1 -Check` reported "harness-generation: no drift" in [P3-T2] on the committed tree.
