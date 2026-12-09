# Executor Decisions - Issue #1257, Remediation Cycle 1

Timestamp: 2026-12-07T16-48
Command: none (decision record; append-only)
EXIT_CODE: 0
Output Summary: Deviations and decisions of remediation-plan.2026-12-06T22-05.md known at the resume of execution at [P1-T1].

- D-RC1-1 (P0-T3 and P1-T8, dependency-cruiser): the plan names a dependency-cruiser architecture check. The repository has no `.dependency-cruiser.*` file and no `depcruise` script in the root, extension, or MCP package manifests, so the check does not exist here. It is recorded as not configured, not as passed. Non-blocking. This is the record that static-typescript.2026-12-06T22-21.md cites and that the outage prevented from being written.
- D-RC1-2 (P0-T4, script name): P0-T2 to P0-T4 ran from one scratch script, issue-1257-cycle1-static-other.sh, instead of the script name the plan gives for P0-T4. The tools and target file are those the task names. Non-blocking.
- D-RC1-3 (P1-T5, shellcheck): the baseline SC1091 finding reports that shellcheck was not given the sourced file. `post-create.sh` already carries `# shellcheck source=.devcontainer/lib/workspace.sh`, so the check will run from the worktree root with `-x`, which follows that directive. No check is disabled.
- D-RC1-4 (CR-6, CR-7): both stay UNVERIFIED, pending integration CI, under coordinator-decision-cr6-cr7.2026-12-07T16-39.md. No CI is dispatched.
- D-RC1-5 (preimplementation gate): the gate denied two compound Bash calls that wrote evidence text through heredocs. The first also held a `git add` and returned TARGET_WORKTREE_AMBIGUOUS; the second quoted test commands in its text and returned PREIMPLEMENTATION_GATE_BLOCKED for the session-root checkpoint. Neither call ran. Evidence is written with the Write tool instead, and each git command names the worktree in its own call; the gate evaluated and allowed those. No hook was changed.
