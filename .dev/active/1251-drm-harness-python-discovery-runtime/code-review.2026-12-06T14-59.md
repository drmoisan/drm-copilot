# Code Review: Python discovery runtime rename to drm_harness_discovery (#1251)

---

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Head reviewed:** `f68a2c3a18f3a43b34a35cc40d714b2df38149ed`
**Feature Folder:** `.dev/active/1251-drm-harness-python-discovery-runtime`
**Feature Folder Selection Rule:** the only active feature folder changed on the branch; its suffix matches issue 1251 in the branch name
**Base Branch:** `origin/epic/drm-harness-rename-integration` (at `9c174e78a545781ddd76a1835ca65cd977c701ab`, also the merge base after the sync)
**Head Branch:** `feature/drm-harness-python-discovery-runtime-1251` (reviewed head `f68a2c3a18f3a43b34a35cc40d714b2df38149ed`)
**Review Type:** Re-audit after remediation cycle 2

---

## Executive Summary

The branch performs the python-surface part of epic #1249 owner decision D1: one tool-driven sweep renames `drm_copilot_discovery` to `drm_harness_discovery`, Poetry regenerates the lock, the build module regenerates the manifest, and a marker enables the python surface guard. Remediation cycle 2 merged `origin/epic/drm-harness-rename-integration` (tip `9c174e78a`, which carries #1256 extension and MCP identity) with merge commit `88146674a` and resolved two conflicts. This review confirmed with `git show --remerge-diff 88146674a` that the two conflicted paths are the only paths that differ from the automatic merge, and that each resolution keeps exactly the ours text. With `extensions/drm-harness/**` now present on the base, the two files of F1 return to their baseline coverage in the final full-suite run.

**What changed in this cycle:**
Merge commit `88146674a` (two parents: `33c2c2381`, `9c174e78a`), then two commits that add only feature-folder files (23 files, 0 deletions). No Python production or test code was authored.

**Top 3 risks:**
1. 21 full-suite nodes fail until the harness and residual surfaces merge into the integration branch. Each is verified as pending integration; the integration PR run must confirm them (S14, U10).
2. Existing developer virtual environments need `poetry sync` after the root project rename (ED-11, carried forward).
3. A later integration sync can raise new conflicts in the same two files if another surface edits them; the ours-side resolution rule from F3 applies again.

