# bats-baseline

Timestamp: 2026-12-05T04-22
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh bats --coverage (run from a git-archive export of HEAD 5e6d95b1 initialized as a standalone repository under SCRATCH, because WSL git cannot follow the linked-worktree .git pointer)
EXIT_CODE: 0
Output Summary:
- plan 1..803; bats exit 0 through shell-qc.sh; 0 'not ok' lines; last result 'ok 803'. Some TAP lines are interleaved with traced stderr in the captured log, so 507 'ok N' lines are intact; the bats exit status 0 with zero 'not ok' lines establishes 803 passed, 0 failed
- pre-existing failures: none
- repo-wide bash line coverage printed by the run: 'Bash coverage (lines): 95.0%' (cov.xml lines-covered=3460 lines-valid=3643)
- .claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_dirt_lib.sh: kcov line-rate 0.942 (162 of 172 lines)
- .claude/skills/cleanup-merged-worktrees/scripts/cleanup-worktrees.sh: kcov line-rate 0.977 (42 of 43 lines)
- source: artifacts/pester/kcov/cov.xml of that run
- bats warnings BW01 (run exit 127 without run -127) are pre-existing warnings, not failures
