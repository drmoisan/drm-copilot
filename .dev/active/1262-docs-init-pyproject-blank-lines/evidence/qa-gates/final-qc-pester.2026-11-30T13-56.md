# Final QC - Pester gate (P2-T2)

Timestamp: 2026-11-30T13-56
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one Invoke-PoshQCParallelTest with coverage, integration and golden lanes excluded; run from the item worktree through a SCRATCH sh wrapper)
EXIT_CODE: 0
Output Summary: Invoke-PoshQCParallelTest workers=8, wall-clock=922.14s, exit code 0, no queue timeout.
- Tests (artifacts/pester/pester-junit.xml, testsuites element): tests=30633, failures=0, errors=0, disabled=22. Pass count 30611, fail count 0.
- Repo-wide line coverage (artifacts/pester/powershell-coverage.xml): covered=48467, missed=1542, 96.92 percent.
- DocsProfileSourceRoot.psm1 (the one changed .psm1 file; the bundle copy is not in the coverage population): covered=45, missed=1, 97.83 percent.
