# Release Preconditions (runbook step 1)

Timestamp: 2026-12-09T17:43Z
Performed by: main-session agent, read-only queries. No publish, tag, deprecation, or token action.

| Condition | Command | Result |
| --- | --- | --- |
| `main` contains the rename merge | `git merge-base --is-ancestor 18eda70ab origin/main` | Exit 0. The rename integration pull request #1282 merged as `18eda70ab`; `origin/main` is at `fe7e9c3c1` (records pull request #1283). |
| CI green on `main` | `gh run list --branch main --event push --limit 3` | `CI` success on `18eda70ab` (run 48329208600) and on `fe7e9c3c1`. |
| npm name unclaimed | `npm view @danmoisan/drm-harness-mcp version` | `E404 Not Found`. |
| Marketplace name unclaimed | HTTP GET of the Marketplace item page for `DanMoisan.drm-harness` | HTTP 404. Control: the page for `DanMoisan.drm-copilot` returns HTTP 200. |
| Repository visibility | `gh repo view --json visibility` | `PUBLIC`. |
| Issue #723 | `gh issue view 723 --json state,stateReason,closedAt` | `CLOSED`, `COMPLETED`, 2026-12-05T07:57:32Z. |
| Issue #724 | `gh issue view 724 --json state,stateReason,closedAt` | `CLOSED`, `COMPLETED`, 2026-12-03T21:18:12Z. |

Outcome: every step 1 precondition holds. Step 2 (owner npm bootstrap) may proceed.
