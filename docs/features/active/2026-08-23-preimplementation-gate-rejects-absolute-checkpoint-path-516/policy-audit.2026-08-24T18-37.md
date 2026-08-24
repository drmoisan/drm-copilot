# Policy Compliance Audit: preimplementation-gate absolute-path normalization (Issue #516)

**Audit Date:** 2026-08-24
**Code Under Test:**
- `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` (modified)
- `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` (modified)
- `extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` (modified, byte-identical mirror)
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` (modified, byte-identical mirror)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1` (added, test file)
- `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1` (added, test file)

Baseline: branch `drm-copilot-wt-2026-08-24T09-02` (HEAD `11100234`) vs base `main`, merge base `4dbc48fb1baff170e904576f992e539c7cd37cb5`. The remaining 25 changed files in the branch diff are Markdown feature documentation and evidence artifacts under `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516/`.

Template provenance: the policy-audit template asset (selector `template`) was sourced from the bundled MCP asset file `extensions/drm-copilot/resources/templates/policy_audit/policy-audit.yyyy-MM-ddTHH-mm.md`, which is the file the MCP server tool resolves; the MCP tool surface itself is unavailable in this review session, so the bundled asset file was read directly and this is documented as a best-effort assumption. The bundled asset is byte-identical to `docs/features/templates/policy_audit/policy-audit.yyyy-MM-ddTHH-mm.md` (verified by `diff`).

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 6 files | 3448 tests | PASS 3448 pass, 0 fail | 96.17% lines repo-wide | 96.14% lines repo-wide | 95.24% (Claude hook), 86.36% (Codex hook) |
| TypeScript | 0 files | N/A | N/A | N/A | N/A | N/A |
| Python | 0 files | N/A | N/A | N/A | N/A | N/A |
| C# | 0 files | N/A | N/A | N/A | N/A | N/A |

Only PowerShell (`.ps1`) and Markdown files changed in the branch diff. TypeScript, Python, and C# have zero changed files, so their coverage rows are legitimately N/A per the coverage-verdict rule.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A — zero TypeScript files changed on this branch.
- TypeScript post-change coverage artifact: N/A — zero TypeScript files changed on this branch.
- PowerShell baseline coverage artifact: `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516/evidence/baseline/poshqc-test-coverage.2026-08-24T09-52.md` (baseline LINE 255 missed / 6407 covered = 96.17%).
- PowerShell post-change coverage artifact: `artifacts/pester/powershell-coverage.xml` and `artifacts/pester/powershell-coverage.koverage.xml` (report LINE 259 missed / 6446 covered = 96.14%), summarized in `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516/evidence/qa-gates/final-poshqc-test-coverage.2026-08-24T17-31.md`; counters re-parsed independently during this review.
- Per-language comparison summary: recorded in section 1.2.1 below.

## Executive Summary

This audit reviews the fix for issue #516: the orchestration preimplementation gate misclassified absolute spellings of exempt paths (the seven orchestrator-checkpoint literals and the `docs/features/active/` documentation tree) as implementation writes, because normalization was separator-only and never stripped the workspace root. The fix adds a pure string helper `ConvertTo-WorkspaceRelativePath` to all four hook copies, an optional `-WorkspaceRoot` injection seam on the decision function (and, in the Codex variant only, on `Test-ImplementationCommand` for apply-patch hunk paths), and replaces the separator-only normalization with a single helper call.

Verdict summary: all audited policy sections PASS. Coverage is verified from the pre-existing PoshQC coverage artifact: repo-wide PowerShell line coverage 96.14% (>= 85% threshold), both measured hook copies above 85% per file (90.84% and 97.22%), new-code coverage on changed lines 95.24% (Claude) and 86.36% (Codex), and zero regression on changed lines (pre-existing uncovered-line counts identical to baseline in both files). Pester does not measure branch coverage, so no branch threshold applies to PowerShell. The full Pester suite passes (3448 tests, 0 failures per the executor evidence; 118 tests in the four directly affected suites and 104 tests in the two source-scan contract suites re-run and passing during this review). Push-down byte parity holds for both mirror pairs (SHA-256 verified during this review). No remediation triggers fired.

**PowerShell coverage verdict: PASS.** TypeScript, Python, C#: N/A (zero changed files each).

## Rejected Scope Narrowing

No scope-narrowing instruction was detected in the caller prompt. The caller requested the full `feature-review-workflow` contract against base `main`, which matches the required feature-vs-base scope. This section is included to record that the check was performed; there is no rejected text to quote.

## Evidence Location Compliance

