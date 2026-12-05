# Phase Gate P1 (issue #1274)

- Timestamp (UTC): 2026-12-05T06-05
- Branch: bug/epic-child-resume-1274
- Head at gate: b261a72dd

## Stages

| Stage | Command | Exit | Findings |
|---|---|---|---|
| 1 Format | Invoke-Formatter check over the 8 Phase 1 test files (SCRATCH static script) | 0 | 0 drift |
| 2 Lint | Invoke-ScriptAnalyzer with the repository settings over the 8 Phase 1 test files | 0 | 0 |
| 3 Type check | not applicable to PowerShell | n/a | n/a |
| 4 Architecture | no boundary check covers these test files | n/a | n/a |
| 5 Unit | sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the 8 Phase 1 test files> | 1 (expected failures only) | below |
| 6 Contract | no schema surface changed in Phase 1 | n/a | n/a |

## Unit Stage Per Shard

| Shard | Summary |
|---|---|
| 1 | Tests Passed: 56, Failed: 5, Skipped: 0, Inconclusive: 0, NotRun: 0 |
| 2 | Tests Passed: 0, Failed: 37, Skipped: 0, Inconclusive: 0, NotRun: 0 |
| 3 | Tests Passed: 1, Failed: 19, Skipped: 0, Inconclusive: 0, NotRun: 0 |
| 4 | Tests Passed: 0, Failed: 29, Skipped: 0, Inconclusive: 0, NotRun: 0 |
| 5 | Tests Passed: 0, Failed: 42, Skipped: 0, Inconclusive: 0, NotRun: 0 |
| 6 | Tests Passed: 0, Failed: 8, Skipped: 0, Inconclusive: 0, NotRun: 0 |
| 7 | Tests Passed: 16, Failed: 55, Skipped: 0, Inconclusive: 0, NotRun: 0 |
| 8 | Tests Passed: 21, Failed: 2, Skipped: 0, Inconclusive: 0, NotRun: 0 |

Each shard holds one Phase 1 test file. Every failure below is an expected failure that its task states; no unexpected failure occurred.

## Expected Failures By Name

### Shard 1

