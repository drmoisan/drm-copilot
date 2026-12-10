# Code Review: records-only changes blocked by gates (#1296), remediation cycle 1 reaudit

- Base: `origin/main` at merge base `4e7371dab7f2d80679d39648acda0c3d49e981bf`
- Head: `9561e6358cd0ab1491da00488a012a509807951d` (PR #1300)
- Reviewer: feature-review agent, 2026-12-10 (UTC)
- Sources: the full branch diff, the remediation commit diff against `c62240426`, the PR context artifacts at the head, spec.md, remediation-plan.2026-12-10T20-02.md, the feature evidence, CI run 48651095841, and real-process probes of the shipped hooks

## Executive Summary

C1 to C4 are resolved in the code, and no guard was weakened, exempted, or evaded. The preimplementation legs deny in every checkpoint state the reviewer probed, and for every other call probed the outcome and text equal those of the base gate, apart from the records suffix the spec defines.

The model-routing leg has one defect. Its checkpoint reader returns `$null` for a zero-byte file, so the leg treats an existing checkpoint as absent and allows the delegation. The defect is in the branch since the first review and was not found then, because the tests mock the reader. It needs a one-function correction, the bundle copy, and test rows.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/enforce-model-routing-receipt-records.ps1` and its bundle copy | `Get-ModelRoutingRecordsOnlyFileText`, line 49 | D1: `return [string](Get-Content -LiteralPath $Path -Raw -ErrorAction Stop)` returns `$null` for a zero-byte file, which the callers read as "no checkpoint". A zero-byte root checkpoint lets the leg allow `Agent(pr-author)`; a zero-byte checkpoint in another live worktree does not hold a touched folder open. | Return an empty string for an existing empty file, as the preimplementation adapter does, and add rows for the empty file at the reader and in both decision paths. | AC-10: the legs do not decide when a checkpoint file exists at the root. AC-7: an unparseable live checkpoint gives FOLDER_OPEN. The base gate denies the call. | Research Log, probes 2 and 3 |
| Minor | `scripts/harness-generation/sources/rules/orchestrator-state.md`, `.agents/skills/execution-environment/SKILL.md`, `.agents/skills/pr-author/SKILL.md`, and their copies | `## Records-Only Legs (issue #1296)`; the "Records-only legs (#1296)" bullet; precondition 2 of the delegation section | CR-5: each lists the admitted records without the R5 research notes. CR-1 was corrected only in the feature-promotion-lifecycle skill. | Optional: add R5 to the three lists in the D1 cycle, outside the ledger-recorded regions. | The lists are narrower than the classifier; behavior is unaffected. | Reviewer search of the three files for `research` |
| Info | `.claude/hooks/enforce-orchestration-preimplementation-gate-records.ps1` | order of the empty-index check and the command-shape check in `Get-OrchestrationRecordsOnlyResult` | CR-6: `git commit -am x` over an empty staged index is denied with STAGED_INDEX_EMPTY, not COMMAND_NOT_MODELLED. With a non-empty index the code is COMMAND_NOT_MODELLED. | None required. | The call is denied either way; only the diagnostic differs from the spec sentence on `-a`. | Probe 1 |
| Info | `.claude/hooks/enforce-model-routing-receipt-records.ps1` | `Get-ModelRoutingRecordsOnlyFileText` | CR-7: the isolation census does not list this reader, because its name does not contain `Checkpoint` and its file holds no `artifacts/` literal. Every affected suite mocks it. | Keep the existing mocks when fixing D1. | The census rule is unchanged by this branch; this records why the guard is silent here. | EpicStateIsolation.Discovery.Helpers.ps1, `Get-EpicStateFileSeamCensus` |

## Implementation Audit

### Python implementation audit (if applicable)

#### What changed well

No Python file changed.

#### Typing and API notes

Not applicable.

#### Error handling and logging

Not applicable.

### TypeScript implementation audit (if applicable)

#### What changed well

No TypeScript file changed.

#### Type safety and maintainability

Not applicable.

#### Error handling and logging

Not applicable.

### PowerShell implementation audit (if applicable)

#### What changed well

- C1. `Get-OrchestrationRecordsOnlyCheckpointText` calls `Get-CheckpointContent`, which the census already lists and the suites already mock. The only file read is in that seam. The adapter holds no read primitive; its one direct file-system call is `Test-Path`, which separates an absent file from an empty one. The guard, its helpers, and its named-seam list are not in the diff. This is reuse of an isolated seam, not a disguised read.
- C1, read order. The checkpoint is now read after the receipt-path match or after the command shape and named-path checks. Every decline before that point returns the same result object as a checkpoint decline (not allowed, empty suffix), and no check before it can allow. The reorder therefore changes no outcome and no text. No git process starts before the checkpoint read.
- C2. Neither `.codex` file imports the development-docs module, and the gates that dot-source them do. Only the help text changed.
- C4. Titles gained a label; the nine paths and their assertions are unchanged.

#### API and safety notes

- `Test-OrchestrationRecordsOnlyCheckpointPresent` returns true on a throw, so an unreadable checkpoint declines. This was confirmed with a file held under an exclusive lock and with a directory at the checkpoint path.
- `Get-CheckpointContent` is defined once per hook tree, so the call-time binding is not ambiguous. The Claude and Codex definitions behave the same.

#### Error handling and logging

Read errors propagate from the adapter and become a decline at the root and FOLDER_UNRESOLVED for another live worktree. The delegation leg gives FOLDER_UNRESOLVED for a locked root checkpoint. Only the zero-byte case (D1) does not fail closed.

### C# implementation audit (if applicable)

#### What changed well

No C# file changed.

#### Type safety and API notes

Not applicable.

#### Error handling and logging

Not applicable.

## Test Quality Audit

### Reviewed test and QA artifacts

- The diffs of the two preimplementation RecordsLeg suites, hook-records-only-context.Tests.ps1, and records-only-route-skill-contract.Tests.ps1
- enforce-model-routing-receipt.RecordsLeg.Tests.ps1
- remediation-gate.2026-12-10T21-19.md, its correction, self-review.2026-12-10T21-20.md, and the five task checks of this cycle
- The JUnit and coverage artifacts of CI run 48651095841

### Quality assessment prompts

- The adapter rows cover a missing file, existing text, a null seam result, an empty existing file, a throwing seam, and a path that is not absolute, in both trees.
- The delegation suite mocks `Get-ModelRoutingRecordsOnlyFileText` in every decision row. Its one direct row uses a non-empty file and an absent file. The 100% line coverage of the file therefore does not show the D1 behavior.
- The self-review marks AC-10 as PASS on the adapter rows, which cover the preimplementation leg only.

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No non-record path newly admitted | PASS | Probe 1: config, code, template, and mixed operands denied with the base text |
| Preimplementation legs decline for every existing or unreadable checkpoint | PASS | Probe 2: not ready, garbage, blank, zero-byte, locked, and directory states denied on Claude and Codex |
| Model-routing leg declines for every existing or unreadable checkpoint | FAIL | Probe 2: a zero-byte root checkpoint is allowed (D1); not ready, one-space, and locked files are denied |
| Open-folder proof fails closed | FAIL | Probe 3: a zero-byte checkpoint in another live worktree gives allow from the model-routing leg and FOLDER_OPEN from the preimplementation receipt leg |
| Other denials unchanged | PASS | Probe 1: 48 base-against-head comparisons; with a checkpoint present every output is identical |
| No `--admin` merge newly admitted | PASS | The change adds a refusal only |
| No Python invocation, no network call | PASS | Diff read; git calls only through `Invoke-DocsOnlyGitExe` |

## Documentation Move (C3)

- Completeness: the `## Records-Only Legs (issue #1296)` section and the brief bullet have the same text before and after the move, compared by hash against `c62240426`.
- Placement: the section follows `## Gate Denial Key (issue #1274)` and precedes `## Release-Commit Allowance Scope`, with one blank line on each side. The brief bullet stands between the #1274 and #1158 suite bullets.
- Mirrors: all four brief copies have one hash; every changed rule and skill bundle copy equals its root file; the generator reports no drift.
- Ledger: no file under `.dev/engineering/process-reductions/` is in the branch diff, and the ledger chain suite passes in CI shard 4.

## Research Log

All probes ran the shipped hook files as separate processes in a scratch clone at the reviewed head, with payloads on standard input.

1. Base against head: 12 calls, with and without a not-ready checkpoint, in both hook trees (48 comparisons). With a checkpoint, all outputs are equal. Without one, the differences are the admitted `git add -- .dev/potential` and the records suffix on the pathless commits and the receipt Write.
2. Checkpoint states at the root. Preimplementation `git add` on Claude and Codex and the receipt Write: allowed with no checkpoint over a records-only diff; denied for zero-byte, blank, not-ready, garbage, locked, and directory states. Model-routing delegation: allowed with no checkpoint; denied for not-ready, one-space, and locked files; allowed for a zero-byte file. The base hook denies that last call.
3. Checkpoint states in another live worktree, with a follow-up in a folder present on `origin/main`: an open checkpoint and garbage text give FOLDER_OPEN from both legs; a zero-byte file gives allow from the model-routing leg and FOLDER_OPEN from the preimplementation receipt leg.
4. Direct call of `Get-ModelRoutingRecordsOnlyFileText`: `$null` for a zero-byte file, non-null for a file that holds one space. `Get-Content -Raw` emits nothing for a zero-byte file, and the cast of an empty result to `[string]` is `$null`.

The same cast occurs in hooks that this branch does not change (the bookkeeping and release siblings and enforce-mermaid-validation.ps1). Those are outside this branch and were not assessed.

## Verdict

REMEDIATION_REQUIRED for D1. C1 to C4, CR-1, and CR-2 of the first cycle are closed. CR-5 to CR-7 are optional.
