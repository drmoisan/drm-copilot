# Fail-before: PublishExtensionWorkflow.Tests.ps1 against the unfixed workflow (second remediation)

Timestamp: 2026-12-03T20-24
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Result from the shard log: Tests Passed: 6, Failed: 4, Skipped: 0 (ten cases discovered).
- Failing cases, each confirmed failing (expected, [expect-fail]):
  1. publish step runs vsce publish --oidc
  2. publish job setup-node uses Node 22 or later
  3. publish step pins vsce to a range with lower bound at least 4.1.1
  4. package step uses the same vsce pin as the publish step
- Passing cases (6): publish job declares permissions contents read; publish job declares permissions id-token write; workflow declares no top-level permissions key; workflow contains neither --pat nor VSCE_PAT; publish step keeps the tag guard; publish job declares no environment key.
- Workflow at this point: job publish runs Node 20 and both vsce invocations are unpinned.
