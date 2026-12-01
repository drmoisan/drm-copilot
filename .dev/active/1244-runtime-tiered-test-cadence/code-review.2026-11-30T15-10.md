# Code Review: Runtime-tiered test cadence, epic fast mode, and derived CI bundle workflows (#1244)

---

**Review Date:** 2026-11-30
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1244-runtime-tiered-test-cadence`
**Feature Folder Selection Rule:** canonical issue #1244 of the combined item (#1244, #1095, #1246, #1247; parallel item of #1013); member folders `.dev/active/1246-epic-fast-mode-direct-child-merge` and `.dev/active/1247-bundled-ci-workflows-generated-and-exercised` are read as cross-references.
**Base Branch:** `main` (merge base `787593cf3b2d108d1781645ee1ee6dd35c748bd1`)
**Head Branch:** `feature/runtime-tiered-test-cadence-1244` (head `e93a31c643af5991412786d4d23bc42dcb06cec1`)
**Review Type:** Re-audit (R4) after light remediation cycle 1; prior review `code-review.2026-11-30T14-47.md` at head `4ee7a17ac`

---

## Executive Summary

Re-audit result: finding F-1 (remediation input R1) is resolved. Commit `e93a31c64` changes only line 1 of the four test-cadence files in each of their four copies, from `#Requires -Version 5.1` to `#Requires -Version 7.0` (16 one-line changes, verified with `git show e93a31c64`), and adds the prior review artifacts and the cycle-1 evidence. The four copies of each file are byte-identical (`cmp`), line counts are unchanged (408, 496, 214, 260), every `#Requires` line in an added or modified PowerShell file on the branch reads `-Version 7.0`, and no branch file invokes the scripts through Windows PowerShell. The cycle-1 evidence records a clean format, analyze, leak-scan, and generator `-Check` pass and a parallel Pester selection of 917 tests with 0 failures. The fix introduced no new finding. The rest of this review is carried from the initial review, re-checked against the new head.

The branch changes 412 paths (252 outside the three feature folders). It adds four PowerShell files for the runtime-tiered test cadence (resolver, diagnostic, coverage comparison, entry script) with Pester suites driven by normative data tables; a direct-merge leg for the epic merge gate shared byte-identically by the Claude and Codex runtimes, with completion-validator support for fast-mode children in Python, TypeScript, and PowerShell; and a TypeScript build step plus `prepack.cjs` derivation that replaces the committed harness-workflow bundle copies, with a CI self-test workflow over C#, Python, TypeScript, and PowerShell fixtures. Skills, the orchestrator-state rule source, the brief, plan templates, and ledger entries 0016 and 0017 carry the policy text.

Evidence reviewed: the PR context artifacts (refreshed at `e93a31c64`), the cycle-1 remediation evidence, the final-QC static, Pester, pytest, and Jest artifacts, the coverage comparison, the scope checks, both main-sync checks, the self-review, and direct inspection of the new production files. Mirror byte identity of every new and edited PowerShell production file was confirmed with `cmp`. Implementation quality is high: seams are narrow, deny paths fail closed, and the tests are data-driven with completeness checks.

**What changed:**
- `.agents/skills/test-execution-policy/scripts/` (source) and its generated `.claude` copy and bundle copies: `Invoke-TestCadence.ps1`, `TestCadenceTier.psm1`, `TestCadenceDiagnostic.psm1`, `TestCadenceCoverage.psm1`; `config/test-cadence.json`.
- `.claude/hooks/enforce-epic-merge-gate-direct.ps1` (and Codex and bundle copies), wiring in both `enforce-epic-merge-gate.ps1`, completion helpers and consistency hooks, fan-in helpers, `OrchestratorStateFastMode.psm1`, Python and TypeScript validator changes.
- `extensions/drm-copilot/src/lib/push-down/push-down-ci-bundle-sync.ts`, `src/tools/sync-ci-workflow-bundle.ts`, `packages/mcp-server/prepack.cjs`, `.github/workflows/_harness-self-test.yml`, `scripts/ci/HarnessSelfTest.psm1`, `scripts/ci/Invoke-HarnessSelfTest.ps1`, harness workflow inputs, and the removal of the four committed bundle copies.

**Top 3 risks:**
1. The CI-only paths (harness self-test jobs, the VSIX check step, the `python-coverage` upload) have not run yet; they are verified only on the PR-head CI run (S9).
2. `packages/mcp-server/prepack.cjs` gained 74 lines of logic outside any coverage population (pre-existing population gap, F-2, non-blocking).
3. Two user-story items are checked while the spec items they cite are pending CI; they need reconciliation at S9.

