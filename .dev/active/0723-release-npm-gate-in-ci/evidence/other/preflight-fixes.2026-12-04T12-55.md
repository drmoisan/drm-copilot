# Preflight Fixes (Round 2)

Timestamp: 2026-12-04T12-55
Plan: .dev/active/0723-release-npm-gate-in-ci/plan.2026-12-04T07-03.md
Signal: PREFLIGHT: ALL CLEAR (fixes below are made in task text and preamble only; no task added, removed, or reordered)
Prior record: .dev/active/0723-release-npm-gate-in-ci/evidence/other/preflight-fixes.2026-12-04T12-38.md (unchanged)

## Round-1 Defect Verification

1. Coverage of the trimmed `scripts/dev-tools/Invoke-ReleaseVerification.ps1`: resolved. Decision D4 and [P4-T1] give `Invoke-GhExe`, `Invoke-NpmExe`, and `Invoke-Sleep` real-body Its; `Test-NpmVersionResolved` (both branches), `Wait-ForWorkflowRun` (found, later attempt, exhaustion, `databaseId` fallback), and `ConvertFrom-JsonSafely` (whitespace and malformed cases, plus the parse path through check (a)) are driven by retained and moved Its. No line of the trimmed library is left without a test. The real-body design was probed in SCRATCH under `Set-StrictMode -Version Latest`: `& 'Write-Output' @args 2>&1` returns the arguments with no process start, `[int](Get-Variable -Name LASTEXITCODE -Scope Global -ValueOnly -ErrorAction Ignore)` yields an `Int32`, a first-line `npm view` seam called with `Write-Output` returns the first argument, and a `Write-Host` call captured with `6>&1` yields exactly one record with the written text. The assembled sleep-cmdlet name passes `.claude/hooks/check-powershell-test-purity.ps1`, whose pattern list forbids only the literal.
2. Recovery literal for AC11: resolved. `git grep -c -F` confirms that "re-run the failed job", "does not wait for npm", and `Wait-PinnedMcpServerVersion` are absent from `README.md`, `extensions/drm-copilot/PUBLISHING.md`, and `.vscode/tasks.json` today (exit 1), so the [P5-T1] checks can fail. The cited headings `### npm publish release procedure`, `### VS Code extension release procedure`, `## CI/CD`, and the task label `Release: Push Release Tags (post-merge)` exist.
3. Gate-step boundary Its: resolved. [P2-T3] carries the no-`continue-on-error` It and the triggers-pin It; the existing `on:` block of `.github/workflows/publish-extension.yml` holds exactly the pinned triggers.

## Fixes

1. Inputs, Terms, and Decisions (Decision D4) | inaccurate preamble claim | D4 stated that every executable seam in the three production files has a real-body test. `Invoke-GitExe` in `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` has none in the plan or in the tree. The scope is narrowed to the gate script and the verification library, and the text states that the unchanged two-line `Invoke-GitExe` body stays uncovered, as in the baseline. Coverage of that file stays above 85% because the rest is driven through mocked seams. No task or assertion changes.
2. Pre-Mortem (Coverage) | inaccurate preamble claim | Same correction: the uncovered lines are the gate entry block and the `Invoke-GitExe` body.
3. [P1-T1] | missing discriminating row for owned behavior | The two-entry case now uses equal pinned values, as R1.4 ("regardless of whether the values agree") requires. A two-entry case with differing values does not fail an implementation that reports only disagreeing pins. Classification: trivial, owned-behavior test-row refinement inside the same task and the same cited spec rule, on the #1016 and #1233 preflight precedent.
4. [P2-T1] | missing test row for owned behavior | The R4.2 Its now also assert the exact-version operand `@danmoisan/drm-copilot-mcp@$version` in the `check-published` step. R4.2 names the operand, and no planned It would fail for a bare-package query. Classification: trivial, owned-behavior test row, same precedent.
5. [P3-T1] | missing discriminating row for owned behavior | The `RUN_NOT_FOUND:` case is also asserted on the fresh path, with `NO_RUN` for `mcp-server-v<ver>` only and `v<ver>` found. R6.7 states "Return 0 only when every pushed tag's run was found", and the single resume-path case pushes one tag, so an implementation that checked only the last run would pass it. The fail-before list names both cases; against the unchanged script both fail because the message lacks `RUN_NOT_FOUND:`. Classification: trivial, owned-behavior test row, same precedent.
6. [P4-T1] | missing test row for owned behavior | The check (a) found cases now also assert that the `--json` argument equals `databaseId,headBranch,status,conclusion,url`. R6.8 names the field list. Because the fixtures carry `url` whether the field is requested or not, no planned It would fail if `url` were omitted from the request. Classification: trivial, owned-behavior test row, same precedent.

## Validators

- MCP `validate_orchestration_artifacts` (plan): ok before the fixes; re-run after the fixes (see the preflight return).
- `env -u VIRTUAL_ENV poetry -C <worktree> run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>`: passed before the fixes; re-run after the fixes (see the preflight return).