- `python scripts/dev_tools/validate_evidence_locations.py --root .` exited 0 with no reported paths.
- Manual scan of the branch diff (`git diff --name-only 4dbc48fb..HEAD`) found no files under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence artifacts on the branch live under the canonical `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516/evidence/<kind>/` scheme.
- Result: PASS. No `EVIDENCE_LOCATION_OVERRIDE_REJECTED` events; no delegation prompt supplied a non-canonical evidence path.

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

- Independence: PASS — every new test builds its own envelope JSON and injects `-CheckpointRaw` and `-WorkspaceRoot`; no shared mutable state between `It` blocks.
- Isolation: PASS — one behaviour per `It`; end-to-end decision cases and direct helper unit cases are separated into distinct `Context` blocks.
- Fast execution: PASS — the two new facet suites complete in 1.33 s and 0.46 s respectively (Pester run during this review).
- Determinism: PASS — no filesystem reads, no temporary files, no wall-clock or random dependence; the workspace root is injected so no assertion depends on the current directory.
- Readability: PASS — each `It` name states the behaviour and cites the spec decision-table row in a comment.

### 1.2 Coverage and Scenarios

- Positive flows: PASS — absolute backslash/forward-slash twins of all seven checkpoint literals, drive-letter and root-segment case variants, trailing-separator root, duplicated separators, dot segments, mixed separators, feature-tree paths (rows 3-10, 15, 16, 21).
- Negative flows: PASS — production-source write, non-literal orchestration file, basename-elsewhere, different root, misaligned prefix, `..` segment, UNC under non-UNC root, drive-relative, upper-cased `DOCS/` tail (rows 8, 11, 12, 14, 17-20, 23).
- Edge cases: PASS — path-equals-root empty tail (row 24), UNC root positive (row 13), tail-case preservation (row 22) covered as helper unit tests.
- Error handling: PASS — deny paths assert the `PREIMPLEMENTATION_GATE_BLOCKED` reason text.
- Coverage thresholds: PASS — detail in 1.2.1 and section 5.

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.17% repo-wide line coverage (255 missed / 6407 covered). Post-change: 96.14% repo-wide line coverage (259 missed / 6446 covered). Change: -0.03 pp, a denominator effect from 43 added executable lines; zero regression on changed lines — pre-existing uncovered-line counts identical to baseline (Claude hook 11 to 11, Codex hook 1 to 1) and per-file coverage 90.84% (Claude, up from 90.00%) and 97.22% (Codex, from 99.18% with all new misses inside added helper lines). New/changed-code coverage: 95.24% Claude hook, 86.36% Codex hook. Disposition: PASS. Evidence: `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516/evidence/qa-gates/coverage-delta.2026-08-24T17-31.md` and `artifacts/pester/powershell-coverage.koverage.xml` (re-parsed during this review).
- TypeScript: N/A — zero changed files on this branch.
- Python: N/A — zero changed files on this branch.
- C#: N/A — zero changed files on this branch.

### 1.3 Test Structure and Diagnostics

- Arrange-Act-Assert: PASS — helper functions arrange the envelope; the act is a single decision or helper call; assertions use `Should -Be` / `-BeExactly` with `-Because` context on the iterated literal cases.
- Failure diagnostics: PASS — the seven-literal iteration adds `-Because` text naming the offending absolute path.

### 1.4 External Dependencies and Environment

- No external services: PASS — pure in-memory calls.
- No temporary files: PASS — `-CheckpointRaw` injection means `Get-CheckpointContent` (the only filesystem read on the path) never executes; verified by inspection of both facet files.
- Test file location: PASS — `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/` mirror the production hook locations, matching the placement of the existing gate test files.

### 1.5 Policy Audit Requirement

- This artifact satisfies the policy-audit requirement for the feature branch. Validation command recorded in Appendix B.

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

- PASS — executor evidence `evidence/baseline/phase0-instructions-read.2026-08-24T09-52.md` records the policy reading order (CLAUDE.md, general code change, general unit test, powershell, quality-tiers, plan-acceptance-gates) before any edit.

### 2.2 Design Principles

- Simplicity first: PASS — the helper is a linear seven-step pure string function mirroring the spec contract one step per comment.
- Reusability: PASS within the constraint — the spec explicitly defers centralization into `.claude/lib/hook-payload/` (the Codex variant does not import that module); the helper is duplicated by design and pinned byte-identical per pair by the push-down parity tests.
- Extensibility: PASS — `-WorkspaceRoot` is an optional keyword parameter with a backward-compatible default; every existing caller binds unchanged.
- Separation of concerns: PASS — normalization is isolated in one pure function upstream of the unchanged classifiers.

