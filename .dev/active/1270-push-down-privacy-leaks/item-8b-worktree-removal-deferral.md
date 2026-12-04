# Item 8(b) Deferral: Removing an Unrecorded Worktree (Issue #1270)

- Issue: #1270
- Item: 8(b), `git worktree remove` for a worktree that no epic or parallel checkpoint recorded
- Decision: deferred. No allow leg is added to either worktree-removal gate.
- Recorded under autonomous mode with the recommended option of the research.

## Decision

The worktree-removal gates (`.claude/hooks/enforce-parallel-worktree-removal-gate.ps1` and `.claude/hooks/enforce-epic-worktree-removal-gate.ps1`) keep their current decisions. A worktree that no epic or parallel checkpoint recorded is removed through the existing cleanup-manifest route of the `cleanup-merged-worktrees` skill: the skill lists the worktree in `removals[]` of `artifacts/orchestration/cleanup-worktrees-manifest.json`, and the gates authorize the removal from that record. The skill states this route in its `### removals[] record fields` section (this issue).

## Reasons

1. Concurrent clean zero-commit worktree. A worktree that a concurrent session has just created, including an isolated `.claude/worktrees/agent-*` worktree, is clean and has no commits beyond its base. It meets the proposed condition while it is in active use, and `git worktree remove` without `--force` refuses only a dirty or locked worktree, so a new allow leg could remove it.
2. Invisible checkpoint references. Whether any checkpoint references a worktree can be decided only by reading `artifacts/` under every live worktree, because `artifacts/` is gitignored. A reference held in another session's memory or in a checkpoint not yet written is invisible to the gate.
3. Base-ref staleness. "No commits beyond the base" needs a base ref. A stale or missing `origin/<base>` produces a false zero, so the condition can admit a worktree that holds unpublished work.
4. Runtime divergence. Both Claude gates would need the same leg, and Codex has only the epic removal gate and the planner twin, with no parallel removal gate, so the Claude and Codex runtimes would diverge.

## Revisit Conditions

The deferral is revisited when a gate can observe every live session's checkpoint references, when a base ref can be verified as current at decision time, and when the Codex runtime has a parallel removal gate to carry the same leg.
