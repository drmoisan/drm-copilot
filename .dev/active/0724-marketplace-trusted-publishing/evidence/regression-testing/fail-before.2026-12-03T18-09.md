# Fail-before: PublishExtensionWorkflow.Tests.ps1

Timestamp: 2026-12-03T18-09
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 3 passed, 4 failed against the unfixed workflow. Failing by name:
- publish job declares permissions contents read
- publish job declares permissions id-token write
- publish step runs vsce publish --oidc
- workflow contains neither --pat nor VSCE_PAT
Passing: workflow declares no top-level permissions key; publish step keeps the tag guard; publish job declares no environment key.
