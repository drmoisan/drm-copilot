# Research: records-only changes blocked by gates (Issue #1296)

- Issue: #1296
- Branch: `bug/records-only-changes-blocked-by-gates-1296`
- Scope: research only; no source, configuration, or test file was changed.
- Sources: the item worktree at the current `main` tip. Every citation names a file, a function, or a heading. No line numbers and no commit identifiers are used.
- Tool limits: the task-researcher has Read, Grep, Glob, WebFetch, and Write. It cannot run `git` or `gh`. Facts that need either are marked **ORCHESTRATOR-CONFIRM**.
- Filename stamp: taken from the hook clock reported by the owner-directive pass-down hook (2026-12-10T15:56:45Z). It sorts after the newest evidence file in the folder (`evidence/baseline/test-cadence-tier.2026-12-10T15-48.md`).

## Summary of Findings

1. Two rows of the issue table describe the current code incorrectly.
   - `gh pr create`: rule E7 already admits `.dev/` paths. `Get-DocsOnlyPathViolation` in `.claude/hooks/hook-docs-only-diff.ps1` accepts any path under `docs/` or `.dev/` (issue #1035, OQ-3), the docs-init workflow path, and paths strictly below `.claude/agent-memory/`. `tests/scripts/claude-hooks/hook-docs-only-diff.Tests.ps1` pins `.dev/active/x/spec.md` as admitted. The E7 line in the header of `enforce-pr-author-skill.docs-only.ps1` and in the header of `enforce-pr-author-skill.ps1` still says `docs/` only, and that text is stale.
   - `gh pr merge`: the docs-only merge branch (M1 to M9, `Get-DocsOnlyMergeExemption`) uses the same path test. It therefore already admits a merge of a pull request that changes only `.dev/` paths and no checkpoint records it. That branch makes no CI check.
2. The bookkeeping leg already derives a worktree root without a checkpoint. `Read-OrchestrationGateCheckpoint` returns `Path` composed beneath the resolved root even when the file is absent, so `Get-OrchestrationGateBookkeepingWorktreeRoot` yields the root. A pathless commit is denied by the D14 anchor (no path under `.claude/agent-memory/`), not by a missing root.
3. The steps an agent cannot complete today without a checkpoint are these:
   - (a) a pathless `git commit`, or any `git commit -F <file>`, of records;
   - (b) the `Agent(pr-author)` delegation, denied by the model-routing gate;
   - (c) the pr-author Write of `artifacts/pr_body_<N>.receipt.json`, denied by the preimplementation gate;
   - (d) staging or committing with operand or text forms that the issue #539 exemption does not model (see Question 5).
   - `git push` is not gated except for forced pushes.
4. The review-verdict `PromotionPr` mode does not recognize the current `.dev/active/<NNNN>-<name>/` folder form. It requires the folder name to end with `-<branch number>`, and its tests use only `thing-77`. A shared classifier must use `ConvertFrom-FeatureFolderName` (`.claude/lib/development-docs/DevelopmentDocsRoot.psm1`).
5. The Codex preimplementation gate is pinned to at most 500 physical lines by `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` and has about 3 lines of headroom.

## Current State Analysis

### Question 1a: Preimplementation gate (`.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`)

Entry: `Invoke-OrchestrationPreimplementationGateDecision`. Evaluation order:

1. **Dependency guard.** `Get-HookDependencyFailureDecision` denies when any guarded dot-source or import failed.
2. **Payload.** `Resolve-ClaudeHookToolInput` denies on an envelope anomaly.
3. **Classification.**
   - A Write or Edit with `file_path` uses `Test-ImplementationPath`.
     - A path under an `active` area of either known root (`Test-FeatureDocumentationOrEvidencePath`, segment-anchored, `-cmatch`) is not implementation.
     - The seven checkpoint paths are not implementation.
     - Otherwise the path is implementation only when it ends in `.py|ps1|psm1|ts|tsx|js|jsx|cs|json|yml|yaml`.
     - Consequences: `artifacts/pr_body_<N>.md` is not gated, and `artifacts/pr_body_<N>.receipt.json` is gated. A `.json` file under `.dev/potential/` is gated, because the potential area is not exempt for paths.
   - A Bash `command` uses `Test-ImplementationCommand`.
     - It has five stage-1 patterns. Index 0 is `(^|\s)git\s+(add|commit)\b`. `git push` matches no pattern, so `git push` is never gated by this hook.
     - A structural `git add` or `git commit` (`Test-CommandLineInvocation`) is classified without stage 2.
     - For index 0 only, `Test-ExemptOrchestrationStagingCommand` (the issue #539 exemption, `enforce-orchestration-preimplementation-gate-helpers.ps1`) clears the hit when the whole line is exempt. It receives `-AdditionalTree (Get-OrchestrationBookkeepingDeclaredRoot)`, which is `.claude/agent-memory/` by default (#1273).
   - An Agent delegation uses `Test-ImplementationDelegation`.
4. A call that is not classified as implementation is allowed. A records `git add` that the #539 exemption clears never reaches any checkpoint read.
5. **Declared checkpoint path cross-check.** This step applies to delegations only.
6. **Epic scope.** `Get-OrchestrationEpicScopeDecision` (`-epic-scope.ps1`) runs for the command and path legs. Outside epic scope it returns `$null`. Inside epic scope it decides with the #1136, #1141, and #1156 allowances and, for `target-mixed`, with the #1274 step-aside and recovery leg.
7. **Single-feature read.** `Read-OrchestrationGateCheckpoint` → `Resolve-OrchestrationGateTarget`.
   - The target is resolved from the `-C` values and absolute operands (`Get-OrchestrationGateCommandTargetOperand`) or from the file path, through `Resolve-HookTargetWorktree`.
   - An unresolvable operand, a failed listing, or an ambiguous target denies with `TARGET_WORKTREE_NOT_DERIVABLE` or `TARGET_WORKTREE_AMBIGUOUS`.
   - Otherwise `Raw` is the checkpoint text (empty when absent) and `Path` is `<root>/artifacts/orchestration/orchestrator-state.json`.
8. `Test-OrchestrationReady` allows a ready checkpoint.
9. **Allow legs, in order. The first leg that allows wins.**
   1. Cleanup (`Get-OrchestrationCleanupContextResult`, #1026): only for the consolidation branch `documentationandmemories` and the session-root manifest.
   2. Bookkeeping (`Get-OrchestrationBookkeepingStagingResult`, #1160):
      - It calls `Get-EpicFanInAllowance` (`hook-epic-fan-in.ps1`) with the predicate `Test-EpicMergedFeaturePath` over the union of the #539 trees and the declared roots.
      - It requires the D14 anchor: at least one named or staged path under a declared root, which is `.claude/agent-memory/` by default.
      - It requires every `-C` value to pass `Test-ExemptOrchestrationSelector`.
      - A pathless commit reads the staged index through `Get-OrchestrationGateStagedIndex` (cleanup sibling, bounded `Invoke-DocsOnlyGitExe`).
      - **Deny cause for records:** a commit whose paths all lie in `.dev/potential/` or `.dev/active/` fails the anchor and keeps the base deny text without a suffix.
   3. Docs-estate (#1169): only with a valid `docs/documentation-estate/docs-profile.json`.
   4. Parallel records (#1182): only a receipt Write at a closed parallel coordinator root whose HEAD is the plan branch.
   5. Release receipt (#1231): only with `.claude/release-commit-allowance.json`.
   6. Release allowance (#1201): same file.
10. The final deny is `PREIMPLEMENTATION_GATE_BLOCKED: ...` followed by the suffixes of the legs.

Per-form outcome for a records change in a worktree with no checkpoint and no epic scope:

| Command | Outcome today | Where decided |
|---|---|---|
| `git -C <abs> add -- .dev/potential/<file>.md` | allowed | #539 exemption (operand under `.dev/potential/`) |
| `git -C <abs> add -- .dev/potential` (no trailing slash) | **denied** | the exemption needs `StartsWith('.dev/potential/')`; the bookkeeping anchor fails |
| `git -C <abs> commit -m "<msg>" -- <records paths>` | allowed when the message has no `$`, backtick, or backslash and the operands are under a #539 tree | #539 exemption |
| `git -C <abs> commit -m "<msg>"` (pathless, staged index) | **denied** | the #539 exemption needs at least one operand; the bookkeeping D14 anchor fails |
| `git -C <abs> commit -F <file>` (with or without paths) | **denied** | the #539 exemption models only `-m`, `--message`, and `--trailer`; the bookkeeping leg accepts `-F` but fails the anchor |
| `git push -u origin <branch>` | allowed | not gated (only forced pushes, by `validate-bash.ps1`) |
| Write `artifacts/pr_body_<N>.md` | allowed | not an implementation path |
| Write `artifacts/pr_body_<N>.receipt.json` beneath a checkpoint-free worktree | **denied** | `.json` is an implementation path; no leg applies (the release-receipt leg needs the allowance file; the parallel leg needs a plan branch) |

The `.dev/completed/` and `.dev/research/` areas are not in the #539 trees (`Get-OrchestrationBookkeepingTree`: the epics, parallel, active, and potential areas of both roots, plus `artifacts/orchestration/`). A records change there is classified and denied.

Codex twin `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1`:

- The leg order is cleanup → bookkeeping → docs-estate → release allowance. There is no parallel-records leg and no release-receipt leg.
- The siblings (helpers, bookkeeping, cleanup, docs, release, epic-scope, operands, classify, commands, targets) and `hook-epic-fan-in.ps1` exist under `.codex/hooks/`. Their stated parity is byte-identical where the brief says so (bookkeeping, docs, release, operands, classify, commands, fan-in).
- The Codex gate itself is a distinct file with about 497 lines. `legacy-codex-hook-contracts.Tests.ps1` (`It 'parse-checks each root and bundled hook and keeps every file within 500 lines'`) pins it and its bundle copy to at most 500 physical lines.

Bundle mirrors:

- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/...`, listed in `claude-customizations/pack-manifests/core.json`.
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/...`, listed in `codex-and-agents-customizations/pack-manifests/core.json`, which is generated (see `## Contract Tests That Pin Mirrored Files` of the brief).

Pinning tests (Claude, under `tests/scripts/claude-hooks/`):

- `enforce-orchestration-preimplementation-gate.Tests.ps1`, `.BookkeepingLeg.Tests.ps1`, `.CommandExemption.Tests.ps1`, `.Classification.Tests.ps1`, `.DocsEstate.Tests.ps1`, `.ParallelRecords.Tests.ps1`, `.ReleaseAllowance.Tests.ps1`, `.MergedFollowUp.Tests.ps1`, `.EpicFanIn.Tests.ps1`, `.Parity.Tests.ps1`, and `.TargetWorktree.Tests.ps1`.
- The sibling parity suites (`-helpers.Parity`, `-bookkeeping.Parity` (below 500 lines), `-commands.Parity`, `-classify.Parity`, `-operands.Parity`, `-targets.Parity`), `hook-docs-estate-context.Parity.Tests.ps1`, and `hook-release-allowance-context.Parity.Tests.ps1`.
- `release-pull-request.Parity.Tests.ps1` pins the release-receipt suffix as the one immediately before the #1201 suffix in both Claude gate copies.

Codex suites under `tests/scripts/codex-hooks/`: `enforce-orchestration-preimplementation-gate-bookkeeping-leg`, `-command-exemption`, `-docs`, `-release-allowance`, and `legacy-codex-hook-contracts`.

### Question 1b: Model-routing gate (`.claude/hooks/enforce-model-routing-receipt.ps1`)

`Invoke-ModelRoutingReceiptDecision` evaluates in this order:

1. Dependency guard, then envelope check.
2. Gated subagent set (`Get-ModelRoutingGatedAgent`; it includes `pr-author`).
3. Epic scope (`Resolve-EpicScopeCheckpoint` on the prompt).
4. `Get-ModelRoutingTargetCheckpointResolution`, which runs `Resolve-WorktreeItemTarget` on the prompt.
   - A `branch:` label alone resolves to the worktree that has the branch checked out.
   - A canonical issue line whose issue another live checkpoint records makes the result Ambiguous (`Resolve-WorktreeItemTargetByBranch`).
   - No identity gives NoTarget, which denies.
5. Checkpoint receipt present → allow. This is followed by the #989 author-asserted check, which applies only when a checkpoint records `issue-num`.
6. Allow legs for a checkpoint-free `Agent(pr-author)`, in order:
   1. cleanup (`Test-ModelRoutingCleanupDelegation`, branch `documentationandmemories` and a fresh manifest);
   2. parallel records (`enforce-model-routing-receipt-parallel.ps1`);
   3. docs-estate (`enforce-model-routing-receipt-docs.ps1`, needs a docs profile);
   4. release (`enforce-model-routing-receipt-release.ps1`, needs the allowance file).
7. Final deny: `MODEL_ROUTING_RECEIPT_BLOCKED: cannot delegate to 'pr-author' before a model_routing_receipts entry ...`, followed by the leg suffixes.

A records-only branch fails every leg. This gate is Claude only. Codex has `enforce-codex-model-routing.ps1`, a different design that is not in this flow.

- Mirrors: `claude-customizations/.claude/hooks/enforce-model-routing-receipt*.ps1`, listed in Claude `core.json`.
- Tests: `enforce-model-routing-receipt.Tests.ps1`, `.Cleanup`, `.DocsEstate`, `.ParallelRecords`, `.Release`, `.AuthorAsserted`, `.EpicScope`, `.EpicModeStrict`, and `.WorktreeResolution`.

The release leg is the pattern to copy. It reads labels through `Get-DocsEstateDelegationLabel` (exactly one `branch:` and one `base:` line), resolves commits with `Get-ModelRoutingDocsEstateCommit`, reads the diff with the bounded `Invoke-DocsOnlyGitExe`, returns `DenySuffix` codes, and never throws.

### Question 1c: PR authoring gate (`.claude/hooks/enforce-pr-author-skill.ps1`)

`Get-PrAuthorBypassReason` (`enforce-pr-author-skill-helpers.ps1`) evaluates in this order:

1. Structural `gh pr create` or `gh pr edit`.
2. Case A: inline `--body` is denied.
3. Case B: no body flag is denied.
4. `Resolve-PrAuthorArtifactRoot` (`enforce-pr-author-skill.artifact-root.ps1`).
   - An epic scope resolves to the epic checkpoint.
   - Otherwise `Resolve-PrAuthorWorktreeTarget` resolves `--head`, `--branch`, or `branch:` through `Resolve-HookTargetWorktree`, then falls back to `Resolve-WorktreeItemTarget` and then to the current branch.
5. Case C: `PR_CONTEXT_MISSING` when `artifacts/pr_context.summary.txt` is absent beneath the root.
6. `Invoke-OrchestratorStatePreflight`. On failure the gate calls `Get-PrAuthorPreflightExemption` (`enforce-pr-author-skill.cleanup.ps1`), which tries in order:
   1. the docs-only exemption E1 to E7 (`Get-PrAuthorDocsOnlyExemption`; E2 needs the checkpoint to be absent, E3 needs exactly one `--base` and no `-B`, `-R`, `--repo`, or `GH_REPO=`, E7 uses `Get-DocsOnlyDiffTextViolation`);
   2. the cleanup exemption;
   3. the release exemption (`enforce-pr-author-skill.release.ps1`).
7. Receipt checks 1 to 6 (`Test-PrAuthorReceiptVerification`).

For a `.dev/`-only branch with no checkpoint, `gh pr create --head <b> --base main --body-file <abs>/artifacts/pr_body_<N>.md` passes E1 to E7 today. It then fails only when the receipt is missing, and the receipt is missing because of the denials in Questions 1a and 1b. The records-only fix therefore needs no new exemption in this gate. It would need a narrower records-only reading only if the design decided that E7 should stop admitting non-record `.dev/` paths, which this research does not recommend (see `## Recommendations`).

- Mirrors: `claude-customizations/.claude/hooks/enforce-pr-author-skill*.ps1` and `hook-docs-only-diff.ps1`.
- Tests: `enforce-pr-author-skill.DocsOnly*.Tests.ps1`, `.Release`, `.Cleanup`, `.TargetResolution`, `.ItemArtifactRoot`, and `hook-docs-only-diff*.Tests.ps1`.
- Codex has no `enforce-pr-author-skill.ps1`.
- `hook-docs-only-diff.ps1` is byte-identical in `.claude/hooks/`, `.codex/hooks/`, and both bundles, and has 515 lines.

### Question 1d: Merge gate (`.claude/hooks/enforce-epic-merge-gate.ps1`)

`Invoke-EpicMergeGateDecision` evaluates in this order:

1. Dependency guard, then envelope check.
2. Fast-mode direct-merge leg (`Get-EpicMergeGateDirectMergeDecision`). It applies only to a merge or push into an epic integration branch, so it skips an ordinary `git push`.
3. Scope (`Test-EpicMergeGateCommandInScope`, `-command.ps1`).
4. PR number (`Get-EpicMergeGateSelectorPrNumber`).
5. Item target by PR number (`Resolve-WorktreeItemTargetByPrNumber`).
6. Review guard and regeneration check. Both are inert without `review_mode: "concurrent"` or `review_kind`.
7. Branch 1, child (#1130 and #1233).
8. Branch 2, epic integration.
9. Branch 3, parallel.
10. Branch 3b, green-CI standalone (`-green-ci.ps1`).
11. Branch 4, standalone authorization (`-authorization.ps1`).
12. **Docs-only branch** (`Get-DocsOnlyMergeExemption`). It runs only when `Test-EpicMergeGateNoRecordingTarget` holds, and checks M1 to M9:
    - one structural `gh pr merge` segment;
    - none of the following: an inline `VAR=`, `-R`, `--repo`, `/pull/`, or `--auto`;
    - `gh pr view <N> --json baseRefName,headRefOid`;
    - an optional `--match-head-commit` equal to the head;
    - `origin/<base>` and the head resolved locally;
    - `git diff <base>...<head>`, in which every path passes `Get-DocsOnlyPathViolation`.
13. Release merge leg (`-release.ps1`).
14. Final deny.

Findings:

- A records-only pull request (`.dev/` and memory paths) is admitted by the docs-only branch today, with no CI check in the hook. **ORCHESTRATOR-CONFIRM:** whether a merge of pull request #1295, #1284, or #1285 was actually denied. The issue's Actual Behavior lists only commit, push, and `gh pr create` as owner-run steps.
- M1 does not reject `--admin`. On a user-owned repository, `--admin` can bypass the required `CI Required Gate` when the token's user is a ruleset bypass actor. **ORCHESTRATOR-CONFIRM:** the ruleset bypass actors, read with a read-only `gh api` call on the repository rulesets.
- `--match-head-commit` is optional in M3.

Codex twin `.codex/hooks/enforce-epic-merge-gate.ps1` (472 lines) carries the same docs-only branch with `-WorktreeRoot $RepositoryRoot` and the release leg. It shares `hook-docs-only-diff.ps1`, `-release.ps1`, `-child-ci.ps1`, `-review.ps1`, `-regeneration.ps1`, `-direct.ps1`, and `-command.ps1` with the Claude gate. The green-CI and authorization logic in the Codex gate differs from the Claude gate.

Tests: `enforce-epic-merge-gate.DocsOnly.Tests.ps1`, `hook-docs-only-diff.MergeExemption.Tests.ps1`, `codex-hooks/enforce-epic-merge-gate-docs-only.Tests.ps1`, `release-merge.Parity.Tests.ps1`, `.GreenCi*`, and `.Authorization*`.

### Question 1e: Other hooks in `.claude/hooks/pretooluse-dispatch.json`

- **`enforce-promotion-mcp-only.ps1` (Bash).** It denies any command whose per-segment scan text contains `potential_to_issue`, `new_potential_bug_entry`, `new-potential-entry.ps1`, or `new_active_feature_folder`, and it denies `gh issue create`. Risk: a commit message that names the MCP tool (for example `-m "Record potential_to_issue results"`) can be denied. Use `-F <file>`, once the new leg admits it, or avoid the token in commit messages. **ORCHESTRATOR-CONFIRM** by running the case if desired; the scan text includes quoted segment content per `hook-command-scanner.ps1`.
- **`validate-bash.ps1`.** Forced pushes and destructive patterns are denied. `cd`-chained reads are denied. A plain `git push` is allowed.
- **`enforce-owner-directive-pass-down.ps1`.**
  - Matcher: `Bash|Write|Edit|MultiEdit|NotebookEdit|Agent|Task|mcp__.*`.
  - It is inert with no ledger and no `owner_directives`.
  - With a ledger in the item worktree, it holds a worker until decision files exist (observed during this research: the artifact Write was held until the three decision files were written).
  - The relay mode denies an `Agent(pr-author)` delegation that lacks a selected directive. This does not block a checkpoint-free flow, but a run that records directives must relay them to pr-author.
- **`enforce-evidence-locations.ps1` (Write/Edit).** Writes under `<FEATURE>/evidence/<kind>/` are allowed.
- **`enforce-file-size-limit.ps1`.** Markdown is exempt.
- **`enforce-feature-folder-order.ps1`.** It applies to plan-file writes only. The records flow writes no plan file after promotion, and the MCP tool's own writes are not hook-gated.
- **`enforce-docs-complete-gate.ps1`.** It applies only to an epic integration merge with a docs profile.
- **Not in this flow:** `enforce-epic-worktree-removal-gate.ps1`, `enforce-parallel-worktree-removal-gate.ps1`, `enforce-parallel-abandon-gate.ps1`, and `enforce-worktree-poetry-venv.ps1`.
- **`enforce-discovery-artifact-gate.ps1`.** It applies to discovery agents only.
- **`enforce-test-execution-policy.ps1`.** It does not apply to git or gh.
- **MCP promotion tools.** `new_potential_entry`, `potential_to_issue`, and `new_active_feature_folder` run in the installed extension, write repository files, and run no git command. No PreToolUse hook gates them other than the owner-directive and discovery hooks.

## Question 2: Existing Classification

Both functions are in `.claude/lib/review-verdict/ReviewVerdictEligibility.psm1`. The entry point is `Invoke-ReviewVerdictStatus.ps1`.

- **`Get-ReviewVerdictRecordsPrDecision` (RecordsPr)**
  - Branch must match `^documentationandmemories\z` and base must be `main` (`Get-ReviewVerdictBranchDecision`).
  - The listing is `git diff --name-only -z --no-renames <merge-base origin/main HEAD> <head>`, and it must be non-empty.
  - Every path must pass `Test-ReviewVerdictRecordsPrPath`: under `.claude/agent-memory/`, or under a known root (`docs/features/` or `.dev/`), but not under the `templates` area of either root and not equal to `<root>/potential/template.md`.
  - Plans, specs, and evidence of any folder count as records. The rule is root-based: `.dev/research/x.md` is accepted and `docs/research/x.md` is not.
- **`Get-ReviewVerdictPromotionPrDecision` (PromotionPr)**
  - Branch must match `^(?:feature|bug)/[a-z0-9][a-z0-9-]*-([0-9]+)\z` and base must be `main`.
  - Each `--name-status` entry must lie under `<root>/potential/` and must not be `template.md`; any status is accepted there.
  - Otherwise each entry must have status `A` under `<root>/active/<name>/`, where `<name>` ends with `-<branch number>` (`$script:ActiveFolderPattern`).
  - Exactly one such folder is allowed, and `git ls-tree -d --name-only <merge-base> -- <folder>` must be empty.
  - **Defect:** issue-first folders such as `.dev/active/1296-records-only-changes-blocked-by-gates` never end with `-1296`, so a real promotion pull request is refused with `REVIEW_VERDICT_NOT_PROMOTION_RECORD`. A multi-issue intake batch (for example pull request #1295, issues #1287 to #1294) is also refused by the exactly-one-folder rule. **ORCHESTRATOR-CONFIRM:** the file list of pull request #1295 (`gh pr view 1295 --json files`).
- **`Test-ReviewVerdictRecordsOnlyPath`** (mode Review, after-review records rule): a path strictly below `.claude/agent-memory/`, or strictly below `<feature-folder>/`.
- **`Get-DocsOnlyPathViolation`** (`hook-docs-only-diff.ps1`, E7 and M9): any path that starts with `docs/` or `.dev/` and is longer than 5 characters, `.github/workflows/_docs-quality.yml`, and paths strictly below `.claude/agent-memory/`. Templates are not excluded.
- **Memory records rule (#1273):** the diff-scope classifiers (`Get-EpicMergeGateReviewHeadState`, `Test-ReviewVerdictRecordsOnlyPath`, and `Get-DocsOnlyPathViolation`) treat `.claude/agent-memory/` paths as records.

### Sharing One Definition

Constraints:

- Hooks dot-source `.ps1` files inside `try` with `Add-HookDependencyFailure`. `hook-dependency-guard-completeness.Tests.ps1` checks the guarded pattern.
- Hooks must not run Python (`enforcement-hooks-no-python-invocation.Tests.ps1`).
- Isolated subagents run `main`'s hooks.
- Codex hooks cannot dot-source `.claude/` hook files. The Codex gate uses `.codex/lib` with a self-hosted `.claude/lib` fallback only for `DevelopmentDocsRoot.psm1`.
- The review-verdict module is a `.psm1` with `Set-StrictMode -Version Latest` at module scope.

Recommendation: one new pure-predicate file, **`hook-records-only-context.ps1`**, byte-identical in four places:

- `.claude/hooks/`
- `.codex/hooks/`
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/`

Rules for the file:

- No I/O.
- No StrictMode or preference assignment.
- Strict-mode clean, so that it loads inside the module.
- Every git fact arrives as an argument or through an injected scriptblock.

Consumers:

- Each gate leg file dot-sources it, guarded.
- `ReviewVerdictEligibility.psm1` dot-sources it at module scope from `(Join-Path $PSScriptRoot '../../hooks/hook-records-only-context.ps1')`. A failure there must stop the module, following the module's fail-fast convention.
- `Test-ReviewVerdictRecordsPrPath` and the path part of `Get-ReviewVerdictPromotionPrDecision` then delegate to the shared predicates. That removes the second definition and fixes the folder-form defect.

Mirrors and manifests a new file needs:

- Claude `core.json`, which also names the bundle copy.
- Codex `core.json`, which is generated, so it must be regenerated rather than hand-edited. **ORCHESTRATOR-CONFIRM:** whether the generator adds hook files automatically.
- `test_push_down_claude_resource_contracts.py` and `test_push_down_codex_and_agents_resource_contracts.py` (bundle equality).
- The two `*_pack_manifest_completeness.py` tests.
- `test_push_down_pack_manifest_dependency_closure.py`. The `$PSScriptRoot` dependency from `ReviewVerdictEligibility.psm1` to the hook file must be in core.
- `legacy-codex-hook-contracts.Tests.ps1` `$script:SharedModuleNames`: parse check, 500-line cap, and root and bundle identity.
- A new `hook-records-only-context.Parity.Tests.ps1` (four-copy byte identity, line bound, `core.json` listing).

The function prefix is `RecordsOnly`. The file uses only `Get-DevelopmentDocsKnownRootPrefix`, `Get-DevelopmentDocsKnownRoot`, and `ConvertFrom-FeatureFolderName` from `DevelopmentDocsRoot.psm1`, which every consumer already loads.

## Question 3: Records-only Path Set

A path is records-only when it is plain and falls in one of the admitted classes.

**Plain form.** The path is relative, uses forward slashes, and has no backslash, glob character, `.` or `..` segment, or leading `/`. This is the same lexical rule as `Test-EpicMergedFeaturePath`. Comparison is ordinal and case-sensitive. Each class applies to both roots (`.dev/` and `docs/features/`) through `Get-DevelopmentDocsKnownRootPrefix`, following the issue #1035 dual-form rule.

| Class | Predicate | Status allowed |
|---|---|---|
| R1 intake | under `<root>/potential/`, including `promoted/`; not `<root>/potential/template.md`; extension `.md` | any (add, modify, delete; promotion moves a file) |
| R2 new promoted folder | `<root>/active/<F>/<file>` where `<F>` parses with `ConvertFrom-FeatureFolderName` and has a non-null `IssueNumber`, `<file>` is directly in the folder, the extension is `.md`, and `<F>` is absent from `refs/remotes/origin/main` | add only |
| R3 finished-folder follow-up | `<root>/active/<F>/...` or `<root>/completed/<F>/...` where `<F>` exists on `refs/remotes/origin/main` (or lies under `completed/`) and no live checkpoint holds it open (Question 4); extension `.md`, `.txt`, `.log`, `.json`, or `.xml`; not `spec.md`, `plan.<stamp>.md`, or `remediation-plan.<stamp>.md` | add or modify, and add only under `<F>/evidence/` |
| R4 agent memory | strictly below `.claude/agent-memory/` | any |
| R5 one-off research | under `.dev/research/` or `docs/research/`, extension `.md` | add or modify |

Excluded:

- `<root>/templates/**`
- `<root>/potential/template.md`
- `<root>/epics/**` and `<root>/parallel/**`, which are run records owned by coordinators that have their own legs (#1136, #1141, and #1182)
- `<root>/archive/**`
- `.dev/backlog.md`
- `.dev/engineering/**`
- `.dev/discovery/**`
- every path outside these roots, including code, tests, configuration, hooks, workflows, and `.github/**`

Rationale:

- The R3 extension list equals the extension list of `config/ci-docs-only-paths.json` (see `## CI Shape and Required Checks` of the brief). A records change in R1, R2, R3, or R5 is therefore also a docs-only CI change.
- The append-only rule under `evidence/` follows the owner rule that evidence is never altered or deleted.
- `spec.md` and plan files are excluded from R3 because a change to an acceptance contract or execution contract after the fact belongs to an orchestrated run.
- R2 admits the `issue.md`, `spec.md`, and `plan.<stamp>.md` that promotion writes. The current folder shows that promotion creates all three.
- `.claude/agent-memory/` belongs in the set, for parity with RecordsPr and the #1273 memory rule, so that a memory note committed with records does not split the commit.

## Question 4: Finished-or-merged Proof Without a Checkpoint

| Option | Network | Failure modes |
|---|---|---|
| (i) `git ls-tree -d --name-only refs/remotes/origin/main -- <folders...>` lists the folder, and no live worktree checkpoint holds it open | none (local ref) | A stale `origin/main` denies a just-merged folder (fail closed; the remedy is `git fetch origin main`). A live run on another host is invisible (accepted; policy-level). A merged epic child whose folder is only on the integration branch is denied (its route is #1141). A folder promoted to `main` but never orchestrated counts as finished, which is harmless for records. |
| (ii) The issue is closed (`gh issue view`) | yes | Needs a bounded network call. Closing does not mean the orchestration finished. Hooks would add a 7-second gh wait per call. |
| (iii) The folder is under `<root>/completed/` | none | Folders are rarely moved there (merged folders stay under `.dev/active/`), so this option alone is insufficient. |

**Recommendation: (i), with (iii) accepted additionally.**

"Open" is defined for each live registered worktree as follows:

- Enumerate the worktrees with one `git worktree list --porcelain`. Remove `prunable` registrations (`ConvertTo-AgentTargetLiveWorktreeListText` in `AgentTargetWorktree.psm1`; Codex `agent-target-worktree.ps1`) or keep only roots that pass `Test-WorktreeResolutionRootMarker`, as `Get-WorktreeItemLiveRoot` does.
- Read each worktree's checkpoints:
  - Item checkpoint: open when `feature-folder` equals the folder (both forms normalized), `next_step` is not `complete`, `completed_steps` lacks `S12_complete` (the same terminal test as `enforce-batch-budget-route.ps1`), and `pr_merge.merge_commit_sha` is not a 40- or 64-character lowercase hex value.
  - Epic checkpoint: open when a `features[]` entry has a `feature_folder` basename equal to `<F>` and a `merge_status` other than `merged` or `worktree_removed`.
  - Parallel checkpoint: open when an `items[]` entry names the folder with a non-terminal `merge_status`.
- An unparseable checkpoint counts as open (fail closed).

Bounding:

- Use one `ls-tree` for all folders and one worktree listing, both through `Invoke-DocsOnlyGitExe` (3000 ms each).
- Read checkpoint files through a seam.
- Cap the distinct folders per call, for example 16. Above the cap, deny with a code.

Existing enumeration:

- `Resolve-HookTargetWorktree` (`HookTargetWorktree.psm1`; Codex `hook-target-worktree.ps1`)
- `Get-WorktreeItemLiveRoot` and `Get-WorktreeItemCheckpointText` (`WorktreeItemResolution.psm1`)
- `Resolve-AgentTargetWorktree` (prunable filter, #1163)

The shared file receives the listing and the checkpoint text through scriptblocks, so the byte-identical predicates do not bind to either runtime's enumeration.

## Question 5: The Traced-later `git add` Denial

A `git -C <abs> add -- <paths>` is not classified as implementation only when `Test-ExemptOrchestrationStagingCommand` returns true. When it is classified, the checkpoint-free single-feature path denies unless the bookkeeping anchor holds, which needs a `.claude/agent-memory/` path. The exemption returns false, and the add is denied, in each of these cases:

1. **The text is unresolvable** (`Test-OrchestrationCommandTextUnresolvable`):
   - a backslash anywhere, including a Windows `-C C:\...` value or a backslash operand;
   - `$` or a backtick outside single quotes (for example `-C "$W"`);
   - `< > # { } , ( ) @` outside quotes;
   - a typographic quote.
2. **The selector is rejected** (`Test-ExemptOrchestrationSelector`):
   - `-C` is not the token directly after `git`;
   - `-C` appears more than once;
   - a relative, UNC, `~`, or dot-segment value;
   - a value with a wildcard or a stray colon;
   - a subcommand that does not directly follow the value.
3. **An operand fails `Test-ExemptOrchestrationOperand`:**
   - an absolute operand;
   - `.`;
   - `-A` or any option on `add`;
   - a glob;
   - a `..` segment;
   - a directory operand without a trailing slash (`.dev/potential` or `.dev/active/<F>`), because the tree test is `StartsWith('.dev/potential/')`;
   - a path in a non-exempt area (`.dev/completed/`, `.dev/research/`, `.dev/templates/`).
4. **Chaining:** a segment that is not an add or commit, such as `git status`, `git diff --cached`, or `git push`, on the same line. Every segment must be exempt.
5. **Epic scope.** The epic-scope decision runs only after classification. An exempt add never meets the `target-mixed` verdict or a session-root epic or parallel checkpoint. A classified add does meet them, and in that case the epic deny text replaces the single-feature text.
6. **Session-root fallback.** A relative operand with no `-C` keeps the session root as the target. This matters only after classification.

**Most likely explanation:** the issue's own Environment line shows `git -C <worktree> add -- .dev/potential`, a directory operand without a trailing slash, which case 3 denies. The earlier admitted add most likely named file paths or `.dev/potential/` with the slash.

Conditions to test:

- `.dev/potential` versus `.dev/potential/`
- a backslash `-C` value
- a chained `&& git status`
- an absolute operand

**ORCHESTRATOR-CONFIRM:** the exact denied command text and its deny reason, from the session transcript or `artifacts/orchestration/` gate-denial records (`## Gate Denial Recording (issue #1274)` of the orchestrate skill). The deny text tells the cases apart: a single-feature text without a suffix points to cases 1 to 4, and a `TARGET_WORKTREE_*` text points to operand resolution.

## Question 6: Skill and Brief Text That Must Change

- **`.claude/skills/orchestrate/SKILL.md`** is native and hand-maintained (`config/harness-parity-matrix.json` id `claude:skill:orchestrate`, disposition `native`). Its `.agents` twin and both bundle copies must be edited in step. Sections to change:
  - The sentence under `## Epic Mode Bounded Return` ("A standalone merged feature uses `git commit -m <msg> -- <paths>` ..."): replace it with the records-only route and its accepted commit forms.
  - `### Adding One Non-Code Root File`: unchanged, because a root file is not a record. Add a sentence that points records-only changes to the new route.
  - `## Review Verdict Status (review/verdict)` item 5: update the PromotionPr wording to the issue-first folder form and to multiple folders.
  - Contract tests: `review-verdict-skill-contract.Tests.ps1`, which must be read for its pinned strings before editing, and `agent-memory-skill-contract.Tests.ps1`, which pins the `## Agent Memory Commit Points` text.
- **`.claude/skills/feature-promotion-lifecycle/SKILL.md`** is generated from `.agents/skills/feature-promotion-lifecycle/SKILL.md` (id `claude:skill:feature-promotion-lifecycle`, `generated_from`). Edit the `.agents` source, run `Invoke-HarnessGeneration.ps1`, and update both bundle copies. The skill has no commit or pull-request section today; add one, for example `## Committing Promotion Records`.
- **`.claude/skills/pr-author/SKILL.md`** is generated from `.agents/skills/pr-author/SKILL.md` (id `claude:skill:pr-author`). Add `## Checkpoint-Free Records Delegation (issue #1296)` beside `## Checkpoint-Free Docs-Estate Delegation (issue #1169)` and `## Checkpoint-Free Release Delegation (issue #1231)`. `release-pull-request.Parity.Tests.ps1` and `pr-author-docs-estate-delegation-contract.Tests.ps1` pin neighboring text in the four copies.
- **Execution-environment brief** (`## Hook Execution Context`, a new records-only legs bullet): byte-identical in four copies, generated from `.agents/skills/execution-environment/SKILL.md`. Section-scoped wording tests read this section, among them the `-operands` and `-classify` parity suites, `release-pull-request.Parity`, and `release-merge.Parity`. Adding a bullet keeps their required strings.
- **`.claude/rules/orchestrator-state.md`**: generated from `scripts/harness-generation/sources/rules/orchestrator-state.json` (id `claude:path-scoped-rule:orchestrator-state`), with a Copilot instruction twin. It states the gate legs that `release-pull-request.Parity` and `hook-release-allowance-context.Parity` pin.
- **Stale headers to correct in the same change:** the E7 description in `enforce-pr-author-skill.docs-only.ps1` and `enforce-pr-author-skill.ps1` (it says `docs/` only).

## Question 7: Concurrency With Issue #1286

Issue #1286 moves the MCP package scope. Its likely file set is the package manifests and locks, release scripts, workflows, `scripts/product-rename/**`, `legacy-name-mapping.ts`, and the MCP configuration files. These files may overlap with this change:

- The four copies of the execution-environment brief, if #1286 restates the MCP package name there.
- The Claude and Codex `core.json` pack manifests, if #1286 adds or renames bundled files.
- `.agents/skills/pr-author/SKILL.md`, only if #1286 edits release text. Low likelihood.

**ORCHESTRATOR-CONFIRM:** the #1286 branch diff (`git diff --name-only origin/main...<1286 branch>`) before planning. Treat a brief overlap as an additive-section merge, not a hard conflict.

## Question 8: Risks

- **File size.**
  - The Claude gate has 501 lines. Two added lines are acceptable (below 700, no pin).
  - The Codex gate has about 497 lines and is pinned at 500 or fewer by `legacy-codex-hook-contracts.Tests.ps1`. Add one dot-source line and one leg line, or move an existing line into a sibling.
  - `enforce-model-routing-receipt.ps1` has 441 lines, `enforce-epic-merge-gate.ps1` has 500, `hook-epic-fan-in.ps1` has 500, and `hook-docs-only-diff.ps1` has 515. Put new logic in new files.
- **Dispatcher.** No new PreToolUse hook is needed. The legs are siblings that existing registered hooks dot-source, so `pretooluse-dispatch.json` and its Codex twin stay unchanged. With `isolation: in-process`, a dot-sourced file shares the dispatcher process. Function names must be unique and must carry the `RecordsOnly` prefix.
- **Linux hook-suite CI** (`poshqc / PowerShell hook suites (Linux)`): use `Join-Path`, forward-slash fixtures, no drive-letter fixtures, and exact file-name case.
- **Test isolation.** No temporary files. `Invoke-DocsOnlyGitExe -GitInvoker`, `Invoke-DocsOnlyGhExe -GhInvoker`, the listing and checkpoint-text scriptblocks, and `Mock` on wrapper functions provide every git, gh, and filesystem fact. Pair each restore with its setup to satisfy `Invoke-PoshQCLeakScan`.
- **Codex runtime gaps.** Codex has no pr-author gate, no Claude-style model-routing gate, and no receipt-Write legs. Only the preimplementation leg and the merge behavior apply on Codex.
- **Isolated subagents.** They run `main`'s hooks, so the new legs are proven by Pester suites until merge.

## Automation Feasibility

The goal is that an agent completes every step with no owner command.

| Step | Achievable after the fix | How |
|---|---|---|
| 1. File the intake (`new_potential_entry` or `new_potential_bug_entry`) | yes, today | MCP tool; no gate |
| 2. Promote (`potential_to_issue`, `new_active_feature_folder`) | yes, today | MCP tool; creates the issue and writes R1 and R2 files; runs no git (D-1296-1) |
| 3. Create a branch and worktree | yes, today | `git worktree add -b <branch> <abs> origin/main` is not classified (no add or commit pattern). **ORCHESTRATOR-CONFIRM** that the worktree-removal gates gate only removal. |
| 4. `git -C <abs> add -- <file paths>` | yes, today for file paths under `active/` or `potential/`; after the fix for directory operands without a slash, `completed/`, and `research/` | #539 exemption, then the new records leg |
| 5. `git -C <abs> commit -F <file>` (pathless) | after the fix | new records leg: staged index read through `Get-OrchestrationGateStagedIndex` beneath the root derived from the checkpoint path |
| 6. `git -C <abs> push -u origin <branch>` | yes, today | not gated |
| 7. `collect_pr_context` | yes, today | MCP tool |
| 8. `Agent(pr-author)` with `branch:` and `base: main` | after the fix | new model-routing records leg (Claude) |
| 9. pr-author Write of the body `.md` | yes, today | not an implementation path |
| 10. pr-author Write of the receipt `.json` | after the fix | new preimplementation records-receipt leg (Claude) |
| 11. `gh pr create --head <b> --base main --body-file <abs body>` | yes once steps 8 to 10 pass | E1 to E7 already admit `.dev/` and memory paths, and the receipt checks pass |
| 12. Wait for CI | yes | the agent polls `gh pr checks` or `gh run list` |
| 13. `gh pr merge <N> --merge --match-head-commit <sha>` | yes, today | docs-only merge branch M1 to M9; GitHub enforces `CI Required Gate` on `main`. **ORCHESTRATOR-CONFIRM** the ruleset bypass actors. |
| Follow-up in a finished folder (R3) | after the fix | same route; the finished proof is Question 4 (i) |

## Rejected Alternatives

- **The MCP promotion tool commits and pushes.** Rejected by decision D-1296-1, and it would put git writes in the installed extension, outside hook control.
- **Extend `bookkeeping_roots` with `.dev/potential/` and `.dev/active/` in `config/preimplementation-gate.json`.** Rejected: configuration cannot express "new folder" or "finished folder", it would admit any change in a live feature folder, and it would make the classifier configuration-dependent.
- **Narrow `Get-DocsOnlyPathViolation` to the records classifier.** Rejected for this item: it changes the docs-only behavior of `docs/` and `.dev/` pull requests outside the scope of "everything else stays unchanged".
- **A separate records-only merge leg.** Rejected: the docs-only branch already admits every records-only set and runs first, so a later leg would never decide. The CI requirement is enforced by the ruleset. The related hardening (reject `--admin` in M1) is listed under Open Questions.

## Requirements Mapping (proposed design)

- **New shared file `hook-records-only-context.ps1`** (four copies). Pure functions:
  - `Test-RecordsOnlyPlainPath`
  - `Get-RecordsOnlyPathClass -Path` (returns `Intake`, `NewFolderCandidate`, `FolderFollowUpCandidate`, `Memory`, `Research`, or `$null`; candidates need git facts)
  - `Get-RecordsOnlyFeatureFolder -Path`
  - `Test-RecordsOnlyFolderOpen -CheckpointText -FeatureFolder` (item, epic, and parallel shapes)
  - `Get-RecordsOnlyChangeDecision -Entry <status,path pairs> -MainFolderSet <string[]> -OpenFolderSet <string[]>`, which returns `Allowed`, `Code`, and `Detail`
- **New Claude and Codex sibling `enforce-orchestration-preimplementation-gate-records.ps1`** (four copies). It defines `Get-OrchestrationRecordsOnlyResult -ToolInput -FilePath -Command -CheckpointPath -StagedIndexReader -GitInvoker -WorktreeListReader -CheckpointTextReader`.
  - It applies only when no checkpoint file exists at the resolved root.
  - Bash command shapes come from `Get-EpicFanInAllowance` with the records path predicate. Every observed path and every staged entry (`git diff --cached --name-status -z --no-renames`) must pass `Get-RecordsOnlyChangeDecision`.
  - The Write shape is `artifacts/pr_body_<N>.receipt.json` beneath a checkpoint-free root whose `refs/remotes/origin/main...HEAD` diff (`--name-status`) is records-only. This sub-leg is Claude only by placement, because Codex has no receipt flow.
  - Placement: in both gates, directly after the bookkeeping leg, so the release-receipt suffix stays immediately before the #1201 suffix as pinned.
  - Deny suffix: ` Records-only leg not applied: RECORDS_ONLY_<CODE>: <detail>`. It is emitted only after a prefilter: a git add or commit segment, or a receipt path, whose named paths all lie under the record roots.
- **New `enforce-model-routing-receipt-records.ps1`** (Claude and its bundle). It defines `Get-ModelRoutingRecordsOnlyDecision -PromptText -WorktreeRoot`.
  - It is placed after the docs-estate leg and before the release leg.
  - It requires `Get-DocsEstateDelegationLabel` to return a branch and a base equal to `main`, the HEAD of the resolved worktree to equal the label, a non-empty `origin/main...HEAD` `--name-status` diff, and `Get-RecordsOnlyChangeDecision` to allow.
  - Suffix: ` Records-only delegation leg not applied: RECORDS_ONLY_DELEGATION_<CODE>: <detail>`.
- **`ReviewVerdictEligibility.psm1`:** `Test-ReviewVerdictRecordsPrPath` and the PromotionPr path rule delegate to the shared file. PromotionPr accepts issue-first folder names through `ConvertFrom-FeatureFolderName`.
- **Code families:**
  - `RECORDS_ONLY_COMMAND_NOT_MODELLED`
  - `RECORDS_ONLY_PATH_NOT_RECORD`
  - `RECORDS_ONLY_FOLDER_OPEN`
  - `RECORDS_ONLY_FOLDER_UNRESOLVED` (`ls-tree` or listing failed)
  - `RECORDS_ONLY_EVIDENCE_NOT_APPEND`
  - `RECORDS_ONLY_STAGED_INDEX_EMPTY`
  - `RECORDS_ONLY_STAGED_INDEX_UNREADABLE`
  - `RECORDS_ONLY_CHECKPOINT_PRESENT`
  - `RECORDS_ONLY_FOLDER_LIMIT`
  - The delegation leg uses the same codes with the `RECORDS_ONLY_DELEGATION_` prefix and adds `RECORDS_ONLY_DELEGATION_LABEL_INVALID`.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for an approved `spec.md` acceptance criterion. The line counts above are descriptive and come from Grep line counts of the named files. They are not acceptance-criterion assertions. A planner that turns any count into an acceptance criterion must derive it under this section's rules.

## Testing Implications

Pester only, under `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/`, with every git and filesystem fact supplied through the seams named above:

- **Shared predicates:** one row per class R1 to R5 admitted; templates, `epics/`, `parallel/`, code, tests, configuration, hooks, workflows, and `.github/` denied; a mixed set denied; an evidence modify or delete denied; an issue-first and a date-first folder parsed; a live open item, epic, or parallel checkpoint denied; an unparseable checkpoint treated as open.
- **Preimplementation leg (both gates):** directory operand without a slash; pathless `-m` and `-F` commits over a seamed staged index; an empty or unreadable index; a checkpoint present, which leaves the leg inapplicable; an unchanged deny text for non-record commands; the receipt Write admitted and denied; the suffix order pinned.
- **Model-routing leg:** label shapes, a base other than `main`, a mixed diff, and an open folder.
- **Review-verdict:** the PromotionPr issue-first folder form and multi-folder batches.
- **Parity suite:** four-copy byte identity, the line bound, and the `core.json` listing for the new files.
- **Contract tests** for the new brief, rule, and skill text.

The test cadence follows `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill. Runs are parallel only, through the test-execution launcher.

## Pre-Mortem

- **Review checklists:** Risk: a reviewer flags a second records definition left in `ReviewVerdictEligibility.psm1`, the stale E7 header text, or a new leg that changes an existing deny text. Mitigation: delegate both review-verdict predicates to the shared file, correct the stale headers in the same change, and pin every existing deny text with an unchanged-row test.
- **Coverage:** Risk: the new PowerShell files fall below 85% line coverage when the gate tests reach them only through the end-to-end decision. Mitigation: add direct unit suites for each new function with seamed git, listing, and checkpoint readers, and confirm that the files are inside the `config/poshqc-coverage.json` population.
- **Mirror parity:** Risk: four-copy byte identity breaks for the new files, the generated Codex `core.json` is not regenerated, or the brief, rule, and skill copies diverge. Mitigation: plan one mirror task that copies all bundles, regenerates Codex `core.json` and the harness-generated skills and rule, adds the parity suite, and updates the four brief copies in the same change.
- **File size:** Risk: the Codex preimplementation gate exceeds its 500-physical-line pin in `legacy-codex-hook-contracts.Tests.ps1`, and the Claude gate drifts toward 700 lines. Mitigation: add exactly one guarded dot-source line and one single-line leg call to each gate, put all logic in the new siblings, and add the new Codex sibling to `$script:SharedModuleNames`.
- **Test isolation:** Risk: a test reads the live worktree list, `origin/main`, or a real checkpoint, or leaves a mock or script-scope variable behind. Mitigation: inject every fact through `-GitInvoker` and the reader scriptblocks, create no temporary files, and pair each setup with its restore so that `Invoke-PoshQCLeakScan` stays clean.
- **CI-only behavior:** Risk: Linux case sensitivity, drive-letter fixtures, or a test that diffs against `origin/main` fails only in `poshqc / PowerShell hook suites (Linux)` or the shell-coverage job. Mitigation: use `Join-Path`, forward-slash relative fixtures, exact case, and seamed refs only.
- **Evidence:** Risk: the fail-before proof for the traced-later deny is missing, or evidence files are back-dated or edited. Mitigation: record fail-before runs of the directory-operand, pathless `-F`, model-routing, and receipt-Write cases under `evidence/regression-testing/` with clock-read stamps before the fix, and keep evidence append-only.

## Recommendations

One recommended design:

1. **Shared module:** `hook-records-only-context.ps1` holds the pure predicates of classes R1 to R5. It is byte-identical in `.claude/hooks`, `.codex/hooks`, and both bundles, and `ReviewVerdictEligibility.psm1` dot-sources it.
2. **Preimplementation leg:** `Get-OrchestrationRecordsOnlyResult` in `enforce-orchestration-preimplementation-gate-records.ps1`, placed in both gates directly after the bookkeeping leg. It covers `git add`, `git commit` with `-m`, `--message`, `-F`, `--file`, or `--trailer`, path-limited or pathless over the staged name-status index, and, on Claude only, the receipt Write. It applies only when no checkpoint exists at the resolved root.
3. **Model-routing leg:** `Get-ModelRoutingRecordsOnlyDecision` in `enforce-model-routing-receipt-records.ps1`, placed after docs-estate and before release, for one `branch:` line and `base: main`.
4. **PR creation:** no new exemption. E7 already admits records. Correct the stale headers.
5. **Merge:** no new leg. The docs-only branch admits records-only pull requests, and the ruleset enforces `CI Required Gate`.
6. **Deny-suffix codes:** `RECORDS_ONLY_*` and `RECORDS_ONLY_DELEGATION_*`.
7. **Finished-folder proof:** the folder is present on `refs/remotes/origin/main` (one bounded `git ls-tree`) or lies under `completed/`, and no live, non-prunable worktree holds an open item, epic, or parallel checkpoint for it.

Open questions, with the recommended answer (autonomous mode):

1. **Reject `--admin` in docs-only M1 (`hook-docs-only-diff.ps1`, shared by both merge gates)?** Recommended: yes, as related hardening in this item, applied after the orchestrator confirms the ruleset bypass actors.
2. **Require `--match-head-commit` for a records merge?** Recommended: document it as required in the skills, and leave M3 optional to avoid changing docs-only behavior.
3. **Branch name for records pull requests?** Recommended: `records/<yyyy-MM-dd>-<slug>`, with no issue number, so that `collect_pr_context` (`extensions/drm-harness/src/lib/pr-context/autoclose.ts`, `classifyReferences` over branch and path references) does not propose closing a newly promoted issue. pr-author emits `- None`. **ORCHESTRATOR-CONFIRM** whether path references such as `.dev/active/1296-...` produce autoclose candidates.
4. **Allow several new promoted folders in one change?** Recommended: yes. An intake batch such as #1287 to #1294 is the observed case. Update PromotionPr in the same change.
5. **Should R3 admit `spec.md` or plan edits in finished folders?** Recommended: no. They go through an orchestrated run.
6. **Should Codex get the receipt and delegation legs?** Recommended: no. Codex has no pr-author or model-routing gate in this flow, and its parity entry records the gap.
7. **Treat an unparseable live checkpoint as open?** Recommended: yes (fail closed), with the code `RECORDS_ONLY_FOLDER_OPEN` and a detail that names the worktree branch.
