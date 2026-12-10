# Task Check P0-T2 (light remediation cycle 1)

Timestamp: 2026-12-10T18-29
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1
EXIT_CODE: 0
Output Summary: Tests Passed: 12, Failed: 0, Skipped: 0.

Changed files:
- `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` (`## Ordered procedure` step 4, `Fallback` bullet: the policy is created in this step; a manual upload follows only an authorization failure of the step 6 extension publish job; later releases use the existing policy).

Selection rule: a changed Markdown path selects the contract tests that read that path; the only test in `tests/` that names the runbook path is `tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1`.

Static steps:
- Format: N/A - Markdown under `.dev/` has no formatter in the repository toolchain.
- Lint: N/A - no Markdown linter in the toolchain or in CI.
- Type check: N/A - Markdown.
