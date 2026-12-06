# Code Review: drm-harness push-down compatibility (#1253)

---

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1253-drm-harness-push-down-compatibility`
**Feature Folder Selection Rule:** the only active folder whose suffix matches issue 1253 in the branch name
**Base Branch:** `epic/drm-harness-rename-integration` (merge base `4a3e5c9bcb3875b4cb96c0a0120e7b8232d01cfa`)
**Head Branch:** `feature/drm-harness-push-down-compatibility-1253` at `0c5cd3c921453b07ff16350987f3de34f79e9fba`
**Review Type:** Initial review

---

## Executive Summary

The branch (21 commits, 118 files) applies the rename tool to the push-down surface and adds legacy-name compatibility. The new logic is concentrated in two modules: `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts` (pure data and helpers, 167 lines) and `extensions/drm-harness/src/lib/push-down-integration/integration-legacy-names.ts` (read-only scanner, 262 lines). Existing modules gain call-site changes only: legacy CI path derivation in `push-down-ci-workflows.ts`, the collision skip in `push-down-ci-layer.ts`, the orphaned-record predicate in `push-down-apply.ts`, the legacy `.gitignore` opener in `claude-gitignore-merge.ts`, the scanner call and legacy workflow paths in `integration-detect.ts`, two item kinds in `integration-items.ts`, both repository forms in the V4 regex, and the legacy ruleset name in `Set-CiRequiredChecks.ps1` (bundle copy byte-identical, verified with `cmp`).

Evidence reviewed: PR context summary and appendix at the reviewed head, the full branch diff of every production file, the five new test files, executor decisions D1 to D15, Phase 0 baselines, final-QC artifacts, and reviewer re-runs of the rename guard, the `-Surface push-down` dry run, and targeted tests. The implementation is consistent with the spec, derives every legacy path and sentinel from renamed constants, and keeps old-name literals inside the excluded compatibility module and the PD5a lines.

**What changed:**
Legacy CI paths are computed with `toLegacyName` from `CI_CALLER_RELATIVE_PATH`, `CI_DATA_FILE_RELATIVE_PATH`, `CI_COMMAND_RELATIVE_PATH`, and `ciCopyRelativePath`; `inferCiWorkflowsMode` accepts either form; `buildNextManifest` drops an orphaned record only for an absent legacy CI path; `evaluateDestinationConflicts` calls `scanLegacyNames` when the kinds filter admits the legacy kinds, so detect, dry run, and apply share one item source.

**Top 3 risks:**
1. The four modified harness workflows and the push-down guard job have no CI run against this head; they run only on the epic integration pull request.
2. 302 cross-child test failures stay red until the residual child (#1257) lands; they are verified as pending integration but keep the integration CI red until then.
3. Decision D13 widens the scanner exemptions beyond spec B3 (frozen identifiers and the legacy ruleset name); a destination occurrence of an exempt literal is not reported by design.

**PR readiness recommendation:** **Conditional Go** — no code defect requires remediation; readiness depends on the epic integration CI run.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `.github/workflows/harness-*.yml` | four workflows, header comments and the PoshQC side-checkout path | modified-workflow-needs-green-run: four workflows modified by the sweep and no green run against the branch head. Classified `awaiting_ci` under the coordinator deferral for #1254. | Let the epic integration pull request into main run the workflows; confirm a green run there. | Workflow edits are validated only by a run; the change to `.drm-harness-harness` paths is functional, not cosmetic. | `git diff 4a3e5c9bc..HEAD -- .github/workflows/`; executor decision D9 |
| Blocker | `scripts/product-rename/enforced/push-down.json` | n/a | CI-dependent criterion: the CI product-rename guard job for the push-down surface has not run. Local guard passes at the reviewed head. Classified `awaiting_ci`. | Confirm the guard job is green on the integration pull request. | The spec AC names the guard passing for the surface. | Reviewer run: `PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness,push-down,python,release; full=false` |
| Blocker | `.dev/active/1253-drm-harness-push-down-compatibility/spec.md` | `## Acceptance Criteria`, last item | CI-dependent criterion: the full CI run on the epic integration pull request is not yet green. Local final QA loop passes. Classified `awaiting_ci`. | Discharge at the epic integration pull request after #1257 lands. | The AC requires both local QA and integration CI. | `evidence/qa-gates/local-qc.2026-12-06T19-30.md` |
| Minor | `scripts/ci/Set-CiRequiredChecks.ps1` | `Invoke-SetCiRequiredChecks`, legacy comparison | The legacy ruleset name counts as existing even when the caller passes a custom `-RulesetName`; a destination with the old ruleset gets a no-op instead of a second, differently named ruleset. | Optional: apply the legacy comparison only when `$RulesetName` equals the renamed default. Not required by spec B9. | The behavior is defensible (the old ruleset already enforces the same required context) but differs from the pre-change custom-name behavior. | Diff of `scripts/ci/Set-CiRequiredChecks.ps1` lines 187-196 |
| Minor | `.dev/active/1253-drm-harness-push-down-compatibility/evidence/other/pending-integration.2026-12-06T19-27.md` | `## Pester (298 nodes in 6 files)` | The 298 Pester node names are held only in the executor scratch directory, so the committed evidence lists them by file rather than by node. | Optional: append a new evidence file with the node list (append-only). | A later re-verification after #1257 lands needs the node list. | Reviewer targeted run reproduced the per-file counts 244/46/3/3/1/1 |
| Nit | `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts` | `LEGACY_SCAN_EXEMPTIONS` | `drmoisan/drm-copilot` appears twice (from `EXTERNAL_REFERENCE_EXEMPTIONS` and `FROZEN_IDENTIFIER_EXEMPTIONS`). | No action needed; the duplicate alternation branch is harmless. | Parity with the tool's protected spans is pinned by test. | File lines 53-91 |
| Info | `extensions/drm-harness/src/lib/push-down-integration/integration-legacy-names.ts` | `exemptJsonKeys` | An unparseable `.mcp.json` returns no exempt key, so every token stays reported. | None; the fallback reports rather than hides. | Fail-safe direction; covered by "ignores the alias list for an unparseable .mcp.json". | Test file line 362 |
| Info | `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts` | `FROZEN_IDENTIFIER_EXEMPTIONS`, `LEGACY_RULESET_NAME` | Deviation D13 adds exemptions beyond spec B3 so pushed frozen identifiers and the PD5a literal do not raise items in every destination. | None; recorded and pinned by parity tests. | Without it, every destination would receive items for identifiers that must not change. | `evidence/other/executor-decisions.2026-12-06T17-39.md` D13 |
| Info | `.github/workflows/harness-powershell.yml` | side-checkout path | The mechanical sweep turned `.drm-copilot-harness` into `.drm-harness-harness`; the checkout path and the excluded-directory list stay consistent. | None. | Functional; naming follows the rename table. | Workflow diff |
| Info | `extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts` | `isLegacyCiPath`, `renamedCiPath` | `legacyCiPathPairs()` is rebuilt on each call. | None; the list has fewer than ten entries. | Negligible cost. | File lines 161-195 |

