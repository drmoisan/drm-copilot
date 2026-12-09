# Code Review: Product rename tool and guard (#1250)

---

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1250-drm-harness-rename-tool-and-guard`
**Feature Folder Selection Rule:** supplied by the delegation; matches issue #1250 in the branch name and is the only active folder with changed scoping documents.
**Base Branch:** `epic/drm-harness-rename-integration` (merge base `a32688eb8b176b651635ff7989016ea2827de470`)
**Head Branch:** `feature/drm-harness-rename-tool-and-guard-1250` at `bdf2a4bed343ad1496f811a4eed1b3a173219e65`
**Review Type:** Initial review

---

## Executive Summary

The branch adds 56 changed files (5740 insertions, 59 deletions): five new PowerShell production files under `scripts/product-rename/`, two data files, eight test files, a reusable guard workflow wired into `ci.yml`, the generated execution-environment brief update with its copies, a `quality-tiers.yml` T4 entry, and the feature records. Evidence reviewed: the PR-context summary, the full source of both entry scripts, targeted sections of the three modules, the workflow and CI diffs, the test seams, the JaCoCo coverage file, and every final-QC artifact under `evidence/qa-gates/`.

The implementation is well structured: the entry scripts are wiring over three pure modules, every executable call goes through the `Invoke-GitExe`/`Invoke-GhExe` wrapper seams, the file system is behind an injectable byte store, and errors are named, mapped to exit codes, and asserted in tests. Coverage of the new files is 96.82% to 100%. No defect requiring a code change was found. The only blocking item is procedural: workflow files changed and no CI run exists at this head, which under `child_ci: integration_only` is satisfied by the integration PR.

**What changed:**
`Invoke-ProductRename.ps1` classifies tracked paths into surfaces, resolves `.dev/active` folders through the `Issue: #N` binding and a read-only `gh issue view <N> --json state`, rewrites the selected surface longest-match-first with protected spans masked, and moves paths with `git mv` deepest-first. `Invoke-ProductRenameGuard.ps1` scans only surfaces that have a marker under `scripts/product-rename/enforced/` (or all paths with `full.json`) and reports findings with path, line, column, token, and surface. `_product-rename-guard.yml` runs the guard on every `ci.yml` run, and `ci-required-gate` needs it.

**Top 3 risks:**
1. The guard has not yet run on the Linux runner; path separators, encoding, and `git ls-files -z` decoding under `pwsh` on `ubuntu-latest` are verified only by the Windows test run until integration CI.
2. `New-ProductRenameGlobMatcher` invokes `ConvertTo-GlobRegexText` inside the `BlastRadiusGlob` module scope, a non-exported function; a rename of that internal function would break the tool at load time of the first glob set (the parity test would detect it).
3. The spec text still states that WG02 "passes with 12" while the delivered and correct count is 13 (decision TG-D28); later surface children reading the cross-child contract could be misled about the gate's job count.

**PR readiness recommendation:** **Conditional Go** — the code is ready; merge readiness depends on the integration CI run that exercises the new workflow and AC-18.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `.github/workflows/ci.yml`, `.github/workflows/_product-rename-guard.yml` | whole files | Workflow files changed and no green workflow run exists against the reviewed head (rule `modified-workflow-needs-green-run`; classified `awaiting_ci`). | Let the integration PR CI run (or a `workflow_dispatch` of `ci.yml` at this head) produce `success` for `product-rename-guard / Product Rename Guard` and `CI Required Gate`. | A CI-gate change must be proven green before merge. | `gh run list --branch feature/drm-harness-rename-tool-and-guard-1250` returned `[]` |
| Minor | `.dev/active/1250-drm-harness-rename-tool-and-guard/spec.md` | lines 481 and 506 (AC-16) | The spec says WG02 expects 12 jobs ("twelve") and AC-16 says WG02 "passes with 12"; the delivered test asserts 13 ("thirteen"), which is correct because the base already had 12 jobs besides the gate after issue #1247. | Amend the two spec lines to 13 with a reference to TG-D28 in a later spec revision, or leave the decision record as the authority. | Cross-child contract text that disagrees with the code can mislead the surface children. | `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1` line 107; `evidence/other/task-check.P3-T1.2026-12-06T07-11.md` (TG-D28) |
| Minor | `scripts/product-rename/ProductRename.Mapping.psm1` | lines 106-109 | `New-ProductRenameGlobMatcher` calls `ConvertTo-GlobRegexText` by invoking a script block in the `BlastRadiusGlob` module's scope, which reaches a non-exported function. | Accept as is (the parity test "compiles a matcher that agrees with Test-GlobMatch" fails if the internal function changes), or export the translator from `BlastRadiusGlob.psm1` in a later change. | Coupling to another module's internals is fragile across refactors. | TG-D24 in `evidence/other/executor-decisions.2026-12-06T06-17.md` |
| Nit | `scripts/product-rename/Invoke-ProductRename.ps1`, `scripts/product-rename/Invoke-ProductRenameGuard.ps1` | lines 43-81 and 23-61 | `Invoke-GitExe` and the repository-root helper are duplicated in both entry scripts. | Optionally move the wrapper into a shared module; the duplication keeps each script's mock surface local, which the tests rely on. | Two copies can drift. | Inspected source |
| Nit | `scripts/product-rename/Invoke-ProductRename.ps1` | lines 234-235 | Two consecutive `if` statements test the same condition (`$decision.Status -cne 'TEXT'`). | Merge into one block. | Readability only. | Inspected source |
| Info | `.github/workflows/ci.yml` | `product-rename-guard` job | The caller job declares no `permissions:` block; the called workflow restricts its job to `contents: read`, so the effective token is read-only. Other existing callers (`root-typescript-tests`, `drm-copilot-extension-tests`) follow the same pattern. | None required. | Least privilege is already enforced in the called workflow. | `.github/workflows/_product-rename-guard.yml` lines 12-20 |
| Info | `tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1` | lines 55-60 | The repository gate reads the local tracked list through `git` and committed files from disk. It is a planned, read-only repository gate (plan verification notes), and asserts rules rather than counts so later children keep it passing. | None required. | Recorded so the live-executable dependency is visible. | Inspected source; precedent `HarnessGeneration.RepoGate.Tests.ps1` |

