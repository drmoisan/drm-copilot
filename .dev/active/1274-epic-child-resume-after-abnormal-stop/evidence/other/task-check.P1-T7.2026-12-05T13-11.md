# Task Check P1-T7

Timestamp: 2026-12-05T13-11
Plan: remediation-plan.2026-12-05T11-32.md
Command: sh SCRATCH/issue-1274-sel.sh p1t7-before tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1 (after the test edit, before the skill edit); then sh SCRATCH/issue-1274-tc.sh p1t7r SCRATCH/issue-1274-p1t6-mirror.txt SCRATCH/issue-1274-p1t7-static.txt -- <pester selection> -- tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py (both through `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>`; pytest through the launcher with VIRTUAL_ENV unset)
EXIT_CODE: 0
Output Summary:

- Changed files: `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1` (rows `SKILL-ARCHIVE [<file>]` for both skill copies, heading `## After the Commit`, tokens `move it to` and `artifacts/orchestration/handoff/`; new It 'CWR <Case> holds no copy instruction in After the Commit' over `SKILL-NOCOPY [<file>]`; both case sets in the `CaseCount` list), `.claude/skills/child-worktree-recovery/SKILL.md` and its bundle copy (`## After the Commit` first bullet: "copy it to" changed to "move it to", rest unchanged).
- Fail-before (test edit only, skill unedited): launcher exit 1, `Invoke-PoshQCParallelTest: workers=1; wall-clock=118.75s; exit code=1`; 75 passed, 4 failed. Failing rows by name: `CWR SKILL-ARCHIVE [.claude/skills/child-worktree-recovery/SKILL.md] holds every token`, `CWR SKILL-ARCHIVE [extensions/drm-copilot/resources/claude-customizations/.claude/skills/child-worktree-recovery/SKILL.md] holds every token`, `CWR SKILL-NOCOPY [.claude/skills/child-worktree-recovery/SKILL.md] holds no copy instruction in After the Commit`, `CWR SKILL-NOCOPY [extensions/drm-copilot/resources/claude-customizations/.claude/skills/child-worktree-recovery/SKILL.md] holds no copy instruction in After the Commit`.
- Bundle parity after the skill edit: `git hash-object` equal for the two copies (`b2b31ce9d23d0844ecc3e7aeca66f9a77dea26d5`).
- Static: formatter drift 0, PSScriptAnalyzer 0 findings on the test file (exit 0). Logical lines of the test file: 270.
- Selection rule: the contract suite that reads the skill, the two wording sweeps over mirrored skills, and the bundle contract test.
- Pass-after: launcher exit 0, `Invoke-PoshQCParallelTest: workers=3; wall-clock=137.63s; exit code=0`; merged JUnit 372 passed, 0 failed (contract suite 79 passed, 0 failed). Pytest `test_push_down_claude_resource_contracts.py`: exit 0, `14 passed`.
- This is a task check, not a gate.
