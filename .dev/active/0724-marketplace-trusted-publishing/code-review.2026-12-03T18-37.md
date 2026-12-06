# Code Review: marketplace-trusted-publishing (#724)

**Review Date:** 2026-12-03
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/0724-marketplace-trusted-publishing`
**Base Branch:** `main`
**Head Branch:** `bug/marketplace-trusted-publishing-724` (head `d8ec28f60700b0a010ba9425993d618ba135ae2f`)
**Review Type:** Initial review

---

## Executive Summary

The branch replaces PAT authentication in the `publish` job of `.github/workflows/publish-extension.yml` with Marketplace Trusted Publishing. It adds job-level `permissions` (`contents: read`, `id-token: write`) and changes the publish command to `npx --yes @vscode/vsce publish --oidc`. It updates `README.md` and `extensions/drm-copilot/PUBLISHING.md`, and adds a seven-case Pester suite. The diff is four product files plus feature-folder records. I read the workflow, document, and test diffs against the tree.

**What changed:**
Workflow: 3 added lines and 1 changed line; no `environment:` key; tag guard and working directory untouched; no top-level `permissions:` key, so the `drm-copilot-extension-tests` job keeps default permissions. Documents: one README bullet rewritten; the `PUBLISHING.md` "CI/CD (Future)" section replaced with a current-state section. Test: `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1`, 118 lines.

**Top 3 risks:**
1. The live proof is the next tagged release: the Marketplace trust policy cannot be validated by this branch (owner-configured, out of scope).
2. `vsce` is unpinned (decision D-3), so a future release lacking `--oidc` would break publishing; the PR-time run skips the publish step through its tag guard.
3. Three of the seven test cases pass before and after the fix; they guard preserved invariants rather than the change.

**PR readiness recommendation:** **Go** - no blocking finding; AC-7 awaits the PR workflow run.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.dev/active/0724-marketplace-trusted-publishing/evidence/other/preflight-fixes.2026-12-03T17-52.md` | filename stamp | Known deviation D-5: the filename stamp 17-52 differs from the recorded write time 17:49Z. | None. Evidence is append-only; do not rename or rewrite. | A rewrite would breach the append-only rule. | Orchestrator-reported deviation; file added once in the branch diff (status A). |
| Info | `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` | cases 3, 6, 7 | Three cases pass against the unfixed workflow by design (no top-level permissions, tag guard, no environment key). | None. | They pin invariants the spec requires to be preserved. | `evidence/regression-testing/fail-before.2026-12-03T18-09.md`: 3 pass, 4 fail. |
| Info | `.github/workflows/publish-extension.yml` | publish step | `vsce` is unpinned. | None; spec decision D-3. | Recorded and accepted in the spec. | `spec.md` Risks. |

No Blockers or Major findings.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The suite reads the workflow as text and partitions job and step blocks by indentation, which follows the sibling suites and avoids a YAML module.
- Guards `Should -BeGreaterThan 0` and `-Not -BeNullOrEmpty` stop an empty partition from satisfying the negative assertions.
- The `permissions` extractor stops at the next key at four spaces or fewer, so the `steps:` block cannot leak into it.

#### API and safety notes

- `Set-StrictMode -Version Latest` is set; no function is defined; file-scope state is `$script:` only.
- Cross-platform: uses `Join-Path`, `Resolve-Path`, and `[regex]`; no 7-only syntax.

#### Error handling and logging

- A moved workflow file fails the suite at `Resolve-Path` in `BeforeAll`.

### Workflow and documentation audit

- Least privilege: permissions are on the `publish` job only; the `contents: read` grant is explicit because job-level `permissions` removes the defaults.
- `--oidc` is present once; `VSCE_PAT` and `--pat` are absent from `.github/`, `README.md`, `PUBLISHING.md`, and `scripts/` (`evidence/other/stale-reference-sweep.2026-12-03T18-34.md`; the literal remains only in the new test and an unrelated in-memory fixture).
- `README.md` keeps its npm OIDC statement ("no npm token secret is used").
- `PUBLISHING.md` One-Time Setup (manual PAT login) is intentionally unchanged, as the spec lists it out of scope. The new CI/CD text names the policy fields (owner, repository, workflow file, empty environment) consistent with the absence of `environment:`.
- Tonality: the added prose is factual and neutral, with no hyperbole, humor, or figurative language.

---

## Test Quality Audit

The seven cases are not vacuous: four fail against the pre-fix workflow (recorded in the fail-before artifact) and the remaining three guard preserved invariants whose regexes I inspected line by line. A direct mutation probe of the three pass-before cases was blocked by the test-execution policy hook, so their discrimination rests on inspection.

### Reviewed test and QA artifacts

- `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` - seven cases, deterministic, no I/O beyond one read.
- `evidence/regression-testing/fail-before.2026-12-03T18-09.md` - pre-fix run, EXIT_CODE 1, expected 1.
- `evidence/qa-gates/final-qc-pester.2026-12-03T18-32.md` - full gate, 32485 pass, 0 fail, 96.95% lines.
- `evidence/qa-gates/coverage-comparison.2026-12-03T18-33.md` - no change against baseline.
- `evidence/qa-gates/final-qc-static-powershell.2026-12-03T18-18.md` - format and analyzer clean.

### Quality assessment prompts

- **Determinism:** fixed path relative to `$PSScriptRoot`; no clock or network.
- **Isolation:** one invariant per case.
- **Speed:** text-only cases.
- **Diagnostics:** `Should -Match` failure output shows the partition text under test.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | The workflow no longer references a secret; no credential in the diff. |
| No unsafe subprocess or command construction | PASS | The run line is a fixed command with no interpolation. |
| Input validation at boundaries | N/A | No input boundary. |
| Error handling remains explicit | PASS | `Resolve-Path` failure surfaces in `BeforeAll`. |
| Configuration / path handling is safe | PASS | `id-token: write` is scoped to the `publish` job; no `environment:`; no absolute path or host data in evidence (search of the feature folder found none). |
| No new Python | PASS | No `.py` path in the branch diff. |
| Evidence append-only and stamped | PASS | All evidence files status `A`; each carries a Timestamp field matching its filename except the recorded D-5 observation. |

---

## Research Log

No external research was required. The `--oidc` flag and permission set are taken from the spec's cited documentation; this review did not re-verify the `vsce` release.

---

## Verdict

The change is ready for normal PR flow. There is no blocking finding. The only outstanding item is the CI-dependent half of AC-7, the green PR run of `publish-extension.yml`, which is resolved after the PR exists.
