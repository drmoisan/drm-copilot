# Research: agent memory commit points (Issue #1273)

- Issue: #1273
- Branch: bug/agent-memory-commit-points-1273
- Feature folder: .dev/active/1273-agent-memory-commit-points/
- Inputs read: .dev/potential/promoted/2026-12-04-agent-memory-left-uncommitted.md, .dev/active/1273-agent-memory-commit-points/spec.md (template only), and the repository files cited below.
- Tool limits: this researcher has no Bash, so `gh issue view 1273`, `git show`, `git check-ignore`, and line counts by `wc -l` were not run. Facts that need them are marked "orchestrator to confirm".
- Timestamp note: the filename stamp is the value the delegation prompt supplied; the researcher could not read the clock.
- Record mismatch: the promoted record's `Status:` line names `.dev/active/1273-agent-memory-left-uncommitted/`, but the active folder is `.dev/active/1273-agent-memory-commit-points/`. The orchestrator should correct the record or note the rename.

Owner rule to deliver: agent memory notes under `.claude/agent-memory/<agent>/` are committed together with the work that produced them; when they are on a different branch or checkout than the work, they are committed periodically; they are never left uncommitted at the end of a stage.

## 1. Current State

### 1.1 Where memory notes are written

- Every agent whose frontmatter carries `memory: project` writes notes under `.claude/agent-memory/<agent>/` with a per-agent `MEMORY.md` index of one-line entries (`- [Title](file.md) - hook`) and one note file per topic with YAML frontmatter (`name`, `description`, `metadata.type`).
- The directory the runtime uses is the project root of the agent's session, not necessarily the worktree the agent works in. Observed in this delegation: the work is in a sibling worktree, while the memory directory the runtime assigned is the main checkout's `.claude/agent-memory/task-researcher/`. The promoted record reports that child worktrees also held memory files, so agents started with worktree isolation write into their own worktree. This is observed behavior, not verified from the runtime's source. Consequence: memory lands in two kinds of location: the item worktree (isolated agents) and the coordinator or session checkout (non-isolated agents).
- The runtime injects the memory instructions; no repository file controls where notes are written. Commit duties therefore have to live in the skills and agent bodies of the agents that commit.

### 1.2 Tracked versus ignored

- This repository ignores the tree: `.gitignore` carries the entry `.claude/agent-memory` under `# Local Tooling`. Memory notes cannot be committed here, and `git status` without `--ignored` never lists them.
- A destination decides by its own `.gitignore`. Push-down publishes only memory notes whose frontmatter declares `metadata.scope: general` (`isUnderAgentMemory` and the scope filter in `extensions/drm-copilot/src/lib/push-down/claude-memory-scope.ts`; the Python counterpart in `scripts/dev_tools/push_down_claude_customizations.py`), and no evidence was found that push-down writes a `.claude/agent-memory` entry into a destination `.gitignore`. A destination that does not ignore the tree sees memory files as `??` or ` M` entries, which is the reported state.
- Detection rule for the design: a repository is in "ignored mode" when `git check-ignore -q .claude/agent-memory/` exits 0 at the worktree root, and in "tracked mode" otherwise. Every commit point is a no-op in ignored mode.

### 1.3 Agents that write memory and their commit capability (question a)

24 agent definitions declare `memory: project` (derivation in `## Numeric Derivation Evidence`). By git capability in the `tools:` frontmatter of `.claude/agents/*.md`:

