# Code Review: drm-harness-extension-and-mcp-identity (#1256)

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1256-drm-harness-extension-and-mcp-identity`
**Feature Folder Selection Rule:** Named by the caller and matching the branch issue number 1256.
**Base Branch:** `epic/drm-harness-rename-integration` (merge base `e866c466fe6eab1524b2ce60a8773a327213a9ba`)
**Head Branch:** `feature/drm-harness-extension-and-mcp-identity-1256` (reviewed code head `2d2e7c6531e571143bba475517bbce624a0af6ba`; branch tip `29cb957b044bfda121064978ea8373fc67764398` adds evidence only)
**Review Type:** Re-review after remediation cycle 1 (light)

---

## Executive Summary

The prior review (`code-review.2026-12-06T11-52.md`) raised three findings that required remediation: CR-1 (README conflict-case sentence), CR-2 (TypeScript per-file coverage not measured), and CR-3 (PowerShell repo-wide coverage not measured by a full run). This re-review checked the only code commit since that review, `2d2e7c653`, and the final-QC pass-4 evidence stamped `2026-12-06T13-04` and `13-06`.

- CR-1 is resolved. The README section now has two bullets. One covers the previous extension already installed at activation: the aliases are not registered. The other covers the previous extension installed after activation: its activation fails on its own command ids in that session, and the bullet states the remedy. This matches `registerLegacyCommandAliases`, which checks `getExtension` once at `command-aliases.ts` line 49, and `spec.md` `## Constraints & Risks`. The README test now pins the consequence, not just the token.
- CR-2 is resolved. The final-QC jest-extension coverage run records the five new modules at 100% lines (branches 100%, `settings-migration.ts` 96%) and `src/extension.ts` at 97.17% lines and 88.46% branches, and every `coverageThreshold` entry passed.
- CR-3 is resolved. The final-QC full Pester run records 97.04% repo-wide lines (51409/52978), equal to the baseline. The reviewer read the same counter from the merged `artifacts/pester/powershell-coverage.xml`.

**What changed since the prior review:**
`extensions/drm-harness/README.md` (+2/-1 inside `## Deprecated command ids`) and `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` (one test body, +11/-2). Everything else in `1ad990ecf..29cb957b0` is feature-folder evidence or AC check-offs.

**Top 3 risks:**
1. The 31 pending-integration nodes, including the `activate` caller `extension.push-down-claude-customizations.test.ts`, are verified only by integration CI after the sibling children land.
2. `repo-automation-command-registration-admin.ts` reads 91.11/81.66 locally (baseline 98.17/90). The cause is the exclusion of the push-down-owned tests of nodes 5 to 16. Integration CI should show it return to at least the baseline.
3. `void legacyIdentity.migration` leaves a rejected migration as an unhandled rejection in the extension host log. This is spec-mandated and unchanged.

