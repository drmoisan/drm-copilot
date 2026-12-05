# Task Check P1-T3

Timestamp: 2026-12-05T12-43
Plan: remediation-plan.2026-12-05T11-32.md
Command: sh SCRATCH/issue-1274-tc.sh p1t3r SCRATCH/issue-1274-p1t2-mirror.txt SCRATCH/issue-1274-p1t3-static.txt -- <pester selection> -- tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py (bundle copy, git hash-object comparison, Invoke-Formatter check-only and PSScriptAnalyzer, logical line counts, then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` and the launcher `pytest` suite with VIRTUAL_ENV unset)
EXIT_CODE: 0
Output Summary:

- Changed files: `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1` (new internal helper `ConvertTo-ChildRecoveryShellQuoted`; `Format-ChildRecoveryCommand` quotes the `-C` value of every line and the `-F` path), its bundle copy, `tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1`, `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1`.
- Bundle parity: `git hash-object` equal for the source and the bundle copy (`5678cdfed4d557a1a272a38f3bfe97b1c92c8d9f`).
- Static: formatter drift 0 files, PSScriptAnalyzer 0 findings over the three edited files (exit 0).
- Logical lines: module 430, module test file 498, gate test file 374.
- Selection rule: the mirrored test of the changed module, every test file that imports or names the module or the changed gate-suite helpers (`ClaudeLibModuleConvention.Tests.ps1`, the entry-point suite, the gate suite, the scenario suite), and the bundle contract test.
- First pass: launcher exit 1; the gate suite failed 33 rows because the `Get-EpicScopeWorktreeHeadBranch` mock body was a closure (`GetNewClosure`), in which Pester did not bind `$WorktreeRoot`. Fix: the mock body is built from text with `[scriptblock]::Create`, carrying the child root as a literal. Re-run from step 1.
- Second pass: Pester selection (`ChildWorktreeRecovery.Tests.ps1`, `ClaudeLibModuleConvention.Tests.ps1`, `Invoke-ChildWorktreeRecovery.Tests.ps1`, the gate suite, `interrupted-child-scenario.Tests.ps1`): launcher exit 0, `Invoke-PoshQCParallelTest: workers=5; wall-clock=149.37s; exit code=0`; merged JUnit 131 passed, 0 failed, 0 skipped. Pytest `test_push_down_claude_resource_contracts.py`: first attempt exit 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`, lock held by another worktree's suite; a queue timeout, not a failure), re-run exit 0, `14 passed`.
- Rows added: module 'quotes the -C value and the -F path for <Label>' (roots containing a space; a child root containing an apostrophe); gate 'allows the quoted <Form> printed for roots containing a space' (add, `-F` commit). Row updated: 'prints the add, commit, and push commands in order' expects the quoted `-C` and `-F` values. `Set-RecoverySeam` and `Invoke-RecoveryLeg` gained `-ChildRoot` and `-SessionRoot` with defaults equal to the prior values. The scenario rows 'admits the recovery add' and 'admits the recovery commit' pass unchanged on the quoted lines.
- This is a task check, not a gate.
