# records-only-changes-blocked-by-gates (Spec)

- **Issue:** #1296
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-10
- **Status:** Approved for planning
- **Version:** 1.0
- **Work Mode:** full-bug (this file is the only acceptance-criteria source)
- **Branch:** `bug/records-only-changes-blocked-by-gates-1296`
- **Research:** `.dev/active/1296-records-only-changes-blocked-by-gates/research/research.2026-12-10T15-56.md`

## Context

An agent can file and promote an issue through the MCP tools (`new_potential_entry`, `new_potential_bug_entry`, `potential_to_issue`, `new_active_feature_folder`), but it cannot finish the change without the owner: several commit forms, the `Agent(pr-author)` delegation, and the pr-author receipt Write are denied when the worktree has no orchestration checkpoint. A records-only change never has a checkpoint, because it is not an orchestrated feature.

On 2026-12-10 the owner ran the commit, push, and `gh pr create` by hand for the promotion records of issues #1287 to #1294 (pull request #1295) and for two runbook follow-ups in a merged feature folder (pull requests #1284 and #1285).

Environment:
- OS/version: any (Windows and Linux hook runtimes)
- Python version: not applicable; the fix is PowerShell only
- Command/flags used: `potential_to_issue`, then `git -C <worktree> add -- .dev/potential`, `git -C <worktree> commit -m <message>`, `Agent(pr-author)`, `gh pr create`, `gh pr merge`
- Data source or fixture: a worktree branched from `main` with no orchestration checkpoint

Impact / Severity:
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Repro & Evidence

Steps to Reproduce:
1. In a worktree branched from `main`, create and promote potential entries with `new_potential_entry` or `new_potential_bug_entry` and `potential_to_issue`.
2. Stage and commit the new and moved files under `.dev/potential/` and the new `.dev/active/<folder>/`.
3. Delegate to `pr-author`, open a pull request for the branch, and merge it after CI passes.

Expected:
An agent completes the whole intake without the owner: stage, commit, push, open the pull request through `pr-author`, and merge on green CI. The same holds for a document or evidence follow-up inside the folder of a feature whose orchestration has finished or merged.

