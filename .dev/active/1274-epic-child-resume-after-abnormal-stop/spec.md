# epic-child-resume (Spec)

- **Issue:** #1274
- **Parent (optional):** none
- **Owner:** repository owner
- **Last Updated:** 2026-12-05T12-27
- **Status:** Ready for planning
- **Version:** 0.3
- **Work Mode:** full-bug (this file is the only acceptance-criteria source; no `user-story.md`)
- **Research:** `.dev/active/1274-epic-child-resume-after-abnormal-stop/research/research.2026-12-05.md`

## Context
During an epic run, a child orchestrator that stops abnormally (owner pause, API connection failure) leaves uncommitted work in its worktree. No agent can then commit that work or continue the child in that worktree: the pre-implementation gate denies every staging, commit, and code edit with `target-mixed`. Recovery requires the owner to type git commands by hand, or a relaunch of the child in a new isolated worktree with files copied across by ad hoc prompts.

Environment:
- OS/version: Windows, Git Bash; observed in a destination repository running the pushed-down harness.
- Python version: not applicable.
- Command/flags used: `/epic-run` in fast mode, manifest `child_ci: integration_only`.
- Data source or fixture: coordinator session rooted in the main checkout on `epic/<slug>-integration`, holding `artifacts/orchestration/epic-orchestrator-state.json`; children run as `Agent(orchestrator)` with worktree isolation under `.claude/worktrees/agent-<id>`.

Impact / Severity:
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low


## Repro & Evidence
Steps to Reproduce:
1. Run an epic with `/epic-run --fast`.
2. Stop a child orchestrator mid-task (owner pause, or a connection failure such as `SELF_SIGNED_CERT_IN_CHAIN` that terminates the epic-orchestrator and the child), leaving modified and untracked files in the child worktree.
3. Resume the child in its existing worktree: the resumed orchestrator is not worktree-isolated and runs from the session root.
4. From the coordinator, run `git -C <absolute child worktree> commit ... --dry-run`, then the same with a relative path.
5. From the coordinator, run `git add .claude/agent-memory/` in the main checkout.
6. Relaunch the child in a new isolated worktree on `<branch>-r1` from the pushed head.

Expected:
- A child that stopped for any reason can be resumed in its own worktree, on its own branch, with its uncommitted work intact.
- Work a child has completed is not left uncommitted across a task boundary.
- The coordinator has a defined, gated way to commit and push finished work in a child worktree that the epic checkpoint records as its own.
- The orchestrator stop hook resolves exactly one checkpoint per issue.

Actual:
a. Resume in the existing worktree: the executor's Edit of a test file in the child worktree is denied with `PREIMPLEMENTATION_GATE_BLOCKED: target-mixed ... (outside the governing epic scope)`. The child returns `blocked_reason: preimplementation_gate_target_mixed`, also surfaced as `policy_hold`. Seen for three children.
b. Coordinator commit by absolute path: `PREIMPLEMENTATION_GATE_BLOCKED: target-mixed: target <path> is not in the epic scope that governs this operation. Implementation operations in epic scope may not also target a worktree outside it.` The worktree path was recorded in the epic checkpoint at the time.
c. Same command with a relative path: `PREIMPLEMENTATION_GATE_BLOCKED: target-unresolvable (selector-not-absolute)`.
d. Coordinator staging in the main checkout: `PREIMPLEMENTATION_GATE_BLOCKED: ... the failed readiness predicate is 'merge-in-progress' ... a production path may be staged or edited only while a merge is in progress.`
e. A child relaunched in a new isolated worktree on `<branch>-r1` from the pushed head ran without gate denials and completed. This is the only arrangement that worked (one child confirmed; two more relaunched the same way).
f. After a relaunch, two or three worktrees (preparation, execution, `-r1`) hold an `orchestrator-state.json` for the same issue. The orchestrator stop hook could not choose between them and reported the child as missing its owner directive and its epic link, although the execution checkpoint held both. Workaround: move the out-of-date checkpoint to its handoff folder and record an absolute `worktree_path` in the epic checkpoint.

Stranded work in one occurrence: one child with 73 files (11 modified, 62 untracked) covering three completed plan phases and a half-done task; another with 4 staged review artifacts.

Logs / Screenshots:
- [x] Attached minimal logs or screenshot
- Snippet: `PREIMPLEMENTATION_GATE_BLOCKED: target-mixed: target <path> is not in the epic scope that governs this operation.`


## Scope & Non-Goals
- In scope:
  - Claude preimplementation gate: a narrow bound-child step-aside in the epic-scope decision (fix 1) and a receipt-bound child recovery leg (fix 3).
  - A coordinator recovery entry point and pure module under `.claude/lib/child-recovery/`, and a new Claude skill `child-worktree-recovery` (fix 3).
  - Per-task commits and phase-gate pushes by `atomic-executor` during the S5 execution delegation, and the orchestrate-skill wording that accompanies them (fix 2).
  - Branch-plus-issue child resolution in the orchestrator stop hook's owner-pass-down check (fix 5).
  - A tolerated top-level checkpoint key `gate_denial` and its rendering in the epic progress report (fix 6).
  - Resume and recovery procedure text in `epic-run`, `parallel-orchestrate`, the new skill, and the execution-environment brief, including archival of superseded child checkpoints.
  - Pester suites with in-memory seams and a skill-contract suite (fix 7).
- Out of scope / non-goals:
  - A Codex gate leg for the bound-child step-aside or the recovery leg. The Codex gate (`.codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1`) has no subagent transcript identity in its payload model. The gap is stated in the execution-environment brief.
  - Per-task commit cadence during R3 remediation. A per-task commit in R3 empties the pre-R4 change set and changes the remediation candidate rule in the paragraph that issue #1273 edits; deferred to a follow-up after #1273 merges.
  - Scripted relaunch on `<branch>-rN` (issue suggestion 4). Fixes 1 and 3 remove the need.
  - A new `blocked_reason` enum member (see disposition table).
  - Requiring an absolute `worktree_path` in any checkpoint.
  - Any general relaxation of the issue #738 verdict rules, including dropping the session-root scope when it is not a target.
- Explicitly excluded systems, integrations, or datasets:
  - Files owned by issue #1273 (branch `bug/agent-memory-commit-points-1273`): its `.claude/agent-memory/` exemption, memory commit points, `.claude/lib/agent-memory/AgentMemoryCommit.psm1`, `validate-agent-memory-committed.ps1`, the `-helpers.ps1` and `-bookkeeping.ps1` gate files, and the cleanup disposition. This change does not duplicate any of them.
  - The orchestrate-skill sections that #1273 edits: `## Pre-Feature-Review Commit`, the pre-R4 commit text of `## Remediation Loop (R1–R5)`, the halt text, and the stage-timing text.
  - Files owned by issue #1272: `scripts/ci/PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json`, `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`, `.gitignore`.
  - Files owned by issue #723: `Invoke-ReleaseTagPush.ps1`, `Invoke-FullRelease.ps1`, `.github/workflows/publish-extension.yml`, `PublishMcpNpmWorkflow.Tests.ps1`. `extensions/drm-copilot/CHANGELOG.md` may be appended to only.
  - Frozen-hash surfaces: `.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md` and its source.
  - `.claude/hooks/hook-epic-fan-in.ps1`, `.claude/hooks/enforce-orchestration-preimplementation-gate-targets.ps1`, every `.codex/hooks/` file, and `config/file-size-baseline.json`.