No Blocker or Major finding requires autonomous remediation; the three Blocker rows are `awaiting_ci`. No covered file is at or above 700 logical lines, so no file-size Warning applies.

---

## Implementation Audit

### Python implementation audit

#### What changed well

`scripts/dev_tools/push_down_claude_gitignore_merge.py` and its three tests change only through the rename sweep (sentinels and comments); their hashes equal the P1-T1 apply values. No logic was added, as spec B8 and the no-new-Python directive require.

#### Typing and API notes

No API change.

#### Error handling and logging

No change.

### TypeScript implementation audit

#### What changed well

- `toLegacyName` uses one longest-first alternation, so each character maps at most once.
- The scanner consumes exemption matches inside the same alternation, which gives the B3 non-overlap rule without a second pass.
- `buildNextManifest` gains an optional predicate, so the existing signature and callers outside the two updated call sites are unchanged.
- `mergeClaudeGitignore` selects the legacy opener and closer only when the renamed opener is absent, which preserves the existing renamed-block path and idempotence.

#### Type safety and maintainability

No `any` and no suppression in changed files. Two `as Record<string, unknown>` narrowings in `exemptJsonKeys` follow runtime `typeof` checks (tier T3 allows them).

#### Error handling and logging

A read error on a present scan-set file propagates (tested). No logging added, as the spec states.

### PowerShell implementation audit

#### What changed well

Exact, case-sensitive `-ceq` comparison for both names; the output message names the ruleset actually found.

#### API and safety notes

No parameter change beyond the swept default name. The legacy literal sits on a line containing `Legacy` so the PD5a protected span covers it.

#### Error handling and logging

Unchanged.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `evidence/qa-gates/final-qc-jest.2026-12-06T19-30.md`, `final-qc-pytest`, `final-qc-pester`, three `final-qc-static-*` artifacts, `local-qc.2026-12-06T19-30.md`
- `evidence/baseline/*.md` (Phase 0)
- `evidence/other/pending-integration.2026-12-06T19-27.md`
- Reviewer targeted runs: Jest (2 failed / 15 passed, both pending-integration), pytest (2 failed / 34 passed, both pending-integration), Pester six files (298 failed, per-file counts equal the list), Pester `Set-CiRequiredChecks.Tests.ps1` (33 passed)

### Quality assessment prompts

- The new tests cover positive, negative, edge, and error cases for every spec rule B3 to B11.
- The end-to-end test drives an old destination through two push-down runs and a simulated resolution, and checks dry run versus apply parity and detect ids.
- Fixtures are built from module exports (`toLegacyName`, `LEGACY_NAME_TOKENS`), so the tests hold no old-name literal outside the excluded parity test and the PD5a line.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Diff inspection |
| No unsafe subprocess or command construction | ✅ PASS | No new process call; `Invoke-GhExe` seam unchanged |
| Input validation at boundaries | ✅ PASS | Item construction still goes through `createIntegrationItem`, which rejects non-relative paths and wrong detail keys |
| Error handling remains explicit | ✅ PASS | Read errors propagate; the JSON parse fallback reports rather than hides |
| Configuration / path handling is safe | ✅ PASS | The push-down writes no new path; legacy records are removed from the manifest only when the file is absent |

---

## Research Log

No external research was required. Repository sources inspected: `scripts/product-rename/rename-mapping.json`, `rename-surfaces.json`, `ProductRename.Surface.psm1`.

---

## Verdict

The implementation is correct against the spec and the policy rules, with complete tests and coverage at or above the governing thresholds. No autonomous remediation is required. The review verdict is `AWAITING_CI`: the three Blocker rows are CI-dependent items that the epic integration pull request discharges.
