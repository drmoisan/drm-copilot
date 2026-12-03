# Code Review: marketplace-trusted-publishing (#724), second remediation (Node 22 and vsce pin)

**Review Date:** 2026-12-03
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/0724-marketplace-trusted-publishing`
**Base Branch:** `main`
**Head Branch:** `bug/marketplace-publish-node22-724` (head `a72f48a8e0d9a22c03e09e813e2a1ee9eef400f2`)
**Review Type:** Review of the second remediation (post-tag-failure fix)

---

## Executive Summary

The v2.0.3 tag run of `publish-extension.yml` failed with an unknown-option error: job `publish` ran Node 20 with an unpinned vsce, so `npx` resolved an older engine-compatible release that lacks `--oidc`. The option exists from `@vscode/vsce` 4.1.1, which declares Node 22 or later. The branch changes three lines of job `publish` (Node 22, pinned package and publish invocations), adds three Pester cases, updates one, and records AC-8 to AC-10 and Revision 0.3 in `spec.md`. I read the full workflow, the test diff, the spec diff, and the QA evidence.

**What changed well:**
- The change is minimal and scoped: the diff hunks of the workflow lie within lines 50-70, all in job `publish`. The matrix job `drm-copilot-extension-tests` still runs Node 20 with unchanged steps; triggers, paths, permissions, tag guard, working directories, and the absence of `environment:` are unchanged.
- One pin range serves both invocations, and a test pins their equality, so the packaging step cannot drift from the publish step.
- Four cases fail before the fix and pass after (`fail-before.2026-12-03T20-24.md`: 6 pass, 4 fail; `phase-gate.P1.2026-12-03T20-30.md`: 10 pass).

**Top 3 risks:**
1. `npm ci` and `vsce package` under Node 22 are unverified until the PR run (AC-10, pending-CI). The extension `package.json` declares no Node engine, which lowers the risk of an install refusal.
2. The caret range `^4.1.1` allows later 4.x minor releases; a future 4.x release could change behavior. The range is the intended lower bound plus compatible updates, matching the spec decision.
3. Live Marketplace publishing is proven only by the next tagged release; the PR run skips the publish step through the tag guard.

**PR readiness recommendation:** **Go** - no blocking finding; AC-10 awaits the PR run.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.github/workflows/publish-extension.yml` | job `publish`, lines 50-70 | Pin uses a caret range, so the resolved vsce can move within 4.x. | None. | `spec.md` Revision 0.3 states the lower bound and the range; an exact pin would require manual bumps. | Workflow read at the head. |
| Info | `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` | pin case | The lower-bound case requires a caret range (`@\^`); a future switch to an exact or tilde pin fails the case and needs a deliberate test update. | None. | The case documents the accepted range form. | Test diff. |
| Info | `.github/workflows/publish-extension.yml` | PR run | AC-10 and the `modified-workflow-needs-green-run` requirement depend on the PR run. | Confirm at S9. | Pending-CI, not a defect. | `spec.md` AC-10. |

No Blockers or Major findings. File-size advisory: `PublishExtensionWorkflow.Tests.ps1` has 149 logical lines; no covered file in the diff reaches 700 lines, so no Warning row applies.

---

## Implementation Audit

### Workflow audit

#### What changed well

- `node-version` is `"22"` in job `publish`; the package run line is `npx --yes @vscode/vsce@^4.1.1 package` and the publish run line is `npx --yes @vscode/vsce@^4.1.1 publish --oidc`.
- The YAML scalar `@vscode/vsce@^4.1.1` is a valid plain scalar and a valid shell word in bash on `ubuntu-latest`.
- No secret or PAT reference was added: the workflow contains neither `--pat` nor `VSCE_PAT`. Permissions remain `contents: read` and `id-token: write` on the job. No tag, release artifact, or `.vsix` is in the diff.

### PowerShell implementation audit

- `Set-StrictMode -Version Latest` is retained; state is `$script:` scoped and read-only after `BeforeAll`.
- Each new case guards its regex match with `Should -BeTrue -Because` before reading groups, and an absent step fails `Should -Not -BeNullOrEmpty` instead of an unrelated null error.
- The Node case reads the major version as an integer (`-BeGreaterOrEqual 22`), so `"22"`, `22`, and `'22'` pass and `"20"` fails. The lower-bound case compares `[version]` values, which avoids lexical comparison.
- The package/publish equality case extracts each spec with `\S+` followed by the subcommand, so a drift in either line fails the case.

### Documentation audit

- `spec.md` appends AC-8 to AC-10 (AC-8 and AC-9 checked, AC-10 unchecked and labeled CI-dependent) and a Revision 0.3 section; Version moves to 0.3 and Last Updated to 2026-12-03T20-27. Existing AC-1 to AC-7 text is unchanged. The prose is factual.
- `README.md` and `PUBLISHING.md` carry no Node version or vsce spec, so no document change is needed.

---

## Test Quality Audit

The updated case still asserts the `publish --oidc` command under the `Publish to Marketplace` step and now also requires a pinned spec; no assertion was weakened. Discrimination is evidenced by the fail-before record and the post-fix phase gate.

### Reviewed test and QA artifacts

- `evidence/regression-testing/fail-before.2026-12-03T20-24.md` - 6 pass, 4 fail, EXIT_CODE 1 as expected.
- `evidence/qa-gates/phase-gate.P1.2026-12-03T20-30.md` - 10 pass, 0 fail, format and lint clean.
- `evidence/qa-gates/final-qc-static-powershell.2026-12-03T20-31.md` - 0 changes, 0 findings.
- `evidence/qa-gates/final-qc-pester.2026-12-03T20-44.md` - full gate, 32488 pass, 0 fail, 96.95% lines.
- `evidence/qa-gates/coverage-comparison.2026-12-03T20-44.md` - no failure and no coverage change against the Phase 0 baseline.
- `evidence/qa-gates/self-review.2026-12-03T20-46.md` - no FAIL row.

### Quality assessment prompts

- **Determinism:** text parsing only.
- **Isolation:** each case asserts one invariant over shared read-only text.
- **Speed:** ten cases, no process or network.
- **Diagnostics:** `-Because` messages name the missing element.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | No credential in the diff; no secret reference in the workflow. |
| No unsafe subprocess or command construction | PASS | Run lines are fixed commands with a literal pin. |
| Input validation at boundaries | N/A | No input boundary. |
| Error handling remains explicit | PASS | Parse guards in each new case. |
| Configuration / path handling is safe | PASS | `id-token: write` scoped to job `publish`; no absolute path or host data in the changed files or the thirteen new evidence files (search found none). |
| Supply chain | PASS | The pin is restricted to a published lower bound; `npx --yes` is unchanged from the prior workflow. |
| No new Python | PASS | No `.py` path in the diff. |
| Evidence append-only and stamped | PASS | Only the workflow, test, and `spec.md` have status `M`; every other path is status `A`; each new evidence `Timestamp` equals its filename stamp. |
| Matrix job unchanged | PASS | `node-version: "20"` in `drm-copilot-extension-tests`; no hunk outside job `publish`. |

---

## Research Log

No external research was required. The vsce version facts (`--oidc` from 4.1.1, Node 22 engines) are taken from `spec.md` Revision 0.3 and were not re-verified against the registry. No toolchain was re-run; results are read from the evidence artifacts.

---

## Verdict

The change is ready for normal PR flow. There is no blocking finding. The outstanding item is CI-dependent: the green `publish-extension.yml` PR run at the head with `npm ci` and `vsce package` succeeding under Node 22 (AC-10).
