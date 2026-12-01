# Research: Epic fast mode, direct child merge into the integration branch (Issue #1246)

- Issue: #1246
- Branch: `feature/epic-fast-mode-direct-child-merge-1246`
- Scope: preparation-mode research for the planner. No source file was changed.
- Evidence rule: every statement below was read from the cited file and symbol in this worktree. Facts that need `git show` or `gh` are listed under `## Facts for the Orchestrator to Confirm`; this researcher has no Bash, `git`, or `gh` access.
- File name: the supplied path `research/research.md` does not match the `Test-IsValidResearchFileName` pattern of `.claude/hooks/validate-task-researcher-output.ps1`, so the artifact uses the date-prefixed form; `research/research.md` holds a pointer to this file.

## Summary of Findings

1. Today a direct `git merge --no-ff <child>` in the integration worktree is admitted by every PreToolUse hook on both runtimes. No hook reads `git merge`, `git pull`, or a non-forced `git push`. The "deny otherwise" half of the acceptance criteria therefore requires new enforcement; it is not a relaxation of an existing gate.
2. The #1233 machinery is reusable without a PR for stages L1, L2, and L3 and for the review head-state comparison. Stages 1 (PR number) and B (live base and head) and the review guard's live-head read are PR-bound (`gh pr view`) and must be replaced by git-only equivalents for a PR-less merge.
3. A PR-less epic child on the `large` route fails `require_complete` today in all three validators (`pr_gate` shape error and `Checkpoint missing required agent receipt: pr-author.`) and fails both completion-consistency hooks (`pr_gate (...)` missing). The epic-orchestrator-state validators do not read `pr_number` or `merge_commit_sha` per feature, so they accept a PR-less merged feature unchanged. `Get-EpicMergedFeatureRoots` in `hook-epic-fan-in.ps1` (the #1141 follow-up allowance) rejects it because it requires `pr_number` above 0.
4. Recommended design: one new byte-identical helper file `enforce-epic-merge-gate-direct.ps1` in `.claude/hooks/` and `.codex/hooks/`, dot-sourced by both `enforce-epic-merge-gate.ps1` gates and evaluated before their gh-based scope filter. It brings a structural `git merge` or `git pull` whose target worktree is epic scope into scope, admits only the fast-mode form after stages that reuse the #1233 helpers, and denies every other child merge with `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage <id> (<name>): <detail>`.

## 1. #1233 Implementation End to End

### Manifest and skills

- Manifest key: `child_ci` in the epic manifest frontmatter, documented as a commented optional key in `.dev/templates/epic/epic.md` (bundle copy `extensions/drm-copilot/resources/feature-templates/epic/epic.md`). No code parses it. A repository search for `child_ci` finds it only in skills, the rule, the brief, the template, validators, hooks, tests, and fixtures; `.claude/lib/epic-wave/` does not read it (only `EpicCrossDependency.psm1` reads manifest keys beyond the DAG).
- `.claude/skills/epic-orchestrate/SKILL.md`: `## Epic Dependency Manifest` (values `per_child` or `integration_only`, other values are a malformed manifest and a synthetic Blocking finding); `## Epic-Level Checkpoint` (copied to the top level of the epic checkpoint at kickoff); `## Merge-on-Green Kickoff Parameter` (kickoff line `Child CI: integration_only.`; child records `child_ci: "integration_only"` at its first checkpoint write; the epic orchestrator never dispatches `CI` for the child; the `features[]` entry moves from `pr_open` to `merged` and is never `ci_green`); `## Epic Integration Branch Lifecycle` (integration PR still requires green CI; CI-dependent child criteria are checked off under the #1141 follow-up allowance). The `.agents/skills/epic-orchestrate/SKILL.md` text is separate and carries the same units under `## Manifest Contract`, `## Integration Branch and Child Worktrees`, `## Fan-In and Conflict Handling`, `## Status Projection and Checkpoint`, and `## Final Integration PR`.
- `.claude/skills/epic-run/SKILL.md` `## Scope` and `.agents/skills/epic-run/SKILL.md` `## Procedure`: one paragraph each.
- `.agents/skills/epic-plan/SKILL.md` `## Decomposition and Wave Design`: one list item (write `child_ci: integration_only` only on owner choice; mark CI-dependent criteria pending integration CI). The Claude copy is generated.
- `.claude/skills/orchestrate/SKILL.md`: `## Step S9 — CI Green Gate` (opt-out paragraph), `## Checkpoint Schema — CI Gate Fields` (`local_qc_gate` fields), `## PR Creation Gate` condition 6. `.agents/skills/orchestrate/SKILL.md` carries separate text under `## CI Green Gate` and `## PR Creation Gate`.
- The epic-orchestrator agent carries no `child_ci` text: a search of `.claude/agents/`, `.codex/agents/`, and `scripts/harness-generation/sources/agents/` for `child_ci`, `integration_only`, and `Child CI` returns no file. Ledger 0015 confirms the agent digest was not re-baselined.

### Checkpoint keys

- Epic checkpoint: top-level `child_ci`, tolerated by the epic validators (they read no unknown key).
- Child checkpoint: top-level `child_ci` and, at S9, `local_qc_gate` `{conclusion, head_sha, evidence_path, verified_at}` in place of `ci_gate`; `review_mode: "concurrent"` is required.
- Predicate: JSON `epic_mode` true and `child_ci` exactly `integration_only` (ordinal). Python `_child_ci_integration_only` in `scripts/dev_tools/validate_orchestrator_state.py`; TypeScript `isChildCiIntegrationOnly` in `extensions/drm-copilot/src/lib/validate/orchestrator-state-child-ci.ts`; PowerShell `Test-OrchestratorStateChildCiIntegrationOnly` in `.claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1`; completion hooks `Test-CompletionChildCiIntegrationOnly` in `enforce-completion-helpers.ps1` (Claude and Codex twins); merge gate `Test-EpicMergeGateChildCiOptOut` in `enforce-epic-merge-gate-child-ci.ps1`, which additionally requires `epic_context.integration_branch` to match `\Aepic/[A-Za-z0-9][A-Za-z0-9._-]*-integration\z` (`$script:EpicMergeGateChildCiIntegrationBranchPattern`).

### Merge-gate helper

`Get-EpicMergeGateChildCiDecision` (parameters `-Checkpoint`, `-CommandPrNumber`, `-GhRoot`, `-GitRoot`) wraps `Get-EpicMergeGateChildCiFailureDetail` in a try/catch that fails closed. Under the predicate, `Get-EpicMergeGateChildLocalQcResult` runs the opt-out stages. Per-stage PR dependence:

| Stage | Function | PR-bound | Reuse for a PR-less merge |
| --- | --- | --- | --- |
| 1 PR number | `Get-EpicMergeGateChildCiPrNumber` | Yes (command number or `pr_gate.pr_number`) | Not reusable. Replace with an operand stage that binds a commit id. |
| B base | `Get-EpicMergeGateChildCiLivePullRequest` (`gh pr view <PR> --json headRefOid,baseRefName`) | Yes | Not reusable. Replace with a target stage: the worktree HEAD equals the recorded integration branch (read through `Resolve-EpicScopeCheckpoint -MatchWorktreeHead`), and with a pushed-head stage reading `refs/remotes/origin/<child branch>`. |
| R review | `Test-EpicMergeGateReviewModeConcurrent`; relies on the review guard `Get-EpicMergeGateReviewDecision` having run first | The guard is PR-bound: `Get-EpicMergeGateReviewLiveHeadSha` runs `gh pr view --json headRefOid` and denies a number-less command | Reuse `Test-EpicMergeGateReviewModeConcurrent`, `Get-EpicMergeGateLastReviewOutcome`, `Test-EpicMergeGateReviewObjectId`, and `Get-EpicMergeGateReviewHeadState` (git-only: `merge-base --is-ancestor` and `diff --name-only -z`) with the merge operand as `-LiveHead`. |
| L1 record | inline checks plus `Test-EpicMergeGateChildCiObjectId`, `Test-EpicMergeGateReviewFeatureFolder`, `Test-EpicMergeGateChildCiEvidencePath` | No | Reuse unchanged. |
| L2 binding | `Get-EpicMergeGateChildLocalQcReviewedHead` | No | Reuse unchanged. |
| L3 evidence | `Get-EpicMergeGateChildLocalQcEvidenceDetail -LiveHead -EvidencePath -RecordedHead -GitRoot` (`git cat-file -p <head>:<path>`) | No (takes a head argument) | Reuse unchanged with `-LiveHead` = merge operand and `-GitRoot` = integration worktree. |

`Get-EpicMergeGateChildLocalQcResult` itself is not reusable as a unit because its first statement calls the PR seam. The L1 to L3 body after stage B is reusable only by calling the same leaf functions; extracting it into a shared function would edit a region recorded by ledger 0015 (see `## Pre-Mortem`, Evidence).

The Claude gate calls the helper only inside branch 1 (`Test-ChildCheckpointAllowsEpicMerge` and `Test-ChildCheckpointPrGateBinding`), after the review guard and `Get-EpicMergeGateRegenerationDecision`. The Codex gate (`Invoke-CodexEpicMergeDecision`) calls it under `Test-CodexChildMergeReady` with `-GhRoot $RepositoryRoot` and no `-GitRoot`. Neither gate reaches branch 1 for a command outside `Test-EpicMergeGateCommandInScope`.

## 2. Hook Surface for `git merge --no-ff <child>` in the Integration Worktree

### Hooks that see the Bash command

Claude (`.claude/hooks/pretooluse-dispatch.json`, `Bash` group, in order): `validate-bash.ps1`, `enforce-promotion-mcp-only.ps1`, `enforce-pr-author-skill.ps1`, `enforce-orchestration-preimplementation-gate.ps1`, `enforce-epic-merge-gate.ps1`, `enforce-docs-complete-gate.ps1`, `enforce-epic-worktree-removal-gate.ps1`, `enforce-parallel-worktree-removal-gate.ps1`, `enforce-parallel-abandon-gate.ps1`, `enforce-worktree-poetry-venv.ps1`; plus `enforce-test-execution-policy.ps1`, `enforce-discovery-artifact-gate.ps1`, `enforce-docs-role-write-scope.ps1`, and `enforce-owner-directive-pass-down.ps1` through wider matchers.

Codex (`.codex/hooks/pretooluse-dispatch.json`, `^Bash$` group): `validate-bash.ps1`, `enforce-promotion-mcp-only.ps1`, `enforce-orchestration-preimplementation-gate.ps1`, `enforce-epic-merge-gate.ps1`, `enforce-epic-worktree-removal-gate.ps1`, `enforce-worktree-poetry-venv.ps1`; plus `enforce-test-execution-policy.ps1` and the `^(Bash|shell_command|apply_patch|Edit|Write|mcp__.*)$` group (`enforce-discovery-artifact-gate.ps1`, `enforce-epic-root-invocation.ps1`, `enforce-codex-model-routing.ps1`, `enforce-epic-planning-only.ps1`, `enforce-epic-wave-barrier.ps1`, `enforce-epic-child-worktree-binding.ps1`). `enforce-epic-wave-barrier.ps1` (Codex) gates launcher-bound child mutations against dependency merge status; it does not read the integration worktree merge.

### Decision of each relevant hook today

- Epic merge gate (both runtimes): `Test-EpicMergeGateCommandInScope` in `enforce-epic-merge-gate-command.ps1` matches only `gh pr merge` (except a pure `--disable-auto`) and `gh api` merge or enqueue mutations through `Get-CommandLineInvocation -CommandWord 'gh'`. It never parses `git merge`. The review shape trigger `Test-EpicMergeGateReviewMergeText` matches `pr ... merge` text, the dynamic `pr $`/`pr (` forms, REST `pulls/<n>/merge`, and non-read-only GraphQL; `git merge --no-ff <branch>` matches none of them. Result: allow (the out-of-scope return). Only a `-m` message containing `pr merge` would trigger the shape rule, and then only when a readable checkpoint carries `review_mode: "concurrent"`.
- Preimplementation gate (both runtimes): `Test-ImplementationCommand` classifies only the five stage-1 patterns (`git add|commit`, the Python tools, the npm and npx patterns, and `pwsh` running Pester or `tests/scripts/`), with the #1188 and #1195 supplements for npm/npx and wrapped payloads. `git merge`, `git pull`, and `git push` are not classified, so `Invoke-OrchestrationPreimplementationGateDecision` returns the allow decision before `Get-OrchestrationEpicScopeDecision` runs. The epic-scope decision, the `merge-in-progress` readiness failure, and `hook-epic-fan-in.ps1` are therefore never consulted for the merge itself.
- `merge-in-progress` semantics: `Get-EpicCommandLegReadinessFailure` in `.claude/lib/worktree-resolution/EpicScopeReadiness.psm1` returns `'merge-in-progress'` when `MERGE_HEAD` is absent (`Test-EpicScopeMergeInProgress`). In the integration worktree a `git add` or `git commit` is therefore allowed while a merge is in progress and otherwise reaches only the #1136 fan-in, #1141 follow-up, and #1156 regeneration allowances. Consequence: after a conflicting `git merge --no-ff`, arbitrary conflict-resolution staging and commits on the integration branch are admitted. Under fast mode that would place unreviewed text in the merge commit; the design must require `git merge --abort` on conflict and route the conflict to the child (see `## Recommended Design`).
- `validate-bash.ps1` (both): `Get-BlockedBashPattern` denies `git push --force`, `git push origin --force`, `git push -f`, `git reset --hard`, and recursive forced removal; the Claude copy also denies cd-chained reads. `git merge` and a plain `git push` are allowed.
- Every other listed hook is inert for this command (worktree-removal gates match the literal removal command; the test-execution hook matches runners; the owner-directive hook emits nothing without a ledger or `owner_directives`).

Today's decision for `git -C <integration worktree> merge --no-ff <child branch or commit>`: allow on Claude and on Codex, independent of fast mode, `child_ci`, `local_qc_gate`, review state, or whether the child head was reviewed. The surface that must admit it under fast mode and deny it otherwise is the epic merge gate, because it owns every merge into an integration branch, already loads the #1233 and #1097 helpers in both runtimes, and its deny token `EPIC_MERGE_GATE_BLOCKED` is the one the skills and the brief already name for merge denials.

### `git push origin <integration branch>` after the merge

Ungated except for the forced-push patterns of `validate-bash.ps1`. `.github/workflows/ci.yml` triggers `push` only on `main` and `development` (per `## CI Shape and Required Checks` of the brief), so a push to `epic/**` starts no CI; under fast mode no child CI runs at all, which matches the owner instruction. A push to `main` is not read by any repository hook ("A direct push to the base branch is not a pull-request merge, and the gate does not read it", `## Concurrent-Review Scope and Backward Compatibility`); the server-side ruleset is the only control (confirm, see below).

### The #1220 waiver merge (2026-11-24)

`.dev/epics/documentation-estate-families/epic-status.md` records the `1220-docs-review-cadence` row as `worktree_removed` with PR column `none (direct merge by the coordinator; child CI waived by owner instruction 2026-11-24)`, a merge commit, and timestamps; the header line states that per-child CI was waived for 1220 only. `.dev/active/1220-docs-review-cadence/policy-audit.2026-11-24T17-39.md` states that no PR is opened for the item and "The coordinator merges the branch into the integration branch". No record in `.dev/`, `docs/`, or `.dev/engineering/process-reductions/` states the exact command; the README rule "One-off waivers for a single item are not entries" explains why the ledger has none. Given finding 1 above, any `git merge` form would have been admitted by the hooks. The command form, the parent topology of the recorded merge commit, and the push are to be confirmed by the orchestrator.

## 3. Validators and Completion-Consistency Hooks

### Orchestrator-state validators under `require_complete`

Call order in `validate_orchestrator_state_text` (Python) and the TypeScript core `orchestrator-state-core.ts`: step-status blocking set, `blocked_reason`, `validate_completion_pr_gate`, `route_requires_ci_gate` then `validate_completion_gate_evidence`, phase completeness, `validate_routing_contract`, preparation terminal contract, concurrent-review completion. `require_pr_creation_ready` runs `validate_orchestrator_state_pr_creation_readiness` independently and never runs the gates above.

What a fast-mode, PR-less epic child fails today:

| Check | Python | TypeScript | PowerShell | Large route | Small route |
| --- | --- | --- | --- | --- | --- |
| `pr_gate` | `validate_completion_pr_gate` in `_orchestrator_state_route_gates.py` (`PR_GATE_KEYS` = `pr_number, pr_url, head_branch, head_sha`) | `validateCompletionPrGate` in `orchestrator-state-completion.ts` | `Get-OrchestratorStateCompletionPrGateError` | Fails: `Checkpoint completion validation failed: pr_gate must be an object with keys: pr_number, pr_url, head_branch, head_sha.` (`requires_pr_gate: true` in `config/orchestration-routing.json`) | Passes (no `requires_pr_gate`) |
| `ci_gate` / `local_qc_gate` | `validate_completion_gate_evidence` | `validateCompletionGateEvidence` | `Get-OrchestratorStateCompletionCiGateError` | Passes when `child_ci: integration_only` and `local_qc_gate` valid | Same |
| Routing contract agent receipts | `validate_routing_contract` in `_orchestrator_state_routing.py` | `validateRoutingContract` in `orchestrator-state-routing.ts` | `OrchestratorStateRoutingContract.psm1` | Fails: `Checkpoint missing required agent receipt: pr-author.` (`large.required_agents` includes `pr-author`) | Passes |
| MCP receipts | same | same | same | `collect_pr_context` is required; it can still be produced (the review coverage hook reads the PR context summary), so no waiver is proposed | Same |
| `step8_status` | `collect_completion_blocking_step_errors` (`COMPLETION_BLOCKING_STEP_STATUS` = `pending`, `blocked`, `failed_remediation_required`, ...) | port | port | Passes with `not-applicable` | Same |
| `epic_merge` | not read by any validator | not read | not read | n/a | n/a |

### Shared corpus and parity tests

`tests/fixtures/orchestrator_state_child_ci/` (one JSON file per case, `name`, `checkpoint`, `expected_errors`), read by `test_child_ci_corpus_matches_expected_errors` and `test_child_ci_corpus_count_meets_floor` in `tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py` (they call `validate_completion_gate_evidence` directly, so the corpus covers only the gate selection, not the PR gate or routing contract), by `extensions/drm-copilot/test/lib/validate/orchestrator-state-child-ci.test.ts`, and by `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateChildCi.Tests.ps1`.

### Completion-consistency hooks

`Get-MissingCompletionEvidence` in `.claude/hooks/enforce-completion-consistency.ps1` (Codex twin differs in text, same change) checks `issue-num`, `feature-folder`, then `local_qc_gate` under `Test-CompletionChildCiIntegrationOnly` or `ci_gate` otherwise, then `pr_gate` when `Test-RouteRequiresPrGate` holds. A fast-mode large-route child Write that asserts completion is denied with `pr_gate (object with pr_number, pr_url, head_branch, and head_sha)`. Completion is asserted by `next_step == "complete"`, `S12_complete`, or `step8_status`/`step9_status`/`step10_status == "completed"`, so `step8_status: "not-applicable"` does not itself assert completion.

### Epic-orchestrator-state validators

`scripts/dev_tools/validate_epic_orchestrator_state.py`: `REQUIRED_EPIC_KEYS`, `VALID_MERGE_STATUS` (eight values), and `_validate_completion` (every feature in `MERGED_STATUSES`; `epic_merge_pr.merge_commit_sha` non-empty; cross-epic gate). No per-feature `pr_number` or `merge_commit_sha` requirement exists in `_epic_orchestrator_state_wave_barrier.py` (barrier reads `merge_status`, `merge_confirmed_at`, `worktree_created_at`) or `_epic_orchestrator_state_resolution.py` (its `pr_number` reads are on `cross_epic_main_gate.prerequisites[]` and D7 hold records only). The TypeScript ports (`epic-orchestrator-state-core.ts`, `-wave-barrier.ts`, `-resolution.ts`, `-launch-binding.ts`) mirror this. A PR-less merged feature with `pr_number: null` passes. Adding a new `merge_status` value would fail `VALID_MERGE_STATUS` in every runtime, so the design adds none.

Predicates that reject a PR-less merged child:

- `Get-EpicMergedFeatureRoots` in `hook-epic-fan-in.ps1` (#1141): skips a feature whose `pr_number` is not an integer above 0, so the follow-up allowance (and the #1233 instruction to check off CI-dependent child criteria under it) is unavailable for a fast-mode child.
- `Test-EpicFanInComplete` (#1136): reads only `route_id`, `integration_branch`, and every `merge_status`; accepts a PR-less child.
- `enforce-epic-worktree-removal-gate.ps1`: matches `worktree_path` and `merge_status` only; accepts.
- `Get-EpicProgressReport.Steps.ps1` (`.claude/skills/epic-progress-report/scripts/`): its `pr` stage is false without `S8_create_pr` or `pr_gate.pr_number`; cosmetic only.

## 4. Harness Generation and Copies

From `config/harness-parity-matrix.json` and ledger 0015 `## Files Changed`:

| Surface | Edited source | Generated or copied targets |
| --- | --- | --- |
| Claude epic-orchestrate skill | `.claude/skills/epic-orchestrate/SKILL.md` (hand-edited, `native`) | bundle `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-orchestrate/SKILL.md` |
| Codex epic-orchestrate skill | `.agents/skills/epic-orchestrate/SKILL.md` (separate text) | bundle under `codex-and-agents-customizations/.agents/skills/` |
| epic-run | `.claude/skills/epic-run/SKILL.md` and `.agents/skills/epic-run/SKILL.md` (both hand-edited, separate text) | both bundles |
| epic-plan | `.agents/skills/epic-plan/SKILL.md` plus `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` (Claude frontmatter including `argument-hint` comes from a substitution; every `find` string must still match after a source edit) | `.claude/skills/epic-plan/SKILL.md` (generated), both bundles |
| orchestrate | `.claude/skills/orchestrate/SKILL.md` and `.agents/skills/orchestrate/SKILL.md` (separate text) | both bundles |
| orchestrator-state rule | `scripts/harness-generation/sources/rules/orchestrator-state.md` and `scripts/harness-generation/sources/rules/orchestrator-state.json` (section id list) | `.claude/rules/orchestrator-state.md`, Claude bundle |
| epic-orchestrator agent | `scripts/harness-generation/sources/agents/epic-orchestrator.md` and `.json` | `.claude/agents/epic-orchestrator.md`, `.codex/agents/epic-orchestrator.toml`, Codex variants via `scripts/dev_tools/generate_codex_agent_variants.py`, bundles |
| execution-environment brief | `.agents/skills/execution-environment/SKILL.md` | `.claude/skills/execution-environment/SKILL.md` (byte-identical), both bundles |
| epic template | `.dev/templates/epic/epic.md` | `extensions/drm-copilot/resources/feature-templates/epic/epic.md` |
| hooks | `.claude/hooks/*.ps1` and `.codex/hooks/*.ps1` (hand-edited) | `claude-customizations/.claude/hooks/`, `codex-and-agents-customizations/.codex/hooks/`; new files listed in the `pack-manifests/core.json` of each bundle |

Run `scripts/harness-generation/Invoke-HarnessGeneration.ps1` once after the source edits, then `-Check`.

Tests that pin the affected text or bytes:

- `tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1`: labeled units `Child CI opt-out (issue #1233):` (brief label `Child-CI opt-out (#1233):`) in named sections of every copy; tokens such as `pr_open`, `never recorded as`, `ci_green` in E-MERGE. New fast-mode text must be added as separate labeled units so these rows stay unchanged.
- `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` `PINNED_FROZEN_SURFACE_HASHES`: digests of `.claude/skills/epic-orchestrate/SKILL.md` and `.claude/agents/epic-orchestrator.md`; any edit requires a re-baseline with a `RE-BASELINED by issue #1246` comment paragraph.
- `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, the Codex generator `--check`, the push-down resource contract tests, pack-manifest completeness, and `test_push_down_pack_manifest_dependency_closure.py` (a new `$PSScriptRoot` dependency must be in core).
- `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`: the new dot-source must use the guarded `try { . (Join-Path $PSScriptRoot ...) } catch { Add-HookDependencyFailure ... }` pattern.
- `tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1` and `concurrent-review-skill-contract.Tests.ps1`: read sections of the orchestrate and epic-orchestrate skills that the fast-mode text sits beside.
- `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`: fails when an edit lands inside a region recorded by ledger 0015 (or another entry) without updating that record.

## 5. Manifest Template, Parsing, and the `--fast` Argument

- Template: `.dev/templates/epic/epic.md`; `child_ci` is a commented frontmatter line. Add `# fast_mode: true` beside it with the same comment style.
- Parsing: no code parses `child_ci`; the epic-orchestrator agent reads the frontmatter under the skill contract. `fast_mode` follows the same model. Malformed values (any present value other than the YAML boolean `true` or `false`) are a malformed manifest and a synthetic Blocking finding before kickoff, matching the `child_ci` rule; `fast_mode: true` with `child_ci: per_child` is also malformed; `fast_mode: true` with `child_ci` absent implies `integration_only`.
- Argument parsing: `/epic-run` passes `$ARGUMENTS` as free text (`argument-hint: "[epic-slug]"`), `/epic-plan` likewise (`"[epic objective or epic-manifest-path]"`, from `epic-plan.substitutions.json`). Precedent for a flag in a skill argument: `.claude/skills/parallel-add/SKILL.md` (`[--after <earlier>] [--reason <text>] [--band <Cn>]`). Recommended rule: `/epic-run` accepts exactly the tokens `<epic-slug>` and an optional `--fast` in either order, and any other `--` token is a usage stop; `/epic-plan` recognises `--fast` only as the first or the last whitespace-delimited token, so prose inside an objective is never read as a flag. On Codex the same rule applies to the invoking request text.
- Effective value: `fast_mode` is on when the manifest records `fast_mode: true` or the invocation carries `--fast`. `/epic-plan --fast` writes `fast_mode: true` (and `child_ci: integration_only`) into the manifest, so the committed kickoff replays it. `/epic-run --fast` on a manifest without the key records `fast_mode: true` and `fast_mode_source: "argument"` in the epic checkpoint at kickoff. A resume whose effective value differs from the recorded epic checkpoint value after any child has launched stops with a synthetic Blocking finding; the toggle never changes mid-run. There is no `--no-fast`.

## 6. Epic Checkpoint Feature Record

Recorded today for a merged child (`## Worktree Cleanup`, `## Documentation Maintenance Boundaries`, `## Epic-Level Checkpoint` of the Claude skill): `merge_status` (`merged`, then `worktree_removed`), `merge_confirmed_at`, `pr_number`, `pr_url`, `merge_commit_sha`, `worktree_path`, `branch_name`, `worktree_created_at`, `pr_opened_at`, `worktree_removed_at`.

Proposed for a fast-mode child (no new enum value):

- Before the merge: `merge_status` stays `worktree_created`; the epic orchestrator writes a tolerated object `direct_merge: { head_sha, requested_at }`, where `head_sha` is the child's pushed head (`refs/remotes/origin/<branch_name>` after fetch) and equals the child's reported final head.
- After the merge: `merge_status: "merged"`, `merge_confirmed_at`, `pr_number: null`, `pr_url: null`, `pr_opened_at: null`, `merge_commit_sha` (the integration merge commit, confirmed by `git rev-parse HEAD` and its second parent equal to `direct_merge.head_sha`), and `direct_merge.merged_at`; the push of the integration branch follows; worktree removal is unchanged.
- `epic-status.md` PR column: `none (fast mode direct merge)`.
- `Get-EpicMergedFeatureRoots`: accept a feature whose `pr_number` is an integer above 0, or whose `pr_number` is `null` and whose `direct_merge.head_sha` is a lowercase 40 or 64 character object id. The epic validators need no change; `fast_mode`, `fast_mode_source`, and `direct_merge` are tolerated keys.

## 7. Integration PR to `main`

- Hook: branch 2 of both merge gates, `Test-EpicCheckpointAllowsMerge` (Claude) and `Test-CodexEpicMergeReady` (Codex), require `epic_merge_pr.ci_gate.conclusion == "success"` and a matching `epic_merge_pr.pr_number` for an explicit number. Branch 2 reads the checkpoint only; it makes no `gh` call.
- Skill: `## Epic Integration Branch Lifecycle` step 6 runs the S9 procedure (`Invoke-CiGateParser.ps1`) against the integration PR and merges with `gh pr merge --merge`, confirmed by polling and ancestry.
- Server side: the `main` ruleset requires `CI Required Gate` (brief, `## CI Shape and Required Checks`; confirm with `gh api`).
- Proving tests (unchanged by this item): `tests/scripts/claude-hooks/enforce-epic-merge-gate.Tests.ps1` cases "allows gh pr merge <N> --merge when epic_merge_pr.ci_gate.conclusion is success and PR number matches" and "denies when epic_merge_pr.ci_gate.conclusion is pending"; Codex `tests/scripts/codex-hooks/enforce-epic-merge-gate-decision-surface.Tests.ps1`. The plan adds one row per runtime asserting that a fast-mode epic checkpoint (`fast_mode: true`) with `epic_merge_pr.ci_gate.conclusion: "pending"` is still denied.

## Candidate Approaches

1. **Recommended: direct-merge leg in the epic merge gate.** A new byte-identical file `enforce-epic-merge-gate-direct.ps1` (`.claude/hooks/`, `.codex/hooks/`, both bundles, both `core.json`), dot-sourced by both gates with the guarded pattern, and called once before `Test-EpicMergeGateCommandInScope`. Advantages: merges have one owner and one deny token; the gate already loads `hook-command-invocation.ps1`, `hook-docs-only-diff.ps1` (bounded `Invoke-DocsOnlyGitExe`), the review guard, and the #1233 helper, so the leg calls existing leaf functions; the Claude gate grows by about two lines and keeps branch order; non-merge Bash costs one pure parse. Limitations: needs epic-scope resolution (`EpicScopeResolution.psm1`) and branch-to-worktree resolution (`Resolve-AgentTargetWorktree`; Codex twin `.codex/hooks/agent-target-worktree.ps1`), which the Codex gate does not load today; these are passed in as seams so the shared file stays byte-identical.
2. Preimplementation-gate leg: classify `git merge`/`git pull` in `Test-ImplementationCommand` and add an epic-scope allowance in `Get-OrchestrationEpicScopeDecision`. Rejected: it widens a classifier whose additions are pinned by #1160/#1188/#1195 decisions (D16 to D19), the gate's deny token and text describe implementation readiness rather than merge verification, and it would have to import the #1233 and #1097 helpers into a second hook family.
3. A new standalone PreToolUse hook registered in both registries. Rejected: duplicates the merge gate's resolution, payload, and dependency-guard wiring, adds a registry entry and a parity-matrix row per runtime, and creates a second merge owner with a different deny token.
4. Keep child PRs and skip only CI (the #1233 status quo). Rejected by the owner decision of 2026-11-28 (no child PRs).

## Recommended Design

### Predicates

- Epic fast predicate (merge gate): the epic checkpoint located by `Resolve-EpicScopeCheckpoint -MatchWorktreeHead` records `fast_mode` as the JSON boolean `true` and `child_ci` exactly `integration_only` (ordinal, read through `Get-EpicMergeGateChildCiOrdinalProperty`).
- Child fast predicate (merge gate, validators, completion hooks): `Test-EpicMergeGateChildCiOptOut` holds (JSON `epic_mode` true, `child_ci` exactly `integration_only`, pattern-matching `epic_context.integration_branch`) and `fast_mode` is the JSON boolean `true`. The validators use their existing #1233 predicate plus `fast_mode is True` (Python), `=== true` (TypeScript), `-is [bool] -and` true (PowerShell).

### Merge-gate stages (`Get-EpicMergeGateDirectMergeDecision`)

Returned shape `{ Applies, Allowed, Reason }`. `Applies` is false, and the gate continues unchanged, unless the command contains a `git merge` or `git pull` invocation (`Get-CommandLineInvocation -CommandWord 'git' -SubcommandPath merge|pull`, Structural or Indeterminate). Stages in order; the first failure denies with `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage <id> (<name>): <detail>` and does not fall through:

| Stage | Name | Rule |
| --- | --- | --- |
| T | target | Resolve the target root from a literal absolute `-C` value or the session root through `Resolve-HookTargetWorktree`; an unresolvable or variable selector denies only when the text is a merge or pull. Resolve epic scope with `Resolve-EpicScopeCheckpoint -MatchWorktreeHead -WorktreeSelector <root>`. Not epic scope and HEAD not matching the integration pattern: `Applies = $false` (unchanged allow). HEAD matching the pattern with no resolvable epic checkpoint: deny. |
| A | source allowlist | Inside epic scope, these keep today's allow and the leg returns `Applies = $false`: `git merge --abort`, `--quit`, `--continue`; a merge or pull whose single source is `origin/main`, `main`, `origin/<own integration branch>`, or `origin/epic/<other>-integration` (main sync, cross-epic D4, post-merge fast-forward). Every other source is a child merge. |
| S | shape | The whole command is one structural segment `git [-C <abs>] merge --no-ff [--no-edit] [-m <literal> | --message <literal> | -F <path> | --file <path>] <operand>`, with `--no-ff` present exactly once and exactly one operand. Denied: chains, pipes, wrappers, `env` prefixes, `git pull`, missing `--no-ff`, `--ff-only`, `--ff`, `--squash`, `--no-commit`, `-s`/`--strategy`, `-X`, `--allow-unrelated-histories`, `--no-verify`, `--autostash`, several operands. |
| F | fast mode | Epic fast predicate holds. A non-fast epic denies here: this is the "deny otherwise" row. |
| O | operand | The operand is a lowercase 40 or 64 character object id equal to `direct_merge.head_sha` of exactly one `features[]` entry whose `merge_status` is not `merged` or `worktree_removed` and whose `branch_name` is non-blank. A branch name, `HEAD~`, `@{u}`, or any other revision form denies. |
| M | merge state | No merge in progress at the target (`Test-EpicScopeMergeInProgress` is false). |
| P | pushed head | One bounded `git rev-parse --verify refs/remotes/origin/<branch_name>^{commit}` at the target root equals the operand. The hook never fetches. |
| C | child checkpoint | Resolve the child worktree by `branch_name` (`Resolve-AgentTargetWorktree -CommandBranch`, `FailClosedOnIdentity`), read `artifacts/orchestration/orchestrator-state.json` there; the child fast predicate holds, `epic_context.integration_branch` equals the target HEAD, `step9_status` is `passed`. |
| R | review | `review_mode` is `concurrent`; the last `review_outcomes[]` entry is `PASS` with an object-id `head_sha`; `Get-EpicMergeGateReviewHeadState -ReviewedHead <head_sha> -LiveHead <operand> -FeatureFolder <feature-folder> -GitRoot <target root>` returns `Current`. |
| L1, L2, L3 | record, binding, evidence | As #1233, through the same leaf functions; L3 calls `Get-EpicMergeGateChildLocalQcEvidenceDetail -LiveHead <operand> -GitRoot <target root>`. |

All stages pass: `Allowed = $true`. The leg makes at most one `git rev-parse` for HEAD (inside the resolver), one `rev-parse` for P, at most two git calls for R, and one `cat-file` for L3; no `gh` call. Unexpected errors deny with the stage-less detail `verification failed with an error: <message>`, mirroring `Get-EpicMergeGateChildCiDecision`.

Wiring: Claude gate, immediately after the payload and command read and before the scope filter; Codex gate, immediately after `$command` is read. Each gate passes `-ResolveBranchWorktree` and `-ReadCheckpointText` scriptblocks bound to its own resolution functions. On Codex the leg imports `EpicScopeResolution.psm1` with the published-`.codex/lib`-then-`.claude/lib` pattern the Codex gate already uses for `DevelopmentDocsRoot.psm1`.

### Push to `main`

Recommended addition in the same leg: inside epic scope under the epic fast predicate, a `git push` whose destination ref is `main` (`main`, `HEAD:main`, `<ref>:main`, `refs/heads/main`) denies with stage `X (main push)`. It closes the obvious bypass of a fast epic pushing its integration tip to `main`; the server ruleset remains the authoritative control. A push of the integration branch itself stays allowed.

### Child run under fast mode (orchestrate skill, both copies)

- Kickoff line `Fast mode: true.` after `Child CI: integration_only.`; the child records `fast_mode: true` and `child_ci: "integration_only"` at its first checkpoint write.
- `review_mode: "concurrent"` is recorded even though the route opens no PR (exception to item 1 of `## Concurrent Review and CI (review_mode)`); the review runs at the pushed head.
- S8 opens no PR: no pr-author delegation, `step8_status: "not-applicable"`, no `pr_gate`. `collect_pr_context` still runs against the integration base for the review.
- S9 writes and commits `local-qc-gate.<timestamp>.md` exactly as #1233, pushes the branch (`git push -u origin <branch>`), records `local_qc_gate` and `step9_status: "passed"`, and does not merge; S9 step 6 is a no-op and PR Creation Gate conditions 5 and 7 do not apply. The bounded return reports `merge_status: "worktree_created"`, `pr_number: null`, `merge_commit_sha: null`, and the final pushed head in place of the PR head is read by the parent from `refs/remotes/origin/<branch>`.

### Epic orchestrator under fast mode (epic-orchestrate skill and agent)

After the child returns: fetch the child branch, write `direct_merge.head_sha`, run `git -C <integration worktree> merge --no-ff --no-edit <head_sha>` as its own Bash call, confirm the merge commit and its second parent, push the integration branch, record the feature as merged. On a conflict: `git merge --abort`, record `merge_status: "merge_conflict"`, and resume the child at S9 with the conflict as a synthetic Blocking finding under `## Merge-Conflict Handling (Fan-In)`; conflict text is never resolved on the integration branch. When `config/orchestration-regeneration.json` is valid, `## Integration-Tip Regeneration` dispatches CI on the integration tip after each merge exactly as today; fast mode does not change that.

### Validators (three runtimes, byte-identical errors)

Under the child fast predicate, in `require_complete`:

- `validate_completion_pr_gate` (Python `_orchestrator_state_route_gates.py`), `validateCompletionPrGate` (TypeScript `orchestrator-state-completion.ts`), and `Get-OrchestratorStateCompletionPrGateError` return no `pr_gate` error.
- `validate_routing_contract` and its ports skip the `pr-author` receipt requirement only; the `required_agents` equality check and every MCP receipt are unchanged.
- Under the epic child predicate with `fast_mode` true but `child_ci` not `integration_only`: one new error, `Checkpoint completion validation failed: fast_mode requires child_ci integration_only.`, appended after the gate-evidence errors.
- New shared corpus `tests/fixtures/orchestrator_state_fast_mode/` with an entry point per runtime that returns the PR-gate, routing-receipt, and fast-mode errors in order, plus a floor test like `test_child_ci_corpus_count_meets_floor`.
- Completion hooks: `Test-CompletionFastMode` in `enforce-completion-helpers.ps1` (both twins byte-identical); `Get-MissingCompletionEvidence` skips the `pr_gate` block under it in both hooks.
- `require_pr_creation_ready` and the epic validators are unchanged.

Python additions stay in existing modules (`_orchestrator_state_route_gates.py`, `_orchestrator_state_routing.py`); no new Python file is created. TypeScript may add `orchestrator-state-fast-mode.ts` with its own `coverageThreshold` entry in `extensions/drm-copilot/jest.config.cjs`.

### Documentation and ledger

- Labeled units `Fast mode (issue #1246):` in the skills and rule, `Fast mode (#1246):` in the brief, pinned by a new `tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1` modelled on the #1233 contract test.
- New rule section `## Epic fast mode (issue #1246)` in `scripts/harness-generation/sources/rules/orchestrator-state.md`, its id in `orchestrator-state.json`, and one `## Enforcement` item; honest disclosure that `fast_mode` and `direct_merge` are self-declared (D10), that a merge inside a script file, a merge through a non-Bash tool, and encoded or variable-composed text are not read, and that the integration PR CI run is the backstop.
- Brief updates in `## Hook Execution Context`, `## CI Shape and Required Checks`, `## MCP Surfaces Run the Installed Extension` (installed MCP applies the fast-mode completion rule only after an extension release; Codex, which has no fallback validator, cannot complete a fast-mode child until then), and `## Contract Tests That Pin Mirrored Files`.
- Ledger entry `NNNN-epic-fast-mode.md` at the next free number at landing (the index currently ends at 0015; a concurrent item may claim 0016), with `## Prior Text` blocks per canonical file, revert steps, and revert signals (more integration-PR CI failures attributable to a child, conflict loops on the integration branch).

## Proposed Normative Decision Table

Abbreviations: ES = target worktree is epic scope (HEAD equals the recorded integration branch); FM = epic fast predicate; CM = child merge (source not in the stage A allowlist). "Unchanged" means the leg returns `Applies = $false` and the gate decides as today.

| Row class | fast_mode (epic checkpoint) | child_ci | local_qc_gate | Review head | Target | Command form | Decision |
| --- | --- | --- | --- | --- | --- | --- | --- |
| D1 | `true` | `integration_only` | valid, `Head:` line equals reviewed head, file present at operand | Current (equal, or only feature-folder paths since) | integration, ES | `git [-C <abs>] merge --no-ff [--no-edit|-m|-F] <recorded head sha>` | allow |
| D2 | `true` | `integration_only` | valid | Stale (code path changed after review, or not an ancestor) | integration | canonical | deny R |
| D3 | `true` | `integration_only` | valid | unresolved (git exit not 0 or 1, reviewed head absent locally) | integration | canonical | deny R |
| D4 | `true` | `integration_only` | missing, non-object, or `conclusion` not `success` | Current | integration | canonical | deny L1 |
| D5 | `true` | `integration_only` | `head_sha` differs from last reviewed head | Current | integration | canonical | deny L2 |
| D6 | `true` | `integration_only` | evidence file absent at operand, first `EXIT_CODE:` not `0`, or no matching `Head:` line | Current | integration | canonical | deny L3 |
| D7 | `true` | absent, `per_child`, other string, non-string | any | any | integration | canonical | deny F (epic checkpoint) or C (child) |
| D8 | absent | any | any | any | integration | child merge, any form | deny F |
| D9 | `false` | any | any | any | integration | child merge | deny F |
| D10 | malformed: `"true"`, `1`, `null`, `{}`, `{"enabled": true}`, `[true]` | any | any | any | integration | child merge | deny F (only JSON boolean `true` counts) |
| D11 | `true` (epic) but child checkpoint `fast_mode` absent or malformed | `integration_only` | valid | Current | integration | canonical | deny C |
| D12 | `true` | `integration_only` | valid | Current | integration | non-canonical form (see enumeration) | deny S |
| D13 | `true` | `integration_only` | valid | Current | integration | operand not equal to a recorded `direct_merge.head_sha`, or matched by more than one feature, or feature already merged | deny O |
| D14 | `true` | `integration_only` | valid | Current | integration | origin tracking ref of `branch_name` differs from operand (not pushed, or pushed later) | deny P |
| D15 | `true` | `integration_only` | valid | Current | integration with `MERGE_HEAD` present | canonical | deny M |
| D16 | any | any | any | any | integration, ES | source `origin/main`, `main`, own `origin/<integration>`, `origin/epic/<other>-integration`, or `--abort`/`--quit`/`--continue` | unchanged (allow) |
| D17 | any | any | any | any | HEAD matches the integration pattern, no resolvable epic checkpoint | child merge | deny T |
| D18 | any | any | any | any | unresolvable target (variable or substitution `-C`, ambiguous) | any merge or pull | deny T |
| D19 | any | any | any | any | feature branch (child worktree), not ES | any merge (child-side sync) | unchanged (allow) |
| D20 | any | any | any | any | `main` checkout, not ES | any merge | unchanged (allow); `main` is guarded by the server ruleset |
| D21 | `true` | `integration_only` | n/a | n/a | integration, ES | `git push` to `main` in any refspec form | deny X |
| D22 | any | any | n/a | n/a | integration, ES | `git push [origin] <integration branch>` without force | unchanged (allow); forced forms denied by `validate-bash.ps1` |
| D23 | `true` | `integration_only` | n/a | n/a | n/a | `gh pr merge <integration PR>` with `epic_merge_pr.ci_gate.conclusion` not `success` | deny (branch 2, unchanged) |
| D24 | `true` | `integration_only` | n/a | n/a | n/a | `gh pr merge <integration PR>` with `ci_gate.conclusion` `success` and matching number | allow (branch 2, unchanged) |

## Adversarial Enumeration

Command forms (all inside epic scope under FM unless stated):

| Form | Expected stage |
| --- | --- |
| `git merge --no-ff <sha>` (session root is the integration worktree) | allow when D1 holds |
| `git -C <abs integration> merge --no-ff --no-edit <sha>` | allow when D1 holds |
| `git merge <sha>` (no `--no-ff`; would fast-forward) | S |
| `git merge --ff-only <sha>`, `--ff`, `--squash`, `--no-commit`, `-s ours`, `-X theirs`, `--allow-unrelated-histories` | S |
| `git merge --no-ff --no-ff <sha>`, `git merge --no-ff <sha> <sha2>` | S |
| `git merge --no-ff feature/x` or `origin/feature/x` (branch name, not a commit id) | O |
| `git merge --no-ff HEAD@{1}`, `<sha>^0`, `<sha>~0`, abbreviated id | O |
| `git merge --no-ff <sha of another child, not recorded>` | O |
| `git pull origin feature/x`, `git pull --no-rebase origin <sha>` | S |
| `git -C $W merge --no-ff <sha>`, `git -C "$(pwd)" merge ...` | T |
| `git -C <child worktree> merge --no-ff origin/<integration>` (child sync) | unchanged (D19) |
| `git merge --no-ff <sha>` while checked out on `main` | unchanged (D20) |
| `git merge --no-ff <sha> && git push origin <integration>` | S (two segments) |
| `git merge --no-ff <sha>; git push origin HEAD:main` | S, and X for the push segment |
| `env GIT_DIR=... git merge ...`, `command git merge ...`, `timeout 60 git merge ...`, `sh -c 'git merge ...'` | S (wrapped or prefixed) |
| `sh <SCRATCH>/merge.sh` holding the merge | not readable; documented limitation (D10), backstopped by the integration PR CI |
| `git merge --no-ff -m "pr merge ..." <sha>` | review shape rule under a concurrent key, then S; use `--no-edit` or `-F` |
| `git merge --abort` after a conflict | unchanged (D16) |
| `git push origin main`, `git push origin HEAD:main`, `git push origin epic/x-integration:main`, `git push origin refs/heads/main` | X |
| `git push --force origin <integration>` | denied by `validate-bash.ps1` |

Config fields:

| Field value | Effect |
| --- | --- |
| `fast_mode: true` (JSON boolean) in epic and child | fast predicate may hold |
| `fast_mode: "true"`, `"True"`, `1`, `0`, `null`, `[]`, `{}`, `{"enabled": true}` | not fast (D10); manifest form is a Blocking finding before kickoff |
| `fast_mode` nested under `epic_context` or `variables` only | not read; not fast |
| key case variant `Fast_Mode` | not read (ordinal property access) |
| `fast_mode: true` with `child_ci: "Integration_Only"` or `per_child` | not fast; validator error `fast_mode requires child_ci integration_only.` under `require_complete` |
| `direct_merge.head_sha` uppercase, abbreviated, or non-string | stage O deny |
| two features with the same `direct_merge.head_sha` | stage O deny |
| `epic_context.integration_branch` not matching the pattern | child predicate false; stage C deny |

## Testing Implications

- Pester (both runtimes): one new test file per runtime for the direct leg, driving `Get-EpicMergeGateDirectMergeDecision` through mocked seams (`Invoke-DocsOnlyGitExe`, the resolver scriptblocks, checkpoint text readers) with in-memory fixtures; one row per decision-table class and per adversarial form; default rows proving that a checkpoint set without `fast_mode` and a non-merge command keep today's decisions. Gate wiring rows in `enforce-epic-merge-gate.Tests.ps1` style and the Codex decision-surface style. Byte-identity and core.json rows for the new file in a parity test modelled on `release-merge.Parity.Tests.ps1`.
- `hook-epic-fan-in.Tests.ps1`: rows for the PR-less `direct_merge` acceptance and its rejections.
- Validators: new corpus read by pytest, Jest, and Pester with byte-identical expected errors; floor tests; a TypeScript `coverageThreshold` entry for any new file.
- Completion hooks: rows in `enforce-completion-consistency.Tests.ps1`, `codex-completion-consistency-hook.Tests.ps1`, and `enforce-completion-helpers.Tests.ps1`.
- Contract text: `fast-mode-skill-contract.Tests.ps1`; re-baseline `PINNED_FROZEN_SURFACE_HASHES`; harness `-Check`.
- Cadence: task checks run their selection through the launcher; phase gates run the union of task selections; the full suite runs only at the `Phase 0 baseline` and in the final QA loop; every gate is a parallel run.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for a `spec.md` acceptance criterion. Corpus floors are to be stated as "equal to the committed case count" and derived by the planner when the corpus is authored.

## Pre-Mortem

- Review checklists: a reviewer can flag the leg as a second merge owner or as a bypass if the deny-otherwise rows are absent. Mitigation: the plan carries decision-table rows D7 to D10 and D17 to D18 as Pester cases and states in the rule that the leg only narrows today's unconditional allow.
- Coverage: the new helper and any new TypeScript file fall under the 85% line floor (75% branch for TypeScript and Python). Mitigation: per-file coverage read from the gate runs, a `coverageThreshold` entry for a new TypeScript file, and seam-level tests that exercise every stage and the catch path.
- Mirror parity: the helper, `hook-epic-fan-in.ps1`, and `enforce-completion-helpers.ps1` must be byte-identical across `.claude/hooks`, `.codex/hooks`, and both bundles; skills, rule, brief, agent, and template must be regenerated or copied; the brief has four byte-identical copies. Mitigation: one generator run plus `-Check`, a parity test for the new file, core.json entries, and a brief-update task named here.
- File size: `.claude/hooks/enforce-epic-merge-gate.ps1` and `hook-epic-fan-in.ps1` are at the 500-line guidance tier, `enforce-epic-merge-gate-child-ci.ps1` and `enforce-epic-merge-gate-review.ps1` are above 600, `OrchestratorStateCompletionChecks.psm1` is near 600, and the Claude epic-orchestrate skill is near 660 (Markdown is exempt). Mitigation: new logic goes into the new helper file; edits to the gates are wiring lines only; no edited code file crosses 700.
- Test isolation: Pester tests that dot-source the gates can leak script-scope state or mocks across files in a shard. Mitigation: no temporary files, seams for every git and checkpoint read, restore pairs for any global, and a clean `Invoke-PoshQCLeakScan`.
- CI-only behavior: the Linux hook-suite job is case-sensitive and has no drive letters; fixtures must use forward-slash relative paths and no `C:/` roots; `_shell-coverage.yml` has no `origin/main`. Mitigation: fixtures built with `Join-Path` and literal relative paths; no test reads gitignored `artifacts/` state.
- Evidence: an edit inside a region recorded by ledger 0015 (for example the opt-out block of `Get-EpicMergeGateChildCiFailureDetail`, `Get-MissingCompletionEvidence`, or the `validate_completion_gate_evidence` region) breaks `ProcessReductionChain.Ledger.Tests.ps1` unless 0015 is updated or the new entry's `Prior` restores 0015's `Current`. Mitigation: place new text and code outside recorded regions where possible, check each edited line against 0015's `Current` fences before editing, keep evidence append-only with clock-read UTC stamps, and record the reduction in its own ledger entry in the same commit.

## Automation Feasibility

No human interaction is expected. Every step is a repository edit, a generator run, a local test run through the launcher, or a CI run: the design adds no secret, no ruleset change, no extension release prerequisite for the Claude path (the Python CLI validates a fast-mode child until the TypeScript port ships), and no owner decision beyond the 2026-11-28 decision already recorded in the issue. The one residual owner-facing item is that Codex cannot complete a fast-mode child until an extension release carries the TypeScript port; that is a documented limitation, not a blocking decision.

## Facts for the Orchestrator to Confirm

- The command form, parent topology, and push of the #1220 direct merge (`git show --format=%P` of the merge commit recorded in the 1220 row of `.dev/epics/documentation-estate-families/epic-status.md`, and the reflog or integration branch history of `epic/documentation-estate-families-integration`).
- That ruleset 15241672 on `main` blocks a direct push that has not passed `CI Required Gate`, and whether any bypass actor exists (`gh api repos/drmoisan/drm-copilot/rulesets/15241672`).
- That no ruleset protects `epic/**` branches against direct pushes (`gh api repos/drmoisan/drm-copilot/rulesets`).
- Whether `.codex/lib/worktree-resolution/EpicScopeResolution.psm1` is published in destination Codex bundles, which decides the Codex import route of the new leg (`git ls-files .codex/lib`).
- That `collect_pr_context` runs against a branch with no open PR (one MCP call on a test branch), which the design relies on to keep that receipt required.

## Rejected Alternatives (brief)

- Preimplementation-gate classification leg: wrong owner and deny text; conflicts with pinned classifier decisions.
- Standalone hook: duplicate merge owner and registry cost.
- Requiring the child head to contain the integration tip before a fast merge: serializes same-wave children, because every sync invalidates the review; the integration PR CI is the agreed backstop instead.
- Merging by branch name: leaves a window between the hook read and the merge; the recorded commit id operand removes it.
- A new `merge_status` value such as `pushed`: fails `VALID_MERGE_STATUS` in three epic validators and the wave-barrier ports.
