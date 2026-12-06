# Remediation Inputs (Issue #1254)

Review-Verdict: PASS

**Entry timestamp:** 2026-12-06T15-06
**Feature folder:** `.dev/active/1254-drm-harness-release-and-deprecation`
**Base branch:** `origin/epic/drm-harness-rename-integration` (merge base `9c174e78a545781ddd76a1835ca65cd977c701ab`)
**Head audited:** `feature/drm-harness-release-and-deprecation-1254` @ `63075272e1c4ca7cdec1874fd9d664bce6a3be5b`
**Work mode:** `full-feature`; AC sources are `spec.md` and `user-story.md`
**Review pass:** re-review after the coordinator deferral; supersedes `remediation-inputs.2026-12-06T14-47.md`
**Finding count requiring remediation:** 0

## Audit Artifacts

- `.dev/active/1254-drm-harness-release-and-deprecation/policy-audit.2026-12-06T15-06.md` (Section 8: PA-1 deferred and UNVERIFIED; PA-N1 and PA-N2 non-blocking)
- `.dev/active/1254-drm-harness-release-and-deprecation/code-review.2026-12-06T15-06.md` (no Blocker or Major rows; three Minor and four Info rows)
- `.dev/active/1254-drm-harness-release-and-deprecation/feature-audit.2026-12-06T15-06.md` (21 PASS, 0 PARTIAL, 2 UNVERIFIED pending integration CI, 0 FAIL)

## Disposition of the Prior Finding

The prior finding R1 (`modified-workflow-needs-green-run` for `.github/workflows/publish-extension.yml`, `.github/workflows/publish-mcp-npm.yml`, and `.github/workflows/verify-published-releases.yml`) is deferred by the epic coordinator decision recorded in the epic checkpoint at 2026-12-06T15:02:07Z (`evidence/other/coordinator-deferral.2026-12-06T15-03.md`) to the integration pull request into `main`. For this child the three rows are UNVERIFIED, pending integration CI, unchecked, and not in the finding list. Merge condition carried forward: the integration pull request into `main` may not merge until each of the three workflows has a green run on its head.

## Findings

None. No code, test, coverage, toolchain, evidence-location, or acceptance defect was found. The `CI` run 47661901917 failures were re-verified against the branch diff and are owned by other rename surfaces (policy audit PA-N1).

## Non-remediation Notes Carried Forward

- PA-N1: the cross-surface failures in run 47661901917 (5 TypeScript suites, 23 tests; 1 Python test) belong to the owning rename children and must be cleared before the integration pull request can be green.
- `scripts/ci/Wait-PinnedMcpServerVersion.ps1`, run by the `publish-extension.yml` gate step, still defaults to the old package name; it belongs to the residual surface and must be swept before the first release.
- PA-N2: two final-QA evidence stamps (`final-pytest-guard`, `self-review`) are later than their commit time; append-only rules forbid rewriting them.
- Spec item 15 and user-story item 8 stay unchecked until the integration pull request runs are green.
