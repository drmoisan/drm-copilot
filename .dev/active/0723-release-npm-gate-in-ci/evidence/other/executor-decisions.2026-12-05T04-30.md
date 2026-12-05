# Executor decisions (autonomous mode, resumed run)

Timestamp: 2026-12-05T04-30
Plan: .dev/active/0723-release-npm-gate-in-ci/plan.2026-12-04T07-03.md
Earlier decisions: evidence/other/executor-decisions.2026-12-04T13-23.md (ED1, ED2), unchanged.

## ED3 - Run-existence budget observed by behavior (P3-T2)

- Plan text: rewrite `Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1` with "Its asserting that each pushed tag reaches `Wait-ForWorkflowRun` with `IntervalSeconds` 10 and `MaxAttempts` 18".
- Observation: spec R6.7 has the call site use the default budget of `Wait-ForWorkflowRun`, so the call passes neither parameter. A Pester `ParameterFilter` on a mocked `Wait-ForWorkflowRun` does not see unbound default values; the first run of the drafted It recorded zero matching calls although both calls were made.
- Decision (recommended option): keep the call site on the default budget, as the spec states, and assert the budget by behavior. The It runs the real `Wait-ForWorkflowRun` with `Invoke-GhExe` mocked to list no run, and asserts 18 run listings for each tag's workflow (`publish-mcp-npm.yml` and `publish-extension.yml`) and 34 calls of `Invoke-Sleep`, all with 10 seconds (17 per tag). Changing the budget at either the call site or the function default fails the It. The other two Its are unchanged.

## ED4 - Empty seam output in the HEAD read (P3-T2)

- Observation: with a git seam that returns no output, `([string](@() | Select-Object -First 1)).Trim()` throws, because the cast of an empty pipeline result stays `$null`. The existing `Invoke-ReleaseTagPush.Tests.ps1` Its return empty output for every git call.
- Decision: the HEAD and local-tag reads use string concatenation (`'' + ...`) before `.Trim()`, which yields an empty string for empty output. Behavior for non-empty output is unchanged.
