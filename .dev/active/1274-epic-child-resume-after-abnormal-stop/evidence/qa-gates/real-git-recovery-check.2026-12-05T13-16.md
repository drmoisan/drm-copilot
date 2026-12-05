# Real-Git Recovery Check (P1-T9)

Timestamp: 2026-12-05T13-16
Plan: remediation-plan.2026-12-05T11-32.md
Command: sh SCRATCH/issue-1274-real-git-check.sh (helper SCRATCH/issue-1274-gate-decide.ps1 runs the branch gate as a separate `pwsh -NoProfile -File` process from the coordinator root with a PreToolUse Bash payload that has no `agent_id`)
EXIT_CODE: 0
Output Summary:

Host paths (long and 8.3 spellings) are replaced by `SCRATCH`; commit and HEAD SHAs are replaced by `<sha>`.

## Topology

- Coordinator repository `SCRATCH/real-git/epic coordinator` (folder name contains a space), branch `epic/s-integration`, local `user.name` and `user.email` `noreply@example.invalid`, five committed files (`.gitignore`, `src/staged-gone.ps1`, `src/old.ps1`, `src/unstaged-gone.ps1`, `src/modified.ps1`).
- Epic checkpoint `artifacts/orchestration/epic-orchestrator-state.json`: `route_id` epic, `epic_feature_folder` s, `epic_manifest_path` `.dev/epics/s/epic.md`, `integration_branch` `epic/s-integration`, `epic_issue_num` 900, one `features[]` record (`feature_folder` c-42, `branch_name` `feature/c-42`, `issue_num` 42, `merge_status` `worktree_created`).
- Child worktree `SCRATCH/real-git/child 42` (folder name contains a space) on `feature/c-42`.

## Child Changes and Porcelain

Produced by `git rm` (staged deletion), `git mv` (staged rename), file removal (unstaged deletion), an append (modification), and a new file (untracked).

```text
PORCELAIN_BEFORE  M src/modified.ps1|R  src/new.ps1|src/old.ps1|D  src/staged-gone.ps1| D src/unstaged-gone.ps1|?? src/untracked.ps1|
RD6_ORDER destination-then-source
```

(NUL separators shown as `|`.) The rename entry lists the destination `src/new.ps1` before the source `src/old.ps1`.

## Entry Point

`pwsh -NoProfile -File <branch>/.claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1 -IssueNumber 42` from the coordinator root: exit 0, standard error empty, three printed lines:

```text
git -C 'SCRATCH/real-git/child 42' add -- 'src/modified.ps1' 'src/new.ps1' 'src/unstaged-gone.ps1' 'src/untracked.ps1'
git -C 'SCRATCH/real-git/child 42' commit -F 'SCRATCH/real-git/epic coordinator/artifacts/orchestration/recovery/recovery.issue-42.message.txt'
git -C 'SCRATCH/real-git/child 42' push -u origin feature/c-42
```

- Receipt `paths`: `src/modified.ps1`, `src/new.ps1`, `src/old.ps1`, `src/staged-gone.ps1`, `src/unstaged-gone.ps1`, `src/untracked.ps1`; `add_paths`: `src/modified.ps1`, `src/new.ps1`, `src/unstaged-gone.ps1`, `src/untracked.ps1`; scan `clean`; `message_file` relative.
- The printed add omits the staged deletion `src/staged-gone.ps1` and the rename source `src/old.ps1`; the `-C` value (child root) and the `-F` value (coordinator root) are single-quoted.

## Ordered Steps

| # | Step | Result | Exit code |
|---|---|---|---|
| 1 | Gate decision for the printed add | `allow` | gate 0 |
| 2 | Negative control: raw `git -C <child> add --` of the full path set | `fatal: pathspec 'src/old.ps1' did not match any files` | 128 |
| 3 | Execute the printed add | staged index: the six receipt paths | 0 |
| 4 | Gate decision for an add of the full path set (before the commit) | `deny`, reason contains `CHILD_RECOVERY_PATHS_MISMATCH: the git add operands are not the receipt add_paths` | gate 0 |
| 5 | Gate decision for the printed commit | `allow` | gate 0 |
| 6 | Execute the printed commit | `wip(child-recovery): recover uncommitted child work (#42)`, 5 files changed, rename `src/{old.ps1 => new.ps1}`, two delete modes, one create mode | 0 |

Step 4 deny reason (verbatim, path replaced): `PREIMPLEMENTATION_GATE_BLOCKED: target-mixed: target SCRATCH/real-git/child 42 is not in the epic scope that governs this operation. Implementation operations in epic scope may not also target a worktree outside it. Child recovery leg not applied: CHILD_RECOVERY_PATHS_MISMATCH: the git add operands are not the receipt add_paths`.

## After the Commit

- Child porcelain after the commit: empty (`PORCELAIN_AFTER []`).
- The push line was not run (no remote exists in the scratch repository).

## Run Notes

- A first run at 2026-12-05T13-15 exited 1 on the script's own check `add line lists a final path`: the glob `*staged-gone*` also matched the legitimate add operand `src/unstaged-gone.ps1`. The check was narrowed to the quoted operands `'src/staged-gone.ps1'` and `'src/old.ps1'`; every other step of that run matched this run (the gate allowed the printed add and commit, the full-set add was denied with `CHILD_RECOVERY_PATHS_MISMATCH`, the raw full-set add exited 128, the printed add and commit exited 0, and the child porcelain was empty). The scratch repositories are rebuilt from scratch on every run.
