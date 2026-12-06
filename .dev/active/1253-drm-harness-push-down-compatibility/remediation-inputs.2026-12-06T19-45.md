# Review disposition inputs: drm-harness push-down compatibility (#1253)

Review-Verdict: AWAITING_CI
Remediation-Path: full
Timestamp: 2026-12-06T19-45
Issue: 1253
Base: epic/drm-harness-rename-integration
Merge-Base: 4a3e5c9bcb3875b4cb96c0a0120e7b8232d01cfa
Reviewed-Head: 0c5cd3c921453b07ff16350987f3de34f79e9fba

## Disposition

There are three blocking findings, all classified `awaiting_ci`, and zero autonomous findings. Do not create a remediation plan target and do not delegate atomic-planner. REMEDIATION_PLAN: NONE. Local static stages, tests, and coverage pass for TypeScript, Python, and PowerShell; every local test failure is a verified pending-integration node owned by another rename surface.

Review artifacts:

- policy-audit: `.dev/active/1253-drm-harness-push-down-compatibility/policy-audit.2026-12-06T19-45.md`
- code-review: `.dev/active/1253-drm-harness-push-down-compatibility/code-review.2026-12-06T19-45.md`
- feature-audit: `.dev/active/1253-drm-harness-push-down-compatibility/feature-audit.2026-12-06T19-45.md`

## Finding R1

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: The epic coordinator recorded a deferral for #1254 that moves this rule to the integration pull request into main, whose pull_request triggers run the workflows; child CI is integration_only, so no run against this child head exists. Awaited workflows: Harness .NET, Harness PowerShell, Harness Python, Harness TypeScript.
Finding-Scope: contained

- Rule: modified-workflow-needs-green-run.
- Location: `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, `.github/workflows/harness-typescript.yml` (rename-sweep edits; `harness-powershell.yml` also changes the side-checkout path to `.drm-harness-harness`).
- Current evidence: executor decision D9; `evidence/qa-gates/local-qc.2026-12-06T19-30.md` `## Pending Integration CI`.
- The orchestrator's S9 CI green gate on the integration pull request remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final head before DONE.
- Expected exit condition: a green run of each of the four workflows on the epic integration pull request.

## Finding R2

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: The acceptance criterion names the guard passing for the push-down surface; the reviewer's local guard run at the reviewed head passes, and the CI product-rename guard job runs only on the epic integration pull request.
Finding-Scope: contained

- Location: spec.md AC 3 and user-story.md AC 17 (old-name token and guard criterion, "pending integration CI").
- Current evidence: `scripts/product-rename/enforced/push-down.json` present; reviewer run `PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness,push-down,python,release; full=false`; `-Surface push-down` dry run 0 changes at the reviewed head.
- Expected exit condition: the product-rename guard job is green on the integration pull request; the item's orchestrator checks off the criterion after that gate.

## Finding R3

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: The acceptance criterion requires the full CI run on the epic integration pull request to be green; the local final QA loop passes, and the remaining failing tests are cross-child pending-integration nodes owned by the residual, harness, python, and extension surfaces until #1257 lands.
Finding-Scope: contained

- Location: spec.md AC 25 and user-story.md AC 18 (final QA loop and integration CI criterion, "pending integration CI").
- Current evidence: `evidence/qa-gates/local-qc.2026-12-06T19-30.md`; `evidence/other/pending-integration.2026-12-06T19-27.md`, each node verified by the reviewer against the coordinator rule (policy-audit `## Pending-Integration Verification`).
- Expected exit condition: integration CI green after #1257 merges; the 302 listed nodes re-run and pass.

## Nonblocking notes

- `scripts/ci/Set-CiRequiredChecks.ps1`: the legacy ruleset name counts as existing even with a custom `-RulesetName`. Optional refinement; spec B9 does not require it.
- `evidence/other/pending-integration.2026-12-06T19-27.md`: the 298 Pester node names are kept only in scratch; a new append-only evidence file with the node list would support the post-#1257 re-verification.