## Root Cause Analysis
Confirmed from the hook source (research sections 1.1 to 1.4), with two corrections to the issue's inference.

1. Every denial in Actual a to d comes from the epic-scope pre-check of the Claude preimplementation gate. `Invoke-OrchestrationPreimplementationGateDecision` (`.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`) calls `Get-OrchestrationEpicScopeDecision` (`.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1`) for every path and command leg before the single-feature path. A non-null result is returned immediately.
2. `Get-OrchestrationEpicScopeDecision` takes the session root from the hook process location. For a non-isolated agent this is the main session's working directory, the integration checkout. `Resolve-OrchestrationEpicTargetVerdict` resolves the session-root scope in addition to every target scope. When any scope is epic scope, a target outside it gives `target-mixed` (Actual a, b), a relative `-C` selector gives `target-unresolvable (selector-not-absolute)` (Actual c), and a target inside the integration checkout without `MERGE_HEAD` gives `merge-in-progress` (Actual d).
3. A child worktree is on its own feature branch, so its scope is never epic scope. No decision of the gate reads `features[].branch_name` or `features[].worktree_path`; the recorded worktree path in Actual b had no effect.
4. A relaunch in a new isolated worktree works (Actual e) because an isolated agent's hook process runs in its own worktree, whose HEAD is the child branch, so no scope is epic scope and the single-feature path reads that worktree's ready checkpoint.
5. The stop hook ambiguity (Actual f) comes from `Resolve-OrchestratorOutputOwnerPassDownChild` (`.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`), which passes only the canonical issue line and ignores the record's `branch_name`. With several live worktrees whose checkpoints record the same issue, resolution returns `TARGET_WORKTREE_AMBIGUOUS`, the probe is not `Resolved`, and the check reports a missing owner directive and epic link.

Corrections to the issue:
- Correction 1: the gate does not decide scope from the session root alone. It decides from the union of the session-root scope and every target scope; the session root is included even when it is not a target. The delegation leg (`Agent(atomic-executor)` from a resumed orchestrator) is not affected, because `Test-ImplementationDelegation` resolves the item from the prompt's issue line and `branch:` label; only the path and command legs fail.
- Correction 2: children do not commit at stage or phase boundaries. `atomic-executor` never commits; the first commit of an execution run is the orchestrator's Pre-Feature-Review Commit after S5 and self-review. Everything from S5 start to that commit is uncommitted, which matches the reported stranded set across three completed phases.

Related, filed separately: #1273 (agent memory files under `.claude/agent-memory/` are never committed and are subject to the same gate). This change coordinates with it and does not duplicate it.


## Proposed Fix

### Design summary (what changes where):

#### Disposition of issue suggestions

| # | Issue suggestion | Disposition | Decision | Summary |
|---|---|---|---|---|
| 1 | Resume path | Adopted (gate step-aside form) | D-3 | A narrow bound-child step-aside in the Claude epic-scope decision, in a new helper file, plus a resume prompt shape. Claude only; Codex deferred and stated as a gap. |
| 2 | Commit cadence | Adopted for S5; R3 deferred | D-4 | `atomic-executor` commits after each completed S5 task and pushes after each passing `[phase-gate]` task, excluding `.claude/agent-memory/`. R3 cadence deferred until after #1273 merges. |
| 3 | Coordinator recovery | Adopted | D-5 | `Invoke-ChildWorktreeRecovery.ps1` (mode `Plan`) writes a receipt and message file and prints the git commands; a receipt-bound Claude gate leg admits exactly those commands. Skill `child-worktree-recovery` documents the procedure. |
| 4 | Scripted relaunch fallback | Deferred | D-5b | Fixes 1 and 3 remove the need. Superseded child checkpoints are archived to `artifacts/orchestration/handoff/` in the child worktree by the resume and recovery procedure text. |
| 5 | Checkpoint identity | Adopted in compatible form | D-6 | The stop hook resolves a child by `branch_name` plus issue. Absolute `worktree_path` is not required (reconciliation below). |
| 6 | Reporting | Adopted in compatible form | D-7 | `blocked_reason` stays `policy_hold`; a tolerated top-level `gate_denial` key carries the gate code, reason code, detail, and recovery step; the progress report renders them. A distinct enum member is deferred (reason below). |
| 7 | Tests | Adopted | D-7b | In-memory-seam Pester suites, an interrupted-child scenario suite, and a skill-contract suite. |

