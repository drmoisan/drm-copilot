# agent-memory-left-uncommitted (Issue #1273)

- Date captured: 2026-12-04
- Author: repository owner
- Status: Promoted -> .dev/active/1273-agent-memory-left-uncommitted/ (Issue #1273)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1273
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1273
- Last Updated: 2026-12-04
- Work Mode: full-bug

## Summary

Agent memory notes written under `.claude/agent-memory/<agent>/` are never committed. They accumulate as uncommitted files in coordinator and child checkouts, block worktree cleanup, cannot be staged by a coordinator during an epic run because the pre-implementation gate treats them as production paths, and the owner's instruction to commit them cannot be relayed through the owner-directives skill.

## Environment

- OS/version: any; observed in a destination repository running the pushed-down harness.
- Python version: not applicable.
- Command/flags used: `/epic-plan`, `/epic-run --fast`, manifest `child_ci: integration_only`.
- Data source or fixture: an epic planned and executed end to end.

## Steps to Reproduce

1. Plan an epic with `/epic-plan` and run it with `/epic-run` in fast mode with `child_ci: integration_only`.
2. Inspect `git status` in the coordinator checkout and in each child worktree.
3. Run worktree cleanup on a child worktree recorded as `fanned_in`.
4. In the coordinator checkout during the run, run `git add .claude/agent-memory/`.
5. Give the owner instruction "commit the memories together with the work" and relay it through the owner-directives skill.

## Expected Behavior

Owner rule: agent memory notes are committed together with the work that produced them; when the notes are on a different branch or checkout than the work, they are committed periodically; they are never left as uncommitted files at the end of a stage.

## Actual Behavior

1. After epic planning the coordinator checkout held 21 modified or untracked files under `.claude/agent-memory/`, and each child worktree held its own.
2. Worktree cleanup refuses to remove a `fanned_in` worktree whose only uncommitted changes are `.claude/agent-memory/` files, so preparation worktrees and branches accumulate.
3. `git add .claude/agent-memory/` in the coordinator checkout is denied with `PREIMPLEMENTATION_GATE_BLOCKED: ... the failed readiness predicate is 'merge-in-progress' ... a production path may be staged or edited only while a merge is in progress.`
4. The owner-directives skill has a closed class set with no fitting class, so the instruction is recorded as `unclassified` and refused.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet: `PREIMPLEMENTATION_GATE_BLOCKED: ... the failed readiness predicate is 'merge-in-progress' ... a production path may be staged or edited only while a merge is in progress.`

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

Required design and implementation, in the harness sources (not generated or pushed-down copies):

- a. Child commit point: each orchestrator stage that already commits (research, spec, plan, preflight fixes, task execution, review) includes that worktree's `.claude/agent-memory/` changes in the same commit, in preparation mode and execution.
- b. Coordinator commit point: epic-planner, epic-orchestrator, parallel-planner, and parallel-orchestrator commit the coordinator checkout's `.claude/agent-memory/` changes with each fan-in commit and at each halt or completion, on the integration branch, never directly on the trunk.
- c. Gates: decide whether `.claude/agent-memory/` is a production path. If not, exempt it explicitly in the pre-implementation gate and every other path-classifying hook, with tests. If it stays gated, give the agents in (a) and (b) a defined, tested staging path. No general bypass.
- d. Worktree cleanup: decide what cleanup does when only agent-memory files remain uncommitted in a fanned-in worktree (commit them, carry them to the integration branch, or report them by name) and implement it instead of a bare refusal.
- e. Merge behavior: define how parallel edits to the same memory file (for example an agent's `MEMORY.md` index) combine at fan-in without conflicts or lost entries, and test it. Related prior work: the additive index conflict resolver (`resolve_additive_index_conflicts`, #1248).
- f. Privacy: the commit path runs the destination's privacy scan, when one is configured, on the staged memory files and stops on a finding.
- g. Stop hooks and validators: a completion check fails a stage, or reports by file name, when `.claude/agent-memory/` changes remain uncommitted in the worktree the agent worked in.
- h. Owner directives: state in the owner-directives skill whether a standing repository rule of this kind needs a directive, or is ordinary project instruction for the destination's CLAUDE.md or AGENTS.md.

Deliverables: updated agent definitions, skills, hooks, and tests in the source set; surfaces regenerated through the harness generator; a note in the push-down release notes; and a short statement of what a destination must do with memory files that are already uncommitted when it receives the update.

## Proposed Fix / Validation Ideas

- [x] Unit coverage areas: gate path classification, cleanup disposition for memory-only dirt, memory index merge, privacy-scan stop, completion check.
- [x] Integration scenario to retest: an epic-style fan-in of two child branches that both edit one agent's `MEMORY.md`.
- [ ] Manual verification notes

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
