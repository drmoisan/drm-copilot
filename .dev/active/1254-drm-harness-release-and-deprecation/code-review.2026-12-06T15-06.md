# Code Review: drm-harness release surface and deprecation procedure (#1254)

---

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1254-drm-harness-release-and-deprecation`
**Feature Folder Selection Rule:** the only active folder whose suffix matches the branch issue number 1254 and whose scoping documents changed on the branch
**Base Branch:** `origin/epic/drm-harness-rename-integration` (merge base `9c174e78a545781ddd76a1835ca65cd977c701ab`; base tip unchanged)
**Head Branch:** `feature/drm-harness-release-and-deprecation-1254` @ `63075272e1c4ca7cdec1874fd9d664bce6a3be5b`
**Review Type:** Re-review after the coordinator deferral (prior review `code-review.2026-12-06T14-47.md` at `6082967994cb416b04a4c331604405644e25a2d9`)

---

## Executive Summary

Since the prior review head, the branch added only feature-folder records (the prior review artifacts, `evidence/other/pending-integration.2026-12-06T14-59.md`, and `evidence/other/coordinator-deferral.2026-12-06T15-03.md`). `git diff --stat 6082967994cb..HEAD -- ':!.dev'` is empty, so the production, test, and workflow content reviewed previously is unchanged, and the final QC evidence remains valid. Evidence reviewed in this pass: the PR-context summary and appendix regenerated at the reviewed head (15:03:54 UTC), the deferral record, the CI classification record, and the failed-job log of `CI` run 47661901917.

**What changed (branch total):**
The rename-tool sweep of the release surface (three workflows, five PowerShell release scripts, `PUBLISHING.md`, `CHANGELOG.md`, one `git mv` of the packaging script and its test); a pure function `Select-TagVersionAboveFloor` with an optional `-VersionFloor` parameter in `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`; a one-key data file `config/release-reconciliation-floor.json` read by `verify-published-releases.yml`; and the release guard marker `scripts/product-rename/enforced/release.json`.

**Top 3 risks:**
1. The three modified release workflows have no green run on the reviewed head. The coordinator deferred this check to the integration pull request into `main`, which may not merge until those runs are green; recorded as UNVERIFIED, not blocking.
2. `scripts/ci/Wait-PinnedMcpServerVersion.ps1`, which the `publish-extension.yml` gate step runs, still defaults to `@danmoisan/drm-copilot-mcp`. It belongs to the residual surface; if it is not swept before the first release, the Marketplace publish gate would wait for the wrong package.
3. `CI` run 47661901917 concluded `failure` because of cross-surface tests owned by other rename children; a gate that reads the newest `CI` run on this branch observes `failure` until the integration pull request runs.

**PR readiness recommendation:** **Ready (child scope)** — no blocking finding; the workflow green-run check is deferred to integration CI by a recorded coordinator decision.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.github/workflows/publish-extension.yml`, `.github/workflows/publish-mcp-npm.yml`, `.github/workflows/verify-published-releases.yml` | whole files | `modified-workflow-needs-green-run`: no run of the three workflows exists on the reviewed head. Deferred by the epic coordinator decision of 2026-12-06T15:02:07Z to the integration pull request into `main`; UNVERIFIED, pending integration CI, not blocking. Supersedes the prior Blocker row. | On the integration pull request, confirm green `pull_request` runs of each workflow before merge, as the deferral requires. | `child_ci: integration_only` places these runs on the integration pull request; the deferral carries the merge condition forward. | `evidence/other/coordinator-deferral.2026-12-06T15-03.md`; `gh run list --workflow <file> --limit 1` |
| Minor | `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1` | lines 243-248 (entry block; line 244 added) | The forwarding of `-VersionFloor` to `Get-ReconciliationReport` (line 244) is not executed by any test, so the workflow's end-to-end call is verified only by text assertions. | Consider extracting the parameter-to-splat decision into a small pure function and testing it. | The coverage policy prefers the thinnest possible host-bound entry point. | `artifacts/pester/powershell-coverage.xml` lines 244-247 uncovered; file 90.70% |
| Minor | `.github/workflows/verify-published-releases.yml` | sweep step, floor read | The workflow rejects a blank floor inline, duplicating the script's `INVALID_VERSION_FLOOR:` validation; spec B4 places logic in the release script. | Optional: let the script read the floor file so the workflow passes only a path. | Single point of validation. | Diff of `verify-published-releases.yml` lines 84-90 |
| Minor | `.dev/active/1254-drm-harness-release-and-deprecation/evidence/qa-gates/` | `final-pytest-guard.2026-12-06T14-35.md`, `self-review.2026-12-06T14-36.md` | The stamps are later than the commit that added the files (`7c7729404`, 14:34:45 UTC). Disclosed in `final-qc-summary`. | No rewrite (evidence is append-only). Read the clock immediately before each evidence write. | Clock-read stamps keep the record order trustworthy. | `git log --format="%h %ad"` |
| Info | `scripts/ci/Wait-PinnedMcpServerVersion.ps1` | lines 44, 153, 200, 241 | The script run by the `publish-extension.yml` npm gate step still defaults to `@danmoisan/drm-copilot-mcp`; residual-surface gap. | Confirm before the first release that the residual child has swept it. | A stale default would make the first Marketplace publish wait and fail. | `evidence/other/rename-dryrun.2026-12-06T13-27.md` residual gap |
| Info | `extensions/drm-harness/test/**`, `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` | 5 TypeScript suites (23 tests), 1 Python test | Re-verified: every failing node in `CI` run 47661901917 is in a file this branch does not change and that reads no file this branch changes. The `orchestration-handoff-authority-service-binding.test.ts` failure comes from mixed tokens already in the base test file (`drm-copilot` repository id beside a `drm-harness` workspace root). | Route to the owning children before the integration pull request; no action on this branch. | Accurate attribution; the integration pull request cannot be green until they are fixed. | `gh run view 47661901917 --log-failed`; `git grep` of the six test files for release-surface paths (exit 1) |
| Info | `scripts/product-rename/enforced/release.json` | `exclude` | The marker excludes the whole `extensions/*/CHANGELOG.md` from the guard, which also tolerates future old-name text elsewhere in that file. | Reviewers of later CHANGELOG edits should check names manually. | Makes the exclusion scope explicit. | `evidence/other/guard-release-surface.2026-12-06T14-12.md` |