### 2.3 Module & File Structure

- File size: PASS — physical line counts 420, 425 (hooks), 316, 209 (tests); all under the 500-line cap (`wc -l` verified during this review). The case matrix was placed in new facet test files because the existing test files are near the cap.

### 2.4 Naming, Docs, and Comments

- PASS — `ConvertTo-WorkspaceRelativePath` uses an approved verb; comment-based help documents purpose, conservatism, and case semantics; step comments map one-to-one to the spec normalization contract.

### 2.5 After Making Changes - Toolchain Execution

- PASS — final clean single pass evidenced by `evidence/qa-gates/final-poshqc-format.2026-08-24T17-31.md` (0 files changed), `final-poshqc-analyze.2026-08-24T17-31.md` (0 findings), `final-poshqc-test-coverage.2026-08-24T17-31.md` (3448 tests, 0 failures). Type checking is skipped for PowerShell per policy. Architecture-boundary, contract, and integration stages have no PowerShell-specific gates in the PoshQC loop; the push-down parity pytest modules (the applicable cross-file contract check) pass (12 passed, re-run during this review).

### 2.6 Summarize and Document

- PASS — spec, plan, and per-task evidence artifacts are complete and cross-referenced under the feature folder.

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

- Advanced functions: PASS — `[CmdletBinding()]`, `[OutputType([string])]`, typed parameters with `[AllowEmptyString()]`/`[AllowNull()]` on the nullable root.
- Analyzer: PASS — PoshQC analyze reports 0 findings post-change (matches the 0-finding baseline).
- Formatting: PASS — PoshQC format changed 0 files; the six changed/added `.ps1` SHA-256 hashes were unchanged by the formatter run.
- No forbidden constructs: PASS — no `CLAUDE_TOOL_INPUT`/`CLAUDE_HOOK_INPUT` environment literals and no Python invocation (104 contract tests re-run and passing during this review).
- Fail-closed behaviour preserved: PASS — unresolvable path forms pass through unchanged and remain gated (decision-table rows 8, 11, 12, 14, 20 covered by named deny tests).
- Change budget: PASS — four production files were delivered in two batches (Claude pair, then Codex pair) with a batch-budget reset recorded at `evidence/other/batch-budget-reset.2026-08-24T10-30.md`, per the PowerShell per-batch cap of 3.

Sections 3A (Python), 3C (Bash), and 3D (JSON) are not applicable: no Python, Bash, or JSON production files changed in the branch diff.

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

- Pester 5, `#Requires` headers: PASS — both facet files declare PowerShell 7 and Pester 5 requirements.
- Deterministic tests: PASS — no cwd dependence (`-WorkspaceRoot` injected), no filesystem access, no temporary files.
- Naming and placement: PASS — `*.Tests.ps1` naming under `tests/scripts/<hook-family>/`, mirroring production structure.
- Existing tests preserved: PASS — `git diff --stat 4dbc48fb..HEAD` over `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1` and `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` is empty; both suites pass (35 and 43 tests, re-run during this review). Absolute twins were added rather than substituted, as the spec requires.

Section 4A (Python) is not applicable: no Python test or production files changed.

## 5. Test Coverage Detail

### ConvertTo-WorkspaceRelativePath and gate decision (40 tests across two facet files)

- Claude facet file: 28 tests — 10 absolute-checkpoint allow cases (rows 3-10, 15, 21), 2 feature-tree allow cases (row 16 and the spec.md absolute twin), 9 non-widening deny cases (rows 8, 11, 12, 14, 17-20, 23), 7 helper unit cases (rows 5, 9, 10, 13, 20, 22, 24).
- Codex facet file: 12 tests — absolute checkpoint allow, seven-literal iteration, feature-tree allow, 5 deny cases, apply-patch hunk-path normalization, mapped Edit/Write path normalization, 2 helper unit cases.
- Per-file line coverage (JaCoCo `artifacts/pester/powershell-coverage.koverage.xml`, re-parsed during this review): `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` 90.84% (12 missed / 119 covered); `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` 97.22% (4 missed / 140 covered). Both above the uniform 85% line threshold.
- The two bundled mirror copies are outside the PoshQC coverage scan set (`config/poshqc-scan.json`); byte parity with the measured copies is proven by identical SHA-256 hashes, so the measured figures apply to their content.
- Uncovered new lines are confined to identity-dot-segment removal bodies (1 line Claude, 3 lines Codex); the Codex helper is byte-identical to the Claude helper, whose facet tests exercise the leading-`./` and interior-`/./` branches.

## 6. Test Execution Metrics

