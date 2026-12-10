# semi-linear-branch-commit-and-merge-procedure (Issue #1299)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1299-semi-linear-branch-commit-and-merge-procedure/ (Issue #1299)

- Issue: #1299
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1299
- Last Updated: 2026-12-10
## Problem / Why

Every orchestrated branch has to balance two needs: a readable history on the target branch, and no lost work from uncommitted files left on a worktree that is never committed.

Today the executor commits after each task (#1274), and the merge uses a merge commit. Every work-in-progress commit therefore lands on `main`; one small bug fix produced 16 commits. Steps other than execution are not committed and pushed as they finish.

The owner wants the semi-linear model. Each feature appears on the target branch as one commit on a short side branch that leaves the target and rejoins it at a merge commit. Squash merging was considered and rejected because it removes that branch-and-merge view.

The repository allows merge commits only (`allow_squash_merge: false`, `allow_rebase_merge: false`). That setting stays unchanged.

## Proposed Behavior

**During the run:**

- Commit and push to origin after each orchestration step and after each plan task.
- Execution commit messages follow the pattern `P<phase>T<task> work`, for example `P2T4 work` for phase 2, task 4.

**Before the feature review**, after execution and the final QA loop, so that the review, the pull request, CI, and the merge all see the squashed head:

1. Fetch, then rebase onto `origin/<target>`. The target is `main`, or `epic/<slug>-integration` for an epic child. Resolve any conflicts and continue the rebase non-interactively, for example `git -c core.editor=true rebase --continue`.
2. `git push --force-with-lease origin <branch>`.
3. Squash the branch:
   - Resolve the base with `git merge-base origin/<target> HEAD`. After the rebase it is the tip of `origin/<target>`.
   - Run `git reset --soft <base-sha>` with the literal SHA. The pre-implementation gate rejects `$` in a git command, so `$(...)` cannot be used.
   - Commit immediately with one conventional commit message written by the commit-message agent. A push between the reset and the commit would leave the remote branch equal to the base, without the work.
4. `git push --force-with-lease origin <branch>`.

**After the squash:**

- Run the feature review, then open the pull request.
- Remediation and CI-fix commits after the review stack on the squashed commit without rewriting it.
- After the pull request is open, sync the target branch by merging, never by rebasing or squashing. A rewrite after the review would stale the review gate (`REVIEW_GATE_HEAD_STALE`) and restart CI.
- Merge with `gh pr merge --merge` as today.

**Scope:** feature, bug, parallel-item, and epic-child branches. An epic integration branch is not rebased or squashed: rebasing drops the child merge commits, and squashing would flatten the whole epic into one commit.

## Acceptance Criteria (early draft)

- [ ] Each orchestration step and each plan task ends with a commit and a push to origin. Execution commits use `P<phase>T<task> work`.
- [ ] Before the feature review, the orchestrator rebases onto `origin/<target>`, force-pushes with lease, squashes to one commit with a conventional message, and force-pushes with lease again. A test or fixture shows the remote branch never equals the base between the reset and the commit.
- [ ] The feature review, pull request, CI gate, and merge gate operate on the squashed head. The merge gate passes without `REVIEW_GATE_HEAD_STALE` for a branch squashed before review.
- [ ] After the pull request is open, every target-branch sync is a merge.
- [ ] Epic integration branches are excluded from the rebase and squash.
- [ ] The orchestrate, pr-author, parallel-orchestrate, epic-orchestrate, and atomic-plan-contract skills, the atomic-executor and orchestrator agents, and their sources and mirrors describe the procedure. The rule "resolve conflicts by merging main, never by rebasing" is replaced, for the pre-review step, by this procedure.
- [ ] The resulting history on `main` for a merged item is one squashed commit on a side branch plus a merge commit.

## Constraints & Risks

- Force-pushing rewrites the remote branch. `--force-with-lease` is required, and plain `--force` stays denied by `validate-bash.ps1`.
- A rebase with conflicts must be resolved without an interactive editor, because interactive git is not available to agents.
- The per-task commits remain recoverable on the remote branch until the squash, which preserves the recovery path of #1274 for an abnormal stop.
- Evidence files are append-only. The squash combines commits but must not drop or rewrite evidence content.
- Stage-timing evidence, progress reports, and the child-worktree recovery skill read plan checkboxes and files, not the commit count. Confirm that none depends on per-task commits after the squash.
- Supersedes the owner preference recorded in #1290 (one commit every 50 tasks). #1290 should be updated to this cadence or closed. #1289 (configurable merge method) is not needed for this procedure.
- Sequencing: run after #1296, which also edits the gates, and after the drm-harness rename migration (#1254 and #1286).

## Test Conditions to Consider

- [ ] The merge-gate review check against a branch reviewed after the squash passes. A branch rewritten after review is still denied.
- [ ] A rebase with a conflict is resolved and continued non-interactively.
- [ ] The reset and commit sequence never pushes a branch equal to its base.
- [ ] Epic integration branches are not squashed.
- [ ] Command-text checks accept `git push --force-with-lease`, `git rebase`, and `git reset --soft <literal sha>` in an orchestrated worktree.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/semi-linear-branch-commit-and-merge-procedure/` folder from the template