#### Reconciliation for fix 5 (absolute `worktree_path`)
Identity of a child worktree is `branch_name` plus issue, resolved at run time against the live, prunable-filtered `git worktree list --porcelain` listing (as `Resolve-AgentTargetWorktree` already does). An absolute `worktree_path` is not required because checkpoints are copied into committed evidence (for example `orchestrator-state.resumed.<ts>.json` under a feature folder's `evidence/other/`), so an absolute path would leak a host path into a committed file, and an absolute path breaks after a host move (the #1163 prunable-registration case). `worktree_path` remains a non-authoritative cache in whatever form the child reports. The issue's goal, one checkpoint per issue, is met by branch-plus-issue resolution and by archival of superseded checkpoints.

#### Reconciliation for fix 6 (distinct `blocked_reason`)
A new enum member requires the Python authority `scripts/dev_tools/_orchestrator_state_blocked_reason.py`, the TypeScript mirror `extensions/drm-copilot/src/lib/validate/orchestrator-state-blocked-reason.ts`, the grouped arrays of `.claude/lib/orchestrator-state/OrchestratorState.psm1` and its bundle copy, the partition corpus and back-compat fixtures, the rule text, and an installed-extension release before installed MCP accepts it; the Codex orchestrator has no fallback to the repository CLI. A checkpoint recording an unknown member is rejected with `Checkpoint has invalid blocked_reason: <value>`. The distinct enum member is therefore deferred. The issue's literal requirement "map the gate denial to a distinct `blocked_reason`" is met in the compatible form: `blocked_reason` stays `policy_hold`, and the distinct gate reason is carried by `gate_denial.reason_code` and printed by the progress report together with the recovery step.

#### Coordination with #1273 boundary "Workers do not commit"
The #1273 boundary is read as "workers have no memory commit duty". `atomic-executor` task commits exclude `.claude/agent-memory/`, which stays with the #1273 commit points.

### Boundaries and invariants to preserve:
- Every call that does not satisfy every conjunct of rule BC-1 to BC-6, or every condition of RL-1 to RL-9, keeps today's verdict. A refused bound-child candidate keeps today's deny text byte for byte; only a call to which the recovery leg was applicable (rule RL-10) gains the appended suffix.
- The single-feature path, the cleanup, bookkeeping, docs-estate, parallel-records, and release legs, and the post-fan-in, merged-feature follow-up, and regeneration allowances are unchanged.
- The delegation leg is unchanged.
- `.claude/hooks/validate-bash.ps1` continues to deny forced pushes; `git push` remains unclassified by the preimplementation gate.
- `blocked_reason` vocabulary, its authority, mirrors, and corpus are unchanged.
- No absolute path, personal data, user name, home path, or destination-specific name appears in any committed file, example, or fixture.
- The bound-child step-aside and the recovery leg are policy-level controls, not security controls: any writer of a subagent prompt or of `artifacts/orchestration/` can satisfy them. This is stated in the leg headers, the new skill, and the execution-environment brief.

### Dependencies or blocked work:
- Issue #1273 may merge before or after this change. Both merge orders must succeed: shared files receive only additive edits at distinct locations (see Risks and Overlap).
- No dependency on #1272 or #723.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

| File | Status | Change | Mirrors and listings |
|---|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | Native Claude hook | Edit only the existing `Get-OrchestrationEpicScopeDecision` call line in place, adding `-Envelope $payload.Envelope`. No line added or removed. | Claude bundle copy |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` | Native Claude hook | Guarded dot-sources of the two new files; `-Envelope` parameter; the step-aside and recovery-leg calls on the `target-mixed` verdict only. | Claude bundle copy |
| New `.claude/hooks/hook-epic-bound-child.ps1` | Native, Claude only | `Get-OrchestrationEpicBoundChildAdmission` and its seams. | Claude bundle copy; `core.json` |
| New `.claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1` | Native, Claude only | `Get-OrchestrationChildRecoveryResult` and its seams. | Claude bundle copy; `core.json` |
| New `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1` | Native | Pure planning module with injected git, file, and clock seams. | Claude bundle copy; `core.json` |
| New `.claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1` | Native | Thin entry point binding real seams. | Claude bundle copy; `core.json` |
| `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | Native, Claude only | `Resolve-OrchestratorOutputOwnerPassDownChild` gains `-Branch`; callers pass the record's `branch_name`. | Claude bundle copy |
| `scripts/harness-generation/sources/agents/atomic-executor.md` | Harness source | One paragraph stating the per-task commit and phase-gate push, placed directly after the `[expect-fail]` paragraph of `## Execution Protocol`; no numbered step is added and `## Toolchain Commands` is unchanged (decision D-9, process-reduction ledger chain). | Regenerate `.claude/agents/atomic-executor.md`, `.codex/agents/atomic-executor.toml`, the Codex `-c1` to `-c4` and `-c3-elevated` variants, bundle copies, Codex `core.json` |
| `.claude/skills/orchestrate/SKILL.md`, `.agents/skills/orchestrate/SKILL.md` | Native in both trees | New sections `## Task Commit Cadence (issue #1274)` and `## Gate Denial Recording (issue #1274)`, placed away from the #1273 sections. | Bundle copies |
| `.claude/skills/epic-run/SKILL.md` | Native Claude | Resume procedure for a stopped child: resume prompt shape, sibling-worktree command forms, checkpoint archival, recovery pointer. | Claude bundle copy |
| `.claude/skills/parallel-orchestrate/SKILL.md` | Native, with `.agents` target per the matrix | Resume and recovery pointer for parallel items (rule PA-1 to PA-3). | Every copy the parity matrix lists |
| New `.claude/skills/child-worktree-recovery/SKILL.md` | Native Claude (Codex deferred) | Recovery procedure, receipt, commands, archival, policy-level statement. | Claude bundle copy; `core.json`; parity-matrix entry |
| `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Stages.ps1` | Native | `Get-EpicProgressBlockage` renders `gate_denial` (rule GD-4). | Claude bundle copy |
| `scripts/harness-generation/sources/rules/orchestrator-state.md` | Harness source | Document the tolerated `gate_denial` key (rule GD-1 to GD-3). | Regenerate `.claude/rules/orchestrator-state.md`, `.agents/skills/orchestrator-state/SKILL.md`, the Copilot instruction, bundle copies |
| `.agents/skills/execution-environment/SKILL.md` | Source of the brief | New bullet in `## Hook Execution Context` after the post-fan-in allowance bullet. | `.claude/skills/execution-environment/SKILL.md` and both bundle copies, byte-identical |
| `extensions/drm-copilot/resources/claude-customizations/core.json` (and Codex `core.json` through the generator) | Manifest | List every new Claude file. | — |
| `config/harness-parity-matrix.json` | Configuration | Entry for the new skill `child-worktree-recovery` only; the matrix has no entry kind for hook helpers or `.claude/lib` modules. | — |
| `quality-tiers.yml` | Configuration | Entry for the new project `.claude/lib/child-recovery`, tier T3. | — |

No file listed under Explicitly excluded is edited. Every new production file stays under 500 lines.

#### Functions/classes/CLI commands impacted:
- `Get-OrchestrationEpicScopeDecision` (new optional `-Envelope` parameter; step-aside and recovery-leg branch on `target-mixed`).
- New `Get-OrchestrationEpicBoundChildAdmission` (in `hook-epic-bound-child.ps1`).
- New `Get-OrchestrationChildRecoveryResult` (in `enforce-orchestration-preimplementation-gate-child-recovery.ps1`).
- New module functions in `ChildWorktreeRecovery.psm1`: `Get-ChildRecoveryRecord`, `Get-ChildRecoveryPathList`, `Find-ChildRecoveryPrivacyFinding`, `New-ChildRecoveryReceipt`, `New-ChildRecoveryMessage`, `Format-ChildRecoveryCommand`, `Invoke-ChildRecoveryPlan`, and the exported baseline accessor `Get-ChildRecoveryHostTokenPatternId`. Names are binding for tests; internal helpers may be added.
- New CLI: `Invoke-ChildWorktreeRecovery.ps1 -IssueNumber <N> [-Mode Plan]`.
- `Resolve-OrchestratorOutputOwnerPassDownChild` (new optional `-Branch`).
- `Get-EpicProgressBlockage` (renders `gate_denial`).

#### Data flow and validation changes:

##### Bound-child step-aside (fix 1)
Inserted in `Get-OrchestrationEpicScopeDecision` after `Resolve-OrchestrationEpicTargetVerdict`, evaluated only when the verdict is `target-mixed` and the payload envelope carries `agent_id`. When `Get-OrchestrationEpicBoundChildAdmission` reports `Admitted`, the epic-scope decision returns `$null`, so the unchanged single-feature path decides against the child worktree's own checkpoint.

- BC-1 Session-root scope: the session-root scope resolves to epic scope.
- BC-2 Single live target worktree: the per-segment target result of `Get-OrchestrationCommandTarget` is resolved, and every target lies in one registered live worktree W (from the prunable-filtered porcelain listing) that is not the session root. A relative path, a git segment without `-C`, a classified non-git segment, a relative `-C` selector, or a second worktree fails BC-2.
- BC-3 Subagent caller: the payload envelope carries a non-empty `agent_id`.
- BC-4 Prompt binding: the caller's delegation prompt, read from its subagent transcript through the existing readers (`Get-OwnerDirectiveSubagentTranscriptPath`, `Read-TranscriptHead`, `Get-TranscriptFirstUserText`), carries exactly one `branch:` label and exactly one canonical issue line `Canonical issue number for this feature is <N>.`
- BC-5 Recorded non-terminal child: W's HEAD branch equals the `branch:` label, and equals the `branch_name` of exactly one `features[]` entry of the governing epic checkpoint, whose `merge_status` is one of `worktree_created`, `pr_open`, `ci_green`, `merge_conflict`, and whose `issue_num` equals the prompt's canonical issue number. `not_started`, `merged`, `worktree_removed`, and `blocked_conflict_loop_limit` fail BC-5.
- BC-6 Child checkpoint ready: after the step-aside, the single-feature path reads W's `artifacts/orchestration/orchestrator-state.json` and requires `Test-OrchestrationReady`, exactly as for an isolated child. A not-ready checkpoint is denied with the single-feature path's existing text.
- BC-7 Refusal text: a call failing any of BC-1 to BC-5 keeps today's verdict and deny text unchanged.
- BC-8 Cost bound: the transcript is read only when the verdict is `target-mixed` and `agent_id` is present.

Resume prompt shape (procedure text in `epic-run` and the new skill): the resumed child orchestrator's prompt carries one `branch: <branch_name>` line and the canonical issue line; the orchestrator's delegations to its workers carry the same lines. The resumed child and its workers use the sibling-worktree command forms of `.claude/rules/bash-command-shape.md`: absolute-path Read/Write/Edit, `git -C <abs W>`, `sh <abs W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh <suite>`, and `sh <SCRATCH>/<file>.sh` for formatters and linters (a classified non-git segment such as `npx --prefix <W> prettier` maps to the session root and stays denied). Before resuming, any superseded child checkpoint in another worktree for the same issue is moved to `artifacts/orchestration/handoff/orchestrator-state.issue-<N>.<yyyy-MM-ddTHH-mm>.json` beneath that worktree (issue #673 hygiene convention).

##### Coordinator recovery entry point (fix 3)
`Invoke-ChildWorktreeRecovery.ps1 -IssueNumber <N>` (mode `Plan`, the only mode), run by the main session from the coordinator root:

- CR-1 Checkpoint read: reads `artifacts/orchestration/epic-orchestrator-state.json` (`features[]`) at the session root; when absent, reads `artifacts/orchestration/parallel-orchestrator-state.json` (`items[]`). Neither present gives `CHILD_RECOVERY_CHECKPOINT_MISSING`; unparsable gives `CHILD_RECOVERY_CHECKPOINT_INVALID`.
- CR-2 Record selection: selects the record whose issue equals `-IssueNumber`. None gives `CHILD_RECOVERY_RECORD_NOT_FOUND`; more than one gives `CHILD_RECOVERY_RECORD_AMBIGUOUS`; a terminal `merge_status` (`not_started`, `merged`, `worktree_removed`, `blocked_conflict_loop_limit`) gives `CHILD_RECOVERY_RECORD_TERMINAL`; an empty `branch_name` gives `CHILD_RECOVERY_BRANCH_MISSING`.
- CR-3 Worktree resolution: resolves W through `Resolve-AgentTargetWorktree -CommandBranch <branch_name> -Policy FailClosedOnIdentity`. `worktree_path` is never read. A non-resolved result gives `CHILD_RECOVERY_WORKTREE_UNRESOLVED: <resolver reason code>`; W equal to the session root gives `CHILD_RECOVERY_WORKTREE_IS_SESSION_ROOT`.
- CR-4 Path list: from `git -C W status --porcelain=v1 -z --untracked-files=all`, builds two sets from the entries. An index-column `D` path and the source path of an index-column `R` join the full path set only (their index status is already final); the source path of an index-column `C` joins neither set (it is unchanged, and the staged index read with `--no-renames` never lists it); every other modified, added, worktree-deleted, staged, or untracked path (including the destination of a rename or copy) joins both the full path set and the add operand set. A path that appears in several entries joins the add operand set when any of its entries adds it. Both sets exclude `.claude/agent-memory/` and its descendants, exclude ignored files (no `--ignored`), convert to forward slashes, de-duplicate, and sort ordinally. An empty full path set gives `CHILD_RECOVERY_NOTHING_TO_COMMIT`.
- CR-5 Privacy scan: scans the content of every listed path that is present in the worktree (paths absent from the worktree, namely an index deletion, a rename source, and a worktree deletion, are not scanned, unless another entry of the same path shows it present, in which case it is scanned) with a host-token baseline whose pattern ids equal the ids `HT1` to `HT6` of `preserve_scan_host_tokens` in `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_preserve_lib.sh`, with matching semantics for Windows and WSL user paths, `/home/<user>`, 8.3 short names, e-mail addresses, and Windows profile variables. E-mail matches whose domain is a reserved example domain (`example.com`, `example.net`, `example.org`, `example.invalid`, `*.example`, `*.invalid`, `*.test`, `*.localhost`) or whose local part starts with `noreply` are allowed. Each finding prints `CHILD_RECOVERY_PRIVACY_FINDING: <relative path> <pattern id>`; the matched text is never printed or stored. Any finding stops the run with exit code 3 and writes no receipt.
- CR-6 Receipt: writes `artifacts/orchestration/recovery/recovery.issue-<N>.json` at the session root (schema in Technical specifications), carrying the full path set as `paths` and the add operand set as `add_paths`, overwriting a previous receipt for the same issue.
- CR-7 Message file: writes `artifacts/orchestration/recovery/recovery.issue-<N>.message.txt` at the session root, whose first line is `wip(<scope>): recover uncommitted child work (#<N>)` (subject starts `wip(`, names the issue) and whose body names the branch, the HEAD SHA, and the receipt's relative path; no absolute path.
- CR-8 Printed commands: prints, in order, `git -C '<W>' add -- <add paths>` (each path single-quoted), `git -C '<W>' commit -F '<session root>/artifacts/orchestration/recovery/recovery.issue-<N>.message.txt'`, and `git -C '<W>' push -u origin <branch>`. The add line is printed only when the add operand set is non-empty, and lists exactly that set; when every path is already staged as final, only the commit and push lines are printed. The `-C` value of every line and the `-F` path are single-quoted with the `'\''` escaping used for operands. Absolute paths appear only in console output, never in the receipt or message file.
- CR-9 Purity: `ChildWorktreeRecovery.psm1` performs no I/O except through injected git, file, and clock seams; the entry point binds the real seams and holds no logic beyond argument handling, seam binding, output, and exit code.
- CR-10 Archival text: the skill instructs moving a superseded child checkpoint to `artifacts/orchestration/handoff/` in its own worktree before resume or relaunch; the script itself moves no file.

##### Child recovery gate leg (fix 3)
`Get-OrchestrationChildRecoveryResult` is called from `Get-OrchestrationEpicScopeDecision` only when the verdict is `target-mixed`, the call is a Bash command leg, and the bound-child step-aside did not admit it. Allowed returns an allow decision; otherwise the call is denied with today's text plus the suffix of RL-10.

- RL-1 Applicability: BC-1, BC-2, and BC-5 (without the prompt-issue conjunct) hold for W; the issue `<N>` is the `issue_num` of the matched `features[]` entry. When applicability fails the leg reports `NotApplicable` and the deny text is unchanged.
- RL-2 Receipt presence and validity: `artifacts/orchestration/recovery/recovery.issue-<N>.json` at the session root exists, parses, has `schema_version` 1, `issue` equal to `<N>`, `branch` equal to W's HEAD branch, `scan.result` `clean`, a `paths_sha256` equal to the SHA-256 of the canonical path-list text (paths joined by `\n`, UTF-8, no trailing newline), and an `add_paths` key that is present and is an array of non-empty strings, each a member of `paths`, with no duplicates; otherwise `CHILD_RECOVERY_RECEIPT_INVALID`.
- RL-3 Freshness: `created_at` is not later than the clock reading and not older than `$script:ChildRecoveryReceiptMaxAgeMinutes` (fixed at 60 minutes).
- RL-4 HEAD binding: `worktree_head_sha` equals W's current HEAD SHA.
- RL-5 Single segment: the command is exactly one segment (no `&&`, `;`, `|`, `||`, newline, or subshell).
- RL-6 Add shape: `git -C <W> add -- <paths>` with `-C` value equal to W (absolute, forward-slash, normalized), no option other than `--`, and an operand set equal to the receipt's `add_paths` (ordinal, forward slashes, order-insensitive, no duplicates). With an empty `add_paths`, every add is denied with `CHILD_RECOVERY_PATHS_MISMATCH`.
- RL-7 Commit shape: `git -C <W> commit -F <file>` or `--file <file>` / `--file=<file>`, no other option (in particular no `-a`, `--all`, `--amend`, `-m`, `--message`, `--no-verify`, `-n`, `--only`, `-i`, `--include`, `--allow-empty`) and no pathspec; `<file>` resolves to the receipt's `message_file` joined to the session root.
- RL-8 Staged-index binding: for a commit, W's staged index read through `Get-OrchestrationGateStagedIndex` equals the receipt's `paths`. With an empty `add_paths`, the commit is admitted on the staged-index binding alone.
- RL-9 Caller: any caller (main session or subagent) may use the leg; the receipt is the control.
- RL-10 Failure suffix: when the leg was applicable (RL-1) and any of RL-2 to RL-8 fails, the deny reason is today's text followed by ` Child recovery leg not applied: CHILD_RECOVERY_<CODE>: <detail>`.
- RL-11 Parallel: no gate leg applies to parallel items; a parallel coordinator root is not epic scope, so `git -C <W> add/commit` is decided by W's own checkpoint.

##### Task commit cadence (fix 2)
- TC-1 After each completed task of the S5 execution delegation (once the task is checked off), `atomic-executor` stages only the task's changed and created paths (plan-listed files, their tests and mirrors, evidence files, the plan file, and AC source files it checked off) with `git add -- <paths>` (or `git -C <abs W> add -- <paths>` when bound to a sibling worktree), never `git add -A` or `git add .`, and never a path under `.claude/agent-memory/`.
- TC-2 The commit message comes from a single-quoted `-m` argument or from `-F <SCRATCH file>`; no heredoc.
- TC-3 After a `[phase-gate]` task passes and is committed, the executor runs `git push -u origin <branch>`; never a forced push.
- TC-4 The cadence applies to the S5 execution delegation only; R3 remediation delegations keep today's behavior. TC-1 to TC-4 are stated in one paragraph directly after the `[expect-fail]` paragraph of `## Execution Protocol` in the `atomic-executor` source, not as a numbered step after Check off and not on the Git line of `## Toolchain Commands`, because those locations break `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` (decision D-9).
- TC-5 The new orchestrate section `## Task Commit Cadence (issue #1274)` states that an empty staged set at the Pre-Feature-Review Commit is not an error when task commits exist on the branch since the merge base, and that the orchestrator then records the existing head and continues.
- TC-6 The same section states the planner guidance: a task's acceptance assertions anchor on `git diff --name-only <base>...HEAD`, where `<base>` is `git merge-base <recorded base branch> HEAD`, plus `git status --porcelain` for the current task's paths only; no assertion depends on an earlier task's uncommitted state.

##### Stop-hook child resolution (fix 5)
- SH-1 `Resolve-OrchestratorOutputOwnerPassDownChild -Issue <N> -Branch <b>` builds the prompt `branch: <b>` followed by the canonical issue line when `<b>` is non-empty, and the canonical issue line alone otherwise.
- SH-2 Every caller (epic `features[]` and parallel `items[]`) passes the record's `branch_name` (empty when absent).
- SH-3 With several live worktrees whose checkpoints record the same issue, a branch label selects the branch's worktree when its checkpoint records the issue (`Resolved`); without a branch label the result stays `TARGET_WORKTREE_AMBIGUOUS` (unchanged).
- SH-4 A resume prompt carrying a `branch:` label resolves the child's own stop to the branch's worktree through `Resolve-OrchestratorOutputItemTarget`.

##### Gate denial reporting (fix 6)
- GD-1 `gate_denial` is an optional top-level key of an `orchestrator-state` checkpoint: an object with string fields `code` (for example `PREIMPLEMENTATION_GATE_BLOCKED`), `reason_code` (for example `target-mixed`), `detail` (the deny text with no absolute path; paths reduced to their worktree-relative form or `<W>`), and `recovery` (for example `/child-worktree-recovery`).
- GD-2 A checkpoint with `gate_denial` records `blocked_reason` `policy_hold`; the existing validators accept it unchanged (no unknown-key rule); a checkpoint without the key validates exactly as before.
- GD-3 The orchestrator records `gate_denial` when a child or worker return reports a preimplementation gate denial, and clears it when the item resumes (section `## Gate Denial Recording (issue #1274)`).
- GD-4 `Get-EpicProgressBlockage` reports `policy_hold (gate: <reason_code>; recovery: <recovery>)` when `blocked_reason` is `policy_hold` and `gate_denial.reason_code` is non-empty; `policy_hold (gate: <reason_code>)` when `recovery` is empty; plain `policy_hold` when `gate_denial` is absent, not an object, or has an empty `reason_code`. Every other reason is unchanged.

##### Parallel runs (research section 11)
- PA-1 Fix 1: parallel items are not affected by the defect (the coordinator root on `parallel/<slug>-plan` is not epic scope); the resume prompt shape and sibling-worktree command forms still apply and are stated in `parallel-orchestrate`.
- PA-2 Fixes 2, 3 (script and skill, no gate leg), 5, and 6 apply to parallel items.
- PA-3 Fix 3 for a parallel item whose checkpoint is not ready: the script plans, but the commands are decided by W's own checkpoint and may be denied; the skill states this.

#### Error handling and logging updates:
- Bound-child refusals emit no new text (BC-7).
- Recovery leg failures append the RL-10 suffix with a `CHILD_RECOVERY_*` code.
- Recovery script errors print one `CHILD_RECOVERY_<CODE>: <detail>` line to standard error and exit with the code listed below. Detail never contains a matched privacy token.

#### Rollback/feature-flag considerations (if applicable):
No feature flag. Rollback is a revert of the change; no data migration. A receipt left in `artifacts/orchestration/recovery/` after a revert is inert. Deleting a receipt disables the recovery leg for that issue.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

Receipt `artifacts/orchestration/recovery/recovery.issue-<N>.json` (session root, gitignored):

```json
{
  "schema_version": 1,
  "issue": 4242,
  "branch": "feature/synthetic-child-4242",
  "worktree_head_sha": "0123456789abcdef0123456789abcdef01234567",
  "paths": ["docs/example.md", "src/example.ps1"],
  "add_paths": ["docs/example.md", "src/example.ps1"],
  "paths_sha256": "<lowercase hex SHA-256 of the canonical path-list text>",
  "message_file": "artifacts/orchestration/recovery/recovery.issue-4242.message.txt",
  "scan": { "pattern_set": "child-recovery-host-tokens-v1", "pattern_ids": ["HT1", "HT2", "HT3", "HT4", "HT5", "HT6"], "result": "clean" },
  "created_at": "2026-12-04T21:30:00Z"
}
```

No field holds an absolute path. `created_at` is a UTC ISO 8601 reading from the clock seam.

Script exit codes:

| Exit | Meaning | Codes |
|---|---|---|
| 0 | Plan written; receipt, message file, and commands printed | — |
| 1 | Unexpected error | `CHILD_RECOVERY_UNEXPECTED` |
| 2 | Input, checkpoint, record, or worktree failure | `CHILD_RECOVERY_CHECKPOINT_MISSING`, `CHILD_RECOVERY_CHECKPOINT_INVALID`, `CHILD_RECOVERY_RECORD_NOT_FOUND`, `CHILD_RECOVERY_RECORD_AMBIGUOUS`, `CHILD_RECOVERY_RECORD_TERMINAL`, `CHILD_RECOVERY_BRANCH_MISSING`, `CHILD_RECOVERY_WORKTREE_UNRESOLVED`, `CHILD_RECOVERY_WORKTREE_IS_SESSION_ROOT`, `CHILD_RECOVERY_WRITE_FAILED` |
| 3 | Privacy finding | `CHILD_RECOVERY_PRIVACY_FINDING` |
| 4 | Nothing to commit | `CHILD_RECOVERY_NOTHING_TO_COMMIT` |

Gate leg codes (RL-10 suffix): `CHILD_RECOVERY_RECEIPT_MISSING`, `CHILD_RECOVERY_RECEIPT_INVALID`, `CHILD_RECOVERY_RECEIPT_STALE`, `CHILD_RECOVERY_RECEIPT_FUTURE`, `CHILD_RECOVERY_SCAN_NOT_CLEAN`, `CHILD_RECOVERY_BRANCH_MISMATCH`, `CHILD_RECOVERY_HEAD_MOVED`, `CHILD_RECOVERY_PATH_HASH_MISMATCH`, `CHILD_RECOVERY_COMMAND_SHAPE`, `CHILD_RECOVERY_PATHS_MISMATCH`, `CHILD_RECOVERY_INDEX_MISMATCH`, `CHILD_RECOVERY_MESSAGE_FILE_MISMATCH`.

`Get-OrchestrationEpicBoundChildAdmission` output: `[pscustomobject]@{ Admitted = <bool>; Failure = <string or $null>; WorktreeRoot = <string or $null>; Issue = <int or $null> }`. Failure values (internal, never printed): `not-target-mixed`, `no-agent-id`, `target-not-single-worktree`, `transcript-unreadable`, `branch-label-count`, `issue-line-count`, `branch-not-recorded`, `merge-status-terminal`, `issue-mismatch`, `head-branch-mismatch`.

`Get-OrchestrationChildRecoveryResult` output: `[pscustomobject]@{ Status = 'Allowed' | 'Denied' | 'NotApplicable'; Code = <string or $null>; Detail = <string or $null> }`.

#### Required configuration keys and defaults:
- `$script:ChildRecoveryReceiptMaxAgeMinutes = 60` in the recovery leg file. Not configurable.
- Pattern set name `child-recovery-host-tokens-v1`.
- No new settings, permissions, or environment variables.

#### Backward-compatibility expectations:
- A checkpoint without `gate_denial` validates and renders exactly as before.
- An epic child launched with worktree isolation is decided exactly as before.
- The stop hook resolves a record without `branch_name` exactly as before.
- Plans written before this change remain valid; per-task commits only empty porcelain status earlier.

#### Performance constraints (latency/throughput/memory):
- No additional I/O on any gate call whose epic-scope verdict is not `target-mixed` (BC-8).
- The transcript head read on a bound candidate reuses `Read-TranscriptHead` (bounded head read).
- The recovery script runs on demand; no latency target.

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access):
  - The runtime writes nested-subagent transcripts as `subagents/agent-<agent_id>.jsonl` beside the root transcript, as `Get-OwnerDirectiveSubagentTranscriptPath` assumes (research open question 6; the plan confirms it or adds a fallback that refuses).
  - Claude Code offers no way to attach an isolated subagent to an existing worktree (sub-agents documentation, research section 2.1).
  - Hooks for isolated subagents run the default branch's copies; the branch behavior is proven by Pester suites, not by a live isolated run.
- Constraints (budget, performance, compatibility):
  - Harness sources only; generated files are regenerated through `scripts/harness-generation/Invoke-HarnessGeneration.ps1` and the Codex generator, never hand-edited.
  - No general bypass of any gate.
  - No new Python; PowerShell for hooks and libraries.
  - No absolute paths, personal data, user names, home paths, or destination-specific names in any committed file or example; synthetic values such as `/synthetic-worktrees/epic-coordinator`, `example-agent`, `user@example.invalid`.
  - Tests run in parallel only; no temporary files; per-file line coverage at least 85% for PowerShell.
  - `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` gains no line.
  - No process-reduction ledger entry: the change adds commits and reduces no evidence, plan, or gate requirement.
- External dependencies (services, libraries, releases):
  - None. The `gate_denial` key needs no extension release because no validator changes.

## Data / API / Config Impact
- User-facing or API changes: new skill `child-worktree-recovery`; new script `Invoke-ChildWorktreeRecovery.ps1`; new gate-leg deny suffix; new progress-report rendering for `policy_hold` with `gate_denial`.
- Data or migration considerations: new gitignored artifacts under `artifacts/orchestration/recovery/`; optional checkpoint key `gate_denial`. No migration.
- Logging/telemetry updates (if any): `CHILD_RECOVERY_*` codes on the gate deny suffix and on script standard error.
- Compatibility notes (CLI flags, config schemas, versioning): checkpoint schemas gain one tolerated optional key; `blocked_reason` vocabulary unchanged.

## Test Strategy
Seeded from issue:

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

- Regression tests to add or update (Pester; in-memory seams; forward-slash synthetic roots such as `/synthetic-worktrees/epic-coordinator` and `/synthetic-worktrees/child-4242`; `Join-Path`; no temporary files; no read of gitignored `artifacts/`):
  - New `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1`: drives `Invoke-OrchestrationPreimplementationGateDecision` with the `EpicScopeResolution` mocks and baseline helpers used by `enforce-orchestration-preimplementation-gate.EpicScopeTargets.Tests.ps1`, an injected envelope (`agent_id`, `transcript_path`), and a transcript-reader seam. Rows: bound Edit allowed against a ready child checkpoint; bound `git -C <W> add` allowed; refusals with today's text for unbound caller (no step-aside without binding), no `agent_id`, branch not recorded, terminal `merge_status` (each terminal value), issue mismatch, two branch labels, two targets, relative `-C`, session-root segment (git without `-C` and classified non-git segment); bound Edit denied when the child checkpoint is not ready.
  - New `tests/scripts/claude-hooks/hook-epic-bound-child.Tests.ps1`: unit rows for each `Failure` value of `Get-OrchestrationEpicBoundChildAdmission`.
  - New `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1`: injected staged-index seam, in-memory receipt text, clock seam. Rows: exact add allowed; exact commit (`-F`, `--file`, `--file=`) allowed; extra path; missing path; duplicate path; stale receipt; future receipt; HEAD moved; branch mismatch; path-hash mismatch; scan not clean; missing receipt; invalid receipt; `-a`; `--amend`; `-m` instead of `-F`; `--no-verify`; pathspec on commit; wrong message file; chained segment; index mismatch; not applicable (unrecorded branch) keeps today's text without suffix; parallel coordinator root not affected.
  - New `tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1`: every CR rule and exit code with injected git, file, and clock seams; porcelain `-z` parsing (rename, deleted, staged, untracked, `.claude/agent-memory/` exclusion); privacy rows per pattern id, reserved-domain and `noreply` allowances, and an assertion that output never contains the matched text; receipt shape and `paths_sha256`; message subject; printed commands; a parity row asserting `Get-ChildRecoveryHostTokenPatternId` equals the `ids=(...)` set parsed from the `preserve_scan_host_tokens` text of `cleanup_worktrees_preserve_lib.sh`.
  - New `tests/scripts/claude-lib/child-recovery/Invoke-ChildWorktreeRecovery.Tests.ps1`: entry-point wiring and exit-code mapping with mocked module functions.
  - Updated `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`: three worktrees whose checkpoints record one issue resolve to the branch's worktree with a branch label (`Resolved`) and stay ambiguous without it; parallel `items[]` record passes its branch.
  - Updated `tests/scripts/claude-hooks/validate-orchestrator-output-target.Tests.ps1`: resume prompt with a `branch:` label resolves to the branch's worktree among duplicates.
  - New `tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1`: one synthetic topology (coordinator on the integration branch, child W with modified and untracked entries reproducing the reported mix in an in-memory porcelain text, a duplicate preparation checkpoint for the same issue) composing: unbound resume denied `target-mixed`; bound resume Edit allowed; recovery plan produces the receipt and commands; the recovery add and commit admitted by the gate leg; the stop hook resolving one checkpoint by branch.
  - Updated `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Stages.Tests.ps1`: every GD-4 row.
  - New `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1` (pattern of `child-ci-opt-out-skill-contract.Tests.ps1`): required wording in every copy of the new skill, `epic-run`, `parallel-orchestrate`, both orchestrate trees, the generated `atomic-executor` outputs, the orchestrator-state rule outputs, and the execution-environment brief; byte-identity of the brief copies; absence of absolute paths and personal tokens in new text.
- Unit tests (pytest) for the fixed behavior and boundaries: not applicable; no Python is added or changed.
- Edge cases and negative scenarios: listed per suite above; every BC and RL refusal has its own row.
- Error handling and logging verification: deny text equality for every refusal; suffix format for every RL code; script standard-error codes and exit codes.
- Coverage impact and targets for changed lines/modules: at least 85% line coverage per new PowerShell file (`hook-epic-bound-child.ps1`, the recovery leg file, `ChildWorktreeRecovery.psm1`, `Invoke-ChildWorktreeRecovery.ps1`) and no reduction on changed lines of edited files; coverage entries derive through `config/poshqc-coverage.json`.
- Toolchain commands to run (format → lint → type-check → test): PowerShell formatter (`Invoke-Formatter`), PSScriptAnalyzer, Pester through the repository launcher in parallel; harness generator `-Check`, the Codex generator `--check`, and the push-down contract tests named in `## Contract Tests That Pin Mirrored Files`; `Invoke-PoshQCLeakScan` clean for every new test file.
- Manual validation steps (if required): none required; branch hook behavior for isolated subagents is proven by Pester and recorded in evidence.


## Acceptance Criteria
Numeric note: the research record carries no `## Numeric Derivation Evidence` section, so no criterion below asserts a count or population of repository members. Membership is asserted by set equality or by reference to a named rule.

Behavior (verifiable locally):
- [x] BC-1 to BC-5: a subagent whose delegation prompt binds it to a recorded non-terminal child branch and issue, and whose targets all lie in that child's live worktree, is admitted by the epic-scope decision stepping aside; asserted by `enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1` (bound Edit and bound `git -C` add rows).
- [x] BC-6: a bound call is denied with the single-feature path's existing text when the child worktree's checkpoint is not ready; asserted by the BoundChild suite.
- [x] BC-7: each refusal case (no `agent_id`, branch not recorded, each terminal `merge_status`, issue mismatch, duplicate branch label, two targets, relative `-C`, session-root segment, unbound caller) keeps today's verdict and deny text byte for byte; asserted by the BoundChild and `hook-epic-bound-child.Tests.ps1` suites.
- [x] BC-8: the transcript reader seam is not invoked when the verdict is not `target-mixed` or `agent_id` is absent; asserted by the BoundChild suite.
- [x] CR-1 to CR-4: the recovery module reads the coordinator checkpoint, selects the non-terminal record, resolves the worktree through `Resolve-AgentTargetWorktree` by branch without reading `worktree_path`, and lists changed, staged, and untracked paths excluding `.claude/agent-memory/` and ignored files; each error code is asserted by `ChildWorktreeRecovery.Tests.ps1`.
- [x] CR-5: the privacy scan pattern ids equal the id set of `preserve_scan_host_tokens`, reserved example domains and `noreply` addresses are allowed, a finding exits 3 with `CHILD_RECOVERY_PRIVACY_FINDING` lines that never contain the matched text, and no receipt is written; asserted by `ChildWorktreeRecovery.Tests.ps1`.
- [x] CR-6 to CR-8: the receipt matches the schema in Technical specifications with no absolute path, the message subject starts `wip(` and names the issue, and the printed commands are the add (only for a non-empty add operand set), commit `-F`, and push lines in that order, with quoted `-C` and `-F` values; asserted by `ChildWorktreeRecovery.Tests.ps1`. Evidence: module rows 'writes add_paths and prints the add line with the add operands only' and 'prints no add line when every path is already staged as final' (`evidence/other/task-check.P1-T2.2026-12-05T12-32.md`), 'quotes the -C value and the -F path for <Label>' and the updated 'prints the add, commit, and push commands in order' (`evidence/other/task-check.P1-T3.2026-12-05T12-43.md`); real git and the real gate (`evidence/qa-gates/real-git-recovery-check.2026-12-05T13-16.md`); remediation gate, 2061 passed and 0 failed, module 100% line coverage (`evidence/qa-gates/remediation-gate.2026-12-05T13-33.md`).
- [x] CR-9: `Invoke-ChildWorktreeRecovery.ps1` maps each module outcome to the exit-code table; asserted by `Invoke-ChildWorktreeRecovery.Tests.ps1`.
- [x] RL-1 to RL-8: the gate leg admits the exact receipt add and the exact `-F`/`--file` commit, and denies extra, missing, or duplicate paths, stale or future receipts, moved HEAD, branch or hash mismatch, unclean scan, forbidden commit options, pathspecs, wrong message file, chained segments, and index mismatch; asserted by `enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1`.
- [x] RL-10: every leg failure appends ` Child recovery leg not applied: CHILD_RECOVERY_<CODE>: <detail>` to today's text, and a not-applicable call keeps today's text without suffix; asserted by the child-recovery suite.
- [x] RL-11 and PA-1: a parallel coordinator root is not affected by the step-aside or the recovery leg; asserted by the child-recovery and BoundChild suites.
- [x] SH-1 to SH-3: with several live worktrees whose checkpoints record one issue, the owner-pass-down child resolution returns `Resolved` for the record's branch when `branch_name` is present and stays ambiguous when it is absent; asserted by `validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`.
- [x] SH-4: a resume prompt with a `branch:` label resolves the child's stop to the branch's worktree among duplicates; asserted by `validate-orchestrator-output-target.Tests.ps1`.
- [x] GD-4: the epic progress report renders `policy_hold (gate: <reason_code>; recovery: <recovery>)`, the variant without recovery, and plain `policy_hold` for absent or malformed `gate_denial`; asserted by `Get-EpicProgressReport.Stages.Tests.ps1`.
- [x] Interrupted-child scenario: one synthetic topology composes the unbound denial, the bound admission, the recovery plan, the admitted recovery add and commit, and single-checkpoint stop-hook resolution; asserted by `interrupted-child-scenario.Tests.ps1`.

Documentation and generated surfaces (verifiable locally):
- [x] TC-1 to TC-4: the `atomic-executor` source states, in one paragraph directly after the `[expect-fail]` paragraph of `## Execution Protocol`, the per-task staging of only the task's paths (excluding `.claude/agent-memory/`), the single-quoted `-m` or `-F` message, the push after a passing `[phase-gate]` task, and the S5-only scope, with `## Toolchain Commands` unchanged; every generated executor output matches the generator; asserted by the skill-contract suite, the generator checks, and `ProcessReductionChain.Ledger.Tests.ps1`.
- [x] TC-5 and TC-6: both orchestrate trees carry `## Task Commit Cadence (issue #1274)` with the empty-staged-set rule and the merge-base-anchored assertion guidance, and the `## Pre-Feature-Review Commit`, pre-R4 commit, halt, and stage-timing text is unchanged from the base commit; asserted by the skill-contract suite and a diff check.
- [x] GD-1 to GD-3: the orchestrator-state rule source documents the tolerated `gate_denial` key and its generated outputs match, and both orchestrate trees carry `## Gate Denial Recording (issue #1274)`; the `blocked_reason` vocabulary files are unchanged; asserted by the skill-contract suite and the generator check.
- [x] Resume procedure: `epic-run` and the new `child-worktree-recovery` skill state the resume prompt shape, the sibling-worktree command forms, checkpoint archival to `artifacts/orchestration/handoff/`, the recovery commands, and the policy-level statement; `parallel-orchestrate` states PA-1 to PA-3; asserted by the skill-contract suite. Evidence: rows `SKILL-ARCHIVE [<file>]` and `SKILL-NOCOPY [<file>]` for both skill copies, failing before and passing after the move wording (`evidence/other/task-check.P1-T7.2026-12-05T13-11.md`); remediation gate union with the skill-contract suite, 0 failed (`evidence/qa-gates/remediation-gate.2026-12-05T13-33.md`).
- [x] Execution-environment brief: the `## Hook Execution Context` bullet placed after the post-fan-in allowance bullet states the bound-child step-aside, the recovery leg, and the Codex gap, and every copy of the brief is byte-identical; asserted by the skill-contract suite.
- [x] Mirrors and listings: every changed or new `.claude` file has a byte-identical bundle copy under `extensions/drm-copilot/resources/claude-customizations/`, and is listed in `core.json`; the new skill `child-worktree-recovery` also has a `config/harness-parity-matrix.json` entry (the matrix has no entry kind for hook helpers or `.claude/lib` modules); generator `-Check`, the Codex generator `--check`, and the push-down contract tests pass.
- [x] Gate file line budget: `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` differs from the base commit only on the `Get-OrchestrationEpicScopeDecision` call line and has the same line count; no excluded file (Scope & Non-Goals) is changed.
- [x] Privacy: no committed file added or changed by this branch contains an absolute path, home path, user name, personal e-mail address, or destination-specific name; asserted by the skill-contract suite's token check over the changed files.
- [x] Coverage: each new PowerShell production file reaches at least 85% line coverage and changed lines of edited files keep their coverage; recorded in `evidence/coverage/`.
- [x] Full local toolchain pass (format, lint, Pester through the parallel launcher, generator checks, `Invoke-PoshQCLeakScan`) completes clean in a single pass.

Pending-CI (checked off at S9 by the item's own orchestrator run after `ci_gate.conclusion` is `success`):
- [x] CI on the PR head is green, including the Linux hook-suite job running `tests/scripts/claude-hooks` on a case-sensitive file system.
- [x] CI file-size check passes for every new and changed file.
- [x] CI push-down manifest dependency-closure check (`test_push_down_pack_manifest_dependency_closure.py`) passes for the new `$PSScriptRoot` dot-sources.

## Risks & Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Bound-child condition too loose becomes a general bypass | Any coordinator-session agent could edit any ready worktree | Conjuncts BC-1 to BC-6, a refusal row for each excluded shape, step-aside only on `target-mixed`, and "policy-level control" stated in the leg headers, skill, and brief |
| Receipt forgery by any writer of `artifacts/orchestration/` | Recovery leg admits a forged list | Receipt bound to HEAD SHA, path hash, staged index, and freshness; stated as a policy-level control |
| Transcript read latency on the epic-scope path | Slower gate calls | Read only on `target-mixed` with `agent_id` (BC-8) |
| Nested-subagent transcript path differs from `subagents/agent-<agent_id>.jsonl` | Bound child refused (fails closed) | Plan confirms the path; an unreadable transcript is a refusal, never an admission |
| Per-task commits break plans that assert on earlier porcelain state | Task checks fail | TC-6 planner guidance |
| R3 cadence absent | A stop during remediation still strands R3 work | Recovery script covers it; follow-up after #1273 merges |
| HT5 matches synthetic fixture e-mail addresses | False privacy findings | Reserved-domain and `noreply` allowances (CR-5) |
| Long recovery path lists exceed command-line length | Add command cannot run | The reported sizes fit within the Windows command-line limit; the skill states the limit, and an oversize list is recorded as a known gap for a follow-up (no split form is admitted) |
| Hooks for isolated subagents run default-branch copies | Live proof not possible on the branch | Pester suites prove branch behavior; recorded in evidence |
| Codex gap | Codex children keep today's behavior | Stated in the execution-environment brief; follow-up |

Overlap with other open work:

| Surface | Other change | This change | Merge handling |
|---|---|---|---|
| `enforce-orchestration-preimplementation-gate.ps1` | #1273 edits the index-0 line of `Test-ImplementationCommand` | Edits only the epic-scope call line in place | Distinct hunks; either order merges |
| `.claude/skills/orchestrate/SKILL.md` (both trees) | #1273 edits Pre-Feature-Review Commit, pre-R4, halt, stage-timing | New sections only, placed away from those | No overlapping hunks |
| `atomic-executor` source | #1273 boundary "Workers do not commit" | Per-task commits excluding `.claude/agent-memory/` | Read as "no memory commit duty" |
| Execution-environment brief (all copies) | #1273 adds bullets | One bullet after the post-fan-in allowance bullet | Additive; the second to merge keeps both |
| `core.json`, `config/harness-parity-matrix.json` | #1273 appends entries | Appends entries | Additive at list ends; keep both |
| Privacy scanning | #1273 `AgentMemoryCommit.psm1` | Own baseline pinned to the same HT ids | Duplication accepted to keep merge order free; consolidate later |
| `extensions/drm-copilot/CHANGELOG.md` | #723 may append | May append | Append-only |
| `epic-orchestrate` skill and `epic-orchestrator` agent | #1273 updates frozen-hash pins | Not edited | No conflict |

## Rollout & Follow-up
- Release/rollout steps: merge to `main`; destinations receive the change on the next push-down after an extension rebuild and reinstall (the push-down serves the installed extension payload).
- Post-fix monitoring or clean-up tasks:
  - Follow-up: Codex gate leg for the bound-child step-aside and the recovery leg.
  - Follow-up after #1273 merges: R3 per-task cadence with a redefined remediation candidate rule.
  - Follow-up: distinct `blocked_reason` member across the authority, mirrors, corpus, and an extension release, if still required.
  - Follow-up: consolidate the child-recovery and #1273 privacy baselines.
- Links: issue #1274; related #1273, #1272, #723, #738, #1163, #673; research `.dev/active/1274-epic-child-resume-after-abnormal-stop/research/research.2026-12-05.md`.
