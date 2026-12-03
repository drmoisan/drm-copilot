# Feature Audit: marketplace-trusted-publishing (#724)

**Audit Date:** 2026-12-03
**Feature Folder:** `.dev/active/0724-marketplace-trusted-publishing`
**Base Branch:** `main`
**Head Branch:** `bug/marketplace-trusted-publishing-724`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (commit `7946c1f073150d3d2050e2aa36bb39f7940796f4`)
- **Head branch/commit:** `bug/marketplace-trusted-publishing-724` (commit `d8ec28f60700b0a010ba9425993d618ba135ae2f`)
- **Merge base:** `7946c1f073150d3d2050e2aa36bb39f7940796f4`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/0724-marketplace-trusted-publishing/evidence/**`
- **Feature folder used:** `.dev/active/0724-marketplace-trusted-publishing`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** the caller named `full-bug`; AC source is `spec.md` only.
- **Scope note:** the full branch diff against the merge base was audited. AC-7 includes a green PR run of `publish-extension.yml`, which depends on CI and is pending until the PR exists.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/0724-marketplace-trusted-publishing/spec.md` - only source

### Acceptance criteria

1. AC-1: Job `publish` declares `permissions` with `contents: read` and `id-token: write`, and the workflow declares no top-level `permissions:` key.
2. AC-2: The publish step runs exactly `npx --yes @vscode/vsce publish --oidc` under the unchanged tag guard, and the workflow contains neither `--pat` nor `VSCE_PAT`.
3. AC-3: Job `publish` declares no `environment:` key.
4. AC-4: `PUBLISHING.md` and `README.md` state that extension publishing uses Marketplace Trusted Publishing through `vsce publish --oidc`, needs no secret, and that the policy is configured in the Marketplace publisher management page; README still states that npm publishing uses OIDC with no npm token.
5. AC-5: Regression tests in `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` fail before the workflow fix and pass after it.
6. AC-6: No existing test or contract suite is broken (full Pester gate has no new failure against the Phase 0 baseline).
7. AC-7: Full toolchain pass completed (format, lint, test) and the PR run of `publish-extension.yml` is green.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 permissions | PASS | Workflow diff adds `permissions:` with `contents: read` and `id-token: write` under the `publish` job (4-space key, 6-space entries); no line matches `^permissions:` | `git diff 7946c1f07..HEAD -- .github/workflows/publish-extension.yml` | Test job unchanged. |
| 2 | AC-2 command and no PAT | PASS | Run line is `npx --yes @vscode/vsce publish --oidc`; `if: startsWith(github.ref, 'refs/tags/v')` and `working-directory` untouched; stale-reference sweep records 0 `VSCE_PAT` in `.github/` | `git grep -n -e VSCE_PAT -e "--pat" -- .github` | Matches remain only in the new test and an unrelated fixture. |
| 3 | AC-3 no environment | PASS | Diff adds no `environment:`; the test asserts none at four spaces in the job block | `git grep -n environment: -- .github/workflows/publish-extension.yml` | Zero matches. |
| 4 | AC-4 documents | PASS | `README.md` extension bullet and `PUBLISHING.md` CI/CD section name `vsce publish --oidc`, state no secret is required, and name the Marketplace publisher management page; README line 453 keeps npm OIDC with no npm token | `git diff 7946c1f07..HEAD -- README.md extensions/drm-copilot/PUBLISHING.md` | Tone is factual. |
| 5 | AC-5 tests fail then pass | PASS | `evidence/regression-testing/fail-before.2026-12-03T18-09.md`: 4 fail against the unfixed workflow; `final-qc-pester.2026-12-03T18-32.md` exit 0 after the fix | Read of the two artifacts | The four failing cases are the changed-behavior cases. |
| 6 | AC-6 no suite broken | PASS | Pester baseline 32478 pass, 0 fail; final 32485 pass, 0 fail (+7 new); coverage 96.95% both | Read of `coverage-comparison.2026-12-03T18-33.md` | No production file changed. |
| 7 | AC-7 toolchain pass and green PR run | PENDING-CI | Toolchain half: static artifact (0 changes, 0 findings) and Pester gate exit 0. PR run half: no PR run exists at review time | `gh run list --workflow publish-extension.yml` after the PR exists | Pending-CI, not a FAIL; remains unchecked for S9 check-off. |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 6 criteria
- **PARTIAL:** 0 criteria
- **PENDING-CI:** 1 criterion (AC-7, not counted as FAIL)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None. AC-7 awaits the PR workflow run.

**Recommended follow-up verification steps:**

1. After the PR opens, confirm the `publish-extension.yml` PR run is green (publish step skipped by the tag guard).
2. After the next release tag, confirm the live publish succeeds against the Marketplace trust policy.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules, criteria evaluated as PASS are checked off in `spec.md`; AC-7 stays unchecked.

### AC Status Summary

- Source: `.dev/active/0724-marketplace-trusted-publishing/spec.md`
- Total AC items: 7
- Checked off (delivered): 6
- Remaining (unchecked): 1
- Items remaining: AC-7 (Full toolchain pass completed and the PR run of `publish-extension.yml` is green; pending CI)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/0724-marketplace-trusted-publishing/spec.md` | 7 | 6 | 1 | Checkbox-backed. AC-1 to AC-6 were already checked at the reviewed head and this review agrees with each; no edit to `spec.md` was needed. AC-7 stays unchecked. |
