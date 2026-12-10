# configurable-merge-method (Issue #1289)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1289-configurable-merge-method/ (Issue #1289)

- Issue: #1289
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1289
- Last Updated: 2026-12-10
## Problem / Why

There is no supported squash-merge path for parallel, epic, or standalone runs.

- `parallel-orchestrate` step 3 hard-codes `gh pr merge --merge <PR>`.
- The standalone-merge-authorization path of the merge gate consults authorization only for `gh pr merge --merge`.
- An owner directive cannot change the merge method: no honorable directive class covers it, so it is classified `unclassified` and refused.

Observed: the owner asked for a squash merge of a 16-commit item. The coordinator merged it with `--merge`, which put all 16 per-task commits on `main`.

## Proposed Behavior

A repository-level merge method setting (`merge`, `squash`, or `rebase`) that every merge step and the merge gate honor.

## Acceptance Criteria (early draft)

- [ ] A `merge_method` setting exists in `config/orchestration-routing.json` (or the run manifest), with default `merge`.
- [ ] The parallel, epic, and standalone merge steps read the setting and issue the matching `gh pr merge` flag.
- [ ] The merge gate accepts the configured method and denies the others.
- [ ] Merge confirmation works for each method.

## Constraints & Risks

- Merge confirmation already uses `mergeCommit.oid` plus an ancestry check, and both work for a squash merge.
- The default must keep today's behavior for repositories that do not set the value.

## Test Conditions to Consider

- [ ] Merge-gate tests for each method, configured and not configured.
- [ ] Merge-step tests that the issued command carries the configured flag.
- [ ] Merge-confirmation tests for a squash merge commit.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/configurable-merge-method/` folder from the template
