# Phase 0 Baseline: Pester

Timestamp: 2026-12-04T02-49
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (Invoke-PoshQCParallelTest, full run, integration and golden lanes excluded by the launcher)
EXIT_CODE: 0
Output Summary:
- Pass type: full; Tier: CURRENT; workers 8; wall-clock 735 seconds
- artifacts/pester/pester-junit.xml: tests 32510, failures 0, errors 0, disabled (skipped) 22; passed 32488
- artifacts/pester/powershell-coverage.xml repo-wide line coverage: 49741 covered, 1563 missed, 96.95 percent
- scripts/dev-tools/new-potential-entry.ps1: 83 covered, 8 missed, 91.21 percent line
- .claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1: 110 covered, 2 missed, 98.21 percent line
- Merged reports copied to artifacts/p0/ (gitignored) for the final comparison.
