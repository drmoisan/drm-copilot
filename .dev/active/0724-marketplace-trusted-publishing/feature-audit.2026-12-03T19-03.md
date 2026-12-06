# Feature Audit: marketplace-trusted-publishing (#724), reaudit after remediation cycle 1

**Audit Date:** 2026-12-03
**Feature Folder:** `.dev/active/0724-marketplace-trusted-publishing`
**Base Branch:** `main`
**Head Branch:** `bug/marketplace-trusted-publishing-724`
**Work Mode:** `full-bug`
**Audit Type:** Reaudit after remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `main` (commit `7946c1f073150d3d2050e2aa36bb39f7940796f4`)
- **Head branch/commit:** `bug/marketplace-trusted-publishing-724` (commit `9a44f1d128d24f0e7c4f37c12a8735b1e56daf52`)
- **Merge base:** `7946c1f073150d3d2050e2aa36bb39f7940796f4`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/0724-marketplace-trusted-publishing/evidence/**`
- **Feature folder used:** `.dev/active/0724-marketplace-trusted-publishing`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** the caller named `full-bug`; AC source is `spec.md` only.
- **Scope note:** the full branch diff against the merge base was audited. AC-7 includes a green PR run, which depends on CI and is pending-CI. The cycle changed three lockfiles; the AC-bearing files (workflow, two documents, test) are unchanged since the prior audit.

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
| 1 | AC-1 permissions | PASS | Workflow unchanged since the prior audit (`git diff --name-status d8ec28f60..HEAD` lists no workflow path); job-level `contents: read` and `id-token: write`, no top-level key | `git diff 7946c1f07..HEAD -- .github/workflows/publish-extension.yml` | Prior PASS holds. |
| 2 | AC-2 command and no PAT | PASS | Run line `npx --yes @vscode/vsce publish --oidc` under the tag guard; sweep record shows no `VSCE_PAT` in `.github/` | `git grep -n -e VSCE_PAT -e "--pat" -- .github` | Prior PASS holds. |
| 3 | AC-3 no environment | PASS | No `environment:` key in the workflow | `git grep -n environment: -- .github/workflows/publish-extension.yml` | Prior PASS holds. |
| 4 | AC-4 documents | PASS | `README.md` and `PUBLISHING.md` unchanged since the prior audit | `git diff 7946c1f07..HEAD -- README.md extensions/drm-copilot/PUBLISHING.md` | Prior PASS holds. |
| 5 | AC-5 tests fail then pass | PASS | `fail-before.2026-12-03T18-09.md`: 4 fail before; Pester gate exit 0 after; test file unchanged in the cycle; cycle selection (audit-gate and workflow suites, 111 tests) passes | Read of the artifacts | Prior PASS holds. |
| 6 | AC-6 no suite broken | PASS | Pester baseline 32478 pass, 0 fail; final 32485 pass, 0 fail; cycle changed lockfiles only, with Pester and Jest selections naming the audit gate and `package-lock.json` passing (111 and 65 tests); `npm ci` plus compile or build pass in all three manifests | `evidence/qa-gates/phase-gate.R1-P1.2026-12-03T19-00.md`, `task-check.R1-P1-T5` to `T8` | The lockfile change introduces no new failure in the evidence read. |
| 7 | AC-7 toolchain pass and green PR run | PENDING-CI | Toolchain half: static artifact, Pester gate, and remediation gate R1-P1 are exit 0. PR run half: the earlier PR run 47177119103 failed in the NPM Audit Gate at `f22f067c0` (F-1); the fix is in the tree and the local gate passes in each manifest; no PR run result at `9a44f1d12` was read | `gh run list --workflow publish-extension.yml` and `gh pr checks 1267` after the PR run completes | Pending-CI, not a FAIL; remains unchecked for S9 check-off. |

---

## Remediation Cycle Check (F-1)

| Item | Status | Evidence |
|------|--------|----------|
| Only lockfiles changed outside evidence | PASS | `git diff --name-status d8ec28f60..HEAD`: status `M` for the three lockfiles only, all else `A` under the feature folder |
| No `package.json` range changed | PASS | No `package.json` in the branch diff |
| `config/npm-audit-exceptions.json` untouched, no waiver | PASS | Not in the branch diff |
| Patched versions resolved | PASS | cross-spawn 7.1.2 (three lockfiles), minimatch 11.0.10 and glob 14.0.7 (root and extension), read from the lockfiles at the head, one entry each |
| Audit gate passes per manifest | PASS (evidence-read) | `task-check.R1-P1-T1` to `T3`, EXIT_CODE 0, `NPM Audit Gate: PASS`; no shell was available to this reviewer, so no `npm audit` was run |
| Remediation gate and self-review without FAIL | PASS | `phase-gate.R1-P1.2026-12-03T19-00.md` EXIT_CODE 0; `self-review.2026-12-03T19-01.md` no FAIL row |
| Evidence append-only, clock-stamped, no absolute paths | PASS | New files only; filename stamp equals the `Timestamp` field; search found no absolute path |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 6 criteria
- **PARTIAL:** 0 criteria
- **PENDING-CI:** 1 criterion (AC-7, not counted as FAIL)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None. AC-7 awaits the PR runs at the head `9a44f1d12`.

**Recommended follow-up verification steps:**

1. Confirm the NPM Audit Gate checks (root, `extensions/drm-copilot`, `packages/mcp-server`) are green on the PR at the head.
2. Confirm the `publish-extension.yml` PR run is green (publish step skipped by the tag guard).
3. After the next release tag, confirm the live publish succeeds against the Marketplace trust policy.

---

## Acceptance Criteria Check-off

Criteria evaluated as PASS stay checked in `spec.md`; AC-7 stays unchecked for the S9 check-off. No edit to `spec.md` was needed in this review.

### AC Status Summary

- Source: `.dev/active/0724-marketplace-trusted-publishing/spec.md`
- Total AC items: 7
- Checked off (delivered): 6
- Remaining (unchecked): 1
- Items remaining: AC-7 (Full toolchain pass completed and the PR run of `publish-extension.yml` is green; pending CI)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/0724-marketplace-trusted-publishing/spec.md` | 7 | 6 | 1 | Checkbox-backed. AC-1 to AC-6 are checked and this reaudit agrees with each. AC-7 stays unchecked. |
