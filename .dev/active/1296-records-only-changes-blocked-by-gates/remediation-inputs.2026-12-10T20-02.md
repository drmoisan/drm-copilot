# Remediation Inputs - Issue 1296 (CI failure, cycle 1)

Timestamp: 2026-12-10T20-02
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1296
Base: main
Merge-Base: 4e7371dab7f2d80679d39648acda0c3d49e981bf
Reviewed-Head: c622404267e2a65a3b315f648962cf474dfa3b02
Author: orchestrator (S9 CI-failure handling), converting finding F1 of remediation-inputs.2026-12-10T19-51.md
CI run: https://github.com/drmoisan/drm-copilot/actions/runs/48630795802

Local evidence of the failures: the failed-job logs of the run above. `main` is green at the merge base, so every failure comes from this branch. Shards 5 and 6, the static job, and the Python, TypeScript, shell, build, and audit jobs passed. `poshqc / PowerShell QC` and `CI Required Gate` fail only as aggregators of the jobs named below.

## Finding C1: closure seam without the isolation mock

Severity: Blocking
Remediability: autonomous
Finding-Scope: contained

- Check: `poshqc / PowerShell QC shard 1` (job 149454122811, 63 failures) and `poshqc / PowerShell hook suites (Linux)` (job 149454122411, the same 63).
- Test: `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`, `AC-4 <suite> complies with the baseline isolation form for every closure seam`.
- Message: `seam Get-OrchestrationRecordsOnlyFileText: Mock of Get-OrchestrationRecordsOnlyFileText missing from outermost BeforeAll`.
- Cause: `Get-OrchestrationRecordsOnlyFileText` in `enforce-orchestration-preimplementation-gate-records.ps1` reads a file, so the seam census of `EpicStateIsolation.Discovery.Helpers.ps1` requires a mock in every suite whose closure reaches it.
- Required: the smallest compliant fix. Prefer an existing read seam that the suites already isolate when its contract fits (candidates: `Get-CheckpointContent`, `Get-EpicCheckpointContent`, `Get-ParallelCheckpointContent`, `Read-OrchestrationGateCheckpoint` in `enforce-orchestration-preimplementation-gate-epic-scope.ps1`); otherwise add the mock to each suite. The guard, its census, and its named-seam list are not weakened, exempted, or evaded by disguising the read.

## Finding C2: Codex import-order guard

Severity: Blocking
Remediability: autonomous
Finding-Scope: contained

- Check: `poshqc / PowerShell QC shard 3` (job 149454123003, 3 failures) and the Linux hook suites (the same 3).
- Test: `tests/scripts/codex-hooks/development-docs-import-order.Tests.ps1` (IMPORT-ORDER for `enforce-orchestration-preimplementation-gate-records.ps1` and `hook-records-only-context.ps1`, and IMPORT-ORDER-DISCOVERY).
- Cause: discovery selects every `.codex/hooks` file whose text contains `DevelopmentDocsRoot.psm1`. Both files name the module file only in comment-based help and import nothing; the gate that dot-sources them imports the module in the required form. Confirm this before fixing.
- Required: both files pass without changing the guard, and the four copies of each stay byte-identical. If neither file needs the import, name the module without its file name in the help text; if either does need it, add the one compliant if statement.

## Finding C3: process-reduction ledger chain

Severity: Blocking
Remediability: autonomous
Finding-Scope: contained

- Check: `poshqc / PowerShell QC shard 4` (job 149454122870, 3 failures).
- Test: `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` (PRC-LEDGER-CHAIN-HOLDS, PRC-LEDGER-SUBCHAIN-HOLDS, PRC-LEDGER-NO-EXCEPTIONS).
- Message: the `Current` text of four revert blocks of `0017-epic-fast-mode.md` was not found: the orchestrator-state rule source `.md` and `.json`, `.claude/rules/orchestrator-state.md`, and `.claude/skills/execution-environment/SKILL.md`.
- Cause: this branch inserted its text inside regions that entry 0017 records.
- Required: move the added text outside every recorded region, so that no ledger entry changes; the ledger `README.md` states that an edit outside every region needs no record. Regenerate the outputs through the generator and keep the four brief copies byte-identical. No skip, allowed-error entry, or test edit.

## Finding C4: test-name uniqueness

Severity: Blocking
Remediability: autonomous
Finding-Scope: contained

- Check: `poshqc / PowerShell QC shard 2` (job 149454123887, 1 failure).
- Test: `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`, repository suite scan.
- Message: `hook-records-only-context.Tests.ps1: colliding folded discriminator 'REFUSES THE NON-PLAIN PATH .DEV/POTENTIAL/A.MD'`.
- Cause: the case-variant root row and another row fold to one ID.
- Required: distinct names; both cases and their assertions stay.

## Non-blocking items to fix in the same cycle

- CR-1 of `code-review.2026-12-10T19-51.md`: add the R5 research class to the admitted set in `## Committing Promotion Records`.
- CR-2: describe RecordsPr in `## Review Verdict Status (review/verdict)` as the R1 to R5 lexical classes.
- CR-3 needs no change: the spec keeps the branch and base rules of PromotionPr, and `review/verdict` is not a required check.

## Required verification before the push

The four guard suites above, the suites of every file the cycle touches, and the other repository-wide guard suites that scan hook files, test files, rules, skills, manifests, or the ledger. The plan derives that list from the tree by a stated rule. Runs are targeted and parallel through the launcher; the full local suite stays waived by OD-4 (OD-1296-3), and CI runs it.