**PR readiness recommendation:** **Ready** — no blocking finding remains; proceed to PR authoring and the S9 CI verification.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`, `TestCadenceTier.psm1`, `TestCadenceCoverage.psm1`, `TestCadenceDiagnostic.psm1` (and their generated `.claude` copies and both bundle copies) | line 1 of each | F-1 (prior Major, remediation input R1): resolved. Each of the 16 files now declares `#Requires -Version 7.0`, which matches its `ConvertFrom-Json -AsHashtable` calls and the repository rule. The fix changes no other line; no new issue was introduced. | None. | The declared host now matches the code; a Windows PowerShell 5.1 host stops with a version error instead of a silent parse fallback. | `git show e93a31c64 -- '*.ps1' '*.psm1'` (16 one-line hunks); `cmp` of the four copies of each file: identical; `#Requires` scan of all added or modified `.ps1`/`.psm1` files: 36 lines, all `-Version 7.0`; `evidence/qa-gates/light-remediation.cycle-1.2026-11-30T15-06.md` (analyze 0 findings, generator no drift, 917 Pester tests 0 failures). |
| Minor | `packages/mcp-server/prepack.cjs` | lines 73-133 (`DERIVED_FILES`, `copyDerivedFiles`) | F-2: the new derivation logic is outside every coverage population (`extensions/drm-copilot/jest.config.cjs` `collectCoverageFrom` is `src/**/*.ts`). This is a pre-existing gap for the whole `packages/mcp-server` project, not a hand-written exclusion added by the branch. | Non-blocking. The behavior is unit-tested by `extensions/drm-copilot/test/packaging/mcp-server-prepack.test.ts` (byte copy, missing source, list parity). Bringing `packages/mcp-server/*.cjs` into a measured population is a repository-level change outside this item. | Untested-by-measurement packaging logic; mitigated by direct tests. | `git diff 787593cf3..HEAD -- packages/mcp-server/prepack.cjs`; `mcp-server-prepack.test.ts` cases at lines 105, 109, 142. |
| Info | `.dev/active/1244-runtime-tiered-test-cadence/user-story.md`; `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/user-story.md` | criterion 5 of #1244; criterion 2 of #1247 | The #1244 story criterion that cites spec AC-12 to AC-14 is checked while spec AC-14 (branch-head CI run green) is unchecked; the #1247 story drift criterion is checked while the matching spec criterion is unchecked. | Reconcile at S9 when the PR-head CI run verifies the spec items. | AC sources should agree; the local parts of both are verified. | Unchecked-item listing of the six AC sources in `feature-audit.2026-11-30T15-10.md`. |
| Info | `.dev/active/1244-runtime-tiered-test-cadence/evidence/qa-gates/self-review.2026-11-30T14-31.md` | row PA-70 | The self-review row "no 7-only syntax in the scripts" remains as written; it was inaccurate when recorded. Evidence is append-only, so the record is not edited; the initial review and the cycle-1 evidence document the correction. | None. | Append-only evidence rule; the code now matches a 7.0 declaration. | `remediation-inputs.2026-11-30T14-47.md` finding R1; `light-remediation.cycle-1.2026-11-30T15-06.md`. |
| Info | `.dev/active/1244-runtime-tiered-test-cadence/evidence/qa-gates/sync-check.2026-11-30T14-39.md` | Output Summary | The second main sync (PR #1263) ran its targeted tests and the ledger tests but records no static re-run. The merged files are unchanged copies from `main`. | None required. | Static state of `main` files is established by `main` CI. | `git diff` of the merge commit lists only `DocsProfileSourceRoot.psm1`, its bundle copy, and three tests. |
| Nit | `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | `Test-EpicMergeGateDirectMainPush`, lines 156-179 | A bare `git push` (no refspec) from a worktree whose upstream is `main` is not classified as a main push; stage X only sees explicit destinations, `--all`, and `--mirror`. | No change required unless the adversarial enumeration is extended; the integration worktree tracks the integration branch, and the existing #1233 gate still governs `main`. | Defense in depth only. | Code inspection; rows D21 and D32 of the decision table cover the specified refspec forms. |

No file at or above 700 logical lines: no Warning rows. Largest covered files: `extensions/drm-copilot/jest.config.cjs` 697, `tests/scripts/claude-hooks/enforce-completion-consistency.Tests.ps1` 652, `enforce-epic-merge-gate-direct.ps1` 640.

---

## Implementation Audit

### Python implementation audit

#### What changed well

- The fast-mode predicate is restated in `scripts/dev_tools/_orchestrator_state_route_gates.py` and `_orchestrator_state_routing.py` to avoid an import cycle (plan PD-4); the waiver applies only under the child fast predicate, so non-fast checkpoints return the same errors as before (shared corpus and the #1233 child CI readers pass).

#### Typing and API notes

- No new public Python module. Annotations are complete; Pyright 0 errors.

#### Error handling and logging

- Errors are returned as strings appended after the gate-evidence errors, matching the TypeScript and PowerShell validators byte for byte through the shared corpus `tests/fixtures/orchestrator_state_fast_mode/`.

### TypeScript implementation audit

#### What changed well

- `push-down-ci-bundle-sync.ts` performs no I/O, reads every source before writing anything (a missing source writes nothing), and copies bytes (`Uint8Array`), preserving line endings.
- `sync-ci-workflow-bundle.ts` binds the seams to `node:fs`, runs `main` only when it is the process entry, and returns an exit code instead of throwing.
- `orchestrator-state-fast-mode.ts` has no imports and a per-file `coverageThreshold` entry.

#### Type safety and maintainability

- Readonly interfaces for seams and findings; a string-literal union for drift reasons; no suppressions added; no `any`.

#### Error handling and logging

- Missing sources raise an error naming the source and bundle paths; the entry point reports the message through an injectable reporter.

### PowerShell implementation audit

#### What changed well

- The direct-merge leg classifies the command before invoking any seam, runs the 13 stages in DEC-2 order with no fall-through, makes no `gh` call, reuses the #1233 and #1097 leaf functions, and denies on any thrown error (`Get-EpicMergeGateDirectMergeDecision`, lines 625-639).
- The canonical shape check (stage S) rejects every option outside `--no-ff`, `--no-edit`, and one message flag, and requires exactly one operand that must equal a recorded `direct_merge.head_sha` (stage O) and the pushed remote head (stage P).
- `Invoke-TestCadence.ps1` routes `gh`, `git`, and file access through named wrapper seams with `-GhArgs`/`-GitArgs` parameters, as the PowerShell rule requires.

#### API and safety notes

- Approved verbs, `[CmdletBinding()]`, `[OutputType()]`; analyzer clean. No state-changing cmdlet without a seam; `Write-TestCadenceText` is the only writer.
- F-1 resolved: the four test-cadence files declare `#Requires -Version 7.0` in all copies (see the Findings Table).

#### Error handling and logging

- Exit codes follow rule EX (0, 1, 2, 3, precedence 2, 1, 3, 0); fallbacks carry reason codes.

### C# implementation audit

#### What changed well

- The four `.cs` files are self-test fixtures under `tests/fixtures/harness-ci/dotnet-modern` and `dotnet-legacy`, with MSTest test projects as the repository rule requires. No product C# changed.

#### Type safety and API notes

- Not applicable to product code.

#### Error handling and logging

- Not applicable.

---

## Test Quality Audit

All three final gates ran through the parallel launcher with 0 failures; coverage held or rose for every language and every changed file with a baseline figure.

### Reviewed test and QA artifacts

- `tests/scripts/claude-skills/test-execution-policy/*.Tests.ps1` — data-driven over the TRS, TRF, SRN, refresh job-mapping, and run-selection tables; each file pins its expanded case-ID list and fails on a data-file mismatch (rule ND).
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1`, `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1` — 236 entries from `tests/fixtures/epic_merge_gate_direct/decision-table.json`, deny strings asserted byte for byte; `gh` mocked to fail the test on any call.
- `extensions/drm-copilot/test/lib/push-down/push-down-ci-bundle-sync.test.ts` — byte equality including CRLF and non-ASCII bytes, missing source, drift contract case.
- `.dev/active/1244-runtime-tiered-test-cadence/evidence/qa-gates/coverage-comparison.2026-11-30T14-29.md` — baseline versus final per language and per file.
- `.dev/active/1244-runtime-tiered-test-cadence/evidence/regression-testing/fail-before.direct-leg.2026-11-29T07-00.md` — the direct-leg suites failed before the leg existed (expected exit 1).

### Quality assessment prompts

- **Determinism:** clock, `gh`, `git`, and readers injected; no temporary files; no wall-clock waits.
- **Isolation:** one decision row or table case per `It`.
- **Speed:** full Pester 862 s for 32492 tests; Jest 110 s; pytest 154 s.
- **Diagnostics:** case ids and expected reasons appear in the failure output.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | No credentials or tokens added; `gh` uses the ambient authenticated CLI. |
| No unsafe subprocess or command construction | ✅ PASS | `gh` and `git` invoked with argument arrays through wrapper functions; no `Invoke-Expression`; Node uses `node:fs` only. |
| Input validation at boundaries | ✅ PASS | Path parameters reject absolute paths and `..` segments (`Test-TestCadencePathParameter`, SRN-22, SRN-23, SRN-30); the leg reads checkpoint keys ordinally and type-checks each value. |
| Error handling remains explicit | ✅ PASS | The leg fails closed on any error. The test-cadence scripts now stop with a version error on an unsupported host (`#Requires -Version 7.0`) instead of converting the parameter error into a parse fallback. |
| Configuration / path handling is safe | ✅ PASS | Repository-relative paths only; scope check (g) found no host path in any added file or evidence artifact. |
| Mirror and generator integrity | ✅ PASS | `cmp` of every new and edited PowerShell production file against its mirrors: identical (re-checked at `e93a31c64` for the four test-cadence files); harness generation `-Check` reports no drift in the cycle-1 evidence, and the Codex generator `--check` reported no drift in the final gate. |

---

## Research Log

No external research was required. Version support of `ConvertFrom-Json -AsHashtable` (added in PowerShell 6.0) is documented PowerShell behavior.

---

## Verdict

The change is well structured and thoroughly tested, and the CI-dependent items are tracked for S9. The only blocking finding of the initial review (F-1) is resolved by `e93a31c64`, which is limited to line 1 of the 16 files named in R1 and changes no behavior on the supported `pwsh` host. F-2 and the Info and Nit rows are non-blocking. No blocking finding remains.

The branch is ready for normal PR flow, with the 19 CI-dependent acceptance criteria verified at S9.