**PR readiness recommendation:** **Ready** for merge into the integration branch. No blocking finding.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.dev/active/1251-drm-harness-python-discovery-runtime/spec.md` | `## Acceptance Criteria`, S5 | (carried forward) The S5 check-off appended ` Evidence: ...` to the criterion line. The acceptance-criteria tracking protocol (preserve text) permits only the checkbox change. The criterion meaning is unchanged. | When the spec is next edited, move the evidence path to the plan or the feature audit. Not blocking. | Criterion text belongs to planning agents. | `spec.md` line 137 |
| Minor | `pyproject.toml` | line 6 | (carried forward) Root project name changed from `drm-copilot` to `drm-harness` (ED-10). Existing virtual environments keep stale console-script entries until `poetry sync`. | Record the `env -u VIRTUAL_ENV poetry sync` step in the epic runbook (#1255 scope). Not a branch fix. | Stale entry points can hide the rename. | `evidence/other/poetry-install.post.2026-12-06T09-05.md` |
| Info | `tests/scripts/dev_tools/test_host_environment_contracts.py` | `test_development_node_workflow_matches_host_baseline[_drm-harness-extension-tests.yml]` | The node fails with `FileNotFoundError` because the residual-surface workflow file still carries its pre-rename name `_drm-copilot-extension-tests.yml`. The pre-rename token is in the file name, not the file content. This review accepts it as a pre-rename token under the owner rule. | None in this child; the residual surface renames the file. | The parameter value was swept by this child; the data file is owned by `residual`. | `ls .github/workflows` shows only `_drm-copilot-extension-tests.yml`; surface map `residual` |
| Info | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/scope-check.2026-12-06T14-46.md` | Output Summary | The scope check names `88146674a` as HEAD; the reviewed head is `f68a2c3a1`. The two later commits add feature-folder files only, so the scope result holds. | None. | Recorded so that later readers do not take the scope check as stale. | `git diff --stat 88146674a f68a2c3a1` |
| Info | `scripts/dev_tools/check_quality_tiers.py` inputs | n/a | (D-R2) On the synced head the tier check exits 0 with no QT008 finding. It stays recorded as an epic-level residual. | None in this child. | Not this item's defect. | `evidence/other/executor-decisions.2026-12-06T13-57.md` |

No covered file in the branch diff is at or above 700 logical lines (largest: `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`, 676), so no file-size Warning applies. `config/file-size-baseline.json` is unchanged.

Resolved since the prior review:
- **F3** (integration-sync conflicts): both conflicts resolved to the ours side; merge commit has two parents; no other hand edit (remerge diff lists only the two conflicted paths).
- **F1** (per-file coverage): `scripts/dev_tools/skill_bundle_contract_cli.py` 93.10% line / 77.27% branch and `scripts/dev_tools/generate_codex_agent_variants.py` 95.28% / 90.91% in the final full-suite gate run, recomputed by this review from the run's JSON report.

---

## Implementation Audit

### Python implementation audit

#### What changed well

- The conflict resolution removed markers only. `scripts/dev_tools/codex_native_converter/README.md` names `drmHarnessExtension.runCodexNativeConverter`, which matches the command registered by the integration branch's `extensions/drm-harness/package.json`. The test mount list keeps the `/workspaces/drm-harness` targets that this child's sweep produced.
- The executor did not add tests or hand-edit swept constants for F1; it measured first and found both files above thresholds once the base carried `extensions/drm-harness/**`, as the inputs prescribed.
- The cycle classified every failing node by the owner rule and recorded the classification twice (sync check and final run), with identical sets.

#### Typing and API notes

- No Python code changed in the cycle. Public import name and entry points unchanged since the prior review.

#### Error handling and logging

- No error-handling code changed.

---

## Test Quality Audit

No test was added or changed in substance in the cycle; the resolved test node keeps the ours list. The final full suite ran once under `pytest -n auto` with no deselection.

### Reviewed test and QA artifacts

- `evidence/qa-gates/phase-gate.P1.2026-12-06T14-20.md`, `phase-gate.P2.2026-12-06T14-37.md`: cycle gates.
- `evidence/other/f1-coverage.2026-12-06T14-33.md`: F1 selection run, 31 passed, both files above thresholds.
- `evidence/qa-gates/final-qc-pytest.2026-12-06T14-43.md`: 17152 cases, 21 failures; this review re-read its JUnit and JSON reports.
- `evidence/qa-gates/coverage-comparison.2026-12-06T14-44.md`: 0 drops of 368 files.
- `evidence/other/pending-integration.2026-12-06T14-12.md`, `pending-integration.2026-12-06T14-44.md`: 21 nodes; verified node by node in the policy audit section 8.

### Quality assessment prompts

- **Determinism:** the same 21 nodes fail in the sync check and the final run; each failure is data-driven.
- **Isolation:** unchanged.
- **Speed:** full suite 185.39 s.
- **Diagnostics:** each failure message shows the expected `drm-harness` value and the actual pre-rename value.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Diff carries renamed identifiers, lock metadata, and Markdown evidence. |
| No unsafe subprocess or command construction | ✅ PASS | No code authored in the cycle. |
| Input validation at boundaries | ✅ PASS | Unchanged. |
| Error handling remains explicit | ✅ PASS | Unchanged. |
| Configuration / path handling is safe | ✅ PASS | Module-level constants naming `extensions/drm-harness/**` now resolve on the synced base; evidence records scratch as `SCRATCH` and contains no absolute path. |

---

## Research Log

No external research was required.

---

## Verdict

F3 and F1 are resolved. No blocking finding remains. The 21 full-suite failures are verified as pending integration and do not block the child under `child_ci: integration_only`. Two Minor findings are carried forward as non-blocking.
