# Task Check P1-T1 (remediation cycle 1, finding C1)

Timestamp: 2026-12-10T20-41
Plan: remediation-plan.2026-12-10T20-02.md
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <84 files>; static check with SCRATCH/issue-1296-static.ps1 over the 12 Phase 1 PowerShell files
EXIT_CODE: 0
Output Summary:
- Changed: enforce-orchestration-preimplementation-gate-records.ps1 in its four copies (byte-identical), and both RecordsLeg suites. The adapter Get-OrchestrationRecordsOnlyCheckpointText replaces Get-OrchestrationRecordsOnlyFileText and reads through Get-CheckpointContent; Test-OrchestrationRecordsOnlyCheckpointPresent is called after the text-only checks and before any git read.
- The old function name occurs in no tracked file under .claude/, .codex/, extensions/, or tests/ (git grep exit 1).
- Selection rule: every enforce-orchestration-preimplementation-gate suite of both hook trees, the EpicStateIsolation guard suites, and every suite that names one of the two records hooks (git grep -l).
- Result: 5083 tests, 0 failures, 0 errors, 0 disabled, including enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 and the unchanged suites that assert call counts of Get-CheckpointContent.
- New rows in each tree: four adapter results, a throwing seam, a non-absolute path, a root read that throws (base text, no records suffix), and another live worktree whose read throws (FOLDER_UNRESOLVED).
- Format 0 differing files; analyzer 0 findings.
- Note: the first design order (checkpoint read before the text-only checks) failed 37 existing call-count rows in a scratch prototype; see preflight-fixes.2026-12-10T20-32.md entry 1.
