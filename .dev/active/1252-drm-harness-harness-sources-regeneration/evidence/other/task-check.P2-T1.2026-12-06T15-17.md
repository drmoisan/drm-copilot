# Task Check P2-T1

Timestamp: 2026-12-06T15-17
Command: sh SCRATCH/issue-1252-tc-p2.sh p2t1 (Invoke-Formatter check and Invoke-ScriptAnalyzer with the repo settings over the new file; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1)
EXIT_CODE: 0
Output Summary: changed file tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1 (new, 142 lines). Format findings 0, analyzer findings 0. Selection: the new file (rule: the changed test file itself). JUnit: 26 tests, 0 failures, 0 errors. Registry cases cover the Claude and Codex dispatch registries and both bundle copies: positive mcp__drm-harness__run_poshqc_test and run_poshqc_suite; negative the renamed analyze tool, the previous product test tool, and another server test tool. Policy cases cover Invoke-TestExecutionPolicyDecision in .claude/hooks and .codex/hooks with an injected busy lock: the renamed test tool is denied; the previous product and another server test tools are not controlled. The file reads committed JSON in place, builds payloads in memory, creates no temporary file, removes the imported HookDispatch module in AfterAll, and builds paths with Join-Path.

