# epic-child-resume-after-abnormal-stop (Issue #1274)

- Date captured: 2026-12-04
- Author: repository owner
- Status: Promoted -> .dev/active/1274-epic-child-resume-after-abnormal-stop/ (Issue #1274)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1274
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1274
- Last Updated: 2026-12-05
- Work Mode: full-bug

## Summary

During an epic run, a child orchestrator that stops abnormally (owner pause, API connection failure) leaves uncommitted work in its worktree. No agent can then commit that work or continue the child in that worktree: the pre-implementation gate denies every staging, commit, and code edit with `target-mixed`. Recovery requires the owner to type git commands by hand, or a relaunch of the child in a new isolated worktree with files copied across by ad hoc prompts.

## Environment

- OS/version: Windows, Git Bash; observed in a destination repository running the pushed-down harness.
- Python version: not applicable.
- Command/flags used: `/epic-run` in fast mode, manifest `child_ci: integration_only`.
- Data source or fixture: coordinator session rooted in the main checkout on `epic/<slug>-integration`, holding `artifacts/orchestration/epic-orchestrator-state.json`; children run as `Agent(orchestrator)` with worktree isolation under `.claude/worktrees/agent-<id>`.

## Steps to Reproduce

1. Run an epic with `/epic-run --fast`.
2. Stop a child orchestrator mid-task (owner pause, or a connection failure such as `SELF_SIGNED_CERT_IN_CHAIN` that terminates the epic-orchestrator and the child), leaving modified and untracked files in the child worktree.
3. Resume the child in its existing worktree: the resumed orchestrator is not worktree-isolated and runs from the session root.
4. From the coordinator, run `git -C <absolute child worktree> commit ... --dry-run`, then the same with a relative path.
5. From the coordinator, run `git add .claude/agent-memory/` in the main checkout.
6. Relaunch the child in a new isolated worktree on `<branch>-r1` from the pushed head.

## Expected Behavior

- A child that stopped for any reason can be resumed in its own worktree, on its own branch, with its uncommitted work intact.
- Work a child has completed is not left uncommitted across a task boundary.
- The coordinator has a defined, gated way to commit and push finished work in a child worktree that the epic checkpoint records as its own.
- The orchestrator stop hook resolves exactly one checkpoint per issue.

## Actual Behavior

a. Resume in the existing worktree: the executor's Edit of a test file in the child worktree is denied with `PREIMPLEMENTATION_GATE_BLOCKED: target-mixed ... (outside the governing epic scope)`. The child returns `blocked_reason: preimplementation_gate_target_mixed`, also surfaced as `policy_hold`. Seen for three children.
b. Coordinator commit by absolute path: `PREIMPLEMENTATION_GATE_BLOCKED: target-mixed: target <path> is not in the epic scope that governs this operation. Implementation operations in epic scope may not also target a worktree outside it.` The worktree path was recorded in the epic checkpoint at the time.
c. Same command with a relative path: `PREIMPLEMENTATION_GATE_BLOCKED: target-unresolvable (selector-not-absolute)`.
d. Coordinator staging in the main checkout: `PREIMPLEMENTATION_GATE_BLOCKED: ... the failed readiness predicate is 'merge-in-progress' ... a production path may be staged or edited only while a merge is in progress.`
e. A child relaunched in a new isolated worktree on `<branch>-r1` from the pushed head ran without gate denials and completed. This is the only arrangement that worked (one child confirmed; two more relaunched the same way).
f. After a relaunch, two or three worktrees (preparation, execution, `-r1`) hold an `orchestrator-state.json` for the same issue. The orchestrator stop hook could not choose between them and reported the child as missing its owner directive and its epic link, although the execution checkpoint held both. Workaround: move the out-of-date checkpoint to its handoff folder and record an absolute `worktree_path` in the epic checkpoint.

Stranded work in one occurrence: one child with 73 files (11 modified, 62 untracked) covering three completed plan phases and a half-done task; another with 4 staged review artifacts.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet: `PREIMPLEMENTATION_GATE_BLOCKED: target-mixed: target <path> is not in the epic scope that governs this operation.`

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

Inferred from gate messages and from which arrangements worked; not confirmed from the hook source:

- The gate decides scope from the session root. An agent not launched with worktree isolation inherits the main checkout as root and is treated as an epic-scope actor, for which a child worktree is an outside target.
- Agent worktree isolation always creates a new worktree; an agent cannot be launched attached to an existing one, so a resume cannot be both isolated and in the original worktree.
- Children commit at stage or phase boundaries, not at each task, so an abnormal stop strands everything since the last commit.

Related, filed separately: #1273 (agent memory files under `.claude/agent-memory/` are never committed and are subject to the same gate). Coordinate with that change; do not duplicate it.

## Proposed Fix / Validation Ideas

Suggested fixes, to be chosen and designed in the harness sources:

1. Resume path: let epic-orchestrator relaunch a child attached to its recorded worktree, or have the gate treat an agent whose delegation prompt binds it to a worktree recorded in the epic checkpoint as in scope for that worktree only.
2. Commit cadence: atomic-executor commits after every completed task (work, evidence, plan checkbox, agent memory) and pushes at each phase gate, so an abnormal stop loses at most one task.
3. Coordinator recovery: one gated operation that stages, privacy-scans, commits, and pushes the uncommitted work of a recorded child worktree as a work-in-progress commit, usable on pause and after a crash.
4. Scripted fallback: if relaunch on a new branch remains the recovery method, automate it (create `<branch>-rN` from the pushed head, carry over modified, untracked, and needed ignored files such as the child checkpoint, verify, commit).
5. Checkpoint identity: when a child gains a second worktree, archive the superseded checkpoint automatically and always record `worktree_path` as an absolute path, so the stop hook resolves exactly one checkpoint per issue. Reconcile with the repository rule against absolute paths in committed artifacts.
6. Reporting: map the gate denial to a distinct `blocked_reason`, print the recovery step instead of `policy_hold`, and have the progress report show the real reason.
7. Tests: an interrupted-child scenario (child stopped mid-task with untracked and modified files) covering resume, coordinator commit, and the stop hook with duplicate checkpoints.

Constraints: change harness sources, regenerate the generated surfaces, add no general bypass of the gate, and use no personal data or destination-specific names in examples.

- [x] Unit coverage areas: gate scope resolution for a bound child worktree, coordinator recovery operation, checkpoint archival, blocked_reason mapping.
- [x] Integration scenario to retest: interrupted child resumed in its own worktree; coordinator recovery commit; stop hook with duplicate checkpoints.
- [ ] Manual verification notes

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