Actual:
The owner ran the commit, push, and `gh pr create` by hand (pull requests #1295, #1284, #1285).

Corrected gate table. The issue table described the `gh pr create` and `gh pr merge` rows incorrectly; the research traced the current code and this table replaces it. Outcomes are for a worktree with no checkpoint and no epic scope.

| Step | Gate (decision point) | Outcome today | Cause |
| --- | --- | --- | --- |
| `git -C <abs> add -- .dev/potential/<file>.md` | preimplementation gate, issue #539 exemption | allowed | operand lies under an exempt tree |
| `git -C <abs> add -- .dev/potential` (directory operand, no trailing slash) | preimplementation gate | denied | the #539 operand test needs the `.dev/potential/` prefix with a slash; the bookkeeping leg fails its D14 anchor (no `.claude/agent-memory/` path) |
| `git -C <abs> add -- .dev/completed/...` or `.dev/research/...` | preimplementation gate | denied | neither area is a #539 tree; the bookkeeping anchor fails |
| `git -C <abs> commit -m "<msg>" -- <record paths>` | preimplementation gate, #539 exemption | allowed when the message has no `$`, backtick, or backslash | #539 exemption |
| `git -C <abs> commit -m "<msg>"` (pathless) | preimplementation gate, bookkeeping leg | denied | the #539 exemption needs an operand; the bookkeeping leg reads the staged index but fails the D14 anchor |
| `git -C <abs> commit -F <file>` (with or without paths) | preimplementation gate, bookkeeping leg | denied | the #539 exemption models only `-m`, `--message`, and `--trailer`; the bookkeeping leg fails the D14 anchor |
| `git push -u origin <branch>` | none (only forced pushes are denied by `validate-bash.ps1`) | allowed | not gated |
| `Agent(pr-author)` with `branch:` and `base: main` | `enforce-model-routing-receipt.ps1` | denied | no checkpoint receipt; the checkpoint-free legs (cleanup, parallel records, docs-estate, release) do not apply |
| pr-author Write of `artifacts/pr_body_<N>.md` | preimplementation gate | allowed | not an implementation path |
| pr-author Write of `artifacts/pr_body_<N>.receipt.json` | preimplementation gate | denied | `.json` is an implementation path and no leg applies |
| `gh pr create --head <b> --base main --body-file <abs>` | `enforce-pr-author-skill.ps1`, docs-only exemption E1 to E7 | allowed once the receipt exists | `Get-DocsOnlyPathViolation` already admits `docs/`, `.dev/`, and `.claude/agent-memory/` paths; the E7 header comments that say `docs/` only are stale |
| `gh pr merge <N> --merge` | `enforce-epic-merge-gate.ps1`, docs-only branch M1 to M9 | allowed | the docs-only branch admits a `.dev/`-only diff with no recording target; M1 does not reject `--admin` |

The orchestrate skill documents `git commit -m <msg> -- <paths>` for a docs follow-up of a merged standalone feature; that route works only for paths under a #539 tree and with a plain message, and the skill does not name the pathless, `-F`, delegation, or receipt steps that are denied.

Logs / Screenshots:
- Snippet: `PREIMPLEMENTATION_GATE_BLOCKED: Implementation operations require artifacts/orchestration/orchestrator-state.json to contain issue number, feature folder, route metadata, lifecycle readiness, and checkpoint state before implementation begins.`
- The traced-later `git add` denial (D-1296-9): the issue's own command `git -C <worktree> add -- .dev/potential` uses a directory operand without a trailing slash, which the #539 exemption rejects. This is the most likely cause; the fix admits that form explicitly (see `### Directory operand decision`).

## Root Cause Analysis

1. The checkpoint-free allow legs were each written for one named flow (cleanup consolidation, docs-estate, parallel records, release). No leg models a records-only change, so a checkpoint-free records change falls through to the base deny in the preimplementation gate and in the model-routing gate.
2. The bookkeeping leg (issue #1160) admits records only when at least one path lies under a declared bookkeeping root (decision D14, default `.claude/agent-memory/`). Intake and feature-folder records never satisfy that anchor.
3. The issue #539 exemption is lexical: it requires named operands, models only `-m`, `--message`, and `--trailer`, and tests trees by prefix with a trailing slash. Pathless commits, `-F`/`--file` commits, and directory operands without a slash fall outside it.
4. The repository already has a records classification in `.claude/lib/review-verdict/ReviewVerdictEligibility.psm1` (`RecordsPr` and `PromotionPr`), but no gate uses it, and `PromotionPr` is itself defective: it requires the folder name to end with `-<branch number>`, so an issue-first folder such as `1296-records-only-changes-blocked-by-gates` is refused, and it allows exactly one new folder, so a multi-issue intake batch is refused.
5. The docs-only merge branch M1 does not reject `--admin`, so the only CI guarantee for a records merge is the repository ruleset, which a bypass actor can skip.

## Scope & Non-Goals

- In scope:
  - One shared, pure records-only classifier (`hook-records-only-context.ps1`) used by every gate leg and by the review-verdict module (D-1296-1, D-1296-6).
  - A new records leg in the Claude and Codex preimplementation gates for `git add` and `git commit`, and, on Claude only, the pr-author receipt Write.
  - A new Claude model-routing records leg for a checkpoint-free `Agent(pr-author)`.
  - Delegation of `RecordsPr` and `PromotionPr` path rules to the shared file, fixing the issue-first folder defect and admitting multi-folder intake batches.
  - Rejecting `--admin` in docs-only merge rule M1 (D-1296-7).
  - Correcting the stale E7 header comments.
  - Skill, brief, and rule text that states the records route and its accepted command forms.
- Out of scope / non-goals:
  - The release version-bump pull request (D-1296-1).
  - Any git operation inside the MCP promotion tools; they keep writing files only (D-1296-1).
  - A new `gh pr create` exemption or a new merge leg; E7 and M1 to M9 already admit records paths (D-1296-6).
  - Narrowing `Get-DocsOnlyPathViolation`; docs-only behavior for `docs/` and `.dev/` pull requests stays as it is, apart from the `--admin` rejection.
  - Making `--match-head-commit` mandatory in M3; it stays optional in the hook and is documented as required in the skills (D-1296-7).
  - Codex receipt and delegation legs; Codex gets only the preimplementation leg (D-1296-8).
  - Publishing, tagging, deprecating, or renaming anything (owner directive OD-3).
- Explicitly excluded systems, integrations, or datasets:
  - `pretooluse-dispatch.json` and its Codex twin (no new hook is registered).
  - `config/preimplementation-gate.json` `bookkeeping_roots` (no configuration change).
  - Python validators and the TypeScript extension source.

## Proposed Fix

### Design summary (what changes where):

1. **Shared classifier.** New file `hook-records-only-context.ps1`, byte-identical in `.claude/hooks/`, `.codex/hooks/`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/`. It holds pure predicates over the path classes R1 to R5 and the finished-folder proof. It performs no I/O; every git fact, worktree listing, and checkpoint text arrives as an argument or through an injected scriptblock.
2. **Preimplementation records leg.** New sibling `enforce-orchestration-preimplementation-gate-records.ps1` in the Claude and Codex hook directories and their bundles. Each gate dot-sources it (guarded) and calls `Get-OrchestrationRecordsOnlyResult` directly after the bookkeeping leg. The leg applies only when no checkpoint file exists at the resolved worktree root.
3. **Model-routing records leg (Claude only).** New sibling `enforce-model-routing-receipt-records.ps1` and its Claude bundle copy. `enforce-model-routing-receipt.ps1` calls `Get-ModelRoutingRecordsOnlyDecision` after the docs-estate leg and before the release leg.
4. **Review verdict.** `ReviewVerdictEligibility.psm1` dot-sources the shared file at module scope; `Test-ReviewVerdictRecordsPrPath` and the path rule of `Get-ReviewVerdictPromotionPrDecision` delegate to it. PromotionPr parses folders with `ConvertFrom-FeatureFolderName` and accepts one or more new folders.
5. **Merge hardening.** `Get-DocsOnlyMergeExemption` in `hook-docs-only-diff.ps1` (shared by both merge gates, four copies) rejects a merge segment that carries `--admin`.
6. **Header correction.** The E7 description in `enforce-pr-author-skill.docs-only.ps1` and `enforce-pr-author-skill.ps1` states the admitted path set (`docs/`, `.dev/`, the docs-init workflow path, and `.claude/agent-memory/`).
7. **Documentation.** The orchestrate, feature-promotion-lifecycle, and pr-author skills, the execution-environment brief, and the orchestrator-state rule describe the records route.

### Path classes (D-1296-8)

A path is records-only when it is plain and falls in one class. Plain means relative, forward slashes, no backslash, no glob character, no `.` or `..` segment, and no leading `/`; comparison is ordinal and case-sensitive. Every class applies to both known roots (`.dev/` and `docs/features/`) through `Get-DevelopmentDocsKnownRootPrefix`.

| Class | Predicate | Statuses allowed |
| --- | --- | --- |
| R1 intake | under `<root>/potential/` including `promoted/`; not `<root>/potential/template.md`; extension `.md` | add, modify, delete |
| R2 new promoted folder | `<root>/active/<F>/<file>`, `<F>` parses with `ConvertFrom-FeatureFolderName` and has an issue number, `<file>` lies directly in `<F>`, extension `.md`, and `<F>` is absent from `refs/remotes/origin/main`; one or more such folders per change | add |
| R3 finished-folder follow-up | `<root>/active/<F>/...` or `<root>/completed/<F>/...`, where `<F>` is finished (below); extension `.md`, `.txt`, `.log`, `.json`, or `.xml`; not `spec.md`, `plan.<stamp>.md`, or `remediation-plan.<stamp>.md` | add or modify; add only under `<F>/evidence/` |
| R4 agent memory | strictly below `.claude/agent-memory/` | add, modify, delete |
| R5 one-off research | under `.dev/research/` or `docs/research/`, extension `.md` | add or modify |

Everything else is excluded, including `<root>/templates/**`, `<root>/potential/template.md`, `<root>/epics/**`, `<root>/parallel/**`, `<root>/archive/**`, `.dev/backlog.md`, `.dev/engineering/**`, `.dev/discovery/**`, and every path outside these roots (code, tests, configuration, hooks, workflows, `.github/**`).

A change is records-only when it is non-empty and every entry belongs to one class with an allowed status.

### Finished-or-merged proof (D-1296-5)

Folder `<F>` is finished when both hold:

1. `<F>` exists on `refs/remotes/origin/main` (one bounded local `git ls-tree -d --name-only refs/remotes/origin/main -- <folders>` for all folders of the change; no network), or `<F>` lies under `<root>/completed/`.
2. No live, non-prunable registered worktree holds an open checkpoint for `<F>`:
   - item checkpoint: open when `feature-folder` names `<F>` (both root forms normalized), `next_step` is not `complete`, `completed_steps` lacks `S12_complete`, and `pr_merge.merge_commit_sha` is not a 40- or 64-character lowercase hex value;
   - epic checkpoint: open when a `features[]` entry has a `feature_folder` basename equal to `<F>` and a `merge_status` other than `merged` or `worktree_removed`;
   - parallel checkpoint: open when an `items[]` entry names `<F>` with a non-terminal `merge_status`;
   - an unparseable live checkpoint counts as open.

The worktree listing is one bounded `git worktree list --porcelain`, filtered for prunable registrations. The number of distinct folders evaluated per call is capped by a constant in the shared file; above the cap the leg declines with `RECORDS_ONLY_FOLDER_LIMIT`.

A stale `origin/main` makes a just-merged folder read as unfinished and the leg declines (fail closed); the remedy, stated in the skills, is `git fetch origin main`.

### Directory operand decision (D-1296-9)

Recorded decision: **expand directory and file operands through one bounded read, and classify the resulting entries; do not classify a directory prefix by itself.**

- For `git add -- <operands>`, the leg runs one bounded `git -C <root> ls-files -z --others --exclude-standard --modified --deleted -- <operands>` and assigns status `A` to untracked entries, `M` to modified entries, and `D` to deleted entries. The resulting entries, merged with the current staged index (`git diff --cached --name-status -z --no-renames`), must form a records-only change.
- For a path-limited `git commit -- <operands>`, the leg evaluates the same expansion of the operands plus the staged entries under those operands.
- For a pathless `git commit`, the leg evaluates the staged index alone.
- An expansion or staged index that is empty declines with `RECORDS_ONLY_STAGED_INDEX_EMPTY`; a failed or timed-out read declines with `RECORDS_ONLY_STAGED_INDEX_UNREADABLE`.

Rationale: classifying the prefix alone cannot enforce the R2 new-folder rule, the R3 exclusions for `spec.md` and plan files, or the evidence add-only rule, because those depend on the individual files and their statuses. The expansion is a read, so it is safe before the tool runs.

### Boundaries and invariants to preserve:

- Every command, Write, and delegation that the gates deny today and that is not a records-only change in the sense above stays denied.
- Existing deny texts are unchanged; the new legs only append their own suffix to the base deny text.
- The order of existing legs is unchanged. The preimplementation records leg sits directly after the bookkeeping leg in both gates, so the pinned suffix order (release-receipt suffix immediately before the #1201 release-allowance suffix) is unchanged. The model-routing records leg sits after docs-estate and before release.
- A worktree with a checkpoint file never reaches a records leg decision; the leg returns not-applicable and the existing checkpoint path decides.
- Epic scope decides before the single-feature path; the records leg does not alter epic-scope decisions.
- The #539 exemption, the bookkeeping leg, and `Get-DocsOnlyPathViolation` keep their current admitted sets.
- Byte identity that exists today between Claude, Codex, and bundle copies is preserved, and new shared files join it.
- The Codex preimplementation gate stays at or below 500 physical lines, and its bundle copy matches.
- Hooks invoke no Python.

### Dependencies or blocked work:

- `DevelopmentDocsRoot.psm1` (`Get-DevelopmentDocsKnownRootPrefix`, `Get-DevelopmentDocsKnownRoot`, `ConvertFrom-FeatureFolderName`), already loaded by every consumer.
- `Invoke-DocsOnlyGitExe` (bounded git), `Get-EpicFanInAllowance` (command shapes), `Get-OrchestrationGateStagedIndex`, `Get-DocsEstateDelegationLabel`, and the worktree enumeration helpers (`ConvertTo-AgentTargetLiveWorktreeListText` on Claude, `agent-target-worktree.ps1` on Codex).
- Possible overlap with issue #1286 in the execution-environment brief copies and the `core.json` pack manifests; treat as an additive merge.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

Production (new):
- `.claude/hooks/hook-records-only-context.ps1` and `.codex/hooks/hook-records-only-context.ps1` (byte-identical).
- `.claude/hooks/enforce-orchestration-preimplementation-gate-records.ps1` and `.codex/hooks/enforce-orchestration-preimplementation-gate-records.ps1` (byte-identical; the receipt sub-leg is reachable only from the Claude gate).
- `.claude/hooks/enforce-model-routing-receipt-records.ps1`.

Production (changed):
- `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` and `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1`: one guarded dot-source line and one leg call each.
- `.claude/hooks/enforce-model-routing-receipt.ps1`: one guarded dot-source line and one leg call.
- `.claude/lib/review-verdict/ReviewVerdictEligibility.psm1`: module-scope dot-source of the shared file; `RecordsPr` and `PromotionPr` path rules delegate to it.
- `.claude/hooks/hook-docs-only-diff.ps1` and `.codex/hooks/hook-docs-only-diff.ps1`: M1 rejects `--admin`.
- `.claude/hooks/enforce-pr-author-skill.docs-only.ps1` and `.claude/hooks/enforce-pr-author-skill.ps1`: E7 header comment only.

Mirrors and manifests:
- Bundle copies of every file above under `extensions/drm-harness/resources/claude-customizations/.claude/` and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/`.
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (hand-maintained listing).
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` (regenerated, not hand-edited).
- `config/harness-parity-matrix.json` entries for the new files, recording the Codex receipt and delegation gap.

Tests (Pester, new or changed):
- `tests/scripts/claude-hooks/hook-records-only-context.Tests.ps1` (new).
- `tests/scripts/claude-hooks/hook-records-only-context.Parity.Tests.ps1` (new; four-copy identity and `core.json` listing).
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.RecordsLeg.Tests.ps1` (new).
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1` (new).
- `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-records-leg.Tests.ps1` (new).
- `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1` (new).
- `tests/scripts/claude-hooks/hook-docs-only-diff.MergeExemption.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-merge-gate.DocsOnly.Tests.ps1`, and `tests/scripts/codex-hooks/enforce-epic-merge-gate-docs-only.Tests.ps1` (add `--admin` rows).
- The review-verdict eligibility suite under `tests/` that covers `ReviewVerdictEligibility.psm1` (add issue-first and multi-folder PromotionPr rows and RecordsPr delegation rows).
- `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` (`$script:SharedModuleNames` gains the new Codex files).
- `release-pull-request.Parity.Tests.ps1` (suffix order unchanged; verify, edit only if a pinned string moves).
- The push-down resource contract and pack-manifest completeness and dependency-closure tests (`test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, the two `*_pack_manifest_completeness.py` tests, `test_push_down_pack_manifest_dependency_closure.py`) run unchanged against the new listings; no new Python is written.
- Skill and brief contract tests: `review-verdict-skill-contract.Tests.ps1`, `agent-memory-skill-contract.Tests.ps1`, `pr-author-docs-estate-delegation-contract.Tests.ps1`, plus one new contract suite pinning the records-route text (for example `tests/scripts/claude-hooks/records-only-route-skill-contract.Tests.ps1`).

Skills and documentation:
- `.claude/skills/orchestrate/SKILL.md` (native), its `.agents/skills/orchestrate/SKILL.md` twin, and both bundle copies: replace the standalone merged-feature commit sentence under `## Epic Mode Bounded Return` with the records route; add a pointer under `### Adding One Non-Code Root File`; update `## Review Verdict Status (review/verdict)` item 5 for issue-first folders and multiple folders.
- `.agents/skills/feature-promotion-lifecycle/SKILL.md` (source), regenerated `.claude` copy, and bundles: new section `## Committing Promotion Records`.
- `.agents/skills/pr-author/SKILL.md` (source), regenerated `.claude` copy, and bundles: new section `## Checkpoint-Free Records Delegation (issue #1296)`.
- `.agents/skills/execution-environment/SKILL.md` (source) and its four generated copies: a records-leg bullet in `## Hook Execution Context`.
- `scripts/harness-generation/sources/rules/orchestrator-state.json` and the regenerated `.claude/rules/orchestrator-state.md` and Copilot instruction twin: state the records legs.

#### Functions/classes/CLI commands impacted:

Shared file `hook-records-only-context.ps1` (prefix `RecordsOnly`):
- `Test-RecordsOnlyPlainPath -Path`
- `Get-RecordsOnlyPathClass -Path` returns `Intake`, `NewFolderCandidate`, `FolderFollowUpCandidate`, `Memory`, `Research`, or `$null`.
- `Get-RecordsOnlyFeatureFolder -Path`
- `Test-RecordsOnlyFolderOpen -CheckpointText -FeatureFolder` (item, epic, and parallel shapes; unparseable text returns open).
- `Get-RecordsOnlyChangeDecision -Entry <status,path pairs> -MainFolderSet <string[]> -OpenFolderSet <string[]>` returns an object with `Allowed`, `Code`, and `Detail`.

Preimplementation sibling:
- `Get-OrchestrationRecordsOnlyResult -ToolInput -FilePath -Command -CheckpointPath -StagedIndexReader -GitInvoker -WorktreeListReader -CheckpointTextReader` returns `Allowed` and `DenySuffix`.

Model-routing sibling:
- `Get-ModelRoutingRecordsOnlyDecision -PromptText -WorktreeRoot` (plus seams for git, listing, and checkpoint text) returns `Allowed` and `DenySuffix`.

Changed:
- `Invoke-OrchestrationPreimplementationGateDecision` (both gates), `Invoke-ModelRoutingReceiptDecision`, `Test-ReviewVerdictRecordsPrPath`, `Get-ReviewVerdictPromotionPrDecision`, `Get-DocsOnlyMergeExemption`.

Deny codes and suffixes:
- Preimplementation suffix: ` Records-only leg not applied: RECORDS_ONLY_<CODE>: <detail>`.
- Model-routing suffix: ` Records-only delegation leg not applied: RECORDS_ONLY_DELEGATION_<CODE>: <detail>`.
- Codes: `COMMAND_NOT_MODELLED`, `PATH_NOT_RECORD`, `FOLDER_OPEN`, `FOLDER_UNRESOLVED`, `EVIDENCE_NOT_APPEND`, `STAGED_INDEX_EMPTY`, `STAGED_INDEX_UNREADABLE`, `CHECKPOINT_PRESENT`, `FOLDER_LIMIT`; the delegation leg adds `LABEL_INVALID`.
- Merge: an `--admin` segment fails M1 with a docs-only merge detail that names `--admin`, appended in the existing docs-only suffix form.
- The preimplementation suffix is emitted only after a prefilter: a `git add` or `git commit` segment, or a receipt path, whose named paths all lie under the record roots. Other denials keep their text without the suffix.

#### Data flow and validation changes:

Preimplementation leg (both gates):
1. The gate classifies the call as implementation, resolves the target root, and finds no ready checkpoint (existing steps).
2. The records leg returns not-applicable when a checkpoint file exists at the root (`RECORDS_ONLY_CHECKPOINT_PRESENT` is used only in the suffix when the prefilter matched).
3. Command shapes come from `Get-EpicFanInAllowance` with the records path predicate. Admitted shapes: `git add -- <operands>` and `git commit` with `-m`, `--message`, `-F`, `--file`, or `--trailer`, path-limited or pathless. Options such as `-a`, `--all`, `--amend`, `-A`, or `.` decline with `RECORDS_ONLY_COMMAND_NOT_MODELLED`.
4. Entries are built per `### Directory operand decision`.
5. Folder facts: one `ls-tree` against `refs/remotes/origin/main` for the folders of R2 and R3 candidates, one worktree listing, and one checkpoint-text read per live worktree checkpoint, through seams.
6. `Get-RecordsOnlyChangeDecision` allows or returns a code.
7. Claude only: a Write or Edit of `artifacts/pr_body_<N>.receipt.json` beneath a checkpoint-free root is admitted when the `refs/remotes/origin/main...HEAD` `--name-status` diff of that root is non-empty and records-only.

Model-routing leg (Claude):
1. `Get-DocsEstateDelegationLabel` must return exactly one `branch:` line and a `base:` equal to `main`; otherwise `RECORDS_ONLY_DELEGATION_LABEL_INVALID`.
2. The resolved worktree has no checkpoint file and its HEAD branch equals the label.
3. The `origin/main...HEAD` `--name-status` diff is non-empty and `Get-RecordsOnlyChangeDecision` allows it.

Review verdict:
- RecordsPr: every path passes the shared path predicate (R1 to R5 lexical classes); the existing branch and base rules are unchanged.
- PromotionPr: every entry is R1 or R2; one or more R2 folders; each folder name parses with `ConvertFrom-FeatureFolderName` and its issue number is taken from the folder, not from a name suffix; each folder is absent at the merge base.

#### Error handling and logging updates:

- Fail closed: any read failure, timeout, unparseable listing, or unparseable checkpoint leads to a decline with a code; never an allow.
- Every git call goes through `Invoke-DocsOnlyGitExe` with its existing bounded timeout; the leg makes no network call and never calls `gh`.
- A leg never throws to the gate. Internal exceptions are caught at the leg boundary and returned as a decline with `RECORDS_ONLY_FOLDER_UNRESOLVED` or `RECORDS_ONLY_STAGED_INDEX_UNREADABLE`.
- Dot-sourcing is guarded with `Add-HookDependencyFailure`, so a missing file denies through the existing dependency guard.
- In `ReviewVerdictEligibility.psm1`, a failed dot-source of the shared file stops module import, following the module's fail-fast convention.
- No new log channel; the deny suffix is the diagnostic.

#### Rollback/feature-flag considerations (if applicable):

No flag. Rollback is a revert of the change; the legs are additive and removing them restores today's behavior.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

- Entries are pairs of a status letter (`A`, `M`, `D`) and a plain relative path.
- Leg results are objects with `Allowed` (bool) and `DenySuffix` (string, empty when allowed or not applicable).
- `Get-RecordsOnlyChangeDecision` returns `Allowed`, `Code` (without prefix), and `Detail` (names the first offending path or folder; no absolute paths).

#### Required configuration keys and defaults:

None. The leg reads no configuration file.

#### Backward-compatibility expectations:

- All existing tests that pin deny texts, suffix order, leg order, byte identity, and file-size bounds pass without edits to their expectations, except tests that pin the `PromotionPr` folder-suffix defect, which are updated to the corrected behavior, and tests that enumerate shared module names or manifest entries, which gain the new files.
- Docs-only `gh pr create` and `gh pr merge` behavior is unchanged except that `--admin` is now denied in the docs-only merge branch.

#### Performance constraints (latency/throughput/memory):

- Per gated call the leg makes at most one staged-index read, one operand expansion, one `ls-tree`, one worktree listing, and one checkpoint read per live worktree, each bounded by the existing `Invoke-DocsOnlyGitExe` timeout.
- The folder cap bounds the `ls-tree` operand list.
- The leg runs only after the existing classification has decided the call is implementation and no ready checkpoint exists; unrelated calls pay no added cost.

## Assumptions, Constraints, Dependencies

- Assumptions:
  - `refs/remotes/origin/main` is present locally; when stale, the leg fails closed.
  - Live runs on another host are invisible to the open-folder check (accepted as policy-level).
  - The repository ruleset requires `CI Required Gate` on `main`; with `--admin` rejected, a hook-admitted merge cannot bypass it through that flag.
- Constraints:
  - No new Python; hooks never invoke Python.
  - Tests create no temporary files; every git, gh, listing, and checkpoint fact is injected through seams.
  - Test runs are parallel only.
  - Evidence is append-only.
  - No absolute paths or personal data in artifacts or deny details.
  - Codex preimplementation gate at or below 500 physical lines.
  - Function names carry the `RecordsOnly` prefix to stay unique in the in-process dispatcher.
- External dependencies: none.

## Data / API / Config Impact

- User-facing or API changes: new deny-suffix codes; `--admin` denied in the docs-only merge branch; review-verdict PromotionPr admits issue-first and multi-folder batches.
- Data or migration considerations: none.
- Logging/telemetry updates: none beyond deny suffixes.
- Compatibility notes: pack manifests list the new files; push-down destinations receive them on the next push-down.

## Test Strategy

Pester only, under `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/`. Every git fact is supplied through `-GitInvoker` or the reader scriptblocks; no test reads the live worktree list, `origin/main`, or a real checkpoint, and none writes a file. Each mock or script-scope setup is paired with its restore. Fixtures use forward-slash relative paths and `Join-Path`.

| Leg / unit | Case | Expected | Test file |
| --- | --- | --- | --- |
| Shared classifier | R1, R2, R3, R4, R5 each admitted | allowed | `hook-records-only-context.Tests.ps1` |
| Shared classifier | template, `potential/template.md`, `epics/`, `parallel/`, `archive/`, code, test, configuration, hook, workflow, `.github/` path | `PATH_NOT_RECORD` | `hook-records-only-context.Tests.ps1` |
| Shared classifier | mixed records and code entries | `PATH_NOT_RECORD` | `hook-records-only-context.Tests.ps1` |
| Shared classifier | R3 `spec.md` or plan edit; evidence modify or delete | `PATH_NOT_RECORD`; `EVIDENCE_NOT_APPEND` | `hook-records-only-context.Tests.ps1` |
| Shared classifier | issue-first and date-first folder names parsed | folder resolved | `hook-records-only-context.Tests.ps1` |
| Shared classifier | open item, epic, and parallel checkpoints; unparseable checkpoint | `FOLDER_OPEN` | `hook-records-only-context.Tests.ps1` |
| Shared classifier | R2 folder already on `origin/main`; R3 folder absent from `origin/main` | declined | `hook-records-only-context.Tests.ps1` |
| Shared classifier | folder count above the cap | `FOLDER_LIMIT` | `hook-records-only-context.Tests.ps1` |
| Preimplementation leg (Claude and Codex) | `git -C <abs> add -- .dev/potential` and `-- .dev/active/<F>` with records-only expansion | allowed | `enforce-orchestration-preimplementation-gate.RecordsLeg.Tests.ps1`, `enforce-orchestration-preimplementation-gate-records-leg.Tests.ps1` |
| Preimplementation leg | directory operand whose expansion contains a non-record path | denied, `PATH_NOT_RECORD` suffix | same files |
| Preimplementation leg | pathless `git commit -m` and `git commit -F <file>` over a records-only staged index | allowed | same files |
| Preimplementation leg | `--file`, `--message`, `--trailer`, path-limited forms | allowed when records-only | same files |
| Preimplementation leg | empty staged index; unreadable or timed-out staged index | `STAGED_INDEX_EMPTY`; `STAGED_INDEX_UNREADABLE` | same files |
| Preimplementation leg | mixed staged index | denied | same files |
| Preimplementation leg | open folder (live checkpoint) | `FOLDER_OPEN` | same files |
| Preimplementation leg | `-a`, `--amend`, `-A`, `.` | `COMMAND_NOT_MODELLED` | same files |
| Preimplementation leg | checkpoint file present at root | leg not applicable; existing decision and text unchanged | same files |
| Preimplementation leg | non-record command (for example a code-path commit) | base deny text unchanged, no records suffix | same files |
| Preimplementation leg (Claude) | receipt Write beneath a checkpoint-free root with a records-only diff; with a mixed diff | allowed; denied | `enforce-orchestration-preimplementation-gate.RecordsLeg.Tests.ps1` |
| Preimplementation leg | suffix order; release-receipt suffix immediately before #1201 suffix | unchanged | `release-pull-request.Parity.Tests.ps1` |
| Model-routing leg | `branch:` plus `base: main` with records-only diff | allowed | `enforce-model-routing-receipt.RecordsLeg.Tests.ps1` |
| Model-routing leg | missing or repeated `branch:`, base not `main`, HEAD mismatch, mixed diff, empty diff, open folder | denied with `RECORDS_ONLY_DELEGATION_*` | `enforce-model-routing-receipt.RecordsLeg.Tests.ps1` |
| Model-routing leg | checkpoint present | existing receipt path decides; text unchanged | `enforce-model-routing-receipt.RecordsLeg.Tests.ps1` |
| Merge | `gh pr merge <N> --merge --admin` on a docs-only diff (Claude and Codex) | denied | `hook-docs-only-diff.MergeExemption.Tests.ps1`, `enforce-epic-merge-gate.DocsOnly.Tests.ps1`, `enforce-epic-merge-gate-docs-only.Tests.ps1` |
| Merge | `gh pr merge <N> --merge --match-head-commit <sha>` on a records-only diff | allowed | same files |
| Review verdict | PromotionPr with an issue-first folder; with a multi-folder intake batch | eligible | review-verdict eligibility suite |
| Review verdict | PromotionPr with a folder present at the merge base; RecordsPr with a template path | refused | review-verdict eligibility suite |
| Parity and manifest | four-copy byte identity of `hook-records-only-context.ps1` and the preimplementation sibling; bundle identity of the model-routing sibling; `core.json` listings | identical, listed | `hook-records-only-context.Parity.Tests.ps1`, `enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1`, `legacy-codex-hook-contracts.Tests.ps1` |
| File size | Codex preimplementation gate and its bundle copy | at or below 500 physical lines | `legacy-codex-hook-contracts.Tests.ps1` |
| No Python | new and changed hooks | no Python invocation | `enforcement-hooks-no-python-invocation.Tests.ps1` |
| Dependency guard | new dot-sources guarded | pass | `hook-dependency-guard-completeness.Tests.ps1` |
| Documentation | records route text in skills, brief, and rule | pinned strings present in every copy | new records-route skill contract suite and existing contract suites |

- Regression evidence: fail-before runs of the directory-operand add, pathless `-F` commit, model-routing delegation, receipt Write, and `--admin` merge cases are recorded under `evidence/regression-testing/` before the fix, with clock-read stamps.
- Coverage: new PowerShell files are inside the `config/poshqc-coverage.json` population and meet the repository line-coverage threshold; changed lines do not reduce coverage.
- Toolchain: PowerShell format (`Invoke-Formatter`), lint (PSScriptAnalyzer), Pester through the parallel test-execution launcher; harness generation `-Check` for generated skills, brief, and rule; the push-down contract tests for bundles and manifests.
- Test cadence follows `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill.

## Automation Feasibility

| Step | Achievable after the fix | Mechanism |
| --- | --- | --- |
| 1. File the intake | yes | MCP `new_potential_entry` or `new_potential_bug_entry`; not gated |
| 2. Promote | yes | MCP `potential_to_issue` or `new_active_feature_folder`; writes R1 and R2 files, runs no git |
| 3. Create branch and worktree | yes | `git worktree add -b records/<yyyy-MM-dd>-<slug> <abs> origin/main`; not classified as implementation |
| 4. Stage | yes | `git -C <abs> add -- <files or directories>`; #539 exemption or the new records leg |
| 5. Commit | yes | `git -C <abs> commit -F <file>` or `-m`, pathless or path-limited; new records leg over the staged index |
| 6. Push | yes | `git -C <abs> push -u origin <branch>`; not gated |
| 7. Collect PR context | yes | MCP `collect_pr_context` |
| 8. Delegate to pr-author | yes | `Agent(pr-author)` with one `branch:` and `base: main`; new model-routing records leg |
| 9. Write PR body | yes | not an implementation path |
| 10. Write receipt | yes | new preimplementation records receipt sub-leg (Claude) |
| 11. Open PR | yes | `gh pr create --head <b> --base main --body-file <abs>`; existing E1 to E7 plus receipt checks |
| 12. Wait for CI | yes | agent polls `gh pr checks` |
| 13. Merge | yes | `gh pr merge <N> --merge --match-head-commit <sha>`; existing docs-only branch M1 to M9 (now rejecting `--admin`); ruleset enforces `CI Required Gate` |
| Finished-folder follow-up (R3) | yes | same steps 3 to 13; finished proof per D-1296-5 |
| Codex runtime | steps 4, 5, and 13 | Codex has the preimplementation leg and the shared docs-only merge branch; it has no pr-author or model-routing gate in this flow |

## Acceptance Criteria

- [x] AC-1: In a checkpoint-free worktree whose changes are intake records (R1) and one or more new promoted folders (R2), the preimplementation gate admits `git -C <abs> add -- .dev/potential` and `git -C <abs> add -- .dev/active/<F>` (directory operands without a trailing slash) on both Claude and Codex, verified by the records-leg suites with seamed git facts.
- [x] AC-2: In a checkpoint-free worktree with a records-only staged index, the preimplementation gate admits pathless `git commit -m <msg>` and `git commit -F <file>` and the path-limited `--message`, `--file`, and `--trailer` forms on both Claude and Codex.
- [x] AC-3: `Agent(pr-author)` with exactly one `branch:` line naming the checked-out branch and `base: main` is admitted by `enforce-model-routing-receipt.ps1` when the worktree has no checkpoint and its `origin/main...HEAD` diff is records-only.
- [x] AC-4: The pr-author Write of `artifacts/pr_body_<N>.receipt.json` beneath a checkpoint-free root with a records-only `origin/main...HEAD` diff is admitted by the Claude preimplementation gate, and the same Write with a mixed diff is denied.
- [x] AC-5: `gh pr create --head <b> --base main --body-file <abs>` for a records-only branch with a valid receipt and `gh pr merge <N> --merge --match-head-commit <sha>` for a records-only pull request are admitted without a checkpoint or authorization record, verified by the existing and extended docs-only suites.
- [x] AC-6: A document or evidence follow-up (R3) in a folder present on `refs/remotes/origin/main` or under `completed/`, with no open live checkpoint, is admitted by the add, commit, delegation, and receipt legs; a `spec.md` or plan edit, or a modify or delete under `evidence/`, in that folder is denied with `RECORDS_ONLY_PATH_NOT_RECORD` or `RECORDS_ONLY_EVIDENCE_NOT_APPEND`.
- [ ] AC-7: A folder held by a live non-prunable item, epic, or parallel checkpoint that is not terminal, or by an unparseable live checkpoint, is denied with `RECORDS_ONLY_FOLDER_OPEN` by the preimplementation and model-routing legs.
- [x] AC-8: Any change that includes a code, test, configuration, hook, template, workflow, `.github/`, `epics/`, `parallel/`, or other excluded path, alone or mixed with records, stays denied by every leg, and the base deny text is unchanged apart from the appended records suffix.
- [x] AC-9: An empty staged index or operand expansion is denied with `RECORDS_ONLY_STAGED_INDEX_EMPTY`, and a failed or timed-out git read is denied with `RECORDS_ONLY_STAGED_INDEX_UNREADABLE` or `RECORDS_ONLY_FOLDER_UNRESOLVED`; no leg throws to its gate.
- [ ] AC-10: When a checkpoint file exists at the resolved root, the records legs do not decide, and the existing allow or deny outcome and text are unchanged.
- [x] AC-11: The order of existing legs and the pinned suffix order are unchanged, verified by `release-pull-request.Parity.Tests.ps1` and the existing gate suites passing without changes to their expected texts.
- [x] AC-12: `gh pr merge <N> --merge --admin` is denied by the docs-only merge branch in both the Claude and Codex merge gates, and `--match-head-commit` remains optional in the hook.
- [x] AC-13: Review-verdict `PromotionPr` accepts an issue-first folder name and a batch of several new promoted folders, and `RecordsPr` and `PromotionPr` path rules are delegated to `hook-records-only-context.ps1`, with no second records-path definition left in `ReviewVerdictEligibility.psm1`.
- [x] AC-14: `hook-records-only-context.ps1` and `enforce-orchestration-preimplementation-gate-records.ps1` are byte-identical across their Claude, Codex, and bundle copies; `enforce-model-routing-receipt-records.ps1` matches its bundle copy; the new files are listed in both `core.json` manifests; and the push-down contract, completeness, and dependency-closure tests pass.
- [x] AC-15: The Codex preimplementation gate and its bundle copy are at or below 500 physical lines, and no new or changed hook invokes Python.
- [x] AC-16: The new and changed PowerShell files meet the repository line-coverage threshold, and every new test injects git, listing, and checkpoint facts through seams and creates no temporary file.
- [x] AC-17: The orchestrate, feature-promotion-lifecycle, and pr-author skills, the execution-environment brief, and the orchestrator-state rule state the records route (accepted add and commit forms, `records/<yyyy-MM-dd>-<slug>` branch recommendation, pr-author delegation labels, `--match-head-commit` required by policy, `git fetch origin main` for a stale ref), every copy matches its source, and harness generation `-Check` reports no drift.
- [x] AC-18: The E7 header comments in `enforce-pr-author-skill.docs-only.ps1` and `enforce-pr-author-skill.ps1` describe the admitted path set accurately.
- [x] AC-19: Fail-before evidence for the directory-operand add, pathless `-F` commit, pr-author delegation, receipt Write, and `--admin` merge cases is recorded under `evidence/regression-testing/`, and the same cases pass after the fix.

## Risks & Mitigations

- Technical or operational risks:
  - Codex gate exceeds the 500-line pin. Mitigation: one dot-source line and one leg call; logic lives in the sibling.
  - Mirror drift between four copies or a hand-edited generated manifest. Mitigation: one mirror task, regenerated Codex `core.json`, parity suites.
  - A second records definition survives in the review-verdict module. Mitigation: delegate both predicates; AC-13.
  - Linux-only CI failures from path case or drive letters. Mitigation: forward-slash relative fixtures and seamed refs.
  - A commit message naming an MCP promotion tool trips `enforce-promotion-mcp-only.ps1`. Mitigation: skills recommend `-F <file>` and avoiding those tokens in messages.
  - Stale `origin/main` denies a just-merged folder. Mitigation: fail closed; skills state the fetch remedy.
- Mitigations and rollbacks: the change is additive; revert restores today's behavior.

## Rollout & Follow-up

- Release/rollout steps: merge to `main`; isolated subagents use the new legs only after merge, because they run the default branch's hooks. No publish, tag, deprecation, or rename (OD-3).
- Post-fix monitoring or clean-up tasks: the next intake batch uses the records route end to end without owner commands.
- Links: issue #1296; research `research/research.2026-12-10T15-56.md`; pull requests #1284, #1285, #1295.
