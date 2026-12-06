# Code Review: drm-harness release surface and deprecation procedure (#1254)

---

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1254-drm-harness-release-and-deprecation`
**Feature Folder Selection Rule:** the only active folder whose suffix matches the branch issue number 1254 and whose scoping documents changed on the branch
**Base Branch:** `origin/epic/drm-harness-rename-integration` (merge base `9c174e78a545781ddd76a1835ca65cd977c701ab`)
**Head Branch:** `feature/drm-harness-release-and-deprecation-1254` @ `6082967994cb416b04a4c331604405644e25a2d9`
**Review Type:** Initial review

---

## Executive Summary

The branch changes 49 files (1131 insertions, 118 deletions), most of them feature-folder evidence. The production delta is small: a tool-driven rename sweep of the release surface (three workflows, five PowerShell release scripts, `PUBLISHING.md`, `CHANGELOG.md`, and one `git mv` of the packaging script and its test), a new pure function `Select-TagVersionAboveFloor` with an optional `-VersionFloor` parameter in `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`, a one-key data file `config/release-reconciliation-floor.json` read by `verify-published-releases.yml`, and the release guard marker `scripts/product-rename/enforced/release.json`. Evidence reviewed: the PR-context summary and appendix for the reviewed head, the Phase 0 baseline, phase gates, final QA artifacts, executor decisions, the coverage file `artifacts/pester/powershell-coverage.xml`, a reviewer re-run of the product rename guard, and the logs of the dispatched `CI` run 47661901917.

**What changed:**
The sweep replaces old package and folder names with `@danmoisan/drm-harness-mcp` and `drm-harness` in the workflows and release scripts and renames the test job id to `drm-harness-extension-tests`. The reconciliation sweep now compares only tags strictly above an exclusive version floor (`2.0.4`), parsed as `[System.Version]`; a blank or unparseable floor throws `INVALID_VERSION_FLOOR:`. `PUBLISHING.md` gains a new-name-only pointer to issue #1254 and a paragraph on the verify workflow; `CHANGELOG.md` gains rename, migration, alias, and planned-deprecation bullets under `[Unreleased]`, with the released `[0.0.1]` section byte-identical to the base. The runbook in the feature folder holds the ordered procedure and the verbatim deprecation texts.

**Top 3 risks:**
1. The modified release workflows have no green run on the reviewed head; their `pull_request` behavior is verified only on the integration pull request (blocking, wait class).
2. `scripts/ci/Wait-PinnedMcpServerVersion.ps1`, which the `publish-extension.yml` gate step runs, still defaults to `@danmoisan/drm-copilot-mcp`. It belongs to the residual surface and is recorded as a gap; if it is not swept before the first release, the Marketplace publish gate would wait for the wrong package and fail.
3. The dispatched `CI` run on this head carries cross-surface failures (TypeScript and Python tests owned by other rename surfaces); a gate that reads the newest `CI` run on this head will see `failure`.

**PR readiness recommendation:** **Blocked** — no code defect was found, but the rule `modified-workflow-needs-green-run` holds the child until the awaited workflow runs exist.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `.github/workflows/publish-extension.yml`, `.github/workflows/publish-mcp-npm.yml`, `.github/workflows/verify-published-releases.yml` | whole files | The branch modifies three workflows and no run of them exists on the reviewed head or a qualifying predecessor head (`modified-workflow-needs-green-run`). The dispatched `CI` run 47661901917 is a different workflow and had failed jobs at review time. | Wait for the integration pull request runs of the three workflows and of `CI`; no code change is required on this branch. | The rule requires a green run of each affected workflow before the change is trusted; `child_ci: integration_only` places those runs on the integration pull request. | `gh run list --workflow <file> --limit 3` (latest runs precede the branch); `gh run view 47661901917` |
| Minor | `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1` | lines 243-248 (entry block; line 244 added) | The forwarding of `-VersionFloor` from the script parameters to `Get-ReconciliationReport` (line 244) is not executed by any test, so the end-to-end path the workflow uses (`& ./scripts/dev-tools/Invoke-ReleaseReconciliation.ps1 ... -VersionFloor $versionFloor`) is verified only by text assertions. | Consider extracting the parameter-to-splat decision into a small pure function (for example `Get-ReconciliationFloorArgument`) and testing it, keeping the entry block to two lines. | The repository's coverage policy prefers the thinnest possible host-bound entry point; a mistake in the splat would pass every current test. | `artifacts/pester/powershell-coverage.xml` lines 244-247 `ci="0"`; file 90.70% |
| Minor | `.github/workflows/verify-published-releases.yml` | sweep step, floor read | The workflow parses the floor file and rejects a blank value inline, duplicating the script's own `INVALID_VERSION_FLOOR:` validation. Spec B4 states that logic lives in the release script, not inline in workflow YAML. | Optional: let the script accept a floor file path (or read the data file itself) so the workflow only passes a path; keep the blank-value error in one place. | Single point of validation; less YAML logic to keep in sync with tests. | Diff of `verify-published-releases.yml` lines 84-90 |
| Minor | `.dev/active/1254-drm-harness-release-and-deprecation/evidence/qa-gates/` | `final-pytest-guard.2026-12-06T14-35.md`, `self-review.2026-12-06T14-36.md` | The stamps are later than the commit that added the files (`7c7729404`, 14:34:45 UTC), so they were not read from the clock at write time. The deviation is disclosed in `final-qc-summary`. | No rewrite (evidence is append-only). Read the clock immediately before each evidence write in later cycles. | The evidence convention requires clock-read stamps so that the record order is trustworthy. | `git log --format="%h %ad"`; `evidence-and-timestamp-conventions` skill |
| Info | `scripts/ci/Wait-PinnedMcpServerVersion.ps1` | lines 44, 153, 200, 241 | The script run by the `publish-extension.yml` npm gate step still defaults to `@danmoisan/drm-copilot-mcp`. It is outside the release include set and is recorded as a residual-surface gap. | Confirm before the first release that the residual child has swept it; consider adding that check to runbook step 1. | A stale package default would make the first Marketplace publish wait 244 minutes and fail. | `evidence/other/rename-dryrun.2026-12-06T13-27.md` residual gap; `grep -n drm-copilot scripts/ci/Wait-PinnedMcpServerVersion.ps1` |
| Info | `extensions/drm-harness/test/**`, `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` | 5 TypeScript suites, 1 Python test | Dispatched `CI` run 47661901917 shows 23 TypeScript failures and 1 Python failure, each in a file owned by another rename surface and each a pre-rename or mixed-token mismatch; none reads a file this branch changed. | Route to the owning children before the integration pull request; no action on this branch. | Keeps attribution accurate; the integration pull request cannot be green until they are fixed. | CI job logs 146121217063, 146121217071, 146121217040, 146121217055 |
| Info | `scripts/product-rename/enforced/release.json` | `exclude` | The marker excludes the whole `extensions/*/CHANGELOG.md` from the guard. This is the per-file mechanism the tool provides; it also tolerates any future old-name text elsewhere in that file. | None for this child; reviewers of later CHANGELOG edits should check names manually. | Recorded so the scope of the exclusion is explicit. | `evidence/other/guard-release-surface.2026-12-06T14-12.md` |

No Major findings. One Blocker, which is a wait-class CI dependency and not a code defect. No covered file is at or above 700 logical lines, so no file-size Warning applies.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- `Select-TagVersionAboveFloor` is pure, compares `[System.Version]` values rather than strings, keeps the input order, keeps unparseable tags so they surface instead of disappearing, and throws on a blank or unparseable floor so a bad floor never silently disables the filter.
- `Get-ReconciliationReport` applies the floor only when the parameter is bound, so callers that omit it keep the prior behavior; a test asserts this.
- The sweep edits in `Invoke-FullRelease.ps1`, `Invoke-ReleaseVerification.ps1`, `SideloadedExtensionPublish.psm1`, and `Publish-DrmHarnessExtension.ps1` are string operands only, produced by the tool; script and test throw-message substrings changed together.

#### API and safety notes

- `[CmdletBinding()]` and `[OutputType([string[]])]` on the new function; mandatory parameters with explicit `AllowNull`/`AllowEmptyCollection`/`AllowEmptyString` so the function can report its own specific error.
- `[System.Version]` treats `2.0` and `2.0.0` as different values (`2.0` sorts lower). Release tags in this repository are three-part, so this has no practical effect; noted for completeness.
- PSScriptAnalyzer: 0 findings on the 15 changed files.

#### Error handling and logging

- `INVALID_VERSION_FLOOR: '<value>' is not a parseable version.` is specific and grep-able.
- The workflow emits `::error::config/release-reconciliation-floor.json has no version_floor value.` and exits 1 for a blank value; a missing file fails the step through the runner's `$ErrorActionPreference = 'stop'` default for `pwsh` steps.

---

## Test Quality Audit

Coverage is read from the final full Pester gate (`artifacts/pester/powershell-coverage.xml`, written 14:32 UTC) and its evidence artifact. Repo-wide PowerShell line coverage is 97.04% against a 97.04% baseline. Changed production files: 90.70% to 100%. Added executable lines: 13 of 14 covered (92.9%).

### Reviewed test and QA artifacts

- `tests/scripts/dev-tools/Invoke-ReleaseReconciliation.Tests.ps1` — 11 floor cases covering every case spec B7 names (equal, above all, empty, invalid, mixed) plus blank floor, unparseable tag, and with/without floor at the report level; in-memory literals only.
- `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1` — 5 cases: floor passed from the data file, no numeric literal after `-VersionFloor`, blank-value error annotation, trigger path, floor not above the manifest version.
- `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` — the existing OIDC, permission, `VSCE_PAT`-absence, and tag-guard cases plus the added `needs` case.
- `evidence/qa-gates/final-pester.2026-12-06T14-34.md` — full suite, 33951 tests, 0 failed.
- `evidence/qa-gates/final-pytest-guard.2026-12-06T14-35.md` — token guard, 70 passed.
- `evidence/other/rename-dryrun.2026-12-06T13-27.md` and `rename-apply.2026-12-06T13-44.md` — 16 files, 78 occurrences, 2 renames, no cross-surface references; apply touched exactly the dry-run set.

### Quality assessment prompts

- **Determinism:** no clock, randomness, network, or temporary files; workflow suites read tracked files.
- **Isolation:** one behavior per `It`.
- **Speed:** the added cases run in milliseconds; the full suite took 843 s on 8 workers.
- **Diagnostics:** explicit expected values, `-Because` text, and `-ExpectedMessage` patterns.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | No `VSCE_PAT`, `NPM_TOKEN`, or `NODE_AUTH_TOKEN` text in any workflow; token guard 70 passed |
| No unsafe subprocess or command construction | ✅ PASS | The floor is passed as a parameter value, not interpolated into a command string |
| Input validation at boundaries | ✅ PASS | Floor validated in the script and checked for blank in the workflow |
| Error handling remains explicit | ✅ PASS | Specific `INVALID_VERSION_FLOOR:` error |
| Configuration / path handling is safe | ✅ PASS | `-LiteralPath ./config/release-reconciliation-floor.json` relative to the checkout root |
| No publish, tag, deprecation, or token action (decision D2) | ✅ PASS | No release workflow run from the branch; no new tags; new npm package absent (E404); old package not deprecated |
| Deprecation texts confined to the runbook | ✅ PASS | `git grep` outside `.dev/` returned no match |

---

## Research Log

No external research was required. Facts were read from the repository, the GitHub Actions API (run and job status, job logs), and read-only npm registry queries.

---

## Verdict

The implementation is small, pure where it should be, and fully tested at the function level; the sweep is tool-driven with dry-run and apply evidence, the released CHANGELOG section is byte-identical to the base, and the guard passes for the release surface. No code remediation is required.

The change is not ready for the normal merge flow only because the rule `modified-workflow-needs-green-run` is unmet: the three modified release workflows have no green run on the reviewed head, and under `child_ci: integration_only` those runs occur on the integration pull request. The finding is classified `awaiting_ci`. The Minor and Info findings are non-blocking.
