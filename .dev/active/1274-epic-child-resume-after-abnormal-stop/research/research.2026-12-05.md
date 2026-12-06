# Research: epic child resume after abnormal stop (Issue #1274)

- Issue: #1274
- Branch: `bug/epic-child-resume-1274`
- Base: `origin/main` at the worktree creation commit (orchestrator to confirm the SHA with `git rev-parse`).
- Researcher tool limits: Read, Grep, Glob, WebFetch, Write. Every fact that needs `git show`, `git log`, or `gh` is marked "orchestrator to confirm".
- Citations name files, functions, and headings; no line numbers.

## 1. Root Cause (confirmed, with one correction)

### 1.1 Where each denial comes from

All three denials of Actual Behavior a to d are produced by the epic-scope pre-check of the Claude preimplementation gate, which runs before the single-feature path.

- Call order. `Invoke-OrchestrationPreimplementationGateDecision` in `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` classifies the call (`Test-ImplementationPath` for Write/Edit, `Test-ImplementationCommand` for Bash), then, for every path or command leg, calls `Get-OrchestrationEpicScopeDecision` (`.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1`). A non-null result is returned immediately; only a null result reaches the single-feature path (`Read-OrchestrationGateCheckpoint`, `Test-OrchestrationReady`, and the cleanup, bookkeeping, docs-estate, parallel-records, and release legs).
- Session root. `Get-OrchestrationEpicScopeDecision` takes the session root from `(Get-Location).Path`, the hook process location. For a non-isolated agent this is the main session's working directory, here the main checkout on `epic/<slug>-integration`.
- Per-segment targets. `Get-OrchestrationCommandTarget` (`enforce-orchestration-preimplementation-gate-targets.ps1`, rules R0 to R7) resolves every path and command segment: an absolute path is its own target; a relative path, a non-git segment, and a git segment without `-C` target the session root; a git `-C` value must be absolute, backslash-free, and free of `.`/`..` segments (`Get-OrchestrationGitSelectorTarget`).
- Verdict. `Resolve-OrchestrationEpicTargetVerdict` (rules V1 to V7) always resolves the scope of the session root (`& $ScopeResolver ''`) in addition to each target. When any resolved scope is epic scope, the call is decided in epic scope:
  - an unresolved target result gives `target-unresolvable` with the rule detail (Actual Behavior c: `git -C <relative>` fails `Get-OrchestrationGitSelectorTarget` with `selector-not-absolute`);
  - a target whose scope is not epic scope gives `target-mixed` (Actual Behavior a and b);
  - otherwise each target is evaluated by `Get-EpicCommandLegReadinessFailure` (`.claude/lib/worktree-resolution/EpicScopeReadiness.psm1`), whose last conjunct returns `merge-in-progress` when the effective worktree has no `MERGE_HEAD` (Actual Behavior d). The three allowances in the readiness callback (`Get-EpicFanInAllowance` after fan-in, `Get-EpicMergedFeatureFollowUpAllowance`, `Get-EpicRegenerationAllowance`) admit only status-document, pr-body, merged-feature docs, and configured regeneration paths, never `.claude/agent-memory/` (that case is issue #1273).
- Deny text. `Get-OrchestrationEpicTargetDenyReason` builds the `target-mixed` text quoted in the issue; `Resolve-OrchestrationEpicTargetOutcome` builds the session-root `merge-in-progress` text.

### 1.2 What "the epic scope that governs this operation" is

`Resolve-EpicScopeCheckpoint` (`.claude/lib/worktree-resolution/EpicScopeResolution.psm1`) with `-MatchWorktreeHead`: the candidate branch is the HEAD branch of the effective worktree (the `-C` selector worktree, otherwise the session root), read from the git directory files (`Get-EpicScopeWorktreeHeadBranch`). The governing checkpoint is located by `Resolve-WorktreeEpicTarget` keyed on that branch: the live worktree whose `artifacts/orchestration/epic-orchestrator-state.json` records `route_id` `epic` and `integration_branch` equal to the branch. A scope is epic scope only when the candidate branch equals that `integration_branch`. A child worktree is on its own feature branch, so its scope is never epic scope; the integration checkout is.

### 1.3 How a child worktree is recorded

`features[]` of the epic checkpoint carries `issue_num`, `feature_folder`, `merge_status`, `branch_name`, `worktree_path`, `pr_number`, `merge_commit_sha`, and lifecycle timestamps (`## Bounded Child Return Contract` and `## Epic-Level Checkpoint` of `.claude/skills/epic-orchestrate/SKILL.md`). The skill states that `branch_name` and `worktree_path` are a cache "re-derived like every other field" from `git worktree list --porcelain`. No gate decision in the preimplementation gate reads `features[].worktree_path` or `features[].branch_name`; the epic-scope path never consults the child records at all. The recorded worktree path in Actual Behavior b therefore had no effect on the decision.

### 1.4 Why a resumed non-isolated child is an epic-scope actor

A non-isolated `Agent(orchestrator)` and every agent it launches without isolation run with the main session's working directory, so their hook processes run at the main checkout, whose HEAD is the integration branch. `Resolve-OrchestrationEpicTargetVerdict` always includes that session-root scope, so every gated Write/Edit or staging command they issue is decided in epic scope even when the only target is the child worktree; the child target is outside the epic scope, so the verdict is `target-mixed`.

Correction to the issue's inference: the gate does not decide scope "from the session root" alone; it decides from the union of the session-root scope and every target scope, and the session root is included even when it is not a target. The delegation leg (`Agent(atomic-executor)` from the resumed orchestrator) is not affected: `Test-ImplementationDelegation` resolves the item from the prompt's issue line and `branch:` label (`Resolve-WorktreeItemTarget`), reads the child worktree's ready checkpoint, and allows. Only the path and command legs fail, which matches Actual Behavior a (the executor's Edit is denied, the delegation was not).

