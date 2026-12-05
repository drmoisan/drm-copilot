# Task Check P0-T2 (light remediation, finding R2)

Timestamp: 2026-12-05T07-11
Cycle: light remediation from remediation-inputs.2026-12-05T06-04.md
Changed files:
- scripts/ci/Wait-PinnedMcpServerVersion.ps1 (Invoke-PinnedMcpNpmView returns ('' + $firstLine).Trim())
- tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 (new It in "Wait-PinnedMcpServerVersion seam bodies": npm view seam returns an empty string without an error record when the executable emits no output)

Selection rule: mirrored test file of the changed production file plus every test file under tests/ that names Wait-PinnedMcpServerVersion, extended to the release selection that P0-T2 names (see the QC artifact).

## Fail-before

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 (test added, fix not yet applied)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: the new test failed with RuntimeException "You cannot call a method on a null-valued expression." at the Invoke-PinnedMcpNpmView return expression; one earlier launch ended with exit 75 (queue timeout).

## Format and lint (changed files)

Command: sh SCRATCH/issue-723-rstatic.sh <the four changed PowerShell files of the cycle>
EXIT_CODE: 0
Output Summary: FORMAT files=4 formatted=0 porcelainUnchanged=True; PSSA files=4 findings=0.

Type check: not applicable (PowerShell).

## Test selection

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <ten files listed in evidence/qa-gates/light-remediation-qc.2026-12-05T07-11.md>
EXIT_CODE: 0
Output Summary: workers=8, exit code 0; JUnit tests=139 passed=139 failures=0 errors=0; four earlier launches ended with exit 75 (queue timeout).

Real-process gate run: evidence/qa-gates/r2-gate-real-process.2026-12-05T07-00.md (exit 1 as expected, stderr empty).
