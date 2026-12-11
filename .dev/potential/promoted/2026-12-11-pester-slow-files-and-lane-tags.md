# pester-slow-files-and-lane-tags (Issue #1307)

- Date captured: 2026-12-11
- Author: repository owner
- Status: Promoted -> .dev/active/1307-pester-slow-files-and-lane-tags/ (Issue #1307)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1307
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1307
- Last Updated: 2026-12-11
## Summary

The Pester suite fails the runtime-tier diagnostic of issue #1244 for two reasons: nine test files exceed the outlier threshold, and nine files in the integration lane run in the CI unit jobs. The suite therefore stays at the CURRENT cadence although its CI runtime (1118 seconds) qualifies for T6, so every item runs a local full Pester baseline of about 20 minutes.

## Environment

- OS/version: CI `ubuntu-latest` unit shards (6 shards, 6 workers); observed on Windows 11 locally through the same resolver.
- Python version: not applicable (Pester suite).
- Command/flags used: `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 48827490191` (the green `CI` push run on `main` that the cadence record names).
- Data source or fixture: the Pester JUnit artifacts of CI run 48827490191.

## Steps to Reproduce

1. Run `Invoke-TestCadence.ps1 refresh`.
2. Run `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 48827490191`.
3. Read `checks` in the output.

## Expected Behavior

The `lanes` check reports `LANES_OK` and the `outliers` check reports `OUTLIERS_OK`, so `resolve` places the suite at its measured tier.

## Actual Behavior

`diagnose` exits 1 with `DIAGNOSTIC_FAILED`. The `parallel` check passes (6 workers, 6 shards).

Outliers (`DIAGNOSTIC_OUTLIER`; median file time 0.57 seconds, threshold 60 seconds from `config/test-cadence.json`, `medianMultiplier` 10 and `floorSeconds` 60), seconds summed across shards:

| File | Seconds |
|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 376.1 |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 204.9 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 177.5 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 128.5 |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 127.4 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 108.3 |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 96.1 |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 85.4 |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` | 78.1 |

Integration-lane files in the unit run (`DIAGNOSTIC_LANE_IN_UNIT_RUN`):

- `tests/scripts/claude-hooks/test-execution-policy.Tests.ps1`
- `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1`
- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1`
- `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1`
- `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1`
- `tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1`
- `tests/scripts/claude-lib/docs/DocsReferenceIntegration.Tests.ps1`
- `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1`

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet: `{"check":"outliers","status":"fail","reason":"DIAGNOSTIC_OUTLIER","median_seconds":0.5715,"threshold_seconds":60.0}` and `{"check":"lanes","status":"fail","reason":"DIAGNOSTIC_LANE_IN_UNIT_RUN"}`; resolver evidence: `.dev/active/1306-repository-rename-references/evidence/baseline/test-cadence-tier.pester.2026-12-11T18-33.md` on the branch of issue #1306.

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

The nine outlier files total about 1380 seconds of the suite's worker time, and the 376-second file alone sets a floor of about 6 minutes on the suite's wall time regardless of worker count. Every orchestrated item that touches PowerShell pays a local full baseline run that the T6 cadence would replace with the CI baseline.

## Suspected Cause / Notes

- The outliers are mostly hook and runtime guard tests. Run times of 78 to 376 seconds for such tests suggest per-case process starts (`pwsh` per hook invocation) or a repeated scan of the hook tree, not inherent cost. This is unverified; profile before changing anything.
- The lane finding is either wrong tags or file-name suffixes on unit tests, or a CI unit filter that does not exclude the integration lane of `config/test-execution-policy.json`. `TestCadenceDiagnostic.Tests.ps1` appearing in the list suggests a tag or classifier mismatch rather than a real integration test. One file (`codex-pretooluse-integration.Tests.ps1`) is in both lists.
- Earlier precedent: a multi-hour pytest run was traced by JUnit timings and cProfile to a per-validation registry rebuild.

## Proposed Fix / Validation Ideas

- [ ] Profile the three slowest files (per-`It` timings, process-start counts) and remove the repeated cost; do not shard or reorder as the fix.
- [ ] For each lane file, decide whether it is an integration test (keep the lane and exclude it from the CI unit jobs) or a unit test (correct its tag or name), and record the decision per file.
- [ ] Unit coverage areas: unchanged behavior of each edited test file; no test-order dependence introduced.
- [ ] Validation: `Invoke-TestCadence.ps1 diagnose -Suite pester` against the first green `CI` push run on `main` after the fix reports `OUTLIERS_OK` and `LANES_OK`, and `resolve` reports the measured tier.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