No Major findings. No file is at or above 700 logical lines (largest: `ProductRename.Surface.psm1` at 693), so there is no file-size Warning row.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- Wiring and logic are separated: both entry scripts state they are wiring only, and the three modules take bytes and return objects.
- Determinism is designed in: ordinal comparisons throughout, sorted write order, one issue lookup per issue in ascending order, and byte-identical reports on repeated runs (AC-03).
- Byte fidelity: BOM and line endings preserved; UTF-16 BOM checked before the NUL rule (TG-D22) so UTF-16 is reported `UNSUPPORTED_ENCODING` rather than `BINARY`.
- Performance on about 44,000 tracked paths: glob sets compile to one alternation regex with `Test-GlobMatch` semantics (TG-D24).
- The guard makes no gh call and no network call; the workflow needs no token.

#### API and safety notes

- `[CmdletBinding()]` on every function inspected; `SupportsShouldProcess` on the tool, `Invoke-ProductRename`, and `Invoke-ProductRenameApply`, with `ShouldProcess` checks before each write and each move.
- `Assert-ProductRenameParameter` validates mutual exclusion, surface name, `-Repository` shape (`\A[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+\z`), and rejects report paths with a leading `/`, a `\`, a drive letter, or a `..` segment.
- The apply path checks `git status --porcelain=v1 -z` before any write (exit 5 `PRODUCT_RENAME_TREE_DIRTY`).
- Analyzer suppressions are attribute-scoped with justifications.

#### Error handling and logging

- Every failure is a named error (`PRODUCT_RENAME_*`) written by `Write-ProductRenameNamedError`, which returns the exit code; catch blocks rethrow named errors with the original message.
- A failing `git mv` reports the failed move and the list of moves already applied (exit 6), which supports manual recovery.

---

## Test Quality Audit

The tests use in-memory worlds for git, gh, and the byte store, cover every named error and exit code in the spec, and are organized one file per production unit. The final full Pester run (33938 tests, 0 failed) and the coverage file confirm the figures recorded by the executor.

### Reviewed test and QA artifacts

- `tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1` — parameter rules, exit codes, lookup arguments (`issue view <N> --json state`, `--repo` only with `-Repository`), zero writes on dry run; mocks match production parameter names.
- `tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1` — modes, finding format, marker errors, X-5 qualified spans.
- `tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1` — R6, R7, R8, R10 over the real tracked tree, including "passes the guard on the current tree".
- `tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1` — triggers, permissions, runner, checkout credentials, run line, ungated caller.
- `evidence/qa-gates/pester-final.2026-12-06T07-38.md` — full run, 33920 passed, 97.04% lines; per-file figures independently confirmed from `artifacts/pester/powershell-coverage.xml` JaCoCo counters.
- `evidence/qa-gates/coverage-comparison.2026-12-06T07-42.md` — per-file and repo-wide comparison, PASS.

### Quality assessment prompts

- **Determinism:** no wall clock, no temporary files, no `Set-Location`, no sleeps (grep returned no match); executables mocked at the wrapper seam.
- **Isolation:** each `It` targets one rule or exit code.
- **Speed:** 457 product-rename tests ran in one 7-worker selection run during P2-T3.
- **Diagnostics:** assertions compare exact named-error lines and use `-Because`.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | No credentials or tokens; leak scan 0 failures. |
| No unsafe subprocess or command construction | ✅ PASS | git and gh are invoked with argument arrays through `& $Command @Args`; no `Invoke-Expression`; gh arguments are fixed to `issue view <N> --json state` with an optional validated `--repo`. |
| Input validation at boundaries | ✅ PASS | `Assert-ProductRenameParameter`; marker files validated for stem, keys, `schema_version`, and exclude scope. |
| Error handling remains explicit | ✅ PASS | Named errors and exit codes; no silent catch. |
| Configuration / path handling is safe | ✅ PASS | Report path restricted to safe repository-relative form; report output contains no drive letter, leading `/`, or `\` (AC-09). |
| Workflow permissions | ✅ PASS | `contents: read`, `persist-credentials: false`. |

---

## Research Log

No external research was required. All conclusions rest on the branch diff, the repository rules, and the feature evidence.

---

## Verdict

The implementation is of good quality and matches the spec's cross-child contract; no code change is required. The review cannot clear the `modified-workflow-needs-green-run` rule because no CI run exists for this head, which is expected under `child_ci: integration_only`. The verdict is AWAITING_CI: the integration PR CI run clears the blocker and supplies the AC-18 evidence. The Minor and Nit rows are non-blocking and may be addressed in this item or left as recorded.
