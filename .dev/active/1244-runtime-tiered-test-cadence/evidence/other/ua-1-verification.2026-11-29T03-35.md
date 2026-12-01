# UA-1 Verification (P0-T10; #1246 UA-1, PD-7, AC-27)

Timestamp: 2026-11-29T03-35
Command: static read of extensions/drm-copilot/src/mcp-handlers/collect-context-handlers.ts, extensions/drm-copilot/src/lib/pr-context/pr-context-service-call.ts, extensions/drm-copilot/src/lib/pr-context/collector-core.ts, extensions/drm-copilot/src/lib/pr-context/autoclose.ts, and the `currentPr` method of extensions/drm-copilot/src/lib/pr-context/gh-client-core.ts
EXIT_CODE: 0
Output Summary:
- UA-1: CONFIRMED
- Plan record: AC-27

## Symbol Citations

- `collectPrContextServiceCall` (pr-context-service-call.ts) calls `collectAndWrite` with the requested `base` and the optional `targetRef` head, verifies both written artifacts, and throws only when `classifyPrContextDiffState` reports a diff state other than `populated` (unresolved merge base, head, or an empty diff). No branch of it requires a pull request.
- `collectPrContext` (collector-core.ts) builds the git client, then `GhClient`; `gh.ensureAvailable()` failure sets `ghAvailable` false and continues. `gh.currentPr()` returns `PullRequestDetails | null`, and the `currentPr === null` branch yields the verified-closing reason `None (no PR exists yet for this branch)`; the run continues.
- `currentPr` (gh-client-core.ts, `GhClient`) returns the current branch's PR details or `null` when unavailable; `runGh` runs `gh` with `allowError: true`, so a branch with no open pull request does not throw.
- Diff selection in `collectPrContext` uses `contextResult.mergeBase` and `contextResult.headSha` (`git.diffRange` with `--name-status` and `--numstat`); it reads no pull request number.
- `buildIssuesToAutocloseSection` and `selectPendingPrimary` (autoclose.ts) work from verified closing issues (empty without a PR) and the feature-document pending primary; they render a `None (...)` body when nothing is verified and raise no error.

## Outcome

`collect_pr_context` runs against a branch with no open pull request, computing the diff from the merge base of the requested base and the head. The routing-contract waiver therefore covers only the `pr-author` receipt (#1246 spec routing-contract item). DEC-14 contingency: not triggered; no non-blocking deviation is recorded, and the conditional branch of P4-T1 to P4-T3 is not authorized. The P4-T1 corpus floor is 10 cases.