A second correction: Actual Behavior e (relaunch in a new isolated worktree works) is explained by the hook process location of an isolated agent, which is its own worktree (HEAD on the child branch), so no scope is epic scope and the single-feature path reads that worktree's ready checkpoint.

### 1.5 Minimal admission condition

Admission for the bound agent (fix 1). The epic-scope decision may step aside (return `$null`, so the unchanged single-feature path decides against the child worktree's own checkpoint) only when all of the following hold:

1. The session-root scope is epic scope, and the per-segment target result (`Get-OrchestrationCommandTarget`) is resolved and every target lies in one registered live worktree W that is not the session root. A relative path, a git segment without `-C`, a non-git classified segment, or a second worktree keeps today's decision, because the per-segment model maps each of those to the session root.
2. W's HEAD branch (from the live, prunable-filtered porcelain listing) equals the `branch_name` of exactly one `features[]` entry of the governing epic checkpoint, and that entry's `merge_status` is one of `worktree_created`, `pr_open`, `ci_green`, `merge_conflict` (not `not_started`, `merged`, `worktree_removed`, or `blocked_conflict_loop_limit`).
3. The caller is a subagent (payload `agent_id` present) whose delegation prompt, read from its subagent transcript, carries exactly one `branch:` label equal to that `branch_name` and a canonical issue line equal to that entry's `issue_num`. The transcript readers already exist: `Get-OwnerDirectiveSubagentTranscriptPath` (`owner-directive-pass-down-target.ps1`, derives `subagents/agent-<agent_id>.jsonl`), `Read-TranscriptHead`, `Get-TranscriptFirstUserText`, and `Get-SubagentStopIdentityPrompt` (`subagentstop-target-worktree.ps1`). The envelope is already parsed: `Resolve-ClaudeHookToolInput` returns `Envelope`.
4. The single-feature path then reads W's `artifacts/orchestration/orchestrator-state.json` and requires `Test-OrchestrationReady`, exactly as for an isolated child.

Admission for the coordinator recovery operation (fix 3): conditions 1 and 2, with condition 3 replaced by a fresh recovery receipt for W (section 4) and the command restricted to the receipt shapes.

Must remain denied: any call from the main session or from `epic-orchestrator` that edits or stages in a child worktree without a receipt; a bound agent's call that also targets the session root or another worktree; a relative `-C` selector (`selector-not-absolute`); a call bound to a branch that is not a recorded non-terminal feature; staging in the integration checkout outside the existing allowances (`merge-in-progress`); a call when W's checkpoint is not ready.

## 2. Resume Path (fix 1)

### 2.1 Current launch and resume

- `epic-orchestrator` launches each child as `Agent(orchestrator, isolation: "worktree", run_in_background: true)` with the epic-mode kickoff line (`## Merge-on-Green Kickoff Parameter`, `## Delegation Model` of `.claude/agents/epic-orchestrator.md`). The kickoff line carries `integration_branch:` but no child `branch:` label (the branch is created by the child).
- Resume is defined only at the coordinator level: `epic-orchestrator` resumes from the recorded `next_step` and re-derives state from git and gh (`On every invocation` in the agent body; `.claude/skills/epic-run/SKILL.md` step 4 "resume per the `epic-orchestrate` skill's resume procedure"). No section defines how an in-flight child that stopped mid-task is resumed in its worktree.
- Claude Code documentation (sub-agents page, read with WebFetch) documents `isolation: worktree` as running the subagent "in a temporary git worktree" branched from the default branch, and states that "A subagent starts in the main conversation's current working directory". It documents no parameter that attaches a subagent to an existing worktree or sets its working directory. An isolated resume in the original worktree is therefore not available from the runtime (documentation evidence, not a runtime source read).

### 2.2 Evaluation

| Option | Feasibility | Cost | Risk |
|---|---|---|---|
| A. Gate steps aside for an agent bound to a recorded child worktree (section 1.5) | Feasible on Claude; envelope and transcript readers exist | One new hook helper file, one in-place gate line, a few lines in the epic-scope file, a resume prompt shape | A permissive condition becomes a bypass; mitigated by the four conjuncts and refusal tests |
| B. Relaunch in a new isolated worktree on `<branch>-rN` | Works today (Actual Behavior e) | Duplicate worktrees and checkpoints (Actual Behavior f), manual file carrying | Loss of untracked or ignored files; checkpoint ambiguity |
| Rejected: drop the session-root scope when it is not a target | Simple | Admits any agent of the coordinator session into any ready worktree | General relaxation of the issue #738 verdict rules |

Recommendation: adopt A as the resume path, with B kept only as a fallback that fix 3 makes mechanical (section 5). The resume prompt carries one `branch: <branch_name>` line and the canonical issue line, and the resumed child and its workers use the sibling-worktree command forms of `.claude/rules/bash-command-shape.md` (`git -C <abs W>`, `sh <abs W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh <suite>`, and `sh <SCRATCH>/<file>.sh` for formatters and linters, because a classified non-git segment such as `npx --prefix <W> prettier` maps to the session root in the per-segment model and stays denied).

Codex: the Codex gate (`.codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1`) has its own `Get-OrchestrationEpicScopeDecision` and no subagent transcript identity in its payload model; the report concerns Claude. Defer a Codex leg and state the gap in the execution-environment brief.

## 3. Commit Cadence (fix 2)

### 3.1 Current behavior (verified)

- `atomic-executor` does not commit. Its source `scripts/harness-generation/sources/agents/atomic-executor.md` (`## Execution Protocol`, steps Announce to Check off; `## Toolchain Commands`, Git entry `git diff`, `git status`, `git log`) names no `git add`, `git commit`, or `git push`, although its tool list includes `Bash(git *)`.
- The first commit of an execution run is `## Pre-Feature-Review Commit` in `.claude/skills/orchestrate/SKILL.md` (`git add -A`, `Agent(commit-message)`, `git commit -m`), issued by the orchestrator after S5 and self-review. Remediation commits are the "Pre-R4 commit" of `## Remediation Loop (R1–R5)`. A fast-mode child pushes only at the end (`git push -u origin <branch>`, Fast mode paragraph of the PR Creation Gate section).
- The atomic plan contract defines no commit point (`.claude/skills/atomic-plan-contract/SKILL.md` mentions commits only in the G8 and G8b authoring rules).

Correction to the issue: children do not commit at phase boundaries; everything from S5 start to the pre-review commit is uncommitted, which matches 73 stranded files across three completed phases.

### 3.2 Smallest change

- Executor source `## Execution Protocol`: add a step after Check off: stage the task's changed and created paths (plan-listed files, their tests and mirrors, evidence files, and the plan file) with `git add -- <paths>`, excluding `.claude/agent-memory/`, and commit with a single-quoted `-m` message or `-F <SCRATCH file>`; after a `[phase-gate]` task passes, `git push -u origin <branch>`. Extend the Git line of `## Toolchain Commands` accordingly. Regenerate `.claude/agents/atomic-executor.md`, `.codex/agents/atomic-executor.toml`, the five Codex variants, and the bundle copies.
- Scope to the S5 execution delegation only in the first change. In R3 a per-task commit empties the pre-R4 change set, and cycle accounting ("the pre-R4 commit recorded a non-empty change set" in `## Remediation Loop (R1–R5)`) would record `candidate_applied: false`. Extending the cadence to R3 requires redefining a candidate as a non-empty diff between the cycle's start head and the post-R3 head; that edits the same paragraph that issue #1273 edits (its AC-25), so defer it to a follow-up after #1273 merges.

### 3.3 Consistency checks

- Gate: an executor in a ready item worktree is admitted by the single-feature path today; a bound resumed executor is admitted by fix 1 when it uses `git -C <abs W>`. A per-task commit adds no gate change.
- Pre-Feature-Review Commit keeps working: `git add -A` stages the residue; an empty residue needs a defined no-op (the orchestrate skill must state that an empty staged set is not an error when task commits exist). This edits the same section that #1273 changes (its "checked path list in place of implicit `git add -A`"), so word it as a new section rather than an edit of that list (section 9).
- Plan authoring: G8b pairs a name-listing diff with `git status --porcelain`, and the contract notes that porcelain status "goes empty once the change is committed". A later task asserting on an earlier task's uncommitted state would fail; the planner guidance must state that assertions anchor on `git diff <base>...HEAD` plus porcelain for the current task only.
- Evidence: append-only evidence is unaffected; the phase-gate rules (`## Test Cadence (Mandatory)`) are unaffected.
- Issue #1273 boundary "Workers do not commit" conflicts with this fix as written (section 9).

Recommendation: adopt for S5, defer R3, and obtain an owner ruling on the #1273 boundary wording before planning.

## 4. Coordinator Recovery (fix 3)

### 4.1 Existing pieces

- Privacy scanning available to destinations: `preserve_scan_host_tokens` in `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_preserve_lib.sh` (pattern set `cleanup-wt-host-tokens-v1`, ids HT1 to HT6: Windows and WSL user paths, `/home/<user>`, 8.3 short names, e-mail addresses, Windows profile variables). `scripts/ci/PushDownPrivacyScan.psm1` (`ConvertFrom-PushDownPrivacyPatternText`, `Find-PushDownPrivacyFinding`) is source-repository CI tooling that destinations do not receive and that issue #1272 is editing. Issue #1273 adds `.claude/lib/agent-memory/AgentMemoryCommit.psm1` with a baseline equal to HT1 to HT6 plus an optional pointed pattern file (on its branch; orchestrator to confirm merge state).
- `Invoke-PoshQCLeakScan` (`scripts/powershell/PoshQC/PoshQC.LeakAllowlist.psm1`) is a static test-state leak scan of Pester files; it is not a privacy scanner and does not apply.
- Gated scripted-operation patterns: the cleanup legs (#1026) admit visible `git -C <root> add`/`commit` commands when a fresh valid manifest exists at the session root; the release-commit allowance (#1201) admits visible add/commit shapes against a committed config; the regeneration allowance (#1156) admits visible add/commit of paths a script produced. In each, the script never stages or commits; the agent issues the git command and a narrow leg checks it. Issue #1273 rejected a helper that runs git internally because the gate would not see the command.

### 4.2 Design

1. A PowerShell entry point `Invoke-ChildWorktreeRecovery.ps1` with a pure module `ChildWorktreeRecovery.psm1` under a new `.claude/lib/child-recovery/` folder (bundle copies, `core.json` listing). Mode `Plan`, run by the main session from the coordinator root:
   - reads the coordinator checkpoint at the session root (`epic-orchestrator-state.json` `features[]`, or `parallel-orchestrator-state.json` `items[]`), selects the record by `-IssueNumber`, and requires a non-terminal `merge_status`;
   - resolves W through `Resolve-AgentTargetWorktree -CommandBranch <branch_name> -Policy FailClosedOnIdentity` (never from `worktree_path`);
   - lists changed and untracked paths with `git -C W status --porcelain=v1 -z --untracked-files=all`, excluding `.claude/agent-memory/` (left to the #1273 commit points) and ignored files;
   - scans the listed files with the HT1 to HT6 baseline (allowing reserved example domains such as `example.invalid` and `noreply` addresses, which repository fixtures use) and stops with exit 3 and `CHILD_RECOVERY_PRIVACY_FINDING: <path> <id>` lines that never print the matched text;
   - writes a receipt `artifacts/orchestration/recovery/recovery.issue-<N>.json` (schema version, issue, branch, W HEAD SHA, sorted path list and its SHA-256, scan result, clock-read `created_at`) and a message file whose subject starts `wip(` and names the issue;
   - prints the three commands to run: `git -C <W> add -- <paths>`, `git -C <W> commit -F <message file>`, and `git -C <W> push -u origin <branch>`.
2. A Claude gate leg `Get-OrchestrationChildRecoveryResult` in a new file (`enforce-orchestration-preimplementation-gate-child-recovery.ps1`), called from the epic-scope decision only when the verdict is `target-mixed` and conditions 1 and 2 of section 1.5 hold. It admits exactly one single-segment `git -C <W> add -- <paths>` whose operand set equals the receipt list, and one `git -C <W> commit -F <file>` or `--file` with no other option and no pathspec whose staged index (read through `Get-OrchestrationGateStagedIndex`) equals the receipt list and whose message file is the receipt's. The receipt must be younger than a fixed bound and record W's current HEAD. A failure appends ` Child recovery leg not applied: CHILD_RECOVERY_<CODE>: <detail>`.
3. Parallel runs: the parallel coordinator root is on `parallel/<slug>-plan`, so no scope is epic scope and `git -C <W> add/commit` is decided by W's own checkpoint; a ready W already admits it. No gate change is needed for parallel; the script and skill text apply unchanged.
4. Push: `git push` is not classified by the preimplementation gate; `.claude/hooks/validate-bash.ps1` still denies forced pushes.

This is a policy-level control: any writer of `artifacts/orchestration/` can forge a receipt, as for the pr-author receipt.

Recommendation: adopt.

## 5. Scripted Relaunch Fallback (fix 4)

With fix 3 committing and pushing the tracked and untracked work, a relaunch needs to carry only gitignored state: the child checkpoint `artifacts/orchestration/orchestrator-state.json` and the item's owner-directive ledger and decision files under `artifacts/orchestration/`. `.venv` and `node_modules` are recreated (`## Worktree Python Environment` of the execution-environment brief). Existing worktree tooling: `scripts/dev-tools/new-claude-worktree-session.ps1` (a development tool), the extension commands in `extensions/drm-copilot/src/claude-worktree-session.ts`, and the bash libraries of `cleanup-merged-worktrees`. An isolated relaunched agent cannot run `git -C <other worktree>` (runtime isolation guard), so the carrying step belongs to the main session.

Recommendation: defer the full script. Add a `Relaunch` mode to the recovery entry point only if the owner requires it: archive the old W checkpoint to `artifacts/orchestration/handoff/orchestrator-state.issue-<N>.<yyyy-MM-ddTHH-mm>.json` beneath W (the issue #673 hygiene convention), and print the relaunch prompt lines. Fix 1 removes the need in the reported cases.

## 6. Checkpoint Identity (fix 5)

### 6.1 Resolution today

- The orchestrator stop hook (`.claude/hooks/validate-orchestrator-output.ps1` through `Resolve-OrchestratorOutputItemTarget` in `validate-orchestrator-output-target.ps1`) resolves the item checkpoint from the delegation prompt through `Resolve-SubagentStopTargetWorktree`, `Resolve-AgentTargetWorktree`, and `Resolve-HookTargetWorktree`. With a `branch:` label, the branch's worktree wins when its checkpoint records the prompt's issue (`Resolve-HookTargetWorktree`, branch-plus-issue branch). With an issue line only, every live worktree whose checkpoint records that issue is a candidate, and more than one gives `TARGET_WORKTREE_AMBIGUOUS`.
- The epic stop check for running children (`Get-OrchestratorOutputOwnerPassDownParentDecision` in `validate-orchestrator-output-owner-pass-down.ps1`) resolves each child through `Resolve-OrchestratorOutputOwnerPassDownChild`, which passes only `Canonical issue number for this feature is <N>.` and ignores the record's `branch_name`. With a preparation worktree, the execution worktree, and an `-r1` worktree all holding a checkpoint for the same issue, the resolution is ambiguous, the probe is not `Resolved`, and the gap reported is a missing owner directive and a missing epic link. This matches Actual Behavior f. Moving the stale checkpoint to `handoff/` removed the duplicate issue and made the resolution unique; the recorded absolute `worktree_path` is not read by this check.
- A preparation worktree that is not removed after fan-in keeps its checkpoint. Issue #1273 reports that memory-only dirt blocks that removal, which is one source of the duplicates.

### 6.2 Recommendation

1. `Resolve-OrchestratorOutputOwnerPassDownChild` passes the record's `branch_name` as a `branch:` label together with the issue line when `branch_name` is present (issue-only otherwise). Adopt.
2. Resume and relaunch prompts carry one `branch:` label (section 2.2), so the child's own stop resolves by branch. Adopt.
3. Automatic archival: the recovery entry point's relaunch mode (if adopted) and the resume procedure move a superseded checkpoint to `artifacts/orchestration/handoff/` in its own worktree. Adopt with fix 3.
4. Absolute `worktree_path`: do not require it. `artifacts/` is gitignored (`/artifacts` in `.gitignore`), but checkpoints are copied into committed evidence (for example `orchestrator-state.resumed.<ts>.json` under a feature folder's `evidence/other/`), so an absolute path in a checkpoint can leak a host path into a committed file, and it breaks after a host move (the #1163 prunable-registration case). `Test-WorktreeRunRecordedPathMatchesTarget` already falls back to `branch_name` for a rooted record that names no live registration. Resolve by `branch_name` against the live porcelain listing at run time, as `Resolve-AgentTargetWorktree` does, and keep `worktree_path` a non-authoritative cache in whatever form the child reports.

## 7. Reporting (fix 6)

- `blocked_reason` accepts exactly twelve members (`## Blocked-Reason Vocabulary` of `.claude/rules/orchestrator-state.md`, source `scripts/harness-generation/sources/rules/orchestrator-state.md`). Authority: `scripts/dev_tools/_orchestrator_state_blocked_reason.py`; mirrors: `extensions/drm-copilot/src/lib/validate/orchestrator-state-blocked-reason.ts` and the grouped arrays of `.claude/lib/orchestrator-state/OrchestratorState.psm1` (plus its bundle copy); corpus `tests/fixtures/orchestrator_state_blocked_reason_partition.json`, `tests/fixtures/orchestrator_state_blocked_reason_backcompat_expected.json` and its fixture folder; tests `tests/scripts/dev_tools/test_orchestrator_state_blocked_reason*.py`, `test_validate_orchestrator_state_blocked_reason.py`, `extensions/drm-copilot/test/lib/validate/orchestrator-state-blocked-reason*.test.ts`, `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateBlockedReason.Backcompat.Tests.ps1`. `preimplementation_gate_target_mixed` is not a member; a checkpoint recording it is rejected with `Checkpoint has invalid blocked_reason: <value>`.
- A new member requires the three runtimes, the partition oracle, the corpus, the rule text ("twelve"), the bundle copies, and an extension release before installed MCP accepts it; the Codex orchestrator has no fallback to the repository CLI.
- Producers: `Get-EpicProgressReport.Stages.ps1` (`.claude/skills/epic-progress-report/scripts/`, bundle copy) reports `blocked_reason` verbatim; `## Bounded Child Return Contract` defines the child's `blocked_reason` return field as free text.

Recommendation: do not add an enum member. Record the classification `policy_hold` (a proceed-requires-authorization stop) and add a tolerated top-level checkpoint key, for example `gate_denial` with `code` (`PREIMPLEMENTATION_GATE_BLOCKED`), `reason_code` (`target-mixed`), `detail`, and `recovery` (the `/child-worktree-recovery` step). The checkpoint validators do not reject unknown top-level keys (no unknown-key rule in the orchestrator-state validators under `scripts/dev_tools/`), as with `early_start_synced_at`. The progress report renders `policy_hold (gate: <reason_code>; recovery: <step>)` when the key is present. Adopt.

## 8. Tests (fix 7)

- Gate: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicScopeTargets.Tests.ps1` drives `Invoke-OrchestrationPreimplementationGateDecision` with mocks inside `EpicScopeResolution` (`Find-WorktreeResolutionRoot`, `Get-EpicScopeCheckpointText`, `Get-EpicScopeWorktreeHeadBranch`, `Test-EpicScopeMergeInProgress`, `Resolve-WorktreeEpicTarget`) over synthetic roots such as `/synthetic-worktrees/epic-coordinator`, and the `EpicStateIsolation.Baseline.Helpers.ps1` baseline mocks. Its row "denies a target outside the epic scope of the session root" (`target-mixed`) is the regression guard for an unbound caller. Add a new suite (for example `enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1`) that injects the envelope (`agent_id`, `transcript_path`) and a transcript-reader seam, with rows: bound Edit allowed against a ready child checkpoint; bound Edit denied when the child checkpoint is not ready; unbound (no `agent_id`) denied `target-mixed`; prompt branch not recorded, terminal `merge_status`, issue mismatch, two targets, relative `-C`, and session-root segment each denied with today's text.
- Recovery leg: a new suite with an injected staged-index seam and in-memory receipt text: exact add, exact commit, extra path, missing path, stale receipt, HEAD moved, `-a`, `--amend`, `-m` instead of `-F`, chained segment.
- Recovery module: Pester with injected git, file, and clock seams; parity case pinning the baseline ids equal to the HT ids of `preserve_scan_host_tokens` (#1273 uses the same technique).
- Stop hook: `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1` for the branch-plus-issue child resolution with three worktrees recording one issue; `validate-orchestrator-output-target.Tests.ps1` for a resume prompt with a `branch:` label.
- Interrupted-child scenario: compose the gate, recovery, and stop-hook rows over one synthetic topology (coordinator on the integration branch, child W with 11 modified and untracked entries in an in-memory porcelain text, duplicate preparation checkpoint) inside the suites above; no temporary files, forward-slash synthetic roots, `Join-Path`, and parallel execution through the launcher.
- Contract text: a new skill-contract suite under `tests/scripts/claude-runtime/` for the resume, cadence, and recovery wording in every copy, following `child-ci-opt-out-skill-contract.Tests.ps1`.

## 9. Overlap With #1273, #1272, and #723

Source for #1273: a local copy of `.dev/active/1273-agent-memory-commit-points/spec.md` in a sibling worktree; orchestrator to confirm it equals `origin/bug/agent-memory-commit-points-1273`.

| Surface | #1273 | #1274 (recommended) | Conflict and remedy |
|---|---|---|---|
| `enforce-orchestration-preimplementation-gate.ps1` (Claude) | Changes the index-0 line of `Test-ImplementationCommand`; AC-05 no line growth | Changes the `Get-OrchestrationEpicScopeDecision` call line in place (adds `-Envelope $payload.Envelope`); no line growth | Distinct hunks far apart; either order merges |
| `-epic-scope.ps1` (Claude) | Not edited | Adds guarded dot-sources and a few lines in `Get-OrchestrationEpicScopeDecision` | None |
| Codex epic-scope, `hook-epic-fan-in.ps1`, `-targets.ps1` | Not edited | Not edited | None |
| `-helpers.ps1`, `-bookkeeping.ps1` | Edited (four copies) | Not edited | None |
| New files | `.claude/lib/agent-memory/`, `validate-agent-memory-committed.ps1` | `hook-epic-bound-child.ps1`, `-child-recovery.ps1`, `.claude/lib/child-recovery/` | Separate files; both append to `core.json` and `config/harness-parity-matrix.json` (additive conflict at list ends; resolve by keeping both) |
| `.claude/skills/orchestrate/SKILL.md` | Edits Pre-Feature-Review Commit, pre-R4 commit, halt, and stage-timing text | Add a new section (for example `## Task Commit Cadence (issue #1274)`) placed away from those sections; do not edit them | Avoids overlapping hunks |
| `atomic-executor` source | Not edited; boundary "Workers do not commit" | Adds a per-task commit step | Semantic conflict: owner ruling needed; recommended reading is "workers have no memory commit duty", with the executor excluding `.claude/agent-memory/` from task commits |
| `epic-orchestrate` SKILL.md and `epic-orchestrator` agent | Edited; `PINNED_FROZEN_SURFACE_HASHES` updated | Not edited; resume and recovery text goes into `epic-run` (native) and a new skill | Avoids a hash-line conflict in `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` |
| `.agents/skills/execution-environment/SKILL.md` and three copies | New bullets | New bullets in `## Hook Execution Context` | Additive bullets in the same section; the second to merge rebases and keeps both; place #1274's bullet after the post-fan-in allowance bullet, #1273's elsewhere |
| `validate-orchestrator-output-owner-pass-down.ps1` | Not edited | `Resolve-OrchestratorOutputOwnerPassDownChild` | None |
| Privacy scanning | New `AgentMemoryCommit.psm1` | Own six-pattern baseline, pinned to `preserve_scan_host_tokens` | Duplication accepted to keep merge order free; consolidate later |

#1272 (from #1273's spec): `scripts/ci/PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json`, `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`, `.gitignore`. #1274 edits none of them.

#723 (from task-researcher memory, orchestrator to confirm): release tooling around `Invoke-ReleaseTagPush.ps1`, `Invoke-FullRelease.ps1`, `.github/workflows/publish-extension.yml`, and `PublishMcpNpmWorkflow.Tests.ps1`. #1274 edits none of them; `extensions/drm-copilot/CHANGELOG.md` may be shared (append-only).

## 10. Affected-File Inventory and Generation Status

| File | Status | Bundle and manifest |
|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | Native Claude hook | Claude bundle copy; `core.json` listed |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` | Native Claude hook | Claude bundle copy |
| New `.claude/hooks/hook-epic-bound-child.ps1` | Native, Claude only | Claude bundle copy; `core.json`; parity-matrix entry; `test_push_down_pack_manifest_dependency_closure.py` checks the `$PSScriptRoot` dot-source |
| New `.claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1` | Native, Claude only | Same as above |
| New `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1`, `Invoke-ChildWorktreeRecovery.ps1` | Native | Claude bundle copies; `core.json`; `config/poshqc-coverage.json` derives coverage automatically |
| `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | Native, Claude only (no Codex twin) | Claude bundle copy |
| `scripts/harness-generation/sources/agents/atomic-executor.md` (and `.json` if tools change) | Harness source | Generates `.claude/agents/atomic-executor.md`, `.codex/agents/atomic-executor.toml`, the `-c1` to `-c4` and `-c3-elevated` variants, bundle copies, Codex `core.json`; pinned by `HarnessGeneration.RepoGate.Tests.ps1` and the Codex generator `--check` |
| `.claude/skills/orchestrate/SKILL.md` and `.agents/skills/orchestrate/SKILL.md` | Native in both trees | Bundle copies; contract suites in `tests/scripts/claude-runtime/` |
| `.claude/skills/epic-run/SKILL.md` | Native (`claude:skill:epic-run`); `.agents/skills/epic-run/SKILL.md` is a separate native Codex entry | Bundle copies |
| `.claude/skills/parallel-orchestrate/SKILL.md` | Native, with a `.agents` target listed in the matrix | Bundle copies; `parallel-gate-wording.Tests.ps1` |
| New skill `child-worktree-recovery` | Native Claude (Codex deferred) | Bundle copy; `core.json`; `test_claude_rules_frontmatter.py` for preloads |
| `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Stages.ps1` | Native, shared skill | Claude bundle copy |
| `scripts/harness-generation/sources/rules/orchestrator-state.md` | Harness source for the tolerated `gate_denial` key text | Generates `.claude/rules/orchestrator-state.md`, `.agents/skills/orchestrator-state/SKILL.md`, the Copilot instruction, and bundle copies |
| `.agents/skills/execution-environment/SKILL.md` | Source; `.claude/skills/execution-environment/SKILL.md` is generated from it | Four byte-identical copies: both trees and both bundles. `## Hook Execution Context` must state the bound-child and recovery legs and the Codex gap in the same change (maintenance rule) |
| `config/harness-parity-matrix.json` | Configuration | New entries for every new hook, library, and skill |

Not edited: `.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md` and its source, `hook-epic-fan-in.ps1`, the targets file, every `.codex/hooks/` file, `config/file-size-baseline.json`, and every #1272 and #723 file.

## 11. Parallel Runs

- Resume (fix 1): not affected by the defect. A parallel coordinator root is on `parallel/<slug>-plan`, so no scope is epic scope, and a non-isolated resumed item's absolute-path Write/Edit and `git -C <W>` commands resolve to W through `Resolve-OrchestrationGateTarget` and are decided by W's ready checkpoint. Relative forms resolve to the coordinator root, which holds no item checkpoint, and deny with the generic text, which is correct. The resume prompt shape (`branch:` plus issue line) still applies.
- Commit cadence (fix 2), recovery script (fix 3, without a gate leg), checkpoint identity (fix 5, `items[]` uses the same issue-only child resolver), and reporting (fix 6) apply to parallel items.

## 12. Recommended Design Summary

1. Bound-child step-aside in the Claude epic-scope decision (section 1.5) plus a resume procedure in `epic-run` and the new recovery skill.
2. Per-task executor commits and phase-gate pushes in S5, excluding `.claude/agent-memory/`.
3. Recovery entry point and receipt-bound Claude gate leg for epic children; parallel uses the existing ready-checkpoint path.
4. Relaunch automation deferred; checkpoint archival performed by the resume and recovery procedures.
5. Branch-plus-issue child resolution in the owner-pass-down stop check; no absolute `worktree_path` requirement.
6. `policy_hold` plus a tolerated `gate_denial` key, rendered by the epic progress report.
7. Pester suites with in-memory seams as listed in section 8.

## 13. Open Questions for the Orchestrator

1. Confirm that the #1273 spec and plan on `origin/bug/agent-memory-commit-points-1273` match the sibling-worktree copy read here, and whether #1273 has merged (`gh pr list --head bug/agent-memory-commit-points-1273`).
2. Owner ruling: may `atomic-executor` commit task work (fix 2) given the #1273 boundary "Workers do not commit"?
3. Confirm the files of #1272 and #723 from their branches or pull requests.
4. Confirm the line count of `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` on `origin/main` (read here as ending at the `exit` line with 501 physical lines) and that an in-place edit is acceptable.
5. Confirm from a destination transcript whether the resumed child's delegation prompt carried a `branch:` label (it determines whether the stop hook ambiguity came from the issue-only epic check alone).
6. Confirm that the runtime writes nested-subagent transcripts as `subagents/agent-<agent_id>.jsonl` beside the root transcript, as `Get-OwnerDirectiveSubagentTranscriptPath` assumes.
7. Decide whether the recovery script should also cover a parallel item whose checkpoint is not yet ready (no gate leg proposed for that case).

## 14. Risk List

- A bound-child condition that is too loose becomes a general bypass; mitigated by four conjuncts and refusal rows for each.
- Transcript reads add per-call latency on the epic-scope path; read only when the verdict would be `target-mixed` and `agent_id` is present.
- Per-task commits change the remediation candidate rule if extended to R3; scoped to S5.
- Plans asserting on porcelain status across tasks break under per-task commits; planner guidance needed.
- Receipt forgery by any writer of `artifacts/orchestration/`; stated as a policy-level control.
- HT5 matches every e-mail address, including synthetic fixtures; reserved-domain allowance needed.
- Hooks for isolated subagents run the default branch's copies, so the fix is proven by Pester, not by a live isolated run; the resumed child is non-isolated and runs the session root's hooks.
- Additive conflicts with #1273 in `core.json`, the parity matrix, the execution-environment brief, and the changelog.

## Pre-Mortem

- Review checklists: a reviewer may read the bound-child step-aside or the recovery leg as a general bypass; the plan must carry refusal rows for every excluded shape and state "policy-level control" in the leg headers and the brief.
- Coverage: new PowerShell files (`hook-epic-bound-child.ps1`, the recovery leg, the recovery module and entry point) need at least 85% line coverage; the plan must keep I/O behind injected script-block seams and leave only wiring in the entry point.
- Mirror parity: every changed `.claude/` file needs its bundle copy and `core.json` entry, the execution-environment brief has four byte-identical copies, and the executor source regenerates Claude, Codex, and variant agents; the plan must run the generator, the Codex generator `--check`, and the push-down contract tests named in `## Contract Tests That Pin Mirrored Files`.
- File size: the Claude gate file is at its guidance limit; the plan must change only the existing call line there and put new logic in new files, keeping each under 500 lines.
- Test isolation: transcript, checkpoint, porcelain, and staged-index reads must be mocked; no temporary files; synthetic forward-slash roots; `Invoke-PoshQCLeakScan` must stay clean for every new test file.
- CI-only behavior: the Linux hook-suite job runs `tests/scripts/claude-hooks` on a case-sensitive file system; fixtures must avoid drive letters and backslashes, and no test may read gitignored `artifacts/`.
- Evidence: the fix cannot be shown by a live isolated subagent on the branch; the plan must state that branch hook behavior is proven by Pester suites and record that in evidence, with evidence files append-only and stamped from the clock.
