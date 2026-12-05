# Phase gate: P4

Timestamp: 2026-12-05T05-09
Command: sh SCRATCH/issue-723-gs.sh gate-p4-static (stages 1, 2, 6) then sh SCRATCH/issue-723-unit.sh gate-p4u (stage 5: the launcher pester suite with -TestPath over the union)
EXIT_CODE: 0

Union (Pester): tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1, tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1, tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1, tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1, tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1, tests/scripts/dev-tools/Invoke-FullReleaseFlow.AdditionalFailurePaths.Tests.ps1, tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1, tests/scripts/ci/Select-PythonTestShard.Tests.ps1, tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1
Selection rule: the [P4-T1] selection (including the two readers of config/poshqc-shard-weights.json) plus test-name-uniqueness.Tests.ps1, which reads every *.Tests.ps1 file. No pytest file is in the union.

Stages:
1. Format: Invoke-PoshQCFormat over the repository with a non-writing -WriteFile seam. EXIT_CODE: 0 (1971 files, Formatted: 0, git status --porcelain unchanged).
2. Lint: Invoke-PoshQCAnalyze over the repository. EXIT_CODE: 0 (no findings).
3. Type check: not applicable (PowerShell has no type checker).
4. Architecture-boundary tests: not applicable (no PowerShell architecture-boundary tool is defined).
5. Unit stage: EXIT_CODE: 0 (133 tests, 133 passed, 0 failed, from artifacts/pester/pester-junit.xml); pytest: no selected tests. Three queue timeouts (exit 75) were re-run after the lock holder finished.
6. Contract checks: Invoke-PoshQCLeakScan over the repository. EXIT_CODE: 0.

Output Summary: every stage exits 0; no coverage is measured at a phase gate.