- branch-labelled child seam (issue #1274).builds the branch label and canonical issue prompt when -Branch is non-empty
- branch-labelled child seam (issue #1274).builds the canonical issue prompt alone when -Branch is empty
- branch-labelled child seam (issue #1274).resolves the branch worktree among duplicate issue checkpoints with a branch label
- branch-labelled child seam (issue #1274).passes the record branch_name of epic records to the child seam
- branch-labelled child seam (issue #1274).passes the record branch_name of parallel records to the child seam

### Shard 2

Container failure in `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1` (BeforeAll); cause:

    CommandNotFoundException: The term '.claude/hooks/hook-epic-bound-child.ps1' is not recognized as a name of a cmdlet, function, script file, or executable program.
    Check the spelling of the name, or if a path was included, verify that the path is correct and try again.

Every discovered row of the container failed; the It blocks of the file are:

- baseline mock interception probe
- allows the exact commit with <Form>
- allows a receipt aged exactly 60 minutes
- denies <Label> with CHILD_RECOVERY_<Code>
- reports NotApplicable for <Label>
- allows the exact receipt add for <Caller>
- appends the RL-10 suffix to the unchanged deny text
- keeps the unchanged deny text without suffix for an unrecorded branch
- keeps the unchanged deny text without suffix for a Write or Edit leg
- leaves a parallel coordinator root unaffected

### Shard 3

- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).allows a bound Edit against a ready child checkpoint
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).allows a bound git -C add
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).denies a bound Edit with the single-feature text when the child checkpoint is not ready
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for an unbound caller
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for no agent_id
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for a branch that is not recorded
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for merge_status not_started
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for merge_status merged
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for merge_status worktree_removed
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for merge_status blocked_conflict_loop_limit
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for an issue mismatch
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for two branch labels
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for two targets
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for a relative -C selector
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for git without -C
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).keeps the unchanged deny text for a classified non-git segment
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).does not call the prompt seam when the verdict is not target-mixed
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).does not call the prompt seam when agent_id is absent
- enforce-orchestration-preimplementation-gate.ps1 bound-child step-aside (issue #1274).leaves a parallel coordinator root unaffected

### Shard 4

Container failure in `tests/scripts/claude-hooks/hook-epic-bound-child.Tests.ps1` (BeforeAll); cause:

    CommandNotFoundException: The term '.claude/hooks/hook-epic-bound-child.ps1' is not recognized as a name of a cmdlet, function, script file, or executable program.
    Check the spelling of the name, or if a path was included, verify that the path is correct and try again.

Every discovered row of the container failed; the It blocks of the file are:

- baseline mock interception probe
- admits a bound subagent whose single target lies in the recorded child worktree with merge_status <Status>
- refuses with Failure <Failure> (<Label>)
- does not read the transcript when <Label>
- derives the subagent transcript path for <Label>
- keeps the transcript path body equal to Get-OwnerDirectiveSubagentTranscriptPath

### Shard 5

Container failure in `tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1` (BeforeAll); cause:

    FileNotFoundException: The specified module '.claude/lib/child-recovery/ChildWorktreeRecovery.psm1' was not loaded because no valid module file was found in any module directory.
    at <ScriptBlock>, tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1:17

Every discovered row of the container failed; the It blocks of the file are:

- fails with <Code> when <Label>
- falls back to the parallel checkpoint items[] when no epic checkpoint exists
- never reads worktree_path and resolves the worktree by branch with FailClosedOnIdentity
- lists the child worktree through the git seam when the resolver asks for the worktree list
- lists <Label>
- reports CHILD_RECOVERY_NOTHING_TO_COMMIT with exit 4 for a clean worktree
- calls git status with --porcelain=v1, -z, and --untracked-files=all and without --ignored
- reports <Id> for its host token
- allows the e-mail address <Label>
- returns exit 3 without writing a receipt and never prints the matched text
- does not scan a deleted path
- keeps the host-token pattern ids equal to preserve_scan_host_tokens
- writes a schema_version 1 receipt with no absolute path
- records paths_sha256 as the SHA-256 of the paths joined by a line feed
- overwrites an earlier receipt for the same issue
- writes a wip( subject naming the issue
- writes a message body naming the branch, the HEAD SHA, and the relative receipt path
- prints the add, commit, and push commands in order

### Shard 6

Container failure in `tests/scripts/claude-lib/child-recovery/Invoke-ChildWorktreeRecovery.Tests.ps1` (BeforeAll); cause:

    CommandNotFoundException: The term '.claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1' is not recognized as a name of a cmdlet, function, script file, or executable program.
    Check the spelling of the name, or if a path was included, verify that the path is correct and try again.

Every discovered row of the container failed; the It blocks of the file are:

- maps <Outcome> to exit <Code>
- maps an unexpected error to exit 1
- binds the real git, file, and clock seams to Invoke-ChildRecoveryPlan
- binds a clock seam that returns UTC time
- binds a file reader that returns null for an absent path

### Shard 7

- child worktree resume and recovery text (issue #1274).CWR SKILL [.claude/skills/child-worktree-recovery/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR SKILL [extensions/drm-copilot/resources/claude-customizations/.claude/skills/child-worktree-recovery/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR RUN [.claude/skills/epic-run/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR RUN [extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-run/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR PARALLEL [.claude/skills/parallel-orchestrate/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR PARALLEL [extensions/drm-copilot/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR CADENCE [.claude/skills/orchestrate/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR DENIAL [.claude/skills/orchestrate/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR CADENCE [extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR DENIAL [extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR CADENCE [.agents/skills/orchestrate/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR DENIAL [.agents/skills/orchestrate/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR CADENCE [extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/orchestrate/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR DENIAL [extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/orchestrate/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR RULE [.claude/rules/orchestrator-state.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR RULE [extensions/drm-copilot/resources/claude-customizations/.claude/rules/orchestrator-state.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR RULE [.agents/skills/orchestrator-state/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR RULE [extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/orchestrator-state/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [.claude/agents/atomic-executor.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-executor.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [.codex/agents/atomic-executor.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [.codex/agents/atomic-executor-c1.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c1.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [.codex/agents/atomic-executor-c2.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c2.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [.codex/agents/atomic-executor-c3.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [.codex/agents/atomic-executor-c3-elevated.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3-elevated.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [.codex/agents/atomic-executor-c4.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR EXECUTOR [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c4.toml] holds every token
- child worktree resume and recovery text (issue #1274).CWR BRIEF-TEST [.claude/skills/execution-environment/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR BRIEF-TEST [extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR BRIEF-TEST [.agents/skills/execution-environment/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR BRIEF-TEST [extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md] holds every token
- child worktree resume and recovery text (issue #1274).CWR ORDER [.claude/agents/atomic-executor.md] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-executor.md] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [.codex/agents/atomic-executor.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [.codex/agents/atomic-executor-c1.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c1.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [.codex/agents/atomic-executor-c2.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c2.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [.codex/agents/atomic-executor-c3.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [.codex/agents/atomic-executor-c3-elevated.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3-elevated.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [.codex/agents/atomic-executor-c4.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR ORDER [extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c4.toml] places the task-commit paragraph after the expect-fail paragraph
- child worktree resume and recovery text (issue #1274).CWR BRIEF-BULLET [.claude/skills/execution-environment/SKILL.md] carries the bound-child bullet after the post-fan-in bullet
- child worktree resume and recovery text (issue #1274).CWR BRIEF-BULLET [extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md] carries the bound-child bullet after the post-fan-in bullet
- child worktree resume and recovery text (issue #1274).CWR BRIEF-BULLET [.agents/skills/execution-environment/SKILL.md] carries the bound-child bullet after the post-fan-in bullet
- child worktree resume and recovery text (issue #1274).CWR BRIEF-BULLET [extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md] carries the bound-child bullet after the post-fan-in bullet
- child worktree resume and recovery text (issue #1274).CWR-PRIVACY finds no PD1 to PD4 match in the new files and the #1274 sections

### Shard 8

- Get-EpicProgressBlockage.renders policy_hold with the gate reason and the recovery step
- Get-EpicProgressBlockage.renders policy_hold with the gate reason when recovery is empty
