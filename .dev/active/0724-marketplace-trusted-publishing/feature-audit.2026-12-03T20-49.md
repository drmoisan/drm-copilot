# Feature Audit: marketplace-trusted-publishing (#724), second remediation (Node 22 and vsce pin)

**Audit Date:** 2026-12-03
**Feature Folder:** `.dev/active/0724-marketplace-trusted-publishing`
**Base Branch:** `main`
**Head Branch:** `bug/marketplace-publish-node22-724`
**Work Mode:** `full-bug`
**Audit Type:** Review of the second remediation

---

## Scope and Baseline

- **Base branch:** `main` (commit `a70c40cf4fa4f6e8a836742f0a539d3e2369572f`)
- **Head branch/commit:** `bug/marketplace-publish-node22-724` (commit `a72f48a8e0d9a22c03e09e813e2a1ee9eef400f2`)
- **Merge base:** `a70c40cf4fa4f6e8a836742f0a539d3e2369572f`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/0724-marketplace-trusted-publishing/evidence/**`
- **Feature folder used:** `.dev/active/0724-marketplace-trusted-publishing`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** the caller named `full-bug`; AC source is `spec.md` only.
- **Scope note:** the full branch diff against the merge base was audited (17 paths). Earlier review artifacts are append-only history and were not modified. AC-10 depends on the PR run of `publish-extension.yml` and is pending-CI.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/0724-marketplace-trusted-publishing/spec.md` - only source

### Acceptance criteria

1. AC-1: Job `publish` declares `permissions` with `contents: read` and `id-token: write`, and the workflow declares no top-level `permissions:` key.
2. AC-2: The publish step runs the vsce publish command with `--oidc` under the unchanged tag guard, and the workflow contains neither `--pat` nor `VSCE_PAT`.
3. AC-3: Job `publish` declares no `environment:` key.
4. AC-4: `PUBLISHING.md` and `README.md` state that extension publishing uses Marketplace Trusted Publishing through `vsce publish --oidc`.
5. AC-5: Regression tests fail before the workflow fix and pass after it.
6. AC-6: No existing test or contract suite is broken.
7. AC-7: Full toolchain pass completed and the PR run of `publish-extension.yml` is green.
8. AC-8: Job `publish` runs `actions/setup-node` with `node-version` 22 or later.
9. AC-9: Both vsce invocations of job `publish` are pinned to `@vscode/vsce@^4.1.1`, the same range for `package` and `publish`.
10. AC-10: The PR run of `publish-extension.yml` is green and its log shows `npm ci` and `vsce package` succeeding under Node 22 for job `publish` (CI-dependent).

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 permissions | PASS | Workflow read at the head: job-level `contents: read` and `id-token: write`; no top-level `permissions:` key; test cases for both pass | `git diff origin/main...HEAD -- .github/workflows/publish-extension.yml` | The diff does not touch these lines. |
| 2 | AC-2 command and no PAT | PASS | Publish run line `npx --yes @vscode/vsce@^4.1.1 publish --oidc` under `if: startsWith(github.ref, 'refs/tags/v')`; no `--pat` or `VSCE_PAT` in the file | Read of the workflow; case "publish step runs vsce publish --oidc" | The command now carries the pin; the `--oidc` and tag guard are intact. The prior text "exactly `npx --yes @vscode/vsce publish --oidc`" is superseded by Revision 0.3. |
| 3 | AC-3 no environment | PASS | No `environment:` key in the workflow | Read of the workflow; case "publish job declares no environment key" | Unchanged. |
| 4 | AC-4 documents | PASS | `README.md` and `PUBLISHING.md` are not in the branch diff; neither carries a Node version or vsce spec | `git diff --name-only origin/main...HEAD` | Prior PASS holds. |
| 5 | AC-5 tests fail then pass | PASS | `fail-before.2026-12-03T20-24.md`: 6 pass, 4 fail before; `phase-gate.P1.2026-12-03T20-30.md`: 10 pass after | Read of the artifacts | Four discriminating cases named in both records. |
| 6 | AC-6 no suite broken | PASS | Baseline 32485 pass, 0 fail; final 32488 pass, 0 fail; coverage 96.95% both | `coverage-comparison.2026-12-03T20-44.md`, `final-qc-pester.2026-12-03T20-44.md` | Pass count rises by the three new cases. |
| 7 | AC-7 toolchain pass and green PR run | PENDING-CI | Toolchain half: static artifact exit 0, Pester gate exit 0, phase gate exit 0. PR run half: no result read for head `a72f48a8e` | `gh pr checks <PR>` after the run completes | Already checked in `spec.md` from the first PR cycle; the reviewed head changed, so the PR run at the new head is the confirmation. Not a FAIL. |
| 8 | AC-8 job `publish` Node 22 or later | PASS | `node-version: "22"` in the `Set up Node.js` step of job `publish`; case "publish job setup-node uses Node 22 or later" failed before and passes after | Read of the workflow; `fail-before.2026-12-03T20-24.md`; `task-check.P1-T3.2026-12-03T20-27.md` | Matrix job stays on Node 20. |
| 9 | AC-9 vsce pinned the same in both invocations | PASS | Package line and publish line both use `@vscode/vsce@^4.1.1`; the pin and equality cases failed before and pass after | Read of the workflow; `fail-before.2026-12-03T20-24.md`; `phase-gate.P1.2026-12-03T20-30.md` | Lower bound 4.1.1 is where `--oidc` first exists. |
| 10 | AC-10 PR run green, `npm ci` and `vsce package` under Node 22 | PENDING-CI | Configuration is in place (`npm --prefix extensions/drm-copilot ci` and `npx --yes @vscode/vsce@^4.1.1 package` under Node 22); no PR run result exists for the reviewed head | `gh run list --workflow publish-extension.yml` and `gh pr checks <PR>` | Pending-CI, not a FAIL; remains unchecked for S9. |

---

## Additional Checks

| Item | Status | Evidence |
|------|--------|----------|
| Matrix test job on Node 20 and unchanged | PASS | `node-version: "20"`; no diff hunk outside job `publish` |
| No tag or release artifact | PASS | No tag points at HEAD; no tag, release, or `.vsix` path in the diff |
| No absolute path or host data in committed files | PASS | Search of the changed files and new evidence found no match |
| Evidence append-only | PASS | Status `M` only for the workflow, the test, and `spec.md`; all other paths status `A` |
| Evidence stamps equal `Timestamp` fields | PASS | Checked for all thirteen new evidence files |
| `modified-workflow-needs-green-run` | PENDING-CI | A green PR run at the head is required; the workflow's `pull_request` trigger covers its own path; resolved at S9 |
| Tonality | PASS | Factual wording in spec, test comments, and evidence |

---

## Summary

**Overall Feature Readiness:** PASS (with pending-CI items)

**Criteria summary:**
- **PASS:** 8 criteria (AC-1 to AC-6, AC-8, AC-9)
- **PARTIAL:** 0 criteria
- **PENDING-CI:** 2 criteria (AC-7 re-confirmation at the new head, AC-10; not counted as FAIL)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None. AC-10 awaits the PR run at the head `a72f48a8e`.

**Recommended follow-up verification steps:**

1. Confirm the `publish-extension.yml` PR run is green with `npm ci` and `vsce package` succeeding under Node 22 (publish step skipped by the tag guard).
2. Confirm the other PR checks are green at the head.
3. After the next release tag, confirm the live publish succeeds against the Marketplace trust policy.

---

## Acceptance Criteria Check-off

AC-8 and AC-9 are already checked in `spec.md` and this audit agrees with each. AC-10 stays unchecked for the S9 check-off by the item orchestrator. No edit to `spec.md` was needed in this review.

### AC Status Summary

- Source: `.dev/active/0724-marketplace-trusted-publishing/spec.md`
- Total AC items: 10
- Checked off (delivered): 9
- Remaining (unchecked): 1
- Items remaining: AC-10 (PR run green with `npm ci` and `vsce package` under Node 22; pending CI)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/0724-marketplace-trusted-publishing/spec.md` | 10 | 9 | 1 | Checkbox-backed. AC-7 is checked from the earlier cycle and is re-confirmed by the PR run at the new head. |