**PR readiness recommendation:** **Go** for the child scope. Integration-CI-dependent criteria remain for the epic integration pull request.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `extensions/drm-harness/README.md` | lines 45 and 46, section `Deprecated command ids` | Resolved CR-1. The two bullets state both previous-extension cases. The line holding `installed after the new extension activates` also states `activation fails on its own command ids` and the remedy. The only lines naming `drmCopilotExtension.` (40 and 42) are in the section and contain `deprecated`. | None. | Matches `spec.md` line 138 and `command-aliases.ts` line 49. | Commit `2d2e7c653`; `evidence/other/task-check.P4-T3.2026-12-06T12-44.md`; `evidence/other/rename-dry-run-post-apply.2026-12-06T12-43.md` (0 files changed); guard re-run exit 0. |
| Info | `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` | test `readme states the previous-extension conflict case` | The test now filters the section to the single line with `installed after the new extension activates`, requires exactly one such line, and requires it to contain `activation fails on its own command ids`. A future edit that drops the consequence fails the test. | None. | Closes the gap the prior review noted (tokens pinned, meaning not pinned). | `git show 2d2e7c653`. |
| Info | `extensions/drm-harness/src/legacy-identity/*.ts`, `extensions/drm-harness/src/extension.ts` | whole files | Resolved CR-2. Per-file line/branch coverage: `command-aliases.ts` 100/100, `legacy-identity-activation.ts` 100/100, `legacy-identity-map.ts` 100/100, `settings-migration-plan.ts` 100/100, `settings-migration.ts` 100/96, `src/extension.ts` 97.17/88.46. | None. | Defaults govern (85 line, 75 branch); root `CLAUDE.md` states none. | `evidence/qa-gates/final-qc-jest-extension.2026-12-06T13-04.md`; reviewer cross-read `coverage/coverage-summary.json`. |
| Info | `artifacts/pester/powershell-coverage.xml` | report-level `LINE` counter | Resolved CR-3. The full-suite repo-wide figure is 97.04% lines (missed 1569, covered 51409). `run-scope.pester.json` records `scope: full`, and no Pester selection ran afterward. | None. | Repo-wide coverage must come from a full-suite run. | `evidence/qa-gates/final-qc-pester.2026-12-06T13-04.md`. |
| Info | `extensions/drm-harness/src/repo-automation-command-registration-admin.ts` | push-down command handlers | Local coverage is 91.11% lines and 81.66% branches (baseline 98.17/90). Some tool-substituted lines (push-down command ids, titles, output-channel name) sit in handlers that only the push-down tests of pending nodes 5 to 16 drive. Those tests are excluded or failing under the approved exception. The file stays above 85/75. | No change in this item; confirm on integration CI after #1253 rewrites its tests that the file returns to at least 98.17/90. | The cause is entirely the listed nodes, and the tests are owned by another surface that this item may not edit. | `evidence/qa-gates/coverage-comparison.2026-12-06T13-04.md` rows 318 and 640 (PENDING-INTEGRATION, ED-21). |
| Info | `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/qa-gates/coverage-comparison.2026-12-06T13-04.md` | footer line | The footer reads `FAIL rows: 5`, while the summary and table show no `FAIL` result. The count covers the four PENDING-INTEGRATION rows and one N/A row. | None (append-only evidence). A later comparison script could label the counter as non-PASS rows. | Labeling accuracy only. | Grep of the artifact for `FAIL`, `PENDING`, `N/A`. |
| Info | `extensions/drm-harness/src/extension.ts` | line 428 | `void legacyIdentity.migration` discards a promise that can reject; a rejection surfaces as an unhandled rejection in the extension host log. | No change required for this item; a later change could route the rejection to the output channel. | Spec-mandated; pinned by `activate returns while the migration promise is pending`. | `spec.md` `### Activation wiring`. |
| Info | `.dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md` | AC-36 | AC-36 is checked while one `activate` caller is pending integration and two integration-lane callers run only in CI. | Confirm on integration CI. | Accuracy of the AC record. | `evidence/other/activation-callers.2026-12-06T11-28.md`. |
| Warning | `.claude/lib/epic-wave/EpicCrossDependency.psm1` | file length | 780 logical lines (tool token substitution only). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` (prior review; file unchanged since) |
| Warning | `extensions/drm-harness/resources/claude-customizations/.claude/lib/epic-wave/EpicCrossDependency.psm1` | file length | 780 logical lines (moved with the folder). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` (prior review; file unchanged since) |
| Warning | `extensions/drm-harness/resources/lib/epic-wave/EpicCrossDependency.psm1` | file length | 780 logical lines (moved with the folder). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` (prior review; file unchanged since) |
| Warning | `extensions/drm-harness/resources/claude-customizations/.claude/lib/regeneration/Invoke-RegenerationPath.ps1` | file length | 792 logical lines (moved with the folder). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` (prior review; file unchanged since) |
| Warning | `extensions/drm-harness/resources/claude-customizations/.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` | file length | 711 logical lines (moved with the folder). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` (prior review; file unchanged since) |
| Warning | `extensions/drm-harness/src/lib/push-down-integration/workflow-yaml-reader.ts` | file length | 712 logical lines (moved with the folder). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` (prior review; file unchanged since) |

No covered file in the diff exceeds 800 logical lines. `config/file-size-baseline.json` is unchanged. The only covered file changed since the prior review, `readme-deprecation-note.test.ts`, has 162 lines.

---

## Implementation Audit

### README deprecation note (remediation of CR-1)

#### What changed well

- The edit is confined to one bullet split into two, inside the existing section, and adds no old-name token.
- The wording separates the two orderings that the code distinguishes. The aliases are skipped when `getExtension("DanMoisan.drm-copilot")` is defined at activation. When the previous extension is installed later, the aliases already hold its ids and its activation fails until reload.
- The post-fix dry run lists no README rewrite, so the X-5(b) protected-span treatment of the section still holds, and the guard passes.

### Coverage evidence (remediation of CR-2 and CR-3)

#### What changed well

- The final-QC artifacts carry per-file tables, the head SHA, pass type, restart reason, and `ExpectedExitCode` for the runs that exit 1 on listed nodes.
- Pester shard outputs were merged with `Merge-PoshQCJunitReport` and `Merge-PoshQCCoverageReport`, because the launcher writes merged artifacts only after a green run. The reviewer confirmed that the merged JUnit holds 33934 testcases with exactly the four listed failures.
- The coverage comparison maps renamed files to their pre-rename baseline rows and records a disposition for each non-PASS row.

#### Notes

- The run-scope files for the jest and pytest final-QC runs read `scope: selection` because the pending-node exclusions were passed as arguments. The figures are a lower bound of the full-suite figures and are above threshold.
- No local Jest JUnit file exists. The match of the 14 Jest failures to nodes 17 to 30 rests on the final-QC artifact and the P1 gate's failure-to-list table. The failing-suite count (3) and test count (14) are consistent with the three listed files (4 + 8 + 2).

### Legacy-identity modules and tests

Unchanged since the prior review; the prior assessment stands (typed, host-injected, no suppressions, every spec scenario tested).

---

## Remediation Triggers

None. CR-1, CR-2, and CR-3 are resolved; the Info and Warning rows above require no change in this item.
