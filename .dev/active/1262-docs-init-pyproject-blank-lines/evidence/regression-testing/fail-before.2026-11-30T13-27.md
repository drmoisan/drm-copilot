# Fail-before proof (P1-T4)

Timestamp: 2026-11-30T13-27
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/docs/DocsProfileSourceRoot.Tests.ps1 tests/scripts/claude-lib/docs/DocsProfileCommands.Tests.ps1 tests/scripts/claude-lib/docs/Invoke-DocsCommand.Tests.ps1 (before any production edit; run from the item worktree through a SCRATCH sh wrapper)
EXIT_CODE: 1
Output Summary: 3 shards, 7 failing tests, all three files represented; the retains-src case passes as planned. Earlier attempts in this task: a first run was killed by a wrapper timeout (exit 143) and a second hit a launcher queue timeout (exit 75, machine lock held by another session); both are recorded as non-failures and the run above is the third attempt.

Failing tests (shard logs under artifacts/pester/parallel):
- DocsProfileSourceRoot.Tests.ps1 (5 failures), each ParameterBindingValidationException: Cannot bind argument to parameter 'Line' because it is an empty string.
  - Get-DocsProfileSourceRootDefault blank pyproject lines: selects the tool.poetry.packages include package directory for LF text with blank lines
  - the same for CRLF text with blank lines
  - selects the project.name package directory for LF text with blank lines
  - the same for CRLF text with blank lines
  - does not throw on a blank pyproject line (issue 1262)
- DocsProfileCommands.Tests.ps1 (1 failure): Invoke-DocsInitCommand: previews planned writes and exits 0 when pyproject.toml has blank lines and src lists no file (issue 1262), with the same message: Cannot bind argument to parameter 'Line' because it is an empty string.
- Invoke-DocsCommand.Tests.ps1 (1 failure): Invoke-DocsCommandCli exit codes and output: exits 0 for init on a pyproject.toml with blank lines and no src file (issue 1262), Expected 0, but got 3 (DOCS_CLI_RUNTIME).

Passing before the fix, as planned: retains src when src lists a file and pyproject text has blank lines.