| Metric | Value | Source |
|---|---|---|
| Full Pester suite | 3448 tests, 0 failures, 0 errors, 9 skipped, 212.5 s | `evidence/qa-gates/final-poshqc-test-coverage.2026-08-24T17-31.md` (`artifacts/pester/pester-junit.xml`) |
| Four directly affected suites (re-run 2026-08-24T18-37) | 118 tests, 0 failures, 18.3 s | `Invoke-Pester` run during this review |
| Source-scan contract suites (re-run) | 104 tests, 0 failures, 4.6 s | `Invoke-Pester` run during this review |
| Push-down parity pytest (re-run) | 12 passed, 0.19 s | `poetry run pytest` run during this review |
| Test count delta vs baseline | +40 (3408 to 3448), matching the 28 + 12 added facet tests | baseline and final coverage evidence artifacts |

## 7. Code Quality Checks

| Check | Result | Evidence |
|---|---|---|
| PoshQC format (check state) | PASS — 0 files changed | `evidence/qa-gates/final-poshqc-format.2026-08-24T17-31.md` |
| PSScriptAnalyzer (PoshQC analyze) | PASS — 0 findings | `evidence/qa-gates/final-poshqc-analyze.2026-08-24T17-31.md` |
| Type checking | N/A for PowerShell per policy | `.claude/rules/general-code-change.md` |
| Push-down byte parity | PASS — pair hashes `4bdfe6ff...` (Claude pair) and `7a16d7ea...` (Codex pair) identical | `sha256sum` run during this review |
| Helper scope | PASS — `git grep -l 'ConvertTo-WorkspaceRelativePath' -- '*.ps1'` lists exactly the four hook copies plus the two facet test files | command re-run during this review |
| Evidence locations | PASS — validator exit 0 | `python scripts/dev_tools/validate_evidence_locations.py --root .` |
| modified-workflow-needs-green-run | Not triggered — no diff paths under `.github/workflows/**`, `scripts/benchmarks/**`, or `.github/actions/**` | `git diff --name-only 4dbc48fb..HEAD` filtered during this review |
| File size cap (500 lines) | PASS — 420 / 425 / 420 / 425 / 316 / 209 physical lines | `wc -l` during this review |

## 8. Gaps and Exceptions

### Identified Gaps

1. MCP tool surface unavailable in this review session; the bundled template asset files were read directly from `extensions/drm-copilot/resources/templates/policy_audit/` (the same content the MCP resolver serves) and artifact validation was run through the equivalent CLI `scripts/dev_tools/validate_orchestration_artifacts.py`. Documented assumption; no substantive gap.
2. The Claude-copy trailing-`/.` removal body (1 line) and the Codex-copy dot-segment removal bodies (3 lines) are uncovered in their respective copies. The algorithm is covered through the byte-identical Claude helper tests; per-file and new-code coverage remain above threshold. Informational, not a remediation trigger.
3. PoshQC format and analyze were not re-executed by the reviewer (executor MCP evidence accepted with hash cross-checks); Pester suites, pytest parity modules, hashes, line counts, helper scope, and coverage counters were independently re-verified.

### Approved Exceptions

- None requested; none granted.

### Removed/Skipped Tests

- None removed. No pre-existing test was removed, renamed, or modified; the 9 skips in the full run are pre-existing suite skips unrelated to this change.

## 9. Summary of Changes

### Commits in This PR/Branch

- `11100234` fix(hooks): resolve absolute paths before preimplementation-gate exemption checks (sole commit; range `4dbc48fb..11100234`)

### Files Modified

- 4 hook copies modified (+83/-2 Claude pair, +95/-6 Codex pair): add `ConvertTo-WorkspaceRelativePath`, `-WorkspaceRoot` seams, and helper call sites.
- 2 test files added (316 and 209 physical lines).
- 25 Markdown files added under the feature folder (issue, spec, research, plan, and evidence artifacts).

## 10. Compliance Verdict

### Overall Status: FULLY COMPLIANT

### Policy-by-Policy Summary

| Policy | Verdict |
|---|---|
| General unit test policy | PASS |
| General code change policy | PASS |
| PowerShell code change policy | PASS |
| PowerShell unit test policy | PASS |
| Coverage thresholds (uniform tier rule) | PASS (PowerShell 96.14% repo-wide; per-file 90.84% / 97.22%; new-code 95.24% / 86.36%; no changed-line regression) |
| Evidence locations | PASS |
| modified-workflow-needs-green-run | Not triggered |
| Scope invariant (full feature-vs-base) | PASS — no narrowing attempted |

### Metrics Summary

