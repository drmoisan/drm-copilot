# Phase gate: P2

Timestamp: 2026-12-05T03-55
Command: sh SCRATCH/issue-723-gate.sh gate-p2 (stages 1, 2, 6 and actionlint) then sh SCRATCH/issue-723-unit.sh gate-p2u (stage 5: the launcher pester suite with -TestPath over the Pester union, then the launcher pytest suite over the pytest file)
EXIT_CODE: 0

Union:
- Pester: tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1, tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1, tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1
- pytest: tests/scripts/dev_tools/test_workflow_npm_token_guard.py
Selection rule: union of the task-check selections of [P2-T1], [P2-T2], and [P2-T3] (the contract tests that read the two changed workflow files) plus test-name-uniqueness.Tests.ps1, which reads every *.Tests.ps1 file.

Stages:
1. Format: Invoke-PoshQCFormat over the repository with a non-writing -WriteFile seam. EXIT_CODE: 0 (1972 files, Formatted: 0, git status --porcelain unchanged).
2. Lint: Invoke-PoshQCAnalyze over the repository. EXIT_CODE: 0 (no findings). Workflow lint: scripts/dev-tools/run-actionlint.ps1 on publish-extension.yml and publish-mcp-npm.yml. EXIT_CODE: 0 (no findings).
3. Type check: not applicable (PowerShell has no type checker; no Python or TypeScript file changed).
4. Architecture-boundary tests: not applicable (no tool is defined for the changed languages).
5. Unit stage: Pester EXIT_CODE: 0 (37 tests, 37 passed, 0 failed, from artifacts/pester/pester-junit.xml). pytest EXIT_CODE: 0 (70 passed, 0 failed). Queue timeouts (launcher exit 75, lock held by suite runs of other worktrees): 11 for Pester and 2 for pytest before the first run; each was re-run after the holder finished and is recorded as a queue timeout, not a failure.
6. Contract checks: Invoke-PoshQCLeakScan over the repository. EXIT_CODE: 0.

Expected failures: none. Every [P2-T1] expected failure was cleared by [P2-T2].

Output Summary: every stage exits 0; no coverage is measured at a phase gate.
