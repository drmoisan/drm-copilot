# Phase 0 baseline - Pester gate (P0-T2)

Timestamp: 2026-11-30T13-21
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (launcher pester suite, one Invoke-PoshQCParallelTest, integration and golden lanes excluded; run from the item worktree through a SCRATCH sh wrapper)
EXIT_CODE: 0
Output Summary: Invoke-PoshQCParallelTest workers=8, wall-clock=734.56s, exit code 0, no queue timeout (exit 75 not seen).
- Tests (artifacts/pester/pester-junit.xml, testsuites element): tests=30625, failures=0, errors=0, disabled=22. Pass count 30603 (tests minus disabled), fail count 0.
- Repo-wide line coverage (artifacts/pester/powershell-coverage.xml, report-level LINE counter): covered=48467, missed=1542, 96.92 percent.
- DocsProfileSourceRoot.psm1 line coverage (sourcefile element): covered=45, missed=1, 97.83 percent.
