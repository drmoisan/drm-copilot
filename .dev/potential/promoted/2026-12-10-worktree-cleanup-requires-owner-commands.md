# worktree-cleanup-requires-owner-commands (Issue #1298)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1298-worktree-cleanup-requires-owner-commands/ (Issue #1298)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1298
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1298
- Last Updated: 2026-12-10
## Summary

After a parallel run and a standalone feature run had both merged, four separate defects left worktrees behind. The owner removed each one by hand, with `git worktree remove --force --force` or a long-path delete, because the removal hooks and run rules block every agent path. No run can finish its cleanup unattended.

- **A.** Worktrees created during planning are never registered for cleanup.
- **B.** Agent worktree locks outlive the agent.
- **C.** Standalone feature runs have no authorized worktree-removal path.
- **D.** Worktrees cannot be deleted on Windows because of path length.

## Environment

- OS/version: Windows 11 (defect D); defects A to C on any OS
- Python version: not applicable
- Command/flags used: parallel-run closing; `git worktree remove <path>` after a standalone run merged
- Data source or fixture: a parallel run with a re-plan and a preparation worktree; a standalone feature run with a sibling worktree; a worktree holding about 22,000 untracked archive files

## Steps to Reproduce

1. **Defect A:** run `/parallel-plan`, with the planner creating a re-plan worktree on a `replan/<item-branch>` branch and a detached-HEAD preparation worktree. Run the parallel run to closing.
2. **Defect B:** let an agent-isolated worktree finish its agent, then run `git worktree remove <path>` without force.
3. **Defect C:** merge the pull request of a standalone feature run, then remove its sibling worktree with `git worktree remove <path>`.
4. **Defect D:** on Windows, remove a worktree whose paths exceed 260 characters. Examples:
   - an item worktree under `.claude/worktrees/agent-<id>/`;
   - a sibling worktree with an untracked `artifacts/drm-copilot-harness/.dev/archive/<long feature slug>/evidence/...` tree.

## Expected Behavior

- **A.** Every worktree a planner or orchestrator creates is recorded when it is created, for example in a `scratch_worktrees[]` list on the run checkpoint, so run closing can remove it under the run's authorization.
- **B.** A worktree whose locking agent has finished can be removed without force.
- **C.** A standalone run can remove its own worktree once its checkpoint records that the PR merged: `pr_gate.pr_number` is merged, and the merge commit is an ancestor of `origin/main`.
- **D.** Worktree removal succeeds on Windows.

## Actual Behavior

- **A.** Neither planning worktree appears in any item record of the run manifest or the parallel checkpoint. At run closing the coordinator removed the item worktrees, but the worktree-removal hook denied the two planning worktrees, because no checkpoint links them to the run.
- **B.** Agent-isolated worktrees are locked with the reason `claude agent <agent-id> (pid <n>)`, and the lock remains after the agent finishes. `git worktree remove` then needs `--force --force`, which the run rules forbid ("remove without force"), so cleanup stalls.
- **C.** The removal gate accepts authorization only from an epic or parallel checkpoint, so `git worktree remove` was blocked. Every standalone run leaves a worktree that only the owner can remove.
- **D.** `git worktree remove` failed with `error: failed to delete '<worktree>': Filename too long`. Git unregistered both worktrees but left their folders on disk. Deleting them needed a `\\?\` long-path delete, which no agent rule provides.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: `error: failed to delete '<worktree>': Filename too long`
- Snippet: lock reason `claude agent <agent-id> (pid <n>)`

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

- The removal gate ties authorization to an epic or parallel checkpoint record of the worktree. Worktrees created outside an item record (A) and worktrees of standalone runs (C) have no such record.
- Agent locks are never released on completion (B).
- Harness worktrees do not set `core.longpaths`, and the removal path has no long-path fallback (D).
- Related: #1296, records-only changes blocked by gates. It is the same class of defect: an unattended run needing owner commands.

## Proposed Fix / Validation Ideas

- [ ] **A.** Record each worktree's path and branch when it is created; have the removal gate accept any recorded worktree; have run closing iterate over the recorded worktrees.
- [ ] **B.** Unlock with `git worktree unlock` when an agent completes. Alternatively, at run closing, unlock a worktree whose lock names a pid that is no longer running and an agent the checkpoint records as finished, then remove it without force.
- [ ] **C.** Extend the removal gate with a standalone condition that mirrors the green-CI standalone merge condition:
  - exactly one live worktree's checkpoint records the PR;
  - the PR is confirmed merged;
  - the target path is that worktree.
- [ ] **D.** Set `core.longpaths=true` for worktrees the harness creates. When git reports `Filename too long`, after git has unregistered the worktree, fall back to a long-path-aware delete (`Remove-Item -LiteralPath '\\?\<path>' -Recurse`). Consider shorter worktree roots and archive folder names.
- [ ] **Acceptance criteria:**
  - A parallel run's closing step removes every worktree created by its planner and orchestrators, without owner action.
  - A finished agent's worktree can be removed without `--force`.
  - A standalone feature run removes its own worktree after its PR is confirmed merged.
  - Worktree removal succeeds on Windows when paths exceed 260 characters.
  - No cleanup step requires the owner to run a git or filesystem command by hand.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
