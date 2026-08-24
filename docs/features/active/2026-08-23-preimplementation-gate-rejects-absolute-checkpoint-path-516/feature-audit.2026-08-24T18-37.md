# Feature Audit: preimplementation-gate absolute-path normalization (#516)

**Audit Date:** 2026-08-24
**Feature Folder:** `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516`
**Base Branch:** `main`
**Head Branch:** `drm-copilot-wt-2026-08-24T09-02`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (resolved `origin/main @ cdfd69f6`)
- **Head branch/commit:** `drm-copilot-wt-2026-08-24T09-02` (commit `1110023448acaa6f7975f7d27e85fcecff69ec9d`)
- **Merge base:** `4dbc48fb1baff170e904576f992e539c7cd37cb5`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (collected against base `main`, head SHA matches current HEAD)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516/evidence/**`
  - Additional evidence: commands executed during this review (Pester runs, pytest runs, `sha256sum`, `git grep`, `git diff --stat`, `wc -l`, JaCoCo counter parsing of `artifacts/pester/powershell-coverage.koverage.xml`)
- **Feature folder used:** `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516`
- **Requirements source:** `spec.md` (sole source)
- **Work mode resolution note:** `issue.md` carries the explicit marker `- Work Mode: full-bug`, so `spec.md` is the sole acceptance-criteria source per the work-mode contract.
- **Scope note:** The working tree is clean; the entire branch diff is the single commit `11100234` against merge base `4dbc48fb`. PR-context artifacts were fresh (head SHA match) and were not regenerated. The full branch diff (6 PowerShell files, 25 Markdown files) is the audit scope.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516/spec.md` — only source (work mode `full-bug`)

### Acceptance criteria

All 17 criteria are checkbox items under `## Acceptance Criteria` in `spec.md`, transcribed here in abbreviated form (full text preserved in the source file; row numbers refer to the spec decision table):

1. Absolute Windows-backslash spelling of the checkpoint path produces an allow decision with injected not-ready `-CheckpointRaw` and synthetic `-WorkspaceRoot` (row 3), verified by a named test in the new Claude facet file.
2. Absolute backslash and forward-slash twins of all seven `$script:CheckpointPaths` literals produce allow decisions (rows 3-4 generalized), by iterating the literal list.
3. Confident-resolution variants produce allow decisions: lower-case drive letter (row 5), upper-cased root segments (row 6), trailing-separator root (row 7), duplicated separators (row 9), `/./` segment (row 10), leading `./` (row 15), mixed separators (row 21) — one named test per row.
4. Absolute gated-extension path under `docs/features/active/` (row 16) and the absolute twin of the existing `spec.md` case produce allow decisions.
5. Absolute production-source write under the synthetic root (row 17) produces a deny decision.
6. Absolute `artifacts/orchestration/some-other-file.json` (row 18) produces a deny decision (literal-set, not directory-prefix semantics).
7. Absolute `scripts/parallel-planner-state.json` (row 19) produces a deny decision (full-path equality, not basename).
8. Fail-closed forms produce deny decisions: different root (row 14), misaligned prefix (row 8), `..` segment (row 11), UNC under non-UNC root (row 12), drive-relative (row 20), `DOCS/` tail case (row 23) — one named test per row.
9. `ConvertTo-WorkspaceRelativePath` unit tests assert returned strings for rows 5, 9, 10, 13, 20, 22, 24 by direct call.
10. The Codex variant carries equivalent positive and negative coverage in a new facet file under `tests/scripts/codex-hooks/`.
11. The pre-existing test files (Claude gate tests, legacy Codex hook contracts) are unmodified and every assertion in both passes.
12. All four hook copies carry the fix; `git grep -l 'ConvertTo-WorkspaceRelativePath' -- '*.ps1'` lists exactly the four hooks plus test files.
13. Both push-down parity relations hold (SHA-256 pairs identical) and the two parity pytest modules pass.
14. `PreToolUsePayload.Contract.Tests.ps1` and `enforcement-hooks-no-python-invocation.Tests.ps1` pass against the changed hooks.
15. The full PowerShell toolchain passes clean in a single pass (format: no changes; analyze: zero findings; test: zero failures).
16. PowerShell line coverage for the changed hook files is at or above 85% with no coverage regression on changed lines (no branch criterion for PowerShell).
17. Every changed or added `.ps1` file remains under 500 lines.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | Row 3 absolute-backslash checkpoint allow, named test | PASS | Test `allows the absolute backslash checkpoint path` present in the Claude facet file; suite passed in review re-run | `Invoke-Pester -Path tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1` | 28/28 pass, re-run 2026-08-24T18-37 |
| 2 | Seven-literal absolute twins, both separators | PASS | Tests `allows absolute backslash twins...` and `allows absolute forward-slash twins...` iterate `$script:ExemptCheckpointLiterals` (7 entries) with `-Because` diagnostics | Same Pester run | Mirrors the relative-form iteration in the pre-existing suite |
| 3 | Rows 5, 6, 7, 9, 10, 15, 21 allow variants, one test per row | PASS | Seven named `It` blocks present, each citing its row in a comment | Same Pester run | Row 7 supplies the trailing-separator root explicitly |
| 4 | Row 16 feature-evidence allow plus spec.md absolute twin | PASS | Tests `allows an absolute gated-extension evidence path under the feature tree` and `allows the absolute twin of the feature spec path` | Same Pester run | |
| 5 | Row 17 absolute production-source deny | PASS | Test `denies an absolute production source write under the root` asserts deny and `PREIMPLEMENTATION_GATE_BLOCKED` reason | Same Pester run | The critical negative |
| 6 | Row 18 non-literal orchestration file deny | PASS | Test `denies an absolute non-literal file under the orchestration artifacts folder` | Same Pester run | |
| 7 | Row 19 basename-elsewhere deny | PASS | Test `denies an absolute checkpoint basename outside its literal path` | Same Pester run | |
| 8 | Rows 14, 8, 11, 12, 20, 23 fail-closed denies, one test per row | PASS | Six named deny tests present and passing | Same Pester run | |
| 9 | Helper unit tests for rows 5, 9, 10, 13, 20, 22, 24 | PASS | Seven named helper `It` blocks in the `ConvertTo-WorkspaceRelativePath returned string` context, asserting exact returned strings | Same Pester run | Includes the UNC-root positive and the path-equals-root degenerate |
| 10 | Codex facet file with equivalent coverage | PASS | `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate.path-normalization.Tests.ps1` (12 tests) includes absolute checkpoint allow, production-source deny, hunk-path and mapped-path normalization | `Invoke-Pester -Path tests/scripts/codex-hooks/...path-normalization.Tests.ps1` | 12/12 pass, re-run during review |
| 11 | Pre-existing test files unmodified and passing | PASS | Empty `git diff --stat`; both suites pass (35 and 43 tests) in review re-run | `git diff --stat 4dbc48fb..HEAD -- <both files>`; `Invoke-Pester` | Verified independently |
| 12 | Helper in exactly the four hook copies | PASS | `git grep` lists exactly the 4 hook paths plus the 2 facet test files; no other production file | `git grep -l 'ConvertTo-WorkspaceRelativePath' -- '*.ps1'` | Re-run during review |
| 13 | Push-down parity: pair hashes identical, parity pytest passes | PASS | Claude pair both `4bdfe6ff...`; Codex pair both `7a16d7ea...`; 12 pytest tests pass | `sha256sum <4 paths>`; `poetry run pytest <2 modules>` | Re-run during review; first-invocation transient noted in `evidence/qa-gates/pushdown-pytest.2026-08-24T17-31.md` did not recur |
| 14 | Source-scan contract suites pass | PASS | 104/104 tests pass (77 payload-contract, 27 no-python-invocation) | `Invoke-Pester -Path <both suites>` | Re-run during review |
| 15 | Full toolchain clean single pass | PASS | Format: 0 files changed (hash-stable); analyze: 0 findings; test: 3448 pass / 0 fail | Executor MCP evidence: `evidence/qa-gates/final-poshqc-format.2026-08-24T17-31.md`, `final-poshqc-analyze.2026-08-24T17-31.md`, `final-poshqc-test-coverage.2026-08-24T17-31.md` | MCP tools unavailable to the reviewer; evidence artifacts accepted, cross-checked by the reviewer's independent hash and Pester verification |
| 16 | Hook-file line coverage >= 85%, no changed-line regression | PASS | Claude 90.84%, Codex 97.22% per-file; new-code 95.24% / 86.36%; pre-existing uncovered counts identical to baseline (11→11, 1→1) | JaCoCo counters re-parsed from `artifacts/pester/powershell-coverage.koverage.xml` during review; `evidence/qa-gates/coverage-delta.2026-08-24T17-31.md` | Bundled mirrors outside the scan set; covered via byte parity |
| 17 | Every changed/added `.ps1` under 500 lines | PASS | 420, 425, 420, 425, 316, 209 physical lines | `wc -l <6 files>` re-run during review | Holds on the stricter physical-line measure |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 17 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. After merge, confirm a live orchestration run creates `artifacts/orchestration/orchestrator-state.json` through the `Write` tool with an absolute path (the reported end-to-end scenario) without triggering `PREIMPLEMENTATION_GATE_BLOCKED`.
2. Optional (out of scope for #516, recorded in spec Rollout & Follow-up): distinguish the two block-message failure reasons and document the `lifecycle_ready` requirement.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- All 17 criteria evaluate as PASS.
- All 17 checkboxes in `spec.md` were already checked (`[x]`) by the executor at delivery time, as the tracking protocol permits when work is verified task-by-task. This review independently re-verified each criterion and confirms every check-off is justified; no source-file change was needed and none was made.
- No criterion remains unchecked; no phantom criteria were added.

### AC Status Summary

- Source: `docs/features/active/2026-08-23-preimplementation-gate-rejects-absolute-checkpoint-path-516/spec.md`
- Total AC items: 17
- Checked off (delivered): 17
- Remaining (unchecked): 0
- Items remaining: None.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 17 | 17 | 0 | Checkbox-backed; sole authoritative source under work mode `full-bug` |

No source-file checkbox change was made by this review: every PASS criterion was already checked, and no criterion required unchecking.
