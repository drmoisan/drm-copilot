# Code Review: Python discovery runtime rename to drm_harness_discovery (#1251)

---

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1251-drm-harness-python-discovery-runtime`
**Feature Folder Selection Rule:** the only active feature folder changed on the branch; its suffix matches issue 1251 in the branch name
**Base Branch:** `origin/epic/drm-harness-rename-integration` (merge base `e866c466fe6eab1524b2ce60a8773a327213a9ba`)
**Head Branch:** `feature/drm-harness-python-discovery-runtime-1251` (reviewed head `dfc81a6c554c4a5f70d55623f419391159c42a7d`)
**Review Type:** Re-audit after remediation cycle 1

---

## Executive Summary

The branch carries out the python-surface part of epic #1249 owner decision D1: one tool-driven sweep renames `drm_copilot_discovery` to `drm_harness_discovery`, Poetry regenerates the lock, the build module regenerates the manifest, and a marker enables the python surface guard. Remediation cycle 1 changed only `poetry.lock` outside the feature folder. The lock was restored to its merge-base content (`92f695f6f`) and regenerated with Poetry 2.3.2 without `--regenerate` (`2ca2423c2`). The diff from the merge base is now the name line, the package `python-versions` line, and the content-hash line, and `poetry check --lock` under the CI-pinned Poetry 2.5.1 exits 0, as this review confirmed by re-running it.

**What changed in this cycle:**
`poetry.lock` (6 lines in, 6 lines out against the prior head), the S5 checkbox of `spec.md`, the remediation plan, and 18 new evidence files. No Python, JSON, or TOML file changed.

**Top 3 risks:**
1. `scripts/dev_tools/skill_bundle_contract_cli.py` and `scripts/dev_tools/generate_codex_agent_variants.py` still point at `extensions/drm-harness/**`, which is absent until the extension child merges. Their per-file coverage stays below the thresholds (F1, carried forward, `awaiting_ci`), and the Codex profile `--check` contract stage fails for the same cause (D-R1).
2. The awaited integration CI run needs this child merged, while the concurrent-review merge gate needs a `PASS` review, so the wait is circular at the child level.
3. Existing developer virtual environments need `poetry sync` after the root project rename (ED-11, carried forward).

**PR readiness recommendation:** **Awaiting CI**. No autonomous fix remains. F1 resolves only on the integration pull request.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `scripts/dev_tools/skill_bundle_contract_cli.py`, `scripts/dev_tools/generate_codex_agent_variants.py` | line 42; line 26 | (F1, carried forward) Modified-file coverage is below the 85% line and 75% branch thresholds in the single final-QC gate run: 51.72% / 18.18% and 76.38% / 47.73% (baseline 93.10% / 77.27% and 95.28% / 90.91%). The changed line in each file is a module-level path constant that still executes. The drop comes from covering tests that read `extensions/drm-harness/**`. | Keep the sweep as it is; the spec prohibits a hand edit and an edit of another surface. Re-measure per-file coverage on the integration pull request after the extension (H-1) and harness (H-3) children merge (OD-2). The epic orchestrator resolves the circular merge-gate ordering. | The coverage policy applies to every modified file. The deferral is part of the design (spec D-E, OD-2), but at this head the figures are below the thresholds. The integration branch has not advanced since the merge base, so a sync cannot help. | `evidence/qa-gates/coverage-comparison.2026-12-06T09-28.md`; `git fetch` shows `origin/epic/drm-harness-rename-integration` at `e866c466f` |
| Minor | `.dev/active/1251-drm-harness-python-discovery-runtime/spec.md` | `## Acceptance Criteria`, S5 | The S5 check-off appended ` Evidence: \`evidence/other/poetry-lock.remediation.2026-12-06T09-57.md\`.` to the criterion line. The acceptance-criteria tracking protocol (rule 3, preserve text) permits only the `- [ ]` to `- [x]` change. The criterion's meaning is unchanged. | When the spec is next edited, remove the appended sentence and record the evidence path in the plan or the feature audit instead. Not blocking. | Criterion text is authored by planning agents; appended text can drift from the evidence. | `git diff e866c466f HEAD -- .dev/active/1251-drm-harness-python-discovery-runtime/spec.md` |
| Minor | `pyproject.toml` | line 6 | (carried forward) The root project name changed from `drm-copilot` to `drm-harness` (ED-10). `poetry install` leaves the old root distribution and `drm-copilot-discovery` in existing virtual environments with stale console-script entries. | Record in the epic runbook (#1255 scope) that existing environments run `env -u VIRTUAL_ENV poetry sync` after this child merges. Not a branch fix. | Stale console scripts can hide the rename from developers. | `evidence/other/poetry-install.post.2026-12-06T09-05.md`; ED-11 |
| Info | `scripts/dev_tools/check_quality_tiers.py` inputs | n/a | (D-R2) The tier classification contract stage exits 1 with 3 QT008 findings for directories under `extensions/drm-copilot/resources/`. `quality-tiers.yml`, the checker, and the three directories have no diff from the merge base, so the findings predate this branch. | None in this child. The epic orchestrator routes it as a defect unrelated to this item. | The branch neither introduces nor touches the inputs. | `evidence/other/executor-decisions.2026-12-06T09-58.md`; `git diff --stat e866c466f HEAD -- <inputs>` empty |
| Info | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/remediation-gate.2026-12-06T10-03.md` | Command line | The remediation gate's pytest selection (6830 tests) omits `tests/schemas/discovery/**`, which selection S of the P1 gate included (8171 total with Pester). | None. No Python or schema file changed in the cycle, so no figure depends on the omission. | Recorded so that a later gate does not treat 6830 as the S count. | gate file; `phase-gate.P1.2026-12-06T09-17.md` |
| Info | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/` | n/a | (carried forward) 342 full-suite node ids fail outside selection S, all tied to paths that sibling children create (OD-1). | None in this child; verified on the integration pull request (spec S14, S15, U10). | Designed transient state under `child_ci: integration_only` (spec D-E). | `evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md` |

No covered file in the branch diff is at or above 700 logical lines (largest: `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`, 676), so no file-size Warning applies.

Resolved since the prior review: F2 (`poetry.lock` diff beyond spec S5). `git diff -U0 e866c466f..HEAD -- poetry.lock` holds only lines 599 (`name`), 603 (`python-versions`), and 3627 (`content-hash`). The header reads `@generated by Poetry 2.3.2`, and `env -u VIRTUAL_ENV poetry check --lock` exits 0 under Poetry 2.5.1.

---

## Implementation Audit

### Python implementation audit

#### What changed well

- The lock remediation followed the inputs exactly: it restored the base lock with git, regenerated with the generator version recorded in the base header, made no hand edit, and checked the result with the CI-pinned Poetry. The executor recorded the route deviation (`uvx` in place of the absent `pipx`).
- The scope check confirms that `poetry.lock` is the only path outside the feature folder that the cycle changed, and that no new path entered the branch diff.
- Existing evidence files were not modified; the cycle only appended new ones.

#### Typing and API notes

- No Python code changed in the cycle. The public import name and the entry points are unchanged since the prior review.

#### Error handling and logging

- No error-handling code changed.

---

## Test Quality Audit

No test was added or changed in the cycle. The remediation gate ran the pytest selection in one parallel coverage-mode run (6830 passed, 0 failed). The P1 phase gate of the cycle had an empty unit union, because `poetry.lock` is read by no unit test.

### Reviewed test and QA artifacts

- `evidence/qa-gates/phase-gate.P1.2026-12-06T09-58.md`: static stages clean; lock contract clean; two contract stages exit 1 with classification D-R1 and D-R2.
- `evidence/qa-gates/remediation-gate.2026-12-06T10-03.md`: static stages clean; unit stage 6830 pass.
- `evidence/qa-gates/scope-check-remediation.2026-12-06T10-04.md`: no new path outside the feature folder.
- `evidence/qa-gates/self-review.2026-12-06T10-05.md`: 0 FAIL rows.
- `evidence/other/poetry-lock.remediation.2026-12-06T09-55.md` to `09-57.md`: restore, regeneration, diff limit, check, install, entry point.

### Quality assessment prompts

- **Determinism:** unchanged; the failures are path-dependent, not flaky.
- **Isolation:** unchanged.
- **Speed:** remediation gate 124.59 s in coverage mode.
- **Diagnostics:** contract-stage failures are recorded with their cause and are not hidden behind the gate verdict.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | The cycle diff holds lock metadata lines, a checkbox, and Markdown evidence. |
| No unsafe subprocess or command construction | ✅ PASS | No code changed. |
| Input validation at boundaries | ✅ PASS | Unchanged. |
| Error handling remains explicit | ✅ PASS | Unchanged. |
| Configuration / path handling is safe | ⚠️ PARTIAL | Two module-level path constants name `extensions/drm-harness/**`, which does not exist at this head (transient, owned by H-1; F1). |

---

## Research Log

No external research was required. The Poetry version facts come from the lock header at the merge base and at the head.

---

## Verdict

F2 is resolved, and the lock diff now meets spec S5. One blocking finding remains: F1 (two modified files below the coverage thresholds), classified `awaiting_ci`. No change on this branch can resolve it; the integration pull request run resolves it after the extension and harness children merge. The branch awaits CI. The epic orchestrator has to decide how to order the child merge against the awaited run.
