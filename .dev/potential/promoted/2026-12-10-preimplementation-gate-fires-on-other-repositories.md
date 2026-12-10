# preimplementation-gate-fires-on-other-repositories (Issue #1292)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1292-preimplementation-gate-fires-on-other-repositories/ (Issue #1292)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1292
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1292
- Last Updated: 2026-12-10
## Summary

The PreToolUse Bash pre-implementation gate blocks implementation git commands whenever the session root has no ready orchestration checkpoint, even when the command targets a different repository (`git -C <other repository> add`). It also blocks `git commit-tree`, which changes neither the index nor the worktree.

## Environment

- OS/version: any
- Python version: not applicable
- Command/flags used: `git -C <path to a separate private repository> add -- .gitignore manifest.json`; `git commit-tree` in the session repository
- Data source or fixture: a session rooted in the tool repository with no ready orchestration checkpoint

## Steps to Reproduce

1. Start a session in the tool repository with no ready orchestration checkpoint.
2. Run `git -C <path to another repository> add -- <file>`.
3. Run `git commit-tree` in the session repository.

## Expected Behavior

- The gate applies only to commands whose resolved repository is the session repository or one of its worktrees.
- Plumbing commands that do not touch the worktree or the index, such as `commit-tree`, are not treated as implementation, or are scoped separately.

## Actual Behavior

- Both commands were blocked with `PREIMPLEMENTATION_GATE_BLOCKED`.
- The owner had to run them by hand.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: `PREIMPLEMENTATION_GATE_BLOCKED` for a `git -C` command aimed at another repository.

## Impact / Severity

- [ ] Blocker
- [ ] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

The gate matches the command text and does not resolve which repository the command targets.

## Proposed Fix / Validation Ideas

- [ ] Resolve the target repository from `-C` or `--git-dir`, as `validate-bash` already does for `cd`, and exit early when it is outside the session repository and its worktrees.
- [ ] Classify `git commit-tree` and similar plumbing commands separately from implementation commands.
- [ ] Add hook tests for both cases.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
