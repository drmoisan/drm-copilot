# Code Review: docs-init pyproject blank lines (#1262)

**Review Date:** 2026-11-30
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1262-docs-init-pyproject-blank-lines`
**Feature Folder Selection Rule:** supplied by the caller and matching the issue number
**Base Branch:** `main` (merge base `638a6e79b720c872c089aa8d68fa4f761a451ae3`)
**Head Branch:** `bug/docs-init-pyproject-blank-lines-1262` (head `495990eb492b8f06bbfe2d0966d2a3fac839d629`)
**Review Type:** Initial review

---

## Executive Summary

The change fixes a parameter-binding defect: `Get-DocsProfileTomlKeyValue` declared `-Line` as a mandatory `[string[]]` without `[AllowEmptyString()]`, so each blank pyproject line raised a binding error and `docs-init` exited 3 (`DOCS_CLI_RUNTIME`). The fix is one attribute in `.claude/lib/docs/DocsProfileSourceRoot.psm1` and its bundle copy, plus eight Pester cases in three existing test files and feature-folder evidence. The two module copies are byte-identical (one SHA-256, LF, no BOM) and each differs from the merge base by exactly one line.

**What changed:**
The `-Line` parameter now reads `[Parameter(Mandatory = $true)] [AllowEmptyCollection()] [AllowEmptyString()] [string[]] $Line`. Tests cover both package-detection forms (`tool.poetry.packages` include and `project.name`) with LF and CRLF text, a no-throw case, a precedence case (`src` lists a file), a command-level preview case, and a dispatcher-level `init` case that exits 0.

**Top 3 risks:**
1. Remote CI has not run on the head because the pull request is not open; the Windows and Linux results remain pending.
2. `Test-DocsScannerPunct -Text` still lacks `[AllowEmptyString()]`; tracing shows it is private and called only with literal non-empty arrays, so the risk is latent only.
3. Three spec criteria are recorded as not applicable and remain unchecked; a reader of the check-off counts may read them as outstanding.

**PR readiness recommendation:** **Go** — the fix is minimal, mirrored exactly, and proven by fail-before and pass-after records with no coverage change.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.claude/lib/docs/DocsScannerCommon.psm1` | line 142 (`Test-DocsScannerPunct`) | The only other mandatory `[string[]]` text parameter without `[AllowEmptyString()]` is not reachable with an empty value. | No edit; the decision is recorded. | The function is absent from `Export-ModuleMember`, and its seven call sites (lines 174, 177, 178, 207, 213, 214, 246) pass literal arrays of non-empty punctuators. | `evidence/other/defect-class-assessment.2026-11-30T13-31.md`; own grep of the call sites |
| Info | `.dev/active/1262-docs-init-pyproject-blank-lines/spec.md` | `## Acceptance Criteria`, three items | Three criteria carry an N/A rationale and stay unchecked. | Accept as authored; do not add or rewrite criteria. | Rewriting criteria is outside reviewer scope; each rationale holds for a parameter-attribute change. | `spec.md` lines 134, 135, 137 |
| Info | `.claude/lib/docs/DocsProfileSourceRoot.psm1` | line 68 | Bundle copy equality is proven by hash, not by a parity test in this branch. | None required; the existing bundle contract tests passed (16). | Hash equality was re-derived independently during review. | `sha256sum` of both copies: `21133d75f792abfb94567d77dc45dbeec03884f36d24c231fa5fd2508c4a045a` |

No Blockers or Major findings. No file reaches 700 logical lines (117, 413, 525, 164), so no file-size Warning row applies.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The edit is the smallest change that removes the defect and leaves `Mandatory` and `AllowEmptyCollection` in place.
- The attribute order matches the sibling declarations that already carry `[AllowEmptyString()]` (DocsPageMarkdown, DocsReferenceMarkers, DocsTomlKeys, ProjectFileMerge, ProjectFileMergeGrammar), per the defect-class assessment.
- The bundle copy is updated in the same commit, so the push-down payload carries the fix.

#### API and safety notes

- No public signature changes beyond accepting empty strings in the array; callers are unchanged.
- Only blank source lines are newly accepted; a blank line cannot match the key pattern, so the function still returns no value for it.
- No `ShouldProcess` concern: no state-changing function was added.

#### Error handling and logging

- Behavior for non-blank input is unchanged. Blank lines no longer raise `ParameterBindingValidationException`; `init` now reaches its preview path and exits 0.

---

## Test Quality Audit

The fail-before and pass-after records show the new cases discriminate: seven of the eight fail without the attribute (five source-root cases, one command case, one dispatcher case with exit 3) and all pass with it; the eighth (retains-src) passes both ways by design because `src` takes precedence and pyproject text is never parsed.

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/docs/DocsProfileSourceRoot.Tests.ps1` — four data-driven selection cases (two forms by LF and CRLF), a no-throw case, and a precedence case; in-memory fixtures only.
- `tests/scripts/claude-lib/docs/DocsProfileCommands.Tests.ps1` — init preview case asserting exit 0, empty write log, and at least one planned create.
- `tests/scripts/claude-lib/docs/Invoke-DocsCommand.Tests.ps1` — dispatcher `init` case asserting exit 0 and an empty write log.
- `evidence/regression-testing/fail-before.2026-11-30T13-27.md` and `pass-after.2026-11-30T13-32.md` — before and after outcomes.
- `evidence/qa-gates/final-qc-pester.2026-11-30T13-56.md` and `coverage-comparison.2026-11-30T13-56.md` — 30633 tests, 0 failures, 96.92% lines before and after.

### Quality assessment prompts

- **Determinism:** literal strings, no clock, random input, or I/O; CRLF built in memory with a string replace.
- **Isolation:** each case checks one behavior; no temporary file or TestDrive use (grep of the test file found none).
- **Speed:** 98 tests in the three-file run; the full gate took 922.14 s with 8 workers, in line with the baseline of 734.56 s on a different machine load.
- **Diagnostics:** failures name the bound parameter and the expected exit code.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Diff inspected; no credential-like text. |
| No unsafe subprocess or command construction | ✅ PASS | No subprocess code changed. |
| Input validation at boundaries | ✅ PASS | Empty element accepted only for the line array; key matching still guards content. |
| Error handling remains explicit | ✅ PASS | No catch block added or widened. |
| Configuration / path handling is safe | ✅ PASS | Evidence files hold relative paths only; no absolute path or user directory appears in added feature-folder text (scan of the added lines found none). Evidence files are append-only: each was added once in the branch and none was modified or removed. |

---

## Research Log

No external research was required. Evidence came from the branch diff, the feature-folder artifacts, `artifacts/pester/powershell-coverage.xml` and `pester-junit.xml` at head, and direct reads of the call sites of `Test-DocsScannerPunct`.

---

## Verdict

The change is ready for normal pull request flow. The fix is correct, minimal, mirrored byte for byte, covered by tests that fail before and pass after, and shows no coverage or test-count regression. Remote CI on the head remains pending until the pull request opens.

This conclusion matches the Findings Table: only Info rows are present.
