# Code Review: preimplementation-gate absolute-path normalization (#516)

**Review Date:** 2026-08-24
**Reviewer:** feature-review agent (Claude Code)
**Feature Folder:** `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516`
**Feature Folder Selection Rule:** Sole active feature folder whose suffix matches the canonical issue number (#516) and whose scoping docs carry the material changes in the branch diff.
**Base Branch:** `main` (merge base `4dbc48fb1baff170e904576f992e539c7cd37cb5`)
**Head Branch:** `drm-copilot-wt-2026-08-24T09-02` (HEAD `11100234`)
**Review Type:** Initial review

---

## Executive Summary

This branch fixes issue #516: `enforce-orchestration-preimplementation-gate.ps1` compared the incoming tool `file_path` against repo-relative exemption literals after separator normalization only, so any absolute spelling of an exempt path (including the orchestrator checkpoint the `Write` tool must create with an absolute path) was misclassified as an implementation write and blocked. The change adds a pure string helper `ConvertTo-WorkspaceRelativePath` implementing the spec's seven-step normalization contract, threads an optional `-WorkspaceRoot` injection seam through `Invoke-OrchestrationPreimplementationGateDecision` (both variants) and `Test-ImplementationCommand` (Codex variant only, for apply-patch hunk paths), and replaces the two-line separator-only normalization with a single helper call. All four hook copies carry byte-identical helpers within each pair; the two downstream classifiers, the seven-literal checkpoint set, the extension pattern, the block-message text, and the entry-point contract are unmodified.

Scope is small and tightly bounded: 6 PowerShell files (+881/-16 across the four hooks and two new test files) plus 25 Markdown documentation and evidence files. Evidence reviewed: full PR-context summary and appendix, the complete hook diffs, both new facet test suites, and the executor's baseline/qa-gates/regression evidence set; the affected Pester suites (118 tests), source-scan contract suites (104 tests), and push-down parity pytest modules (12 tests) were re-run during this review and pass. Implementation quality is high: the helper is conservative, fail-closed, and matches the spec decision table row-for-row.

**What changed:**
- `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` (+83/-2) and its byte-identical bundled mirror: helper added at lines 57-130; `-WorkspaceRoot` parameter with `(Get-Location).Path` default at line 324; helper call replaces the separator-only normalization at line 340.
- `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` (+95/-6) and its byte-identical bundled mirror: same helper; additional optional `-WorkspaceRoot` on `Test-ImplementationCommand` with helper-normalized apply-patch hunk paths; decision-function seam and pass-through.
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1` (new, 28 tests) and `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1` (new, 12 tests) covering the spec decision table end-to-end and the helper directly.

**Top 3 risks:**
1. Residual coverage asymmetry: the Codex copy's dot-segment removal bodies (3 lines) are unexercised by the Codex facet file; correctness rests on byte-identity with the Claude helper, which the push-down/pair-parity checks enforce but which a future divergence of the two variants could silently weaken.
2. The `(Get-Location).Path` default on the injection seams depends on the runtime guarantee that hook processes start in the workspace root; if a future registration changes the hook working directory, absolute exempt paths would regress to deny (fail-closed, so a safety-preserving failure mode, but a re-blocking one).
3. A path consisting solely of `..` or ending without a gated extension bypasses the step-4 guard, but this matches pre-change classifier behaviour exactly (no extension means no implementation classification), so no widening results.

**PR readiness recommendation:** **Go** — all toolchain gates pass, coverage exceeds thresholds with no changed-line regression, the exemption surface is provably not widened by the negative test matrix, and no Blocker or Major findings exist.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | helper lines 102, 105, 108 | The three identity-dot-segment removal bodies are uncovered in the Codex copy; the Codex facet file's 12 planned `It` blocks carry no dot-segment case. | No action required for this PR. If the two variants ever diverge, add dot-segment cases to the Codex facet file in that change. | Correctness of these lines currently rests on byte-identity with the Claude helper, whose facet tests exercise the leading-`./` and interior-`/./` branches. | `evidence/qa-gates/coverage-delta.2026-08-24T17-31.md`; JaCoCo counters re-parsed during review (Codex copy 97.22% line coverage) |
| Info | `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | helper trailing-`/.` branch (1 line) | The trailing-`/.` removal body is the only uncovered added line in the Claude copy. | Optional follow-up: one helper unit case for a trailing `/.` input. | Minor coverage nicety; per-file (90.84%) and new-code (95.24%) coverage already exceed the 85% threshold. | Same coverage evidence as above |
| Nit | `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | step 4 guard | A path that is exactly `..` (no separator) passes the guard, since the three patterns require an adjacent `/`. The path then fails the root-prefix test, passes through unchanged, carries no gated extension, and is allowed — identical to pre-change behaviour, so no widening. | None required; recording for completeness. | The guard's job is to prevent textual `..` resolution before stripping, which it does; the degenerate bare `..` never reaches a strip. | Diff inspection of `ConvertTo-WorkspaceRelativePath` step 4; classifier regex `\.(py|ps1|...)$` unchanged |
| Info | `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | `Test-ImplementationCommand` parameter default | `(Get-Location).Path` is evaluated at each default-bound call rather than once. This is intentional (per-invocation cwd is the documented runtime guarantee) and harmless because hook processes are short-lived. | None. | Documented in the in-code comment; tests always inject the root so no assertion depends on it. | Diff inspection; spec Behavioural Specification item 2 |

No Blockers or Major findings.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The helper is a genuinely pure function: no filesystem access, no subprocess, no environment reads, exactly as the spec requires. Every step is a documented ordinal string operation with a one-line comment mapping to the spec's normalization contract, which makes the diff directly checkable against the decision table.
- Fail-closed discipline is preserved end to end: `..`-bearing paths, outside-root paths, UNC-under-non-UNC-root paths, drive-relative forms, and segment-misaligned prefixes all pass through unchanged and remain gated by the untouched classifier. The segment-aligned prefix test (`$root + '/'`) correctly rejects `C:/wt/repository/...` under root `C:/wt/repo`.
- Case semantics are surgically scoped: only the root-prefix comparison uses `OrdinalIgnoreCase`; the returned tail preserves original case so `-contains` (case-insensitive), `StartsWith` (case-sensitive), and `-match` (case-insensitive) keep their pre-change behaviour — verified by the row 22/23 tests.
- The Codex variant correctly extends normalization to both harvested-path surfaces (apply-patch hunk paths and mapped Edit/Write paths) while leaving the Claude copy of `Test-ImplementationCommand` untouched, exactly per the spec's non-goal boundaries.
- Invariants 1-3 hold in the diff: `$script:CheckpointPaths`, `Test-FeatureDocumentationOrEvidencePath`, `Test-ImplementationPath`, and the extension pattern are textually unchanged.

#### API and safety notes

- `ConvertTo-WorkspaceRelativePath` uses an approved verb, `[CmdletBinding()]`, `[OutputType([string])]`, and `[AllowEmptyString()]`/`[AllowNull()]` where empty inputs are legal. The `-WorkspaceRoot` parameters are optional with backward-compatible defaults, so every existing caller binds unchanged.
- The empty-tail (path-equals-root) case deliberately returns the input unchanged; the classifier then allows it because it has no gated extension — a documented degenerate case (row 24) with a pinning test.
- PSScriptAnalyzer reports zero findings; the formatter changed zero files.

#### Error handling and logging

- No new error paths were introduced; the helper cannot throw on any string input. The payload-anomaly deny path and the always-exit-0 entry-point contract are unchanged (spec invariant 6), and the deny tests assert the unchanged `PREIMPLEMENTATION_GATE_BLOCKED` reason text.

---

## Test Quality Audit

The 40 new tests map one-to-one onto the spec decision table, with the negative half (rows 8, 11, 12, 14, 17-20, 23) given equal weight to the positive half — the non-widening invariant is therefore executable, not just prose. Every existing relative-path test is retained unchanged (verified: empty `git diff --stat` on both pre-existing files), so absolute twins were added rather than substituted, closing the test-shape blind spot without relocating it.

### Reviewed test and QA artifacts

- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1` — 28 tests: end-to-end decision cases with injected `-CheckpointRaw` and `-WorkspaceRoot`, plus 7 direct helper unit cases. Re-run during review: all pass in 1.33 s.
- `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1` — 12 tests including the two Codex-specific surfaces (apply-patch hunk paths, mapped Edit/Write paths). Re-run during review: all pass in 0.46 s.
- `evidence/regression-testing/fail-before-claude.2026-08-24T10-15.md` and `fail-before-codex.2026-08-24T10-38.md` — expect-fail runs proving the new suites fail against the unfixed hooks (genuine red-green evidence).
- `evidence/qa-gates/final-poshqc-test-coverage.2026-08-24T17-31.md` and `coverage-delta.2026-08-24T17-31.md` — full-suite pass (3448/0) and per-line changed-line attribution showing zero regression.
- `evidence/qa-gates/pushdown-pair-hashes.2026-08-24T17-31.md` — byte-parity proof for both mirror pairs; independently re-verified by `sha256sum` during this review.

### Quality assessment prompts

- **Determinism:** No filesystem, cwd, clock, or randomness dependence; checkpoint and workspace root are both injected. Deterministic by construction.
- **Isolation:** One behaviour per `It`; helper unit cases isolate the algorithm from the decision plumbing.
- **Speed:** The two facet suites complete in under 2 s combined (observed during review).
- **Diagnostics:** Iterated literal cases carry `-Because` messages naming the offending absolute path; deny cases assert the block-reason text, so a failure identifies both the decision and the message.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Diff inspection; only path literals and synthetic roots appear |
| No unsafe subprocess or command construction | ✅ PASS | Helper is pure string manipulation; no-Python-invocation contract suite passes (27 tests, re-run) |
| Input validation at boundaries | ✅ PASS | `[AllowEmptyString()]`/`[AllowNull()]` declared; unresolvable forms pass through to the fail-closed classifier |
| Error handling remains explicit | ✅ PASS | Anomaly deny path and exit-0 entry contract unchanged; deny reason text asserted in tests |
| Configuration / path handling is safe | ✅ PASS | No textual `..` resolution; segment-aligned prefix matching; exemption surface provably not widened (9 named deny tests) |

---

## Research Log

No external research was required. All conclusions derive from the branch diff, the feature folder's spec/research/evidence artifacts, the repository policy rules, and commands executed during this review.

---

## Verdict

The change is ready for the normal PR flow. It fixes the reported circular precondition (the checkpoint had to exist before it could be created) with a conservative, fail-closed, pure-string normalization applied once upstream of the unchanged exemption classifiers, and it proves the non-widening invariant with a negative test matrix that mirrors the spec decision table. All quality gates pass: formatter clean, analyzer clean, 3448/0 full Pester suite, coverage above every applicable threshold with zero changed-line regression, byte parity across both mirror pairs, and all six changed `.ps1` files under the 500-line cap. The only findings are informational coverage notes on unexercised dot-segment bodies whose correctness is pinned by byte-identity; none requires action before merge.

Recommendation: **Go**.
