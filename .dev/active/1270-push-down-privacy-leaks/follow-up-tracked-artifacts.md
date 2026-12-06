# Follow-Up: Tracked Debug Artifacts (Issue #1270)

- Issue: #1270
- Status: out of scope for #1270; recorded as a follow-up. Neither path is edited by this branch.

## Paths

| Path | `git ls-files` status (Phase 0, evidence/baseline/privacy-inventory-baseline.*.md) | Push-down payload |
|---|---|---|
| `testResults.xml` (repository root) | tracked (1 path listed) | no |
| `virtual/` | tracked (16 paths listed) | no |

## Reason for the Follow-Up

The research for #1270 found absolute user-home paths in both locations: test-result output in `testResults.xml` and conversion reports under `virtual/debug-artifacts*/` that name the execute-hard-lock skill path. `.gitignore` names neither path. Neither path is part of the push-down payload (`extensions/drm-copilot/resources/` bundles), so the privacy guard of #1270 does not scan them, and the spec of #1270 lists them as out of scope.

## Recommended Follow-Up

Remove both paths from version control and add ignore rules for them, or replace their content with synthetic values, in a separate change. This record quotes no personal value; the counts above are the only data it carries.