| Capability | Agents |
|---|---|
| `Bash(git *)` (can stage and commit) | `orchestrator`, `epic-planner`, `epic-orchestrator`, `parallel-planner`, `parallel-orchestrator`, `atomic-executor` |
| Read-only git (`git log`, `git diff`, `git rev-parse`) | `commit-message`, `feature-review`, `staged-review`, `pr-author` |
| No git entry (some hold another `Bash(...)` pattern, which admits bare Bash under the brief's `## Tool Routes by Agent`, but no commit duty) | `atomic-planner`, `task-researcher`, `prd-feature`, `epic-review`, `status-updater`, `human-exception-runbook`, `legacy-parity-analyst`, `migration-coverage-reviewer`, `requirements-reconciler`, `runtime-characterization-analyst`, `csharp-typed-engineer`, `powershell-typed-engineer`, `python-typed-engineer`, `typescript-engineer` |

Recommendation: commits stay with the coordinating agent of each checkout, as the orchestrate skill already states for `git add` and `git commit` (`## Pre-Feature-Review Commit` step 4). The executor does not commit today and should not start. Workers write notes; the item `orchestrator` commits the item worktree's notes; `epic-planner`, `epic-orchestrator`, `parallel-planner`, and `parallel-orchestrator` commit their coordinator checkout's notes; the main session commits session-root notes on the trunk checkout through the consolidation branch (section 3.3).

Codex: no `.codex/agents/*.toml` declares memory, and `.agents/skills/translate-claude-to-codex/SKILL.md` lists `.claude/agent-memory/**` as runtime memory state. Codex agents do not write these notes; Codex twins matter only where a hook file is byte-identical across trees.

### 1.4 Existing stage commits (question a)

Item orchestrator (`.claude/skills/orchestrate/SKILL.md`, native, with a separate native `.agents/skills/orchestrate/SKILL.md`):

| Stage | Execution mode today | Preparation mode today |
|---|---|---|
| Research, spec | No dedicated commit; first explicit commit is the runtime-tier evidence commit under `### Runtime Tier Before Planning (issue #1244)` | Single commit after `PREFLIGHT: ALL CLEAR` (`## Preparation Mode`, **Commit.**; the epic and parallel kickoff lines say "commit the feature folder and plan to the current branch") |
| Plan, preflight fixes | Folded into `## Pre-Feature-Review Commit` (`git add -A`) | Same single preparation commit |
| Task execution | `## Pre-Feature-Review Commit` (`git add -A`, message from `Agent(commit-message)`) | Out of scope |
| Remediation | Pre-R4 commit in `## Remediation Loop (R1–R5)` (`git add -A`) | Out of scope |
| Review | Review records committed and pushed before posting (`## Review Verdict Status (review/verdict)` item 3); stage-timing evidence in the last commit before the merge (`## Checkpoint Handling` item 6) | Out of scope |
| Merge conflict | `## Merge-Conflict Remediation` commit with `git commit -F` | Out of scope |

Observations:

- `git add -A` already stages tracked-mode memory notes in the item worktree at the pre-review and pre-R4 commits, without a privacy scan. The pathspec commits (preparation commit, review records, runtime-tier evidence) never include them, because their pathspecs are `.dev/` paths.
- The preparation-mode commit is where research, spec, plan, and preflight memory is lost today: it is pathspec-scoped to the feature folder.
- Cycle accounting in `## Remediation Loop (R1–R5)` counts an attempt when "the pre-R4 commit recorded a non-empty change set". A change set that holds only memory notes would count as a candidate. The design must exclude memory paths from that test.

Coordinators:

- `epic-planner` (`.agents/skills/epic-plan/SKILL.md`, source of the generated `.claude/skills/epic-plan/SKILL.md`): commits the epic home on the integration branch (`## Integration Branch`), the resolved manifest, each fan-in merge (`## Preparation Fan-In`, step 1), and the kickoff copy (`## Kickoff Prompt Artifact`), with pathspec commits under the issue #539 exemption (`## Integration Commit Form`).
- `epic-orchestrator` (`.claude/skills/epic-orchestrate/SKILL.md`, frozen by `PINNED_FROZEN_SURFACE_HASHES`): commits on the integration branch at main sync (`## Epic Integration Branch Lifecycle` step 3), regeneration (`## Integration-Tip Regeneration`), status-document updates (`## Documentation Maintenance Boundaries`, post-fan-in allowance), and merged-feature follow-ups.
- `parallel-planner` (`.claude/skills/parallel-plan/SKILL.md`): commits the run manifest on `parallel/<slug>-plan`.
- `parallel-orchestrator` (`.claude/skills/parallel-orchestrate/SKILL.md`, `### Run Closing` substep 3): commits `parallel-status.md` and promoted records on `parallel/<slug>-plan`, requires that `git diff --name-only origin/main...HEAD` lists only `docs/` paths, and merges the records pull request through the docs-only branch of the merge gate.

## 2. Gate Analysis (questions b and c)

### 2.1 Why `git add .claude/agent-memory/` is denied with `merge-in-progress` in the epic coordinator checkout

1. `Test-ImplementationCommand` in `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` classifies any structural `git add` or `git commit` as implementation (stage-1 pattern index 0). The only classification-time escape is the issue #539 exemption `Test-ExemptOrchestrationStagingCommand` (`enforce-orchestration-preimplementation-gate-helpers.ps1`), whose operand test `Test-ExemptOrchestrationOperand` admits only the trees of `Get-OrchestrationBookkeepingTree`: the `epics`, `parallel`, `active`, and `potential` areas of each development-docs root, and `artifacts/orchestration/`. `.claude/agent-memory/` is not among them.
2. `Invoke-OrchestrationPreimplementationGateDecision` then calls `Get-OrchestrationEpicScopeDecision` (`enforce-orchestration-preimplementation-gate-epic-scope.ps1`) before any single-feature leg. The coordinator checkout's HEAD equals `integration_branch` of `artifacts/orchestration/epic-orchestrator-state.json`, so the call is epic scope.
3. `Get-EpicCommandLegReadinessFailure` (`.claude/lib/worktree-resolution/EpicScopeReadiness.psm1`) returns `merge-in-progress` because no `MERGE_HEAD` exists. Three allowances apply to that exact failure: post-fan-in (`Test-EpicFanInComplete` plus `Get-EpicFanInAllowance`: only the status document and `artifacts/pr_body_<N>.*`), merged-feature follow-up (`Get-EpicMergedFeatureFollowUpAllowance`: only merged features' docs folders), and regeneration (`Get-EpicRegenerationAllowance`: only configured regeneration patterns). None admits `.claude/agent-memory/`.
4. The epic-scope decision returns a deny built by `enforce-orchestration-preimplementation-gate-targets.ps1` ("... a production path may be staged or edited only while a merge is in progress."). Control never reaches the single-feature branch.

What the issue #1160 bookkeeping leg does and does not cover:

- `Get-OrchestrationBookkeepingStagingResult` (`enforce-orchestration-preimplementation-gate-bookkeeping.ps1`, byte-identical in four copies) runs only in the single-feature branch, after `Test-OrchestrationReady` fails and after the cleanup leg. With `config/preimplementation-gate.json` absent the declared roots are `[".claude/agent-memory/"]`.
- It covers a coordinator root that is not epic scope and holds no ready item checkpoint: the epic planner before an epic-orchestrator checkpoint exists, and a parallel coordinator on `parallel/<slug>-plan`.
- It does not cover epic scope (step 2 returns first), and it does not run when a ready item checkpoint exists (the gate allows before it, so a ready item worktree needs no leg).
- Its path predicate is `Test-EpicMergedFeaturePath`, which requires a path strictly longer than the root. `git add .claude/agent-memory/` (the root itself) is therefore not admitted even in single-feature mode; `git add -- .claude/agent-memory/<agent>/` or explicit files are.
- In this repository the tree is ignored, so `git add` of a memory path fails in git ("paths are ignored") whatever the gate decides.

### 2.2 Correct commit target per coordinator (question b)

| Coordinator | Checkout and branch | Commit target for its memory | Lands on the trunk through |
|---|---|---|---|
| `epic-planner` | Coordinator checkout on `epic/<slug>-integration` | The integration branch, with each fan-in commit and at halt or completion | The integration pull request |
| `epic-orchestrator` | Same checkout, same branch | The integration branch, with each fan-in, status, or sync commit and at halt or completion | The integration pull request |
| `parallel-planner` | Coordinator root on `parallel/<slug>-plan` | The plan branch | The Run Closing records pull request |
| `parallel-orchestrator` | Same root, same branch | The plan branch, at each halt and in Run Closing substep 3 | The Run Closing records pull request |
| Standalone main session on the trunk checkout | `main` | Never `main` directly; the `documentationandmemories` consolidation branch of `cleanup-merged-worktrees` | The records pull request (`-Mode RecordsPr` of `.claude/lib/review-verdict/Invoke-ReviewVerdictStatus.ps1`) |

### 2.3 Is `.claude/agent-memory/` a production path? Path-classifying hooks (question c)

Decision: it is not a production path. Every path classifier except the git-staging classifier and the diff-scope checks already treats it as non-production.

PreToolUse hooks in `.claude/hooks/pretooluse-dispatch.json` and related diff-scope helpers:

| Hook or helper | Effect on `.claude/agent-memory/**` today |
|---|---|
| `enforce-orchestration-preimplementation-gate.ps1`, Write or Edit (`Test-ImplementationPath`) | Not implementation: only `.py .ps1 .psm1 .ts .tsx .js .jsx .cs .json .yml .yaml` are; memory notes are `.md`. Allowed. |
| Same gate, `git add` or `git commit` (`Test-ImplementationCommand`) | Implementation; denied without a ready checkpoint unless a leg admits it. Root cause of the report. |
| `-epic-scope.ps1` (Claude and Codex, not byte-identical) | Denies in epic scope with `merge-in-progress` (2.1). |
| `-bookkeeping.ps1` (#1160) | Admits named memory paths in the single-feature branch only. |
| `-cleanup.ps1` and `hook-cleanup-context.ps1` (#1026) | Admit memory paths only in the consolidation worktree on `documentationandmemories`. |
| `enforce-file-size-limit.ps1` (`Test-FileSizeCoveredPath` in `.claude/lib/file-size-policy/FileSizePolicy.psm1`) | Not covered (extension allowlist excludes `.md`). |
| `enforce-powershell-batch-budget.ps1`, `enforce-python-batch-budget.ps1` | Not counted (only `.ps1/.psm1/.psd1` and `.py`). |
| `enforce-evidence-locations.ps1` | Not affected (only forbidden `artifacts/` evidence prefixes). |
| `check-python-test-purity.ps1`, `check-powershell-test-purity.ps1`, `enforce-mermaid-validation.ps1` | Not affected (language or Mermaid content only). |
| `enforce-feature-folder-order.ps1`, `enforce-checkpoint-monotonic.ps1`, `enforce-completion-consistency.ps1` | Not affected (feature folders and checkpoints only). |
| `enforce-docs-role-write-scope.ps1` | Denies documentation-role writes under `.claude/`; the four documentation roles declare no memory, so no conflict. |
| `hook-docs-only-diff.ps1` (`Get-DocsOnlyPathViolation`, exemptions E7 and M9) | Treats memory paths as non-docs: a records pull request carrying memory loses the docs-only pr-author and merge exemptions (`DOCS_ONLY_EXEMPTION_NON_DOCS_PATH`). |
| `enforce-epic-merge-gate-review.ps1` (`Get-EpicMergeGateReviewHeadState`) | A memory path changed after the reviewed head makes the head `Stale` (only `feature-folder` paths are records-only), so review-stage memory commits would force a new review on every pass. |
| `.claude/lib/review-verdict/ReviewVerdictEligibility.psm1` | `Test-ReviewVerdictRecordsOnlyPath` (mode Pr) rejects memory paths; `Test-ReviewVerdictRecordsPrPath` (mode RecordsPr) already accepts `.claude/agent-memory/`. |
| `hook-planner-worktree-removal.ps1` (`Get-PlannerWorktreeRemovalDecision`) | Any status output refuses with `PLANNER_WORKTREE_DIRTY` (status read `--porcelain=v1 --untracked-files=all`, no `--ignored`). |
| `config/blast-radius.json` | `.claude/agent-memory/**` is in `mandate_reads` (reads not counted as write intent). |
| `scripts/ci/Invoke-CiChangeScope.ps1` with `config/ci-docs-only-paths.json` | Memory paths are not allowlisted, so a head that changes them runs full CI. No change needed. |

Codex: `.codex/hooks/` carries byte-identical twins of the helpers, bookkeeping, docs-only, and review-guard files, plus its own gate and epic-scope files.

### 2.4 Recommended exemption design (question c)

Exempt the declared bookkeeping roots at classification time, reusing the issue #539 shape rules, so memory staging is not an implementation command in any mode:

1. `enforce-orchestration-preimplementation-gate-helpers.ps1` (four byte-identical copies): add an optional `-AdditionalTree [string[]]` parameter to `Test-ExemptOrchestrationStagingCommand`, passed through `Test-ExemptOrchestrationSegmentToken` to `Test-ExemptOrchestrationOperand`. The file stays pure; the caller supplies the roots.
2. `enforce-orchestration-preimplementation-gate-bookkeeping.ps1` (four copies): add `Get-OrchestrationBookkeepingDeclaredRoot`, which returns the configured roots, the default `.claude/agent-memory/` when the file is absent, and an empty list for an invalid file.
3. Both gate files (`.claude/hooks/` and `.codex/hooks/` `enforce-orchestration-preimplementation-gate.ps1`): change the existing index-0 line in `Test-ImplementationCommand` to pass `-AdditionalTree (Get-OrchestrationBookkeepingDeclaredRoot)`. No line is added, which matters because the Claude gate is near its 500-line cap.
4. A command is then exempt only when every segment is `git [-C <absolute>] add [--] <paths>` or `git [-C <absolute>] commit` with only `-m`, `--message`, or `--trailer` and `-- <paths>`, and every operand lies in a #539 tree or a declared root, with the existing lexical rules (no backslash, glob, `..`, rooted path, or interpolation). A pathless commit, `-a`, `--amend`, `-F`, and any operand outside the trees keep today's decision.
5. Keep the #1160 leg for pathless commits in the single-feature branch. Add no epic-scope allowance; classification-time exemption already covers epic scope.

Defined, tested staging path for agents: `git add -- <memory paths>` and either `git commit -m '<msg>' -- <memory paths> [<other exempt paths>]` or inclusion of the staged memory paths in an orchestrator stage commit that is already allowed by a ready checkpoint.

Diff-scope classifiers that must also stop treating memory as code (fixed constant `.claude/agent-memory/`, matching the RecordsPr precedent; the configurable roots apply only to staging):

- `Get-EpicMergeGateReviewHeadState` in `enforce-epic-merge-gate-review.ps1` (four copies): a path under `.claude/agent-memory/` changed after the reviewed head keeps the head `Current`.
- `Test-ReviewVerdictRecordsOnlyPath` in `ReviewVerdictEligibility.psm1`: the same rule for the `review/verdict` status.
- `Get-DocsOnlyPathViolation` in `hook-docs-only-diff.ps1` (four copies): admit `.claude/agent-memory/` paths so a parallel records pull request that carries coordinator memory keeps E7 and M9.

Rejected alternatives: (a) a fourth epic-scope allowance beside `Get-EpicFanInAllowance`: `hook-epic-fan-in.ps1` is at the 500-line limit that `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` enforces for the Codex copy, the Codex epic-scope file is at about 497 lines, and the allowance would not cover a ready item worktree or the single-feature path; (b) a PowerShell helper that runs `git add` and `git commit` internally: the gate never sees that text, which is a general bypass in effect; (c) removing `.claude/agent-memory/` from git classification by a glob: weaker than the #539 lexical rules.

## 3. Behavior Semantics

### 3.1 Child commit points (question a)

The item `orchestrator` runs the memory check (section 4) and includes the item worktree's memory changes in the commit of each stage:

| Stage | Preparation mode | Execution mode |
|---|---|---|
| Research, spec, plan, preflight fixes | Add the memory paths to the post-preflight preparation commit (`-- <feature folder paths> <memory paths>`, admitted by the extended #539 exemption) | Add them to the runtime-tier evidence commit before planning |
| Task execution | Not applicable | Pre-Feature-Review Commit; replace the implicit `git add -A` inclusion with the checked list |
| Review and records | Not applicable | The review-records commit; records-only rule extended (2.4) |
| Remediation | Not applicable | Pre-R4 commit; a memory-only change set is not a candidate |
| Before merge | Not applicable | The stage-timing commit |
| Halt (any `blocked_reason`) | Commit before stopping | Commit before stopping |

### 3.2 Coordinator commit points (question b)

- `epic-planner`: before each fan-in merge, and at halt or completion; on the integration branch with the pathspec commit form.
- `epic-orchestrator`: with each status-document or sync commit, after each child merge, and at halt or completion; on the integration branch. `.claude/skills/epic-orchestrate/SKILL.md` and `.claude/agents/epic-orchestrator.md` are pinned by `PINNED_FROZEN_SURFACE_HASHES` in `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py`; the plan must update both digests in the same change, and `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1` (test S12) forbids the token `owner-directives` in the agent file.
- `parallel-planner`: with the manifest commit on the plan branch.
- `parallel-orchestrator`: at each halt and in Run Closing substep 3. The Run Closing check "`git diff --name-only origin/main...HEAD` lists only `docs/` paths" and the invariant in `## Parallel Manifest Consumption` ("holds only run-level artifacts under `.dev/parallel/<slug>/`") must name the memory root as the one other permitted tree.
- Ignored mode: every commit point records "ignored, nothing to commit" and continues.

### 3.3 Worktree cleanup disposition (question d)

Where the refusal happens:

- Epic preparation worktrees (`fanned_in`): `Get-PlannerWorktreeRemovalDecision` in `hook-planner-worktree-removal.ps1` refuses with `PLANNER_WORKTREE_DIRTY` whenever the status read returns any line; `git worktree remove` without `--force` also refuses natively.
- `cleanup-merged-worktrees`: `remove_worktree` in `scripts/cleanup_worktrees_actions_lib.sh` reports `ACTION|worktree-remove|<path>|BLOCKED-DIRTY`. `classify_dirt_entry` in `scripts/cleanup_worktrees_dirt_lib.sh` maps a memory note absent from `main` to `UNIQUE`, so `DIRTSUM` is `HAS_UNIQUE` and `clear_disposable_dirt` refuses (`ACTION|dirt-clear|<path>|REFUSED-UNIQUE`).
- Ignored mode: the status reads omit ignored files, so cleanup never sees the notes, and `git worktree remove` deletes them with the worktree (the epic-plan skill accepts deletion of ignored files). Notes in a child worktree of an ignored-mode repository are lost on removal. This is pre-existing; the plan should state it as a known limitation or copy notes to the session root first.

Recommended disposition: relocate, then discard.

1. Primary prevention: with the child commit points and the stop check (section 3.4), a fanned-in worktree should hold no memory dirt.
2. Residual dirt: `classify_dirt_entry` gains a verdict `AGENT_MEMORY` for entries under `.claude/agent-memory/`, and `classify_worktree_dirt` emits `DIRTSUM|<path>|MEMORY_ONLY|<detail>` when every entry has that verdict. Report mode names each file.
3. The skill then relocates the notes into the memory home with the existing preserve mode (`cleanup_worktrees_preserve_lib.sh`, which already carries memory files and their `MEMORY.md` index line and runs the `cleanup-wt-host-tokens-v1` scan): the integration worktree for an epic preparation child, and the `documentationandmemories` consolidation worktree otherwise. The memory home's commit point commits them.
4. Only after the relocated content is verified at the target does apply mode clear the `AGENT_MEMORY` entries and retry the non-forced removal. Without a verified preserve record the clear is refused, as today.
5. Optional: append the memory paths to the `PLANNER_WORKTREE_DIRTY` detail when every entry is a memory path, so the epic planner sees the cause by name.

Implementation: `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_dirt_lib.sh` and `cleanup_worktrees_actions_lib.sh` (bash; no Python), the `## Preserve` procedure in the skill, and bats tests beside `tests/shell/test_cleanup_worktrees_classification.bats`, `test_cleanup_worktrees_preserve*.bats`, and the dirt-clear suite. `tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1` pins skill text.

### 3.4 Completion check (question g)

- Add a SubagentStop hook `.claude/hooks/validate-agent-memory-committed.ps1`, registered in `.claude/settings.json` (and its bundle copy) for the matcher `orchestrator|epic-orchestrator|parallel-orchestrator|epic-planner|parallel-planner`. SubagentStop hooks are registered in `settings.json`, not in the PreToolUse dispatcher registry.
- It resolves the worktree the agent worked in with `Resolve-SubagentStopTargetWorktree` (`.claude/hooks/subagentstop-target-worktree.ps1`, `FailClosedOnIdentity`), falling back to the payload `cwd` for coordinators, and runs one bounded `git -C <root> status --porcelain=v1 -z --untracked-files=all -- .claude/agent-memory/` through an injectable seam.
- A non-empty result blocks with `AGENT_MEMORY_UNCOMMITTED: <n> file(s): <first paths>`. Ignored-mode repositories produce no output and are never blocked. A git failure reports `AGENT_MEMORY_CHECK_UNAVAILABLE:` on stderr and allows (report by file name is the minimum the issue asks for). When `stop_hook_active` is true the hook reports and allows, which prevents a block loop.
- A separate file is preferred over extending `validate-orchestrator-output.ps1`: that hook does not run for `epic-planner` or `parallel-planner`, and it imports about a dozen modules.
- Codex: no Codex agent writes agent memory, and `.codex/config.toml` has no orchestrator checkpoint stop hook. No Codex twin; the execution-environment brief states this gap.

### 3.5 Merge behavior of memory files at fan-in (question e)

- The #1248 resolver is TypeScript in the installed extension (`extensions/drm-copilot/src/lib/additive-index/`: `mergeAdditiveIndex` in `additive-index-union.ts`, `splitIndexLines` and `extractLinkTarget` in `additive-index-lines.ts`, `readAdditiveIndexGlobs` in `additive-index-config.ts`), exposed as `mcp__drm-copilot__resolve_additive_index_conflicts`. The default glob is `**/MEMORY.md`; `additive_index_paths` in `config/blast-radius.json` overrides it.
- Index files: the resolver fits. It keeps base lines in place, adds each side's lines per gap, drops a theirs line only when its link target (or exact text) duplicates a base or ours line, refuses removed or changed base lines, BOM or line-ending changes, and checks a never-drop post-condition. That matches `- [Title](file.md) - hook` entries.
- Note files: the resolver does not fit and should not be extended. A note is free text with frontmatter; an edit is rarely purely additive, and a union of two frontmatter blocks yields an invalid note. Git merges note files with disjoint names cleanly; an add/add or edit/edit conflict on the same note is rare and is refused, and the existing conflict procedure (synthetic Blocking finding) handles it.
- `.gitattributes` `merge=union` is rejected: it is lossy on removals, ignores duplicate link targets, and would also apply to notes. It needs no driver, which is its only advantage.
- Gap: the resolver is called by the orchestrate (`## Merge-Conflict Remediation`, "Additive index pass"), parallel-orchestrate (`## Per-Item Merge-Conflict Handling`), and cleanup skills, but not by epic-plan fan-in (`## Preparation Fan-In` step 1 halts on any conflict) and not by the frozen epic-orchestrate fan-in. Once children commit memory, two preparation children that both edit one agent's `MEMORY.md` conflict at fan-in. Recommendation: reuse the resolver unchanged and add the "Additive index pass" to epic-plan step 1 (source `.agents/skills/epic-plan/SKILL.md`, then regenerate) and to `## Merge-Conflict Handling (Fan-In)` of epic-orchestrate (pinned-hash update). Until the installed extension carries the tool, the procedure falls back unchanged.
- Test design: the union logic is already covered by `extensions/drm-copilot/test/lib/additive-index/additive-index-union.test.ts`. Add one case with two memory index files from two branches that each append distinct entries and one duplicate link target, and assert both entries survive and the duplicate is dropped. For the integration scenario in the issue (two child branches editing one `MEMORY.md`), a CI-side or in-memory git fixture is required because tests may not create temporary files; reuse the `additive-index-fakes.ts` git fake rather than a real repository.

### 3.6 Privacy scan (question f)

Facts:

- `scripts/ci/PushDownPrivacyScan.psm1` exports `ConvertFrom-PushDownPrivacyPatternText`, `Test-PushDownPrivacyNoreplyAddress`, `Find-PushDownPrivacyFinding`, and `Get-PushDownPrivacyFileList`. A finding carries only `RelativePath` and `PatternId`.
- `config/push-down-privacy-patterns.json` is schema version 1 with kinds `regex` (PD1 to PD4) and `git-user-name` (PD5) and an `allow` rule `noreply` for PD4.
- Neither file is pushed down: `scripts/ci/` is not in the bundle, and the push-down reads `config/` from the bundle only. A destination therefore has no copy unless it authors one. Issue #1272 is editing both files; this design does not edit them.
- The cleanup preserve mode already ships a fixed host-token set (`preserve_scan_host_tokens`, identifier `cleanup-wt-host-tokens-v1`, HT1 to HT6) in bash.

Recommendation:

- Discovery: an optional destination file `config/agent-memory.json`, schema version 1, exactly the keys `schema_version` and `privacy_patterns`, where `privacy_patterns` is a repository-relative path (no leading `/`, no `..`, forward slashes) to a pattern file in the push-down privacy schema version 1. This repository can point it at `config/push-down-privacy-patterns.json`. The pattern file is declarative, so the harness executes no destination code.
- Absent pointer: the scan uses a built-in baseline equal to HT1 to HT6, so a destination without configuration still stops on home paths, 8.3 names, and email addresses. Whether the baseline also applies when a pointer exists is a decision for the spec; the recommendation is to run both.
- Scope: only the memory files the commit will stage, read from the working tree immediately before `git add`, so nothing is staged on a finding.
- Stop: exit 3 with one line per finding, `AGENT_MEMORY_PRIVACY_FINDING: <relative path> <pattern id>`, never the matched text; the orchestrator stages nothing for that commit point and halts under the existing halt procedure. An invalid pointer or pattern file exits 2 with `AGENT_MEMORY_PRIVACY_CONFIG_INVALID:` and is treated as a stop, never as a pass.
- Implementation: a new module `.claude/lib/agent-memory/AgentMemoryCommit.psm1` (pure: status parsing, ignore-mode decision, pointer validation, pattern parsing for kinds `regex` and `git-user-name` with the `noreply` allow rule, matching) and an entry point `.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1` (I/O seams: git status, `git check-ignore`, `git config user.name`, file reads). It does not import `scripts/ci/PushDownPrivacyScan.psm1`, which destinations lack. Drift risk with #1272 is mitigated by accepting only schema version 1, failing closed on an unknown kind or key, and a test that parses this repository's `config/push-down-privacy-patterns.json` with the new parser and compares the pattern ids with those that `ConvertFrom-PushDownPrivacyPatternText` returns (read-only).
- Output on success: JSON with `mode` (`tracked`, `ignored`), `paths` (the memory paths to stage), and `scan` (`pattern_source`, `result`). The orchestrator then issues `git add -- <paths>` and the stage commit itself, so the gate sees every staging command.

### 3.7 Owner-directives statement (question h)

Proposed new section for `.agents/skills/owner-directives/SKILL.md` (source of the generated `.claude/skills/owner-directives/SKILL.md`), placed after `## Framing (normative)`:

```markdown
## Standing Repository Rules

A standing repository rule is not an owner directive. A rule stated in the repository's committed instructions (`CLAUDE.md`, `AGENTS.md`, a rule file, or a skill) already binds every agent that reads it, so it needs no directive: the coordinator does not record it in `owner_directives` or in the ledger, does not relay it in an `Owner directives:` block, and no agent writes an honored or refused decision for it. Owner text that asks the coordinator to follow such a rule, for example to commit agent memory notes together with the work that produced them, is therefore not classified, is not recorded as `unclassified`, and is not refused; the coordinator applies the rule. A new standing rule takes effect only when it is committed to those files through an ordinary reviewed change; an owner directive cannot make that change, because editing them is the always-refused class `policy_or_settings_edit`. Until such a change merges, owner text that states a new rule is task direction for the current run and is recorded under the honorable class that fits it, or as `unclassified` when none fits.
```

The text keeps every token that `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1` requires and changes no class.

The owner rule itself is delivered as a standing rule. Recommended carrier: a new generated rule source `scripts/harness-generation/sources/rules/agent-memory.md` with its `.json` descriptor, scoped by `paths:` to `.claude/agent-memory/**` (`test_claude_rules_frontmatter.py` rejects a rule without `paths:`), rendered to `.claude/rules/agent-memory.md`, `.agents/skills/agent-memory/SKILL.md`, and `.github/instructions/agent-memory.instructions.md`. The commit duties themselves sit in the orchestrate, epic, and parallel skills, because a coordinator may never touch a memory path and would not load a path-scoped rule.

## 4. Requirements Mapping

Recommended minimal coherent design, in implementation order (question j):

1. Gate classification exemption (2.4 items 1 to 4): helpers, bookkeeping, both gates; four-copy parity. Pester cases for each admitted and refused shape in epic scope, single-feature without a checkpoint, and a ready item worktree.
2. Diff-scope classifiers (2.4, last list): review head currency, verdict records-only, docs-only diff; four-copy parity where applicable.
3. Memory commit check (3.6): new module and entry point with privacy scan and ignore-mode detection; `config/agent-memory.json` schema documented, not committed in this repository.
4. Completion stop hook (3.4): new hook, `settings.json` registration, bundle copy, `core.json` listing.
5. Cleanup disposition (3.3): `AGENT_MEMORY` verdict, `MEMORY_ONLY` aggregate, preserve-then-clear; bats tests.
6. Procedure text: orchestrate (both native copies) commit points and the remediation candidate rule; epic-plan (source, then regenerate) commit points and the additive index pass; epic-orchestrate commit points and fan-in additive pass (digest update); parallel-plan and parallel-orchestrate commit points and Run Closing path rule; cleanup skill disposition; agent bodies of `orchestrator`, `epic-planner`, `epic-orchestrator` (sources, then regenerate), `parallel-planner` and `parallel-orchestrator` (native).
7. Standing rule and owner-directives section (3.7); execution-environment brief bullets for the exemption, the stop hook, the commit check, and the Codex gap (source `.agents/skills/execution-environment/SKILL.md`, four copies).
8. Release note in `extensions/drm-copilot/CHANGELOG.md` and the statement for destinations with already-uncommitted notes: run the commit check once in each checkout, commit tracked-mode notes on the checkout's own non-trunk branch (or through the consolidation branch on the trunk checkout), and resolve any privacy finding before committing; ignored-mode destinations need no action.

State model: commit points are stateless; the check reads git state at each point. No checkpoint key is added, so no validator changes. A stop on a privacy finding uses the existing halt fields.

Sizing: about 11 distinct PowerShell or bash production files (helpers, bookkeeping, Claude gate, Codex gate, review guard, docs-only diff, review-verdict module, new module, new entry point, new stop hook, dirt and actions libraries), roughly 20 more mirror copies, about 15 skill, agent, rule, and brief sources with their generated outputs and bundles, `settings.json` and its bundle, two pack manifests, `config/harness-parity-matrix.json`, the pinned digests, and 10 to 14 new or extended test files. Estimate three to four working days for one item on the `large` route.

One pull request or several: it can land as one pull request on the `large` route, because the parts reference each other (the skills name the check and the exemption). The risk is review size and the four-copy byte-identity work. If the plan exceeds about 45 changed files, split it into an epic of two children: A, enforcement (items 1 to 5 with tests) and B, procedure and documentation (items 6 to 8), with B depending on A.

## 5. Testing Implications

- Pester (parallel gate through the launcher): new cases in `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-bookkeeping.Tests.ps1`, `enforce-orchestration-preimplementation-gate.Classification.Cases.ps1`, `enforce-orchestration-preimplementation-gate.EpicFanIn.Tests.ps1` (epic-scope memory staging now classified non-implementation), the Codex twins under `tests/scripts/codex-hooks/`, the parity suites `enforce-orchestration-preimplementation-gate-bookkeeping.Parity.Tests.ps1` and `cross-tree-helper-identity.Tests.ps1`, review-guard and docs-only suites, `tests/scripts/claude-lib/review-verdict/` suites, new suites for the commit-check module and the stop hook with injected git and file seams (no temporary files, no real repository), and a registration test for the stop hook.
- Bats: dirt classification, `MEMORY_ONLY`, preserve-then-clear, and refusal without a verified preserve record.
- Jest: one additive-index case for two memory index branches.
- Contract and wording suites: `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, the two pack-manifest completeness tests, `test_push_down_pack_manifest_dependency_closure.py` (the new stop hook is named by `settings.json`), the harness generator check `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, `test_claude_rules_frontmatter.py`, `test_parallel_orchestrator_surface_contracts.py` (digests), `owner-directives-skill-contract.Tests.ps1`, `concurrent-review-skill-contract.Tests.ps1`, `cleanup-merged-worktrees.SkillText.Tests.ps1`, and `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`.
- Fixtures use synthetic values only (for example `/synthetic-worktrees/session`, `example-agent`, `user@example.invalid`), never a real name, host, or path.

## 6. File Inventory (question i)

Generated surfaces (edit the source, run `scripts/harness-generation/Invoke-HarnessGeneration.ps1`): agents `orchestrator`, `epic-planner`, `epic-orchestrator` from `scripts/harness-generation/sources/agents/*.json` and `*.md`; skills `epic-plan`, `execution-environment`, `owner-directives` with `.agents/skills/<name>/SKILL.md` as source; the new rule from `scripts/harness-generation/sources/rules/`. The Codex agent variants and Codex `core.json` regenerate through `scripts/dev_tools/generate_codex_agent_variants.py --check`.

Hand-edited surfaces: `.claude/skills/orchestrate/SKILL.md` and `.agents/skills/orchestrate/SKILL.md` (both native); `.claude/skills/epic-orchestrate/SKILL.md` (native, pinned digest) and its `.agents` counterpart; `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/skills/parallel-plan/SKILL.md`, `.claude/skills/cleanup-merged-worktrees/SKILL.md` (shared: the `.agents` copy must equal the source); `.claude/agents/parallel-planner.md` and `parallel-orchestrator.md` (native); every hook and lib file; `.claude/settings.json`.

Complete inventory a change must touch (each `.claude/` or `.codex/` file has a bundle copy under `extensions/drm-copilot/resources/claude-customizations/` or `codex-and-agents-customizations/`):

- Hooks: `.claude/hooks/` and `.codex/hooks/` `enforce-orchestration-preimplementation-gate-helpers.ps1`, `enforce-orchestration-preimplementation-gate-bookkeeping.ps1`, `enforce-orchestration-preimplementation-gate.ps1`, `enforce-epic-merge-gate-review.ps1`, `hook-docs-only-diff.ps1`; new `.claude/hooks/validate-agent-memory-committed.ps1`.
- Libraries: `.claude/lib/review-verdict/ReviewVerdictEligibility.psm1`; new `.claude/lib/agent-memory/AgentMemoryCommit.psm1` and `Invoke-AgentMemoryCommitCheck.ps1`.
- Cleanup scripts: `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_dirt_lib.sh`, `cleanup_worktrees_actions_lib.sh` (and their `.agents` and bundle copies where the parity matrix lists them).
- Settings: `.claude/settings.json`.
- Skills and agents: listed above, plus generated outputs and bundles.
- Rules: new source pair; generated `.claude/rules/agent-memory.md`, `.agents/skills/agent-memory/SKILL.md`, `.github/instructions/agent-memory.instructions.md`, and bundles.
- Configuration and manifests: `config/harness-parity-matrix.json` (new hook, lib, rule entries); `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` and the Codex `core.json` where a Codex file changes; `config/file-size-baseline.json` unchanged (no legacy file grows).
- Pins: `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` (`PINNED_FROZEN_SURFACE_HASHES`).
- Release note: `extensions/drm-copilot/CHANGELOG.md`.
- Not edited: `scripts/ci/PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json` (#1272), `.gitignore` (this repository keeps ignoring the tree).

## 7. Risks

- Review re-entry: without the records-only extension, every review pass that writes memory stales its own head.
- Cycle accounting: a memory-only pre-R4 change set would consume an attempt.
- Four-copy byte identity and the Codex 500-line limit (`hook-epic-fan-in.ps1` is at 500 lines; the Codex epic-scope file is near it). The design adds no line to either.
- The Claude gate file is near its 500-line cap; the design changes one existing line.
- Hooks for isolated subagents run `main`'s copies, so branch behavior is proven by Pester, not by a live run.
- Installed MCP tools (`resolve_additive_index_conflicts`) apply only after an extension release.
- Concurrent edits: #1272 edits the privacy files; avoid them and pin only pattern ids.
- Pre-existing local-only failures to avoid misreading: the bundle-parity test that reads gitignored state (issue #510), PoshQC MCP results that carry no output, tests that read gitignored `artifacts/`, and Linux-only failures from drive-letter fixtures in the hook suites.

## Numeric Derivation Evidence

- Numeric spec.md acceptance criterion: 24 agent definitions declare memory: project and are covered by the commit-point duty.
- Complete Family: memory: project
- Exhaustive Search Scope: the entire worktree tree of agent definitions, `.claude/agents/*.md` and `scripts/harness-generation/sources/agents/*.json`
- Inclusion Rules: an agent definition whose frontmatter declares memory: project, or whose generator source declares the memory key
- Exclusion Rules: generated Codex variants and bundle mirrors, which repeat a counted agent
- Primary Search Strategy or Query Expression: content search for the frontmatter line memory: project over every file in .claude/agents
- Primary Member Set: atomic-executor, atomic-planner, commit-message, csharp-typed-engineer, epic-orchestrator, epic-planner, epic-review, feature-review, human-exception-runbook, legacy-parity-analyst, migration-coverage-reviewer, orchestrator, parallel-orchestrator, parallel-planner, powershell-typed-engineer, pr-author, prd-feature, python-typed-engineer, requirements-reconciler, runtime-characterization-analyst, staged-review, status-updater, task-researcher, typescript-engineer
- Primary Count: 24
- Cross-check Search Strategy or Query Expression: generator source descriptors carrying the memory key (memory: project after rendering) in scripts/harness-generation/sources/agents json files, plus the agent files in .claude/agents that have no generator source
- Cross-check Member Set: atomic-executor, atomic-planner, csharp-typed-engineer, epic-orchestrator, epic-planner, epic-review, feature-review, legacy-parity-analyst, migration-coverage-reviewer, orchestrator, powershell-typed-engineer, pr-author, prd-feature, python-typed-engineer, requirements-reconciler, runtime-characterization-analyst, staged-review, status-updater, task-researcher, typescript-engineer, commit-message, human-exception-runbook, parallel-orchestrator, parallel-planner
- Cross-check Count: 24
- Member-set Comparison: the normalized sets are equal. The 29 agent files minus the 25 generator sources leave the 4 native agents (commit-message, human-exception-runbook, parallel-orchestrator, parallel-planner), all declaring memory; the 5 sources without the key (discovery-capability-sentinel, docs-architect, docs-author, docs-coverage-reviewer, docs-reconciler) are excluded from both sets.

## Pre-Mortem

- Review checklists: a reviewer reports the classification exemption as a general bypass. Mitigation: the plan states that the exemption reuses every #539 lexical rule, admits only declared roots, refuses pathless and amend forms, and carries refusal cases for each.
- Coverage: the new module and stop hook fall below 85% line coverage because git and file I/O are not behind seams. Mitigation: every git call and file read goes through an injectable scriptblock, and the entry point holds only wiring.
- Mirror parity: a four-copy hook, a bundle copy, a pack manifest entry, the parity matrix, a pinned digest, or the four copies of the execution-environment brief are missed. Mitigation: the plan lists each copy per task, runs the generator and the contract tests in section 5, and names the brief-update task.
- File size: the Claude gate, the Codex epic-scope file, or `hook-epic-fan-in.ps1` crosses a 500-line limit. Mitigation: no line is added to those files; new logic goes into the bookkeeping file, the helpers file, and new modules.
- Test isolation: tests create temporary repositories or leak mocks between shards. Mitigation: in-memory git and file seams only, restored state, and the leak scan in the static job.
- CI-only behavior: Linux hook suites fail on drive-letter fixtures or case-sensitive paths, and tests that read the gitignored memory tree pass locally only. Mitigation: forward-slash synthetic roots, no reads of `.claude/agent-memory/` in tests, and `Join-Path`.
- Evidence: evidence is edited after the fact or names an absolute path. Mitigation: append-only evidence under the feature folder's `evidence/<kind>/`, clock-read stamps, and the token `SCRATCH` for scratch paths.
