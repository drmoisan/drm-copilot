# Fail-before: P2-T1

Timestamp: 2026-12-05T02-55
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1

Tree state: tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1 edited; .github/workflows/publish-mcp-npm.yml unchanged.

Output Summary: 14 tests, 9 passed, 5 failed (read from the shard JUnit under artifacts/pester/parallel/shard-1/, because merged reports are written only after a green run). The failures are exactly the expected ones:
- polls the exact published version after publishing and fails the job on a mismatched version (rewritten; the unchanged poll step has no `-ne $version` mismatch block)
- reports a propagation timeout as a warning and exits 0 (rewritten; the unchanged poll step reports a timeout with `::error::` and `exit 1`)
- orders the already-published check between the version equality step and the publish step (new, R4.1; the step does not exist)
- checks the exact version with a reset exit code and reports an existing version with a notice (new, R4.2; the step does not exist)
- skips the publish step when the version is already published and keeps its publish command (new, R4.3; the publish step has no `alreadyPublished` clause)

Every other It passes against the unchanged workflow: the trigger, event-name guard, equality-step, ref-guard, pwsh exit-code, backoff schedule, sleep-cap, exit-code/operand, and publish-order Its.