- PowerShell line coverage repo-wide: 96.14% (threshold 85%). Branch coverage: no threshold for PowerShell (Pester measures line and command coverage only).
- Tests: 3448 pass / 0 fail full suite; 118 pass / 0 fail affected suites re-run; 104 pass / 0 fail source-scan suites re-run; 12 pass / 0 fail parity pytest re-run.
- Analyzer findings: 0. Formatter drift: 0 files.

### Recommendation

Go. No remediation triggers fired; the branch is ready for the standard PR flow.

## Appendix A: Test Inventory

### Complete Test List

New Claude facet suite (`tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1`, 28 tests):

1. allows the absolute backslash checkpoint path (row 3)
2. allows absolute backslash twins of all seven checkpoint literals (row 3 generalized)
3. allows absolute forward-slash twins of all seven checkpoint literals (row 4)
4. allows a lower-case drive letter checkpoint path (row 5)
5. allows an upper-cased root segment checkpoint path (row 6)
6. allows a trailing-separator workspace root (row 7)
7. allows duplicated separators in the checkpoint path (row 9)
8. allows an identity dot segment in the checkpoint path (row 10)
9. allows a leading dot-slash checkpoint path (row 15)
10. allows mixed separators in the checkpoint path (row 21)
11. allows an absolute gated-extension evidence path under the feature tree (row 16)
12. allows the absolute twin of the feature spec path
13. denies an absolute production source write under the root (row 17)
14. denies an absolute non-literal file under the orchestration artifacts folder (row 18)
15. denies an absolute checkpoint basename outside its literal path (row 19)
16. denies a checkpoint-shaped path under a different root (row 14)
17. denies a segment-misaligned root prefix (row 8)
18. denies a parent-directory segment path (row 11)
19. denies a UNC path under a non-UNC root (row 12)
20. denies a drive-relative path (row 20)
21. denies an upper-cased docs tail under the root (row 23)
22. strips a lower-case drive letter root (helper, row 5)
23. collapses duplicated separators before stripping (helper, row 9)
24. removes identity dot segments before stripping (helper, row 10)
25. strips a UNC root from a UNC path (helper, row 13)
26. passes a drive-relative path through unchanged (helper, row 20)
27. preserves tail case after stripping (helper, row 22)
28. returns the input when the path equals the root (helper, row 24)

New Codex facet suite (`tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1`, 12 tests):

1. allows the absolute checkpoint path
2. allows absolute twins of all seven checkpoint literals
3. allows an absolute gated-extension evidence path under the feature tree
4. denies an absolute production source write under the root
5. denies a checkpoint-shaped path under a different root
6. denies a parent-directory segment path
7. denies a UNC path under a non-UNC root
8. denies a drive-relative path
9. normalizes absolute apply-patch hunk paths
10. normalizes absolute mapped edit paths
11. strips the workspace root from an absolute path (helper)
12. passes an outside-root path through unchanged (helper)

Regression suites executed unmodified: `enforce-orchestration-preimplementation-gate.Tests.ps1` (35), `legacy-codex-hook-contracts.Tests.ps1` (43), `PreToolUsePayload.Contract.Tests.ps1` (77), `enforcement-hooks-no-python-invocation.Tests.ps1` (27).

## Appendix B: Toolchain Commands Reference

```
# Formatting (executor, MCP): mcp__drm-copilot__run_poshqc_format — 0 files changed
# Linting (executor, MCP): mcp__drm-copilot__run_poshqc_analyze — 0 findings
# Testing (executor, MCP): mcp__drm-copilot__run_poshqc_test — 3448 pass / 0 fail; coverage in artifacts/pester/powershell-coverage.koverage.xml

# Reviewer re-verification (this audit):
pwsh -NoProfile -Command "Invoke-Pester -Path tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1, tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1, tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1, tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1 -Output Minimal"   # 118 pass / 0 fail
pwsh -NoProfile -Command "Invoke-Pester -Path tests/scripts/claude-hooks/PreToolUsePayload.Contract.Tests.ps1, tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 -Output Minimal"   # 104 pass / 0 fail
poetry run pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_and_agents_pack_manifest_completeness.py   # 12 passed
sha256sum <four hook copies>   # pair hashes identical within each pair
git grep -l 'ConvertTo-WorkspaceRelativePath' -- '*.ps1'   # exactly 4 hooks + 2 test files
git diff --stat 4dbc48fb..HEAD -- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1 tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1   # empty
python scripts/dev_tools/validate_evidence_locations.py --root .   # exit 0
python scripts/dev_tools/validate_orchestration_artifacts.py policy-audit <this file>   # validation of this artifact
```
