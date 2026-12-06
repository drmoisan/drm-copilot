# Remediation Inputs (Issue #1254)

Review-Verdict: AWAITING_CI
Remediation-Path: full

**Entry timestamp:** 2026-12-06T14-47
**Feature folder:** `.dev/active/1254-drm-harness-release-and-deprecation`
**Base branch:** `origin/epic/drm-harness-rename-integration` (merge base `9c174e78a545781ddd76a1835ca65cd977c701ab`)
**Head audited:** `feature/drm-harness-release-and-deprecation-1254` @ `6082967994cb416b04a4c331604405644e25a2d9`
**Work mode:** `full-feature`; AC sources are `spec.md` and `user-story.md`
**Review pass:** initial review
**Blocking finding count:** 1

## Audit Artifacts

- `.dev/active/1254-drm-harness-release-and-deprecation/policy-audit.2026-12-06T14-47.md` (Section 8: PA-1 wait class; PA-N1 and PA-N2 non-blocking)
- `.dev/active/1254-drm-harness-release-and-deprecation/code-review.2026-12-06T14-47.md` (Findings Table: one Blocker, the same finding as PA-1; three Minor and three Info rows non-blocking)
- `.dev/active/1254-drm-harness-release-and-deprecation/feature-audit.2026-12-06T14-47.md` (21 PASS, 0 PARTIAL, 2 UNVERIFIED pending integration CI, 0 FAIL)

## Trigger Justification

The rule `modified-workflow-needs-green-run` of `.claude/skills/feature-review-workflow/SKILL.md` applies because the branch diff modifies `.github/workflows/publish-extension.yml`, `.github/workflows/publish-mcp-npm.yml`, and `.github/workflows/verify-published-releases.yml`, and no green run of those workflows exists against the reviewed head. No code, test, coverage, toolchain, or acceptance defect was found. Because the only blocking finding is classified `awaiting_ci`, no remediation plan target is created and the remediation handoff is not triggered; the orchestrator follows the wait branch.

## Findings

### R1 - Modified release workflows have no green run on the reviewed head (PA-1, code-review Blocker row)

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: The awaited runs are the pull_request runs of publish-extension.yml, publish-mcp-npm.yml, and verify-published-releases.yml and the CI workflow run on the integration pull request into main; under child_ci integration_only no child pull request exists, so no change on this branch can produce them.
Finding-Scope: contained

**Problem.** The rule requires a run of each affected workflow whose conclusion is success on the branch head, or on a qualifying predecessor head. The latest runs of `publish-extension.yml` and `publish-mcp-npm.yml` are the tag pushes of `v2.0.4` and `mcp-server-v2.0.4` at 2026-12-06T00:09Z, which precede every branch commit; `verify-published-releases.yml` has only scheduled runs on `main`. The coordinator-dispatched `CI` run 47661901917 on head `6082967994cb416b04a4c331604405644e25a2d9` is a different workflow and, at review time, was in progress with failed jobs (`root-typescript-tests`, `drm-copilot-extension-tests`, `quality-checks7` Python shard 2 and 3.12). Those failures are in files owned by other rename surfaces and are not attributable to this branch (policy audit PA-N1), but the run cannot serve as green-run evidence.

**Green-run evidence that clears the finding.**

1. On the integration pull request into `main`, a successful `pull_request` run of each of `publish-extension.yml`, `publish-mcp-npm.yml`, and `verify-published-releases.yml` whose head contains this branch's commits.
2. A successful `CI` run on the same integration head.
3. The orchestrator's S9 CI green gate remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head before DONE.

**Do not do.**

- Do not dispatch or run any publish workflow, push a tag, publish, deprecate, or change a token or policy to produce a run (decision D2, epic decision P5).
- Do not change production or test code; no defect was found.
- Do not check off spec item 15 or user-story item 8 until the integration pull request runs are green.
- Do not edit policy documents under `.claude/rules/` or `.github/instructions/`, and do not edit any hook.

## Non-blocking Notes Carried Forward

- PA-N1: the cross-surface CI failures in run 47661901917 (5 TypeScript suites, 23 tests; 1 Python test, `test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract`) belong to the owning rename children and must be cleared before the integration pull request can be green. The run will conclude `failure`, which any gate reading the newest `CI` run on this head will observe.
- `scripts/ci/Wait-PinnedMcpServerVersion.ps1`, run by the `publish-extension.yml` gate step, still defaults to the old package name; it belongs to the residual surface and must be swept before the first release.
- PA-N2: two final-QA evidence stamps (`final-pytest-guard`, `self-review`) are later than their commit time; append-only rules forbid rewriting them.