No Blocker or Major findings. No covered file is at or above 700 logical lines, so no file-size Warning applies.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- `Select-TagVersionAboveFloor` is pure, compares `[System.Version]` values, keeps input order, keeps unparseable tags so they surface, and throws on a blank or unparseable floor so a bad floor never silently disables the filter.
- `Get-ReconciliationReport` applies the floor only when the parameter is bound, so callers that omit it keep the prior behavior; a test asserts this.
- The sweep edits in `Invoke-FullRelease.ps1`, `Invoke-ReleaseVerification.ps1`, `SideloadedExtensionPublish.psm1`, and `Publish-DrmHarnessExtension.ps1` are tool-produced string operands; script and test message substrings changed together.

#### API and safety notes

- `[CmdletBinding()]` and `[OutputType([string[]])]` on the new function; mandatory parameters with explicit `AllowNull`/`AllowEmptyCollection`/`AllowEmptyString`.
- `[System.Version]` treats `2.0` and `2.0.0` as different values; release tags here are three-part, so there is no practical effect.
- PSScriptAnalyzer: 0 findings on the 15 changed files.

#### Error handling and logging

- `INVALID_VERSION_FLOOR: '<value>' is not a parseable version.` is specific and searchable.
- The workflow emits `::error::config/release-reconciliation-floor.json has no version_floor value.` and exits 1 for a blank value.

---

## Test Quality Audit

Coverage is read from the final full Pester gate (`artifacts/pester/powershell-coverage.xml`, written 14:32 UTC, present at review time) and its evidence artifact. Repo-wide PowerShell line coverage is 97.04% against a 97.04% baseline. Changed production files: 90.70% to 100%. Added executable lines: 13 of 14 covered (92.9%). No code or test file changed after that run.

### Reviewed test and QA artifacts

- `tests/scripts/dev-tools/Invoke-ReleaseReconciliation.Tests.ps1` — 11 floor cases covering every case spec B7 names plus blank floor, unparseable tag, and with/without floor at the report level.
- `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1` — 5 cases.
- `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` — existing OIDC, permission, `VSCE_PAT`-absence, and tag-guard cases plus the added `needs` case.
- `evidence/qa-gates/final-pester.2026-12-06T14-34.md` — full suite, 33951 tests, 0 failed.
- `evidence/qa-gates/final-pytest-guard.2026-12-06T14-35.md` — token guard, 70 passed.
- `evidence/other/pending-integration.2026-12-06T14-59.md` — CI run 47661901917 failure classification, independently re-verified in this review.

### Quality assessment prompts

- **Determinism:** no clock, randomness, network, or temporary files.
- **Isolation:** one behavior per `It`.
- **Speed:** the added cases run in milliseconds.
- **Diagnostics:** explicit expected values, `-Because` text, and `-ExpectedMessage` patterns.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | No `VSCE_PAT`, `NPM_TOKEN`, or `NODE_AUTH_TOKEN` text in any workflow; token guard 70 passed |
| No unsafe subprocess or command construction | ✅ PASS | The floor is passed as a parameter value |
| Input validation at boundaries | ✅ PASS | Floor validated in the script and checked for blank in the workflow |
| Error handling remains explicit | ✅ PASS | Specific `INVALID_VERSION_FLOOR:` error |
| Configuration / path handling is safe | ✅ PASS | `-LiteralPath ./config/release-reconciliation-floor.json` relative to the checkout root |
| No publish, tag, deprecation, or token action (decision D2) | ✅ PASS | Latest release workflow runs predate the branch; no further CI dispatch; no code change since the prior read-only registry checks |
| Deprecation texts confined to the runbook | ✅ PASS | `git grep` outside `.dev/` returned no match (prior review; files unchanged) |

---

## Research Log

No external research was required. Facts were read from the repository, the GitHub Actions API (run status, failed-job logs, run lists), and the feature-folder records.

---

## Verdict

The implementation is unchanged from the prior review: small, pure where it should be, fully tested at the function level, tool-driven with dry-run and apply evidence, and guard-clean for the release surface. No code remediation is required.

The only previously blocking item, `modified-workflow-needs-green-run`, is deferred by a recorded coordinator decision to the integration pull request into `main` and is now an UNVERIFIED, non-blocking row. The CI run 47661901917 failures were re-verified as owned by other rename surfaces. No blocking finding remains; verdict PASS for the child.
