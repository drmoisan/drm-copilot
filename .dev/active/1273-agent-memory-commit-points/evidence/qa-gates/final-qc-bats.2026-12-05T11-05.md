# final-qc-bats

Timestamp: 2026-12-05T11-05
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh bats --coverage (run from SCRATCH/p7bats/repo, a git-archive export of the worktree's working tree initialized as a standalone repository, because WSL git cannot follow the linked-worktree .git pointer)
EXIT_CODE: 0
Output Summary:
- Pass type: full
- Tier: CURRENT
- Restart reason: none for bats; this is its first final run (the final Pester restart changed only a Pester test file, which the export includes).
- Trigger files: none
- Duration seconds: 341 (including the machine test-lock queue)
- Result: exit 0; plan 1..815; 0 'not ok' lines; last result 'ok 815' (P0-T5: 803; the 12 added cases are the P4 agent-memory, classify, content-locations, dirt-clear, and preserve cases); failures beyond the P0-T5 list: none.
- Repo-wide bash line coverage printed by the run: 'Bash coverage (lines): 95.0%' (cov.xml lines-covered=3507 lines-valid=3691; P0-T5: 95.0%, 3460 of 3643).
- Per-file kcov line-rate (P0-T5 in parentheses): .claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_memory_lib.sh 0.972 (new file, at or above 0.85); cleanup_worktrees_dirt_lib.sh 0.945 (0.942); cleanup-worktrees.sh 0.977 (0.977).
- Source: artifacts/pester/kcov/cov.xml of this run (inside the export).
