# Code Review: Python discovery runtime rename to drm_harness_discovery (#1251)

---

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1251-drm-harness-python-discovery-runtime`
**Feature Folder Selection Rule:** the only active feature folder changed on the branch; its suffix matches issue 1251 in the branch name
**Base Branch:** `origin/epic/drm-harness-rename-integration` (merge base `e866c466fe6eab1524b2ce60a8773a327213a9ba`)
**Head Branch:** `feature/drm-harness-python-discovery-runtime-1251` (reviewed head `d5e4e3d7a64ef79f450003d82f395a667b13e426`)
**Review Type:** Initial review

---

## Executive Summary

The branch performs the python-surface part of epic #1249 owner decision D1. One `-Surface python -Apply` run of `scripts/product-rename/Invoke-ProductRename.ps1` moved `packages/discovery-runtime/src/drm_copilot_discovery` to `drm_harness_discovery` and rewrote every mapping token in the python surface; Poetry regenerated `poetry.lock`; the existing build module regenerated `_build_manifest.json`; and the hand-authored marker `scripts/product-rename/enforced/python.json` enables the guard for the surface. The diff has 584 name-status rows: 184 renames, 368 modifications, 31 added evidence files, the marker, and the manifest pair (`D` plus `A`, because its single line changed).

**What changed:**
Every `.py` row has equal added and deleted counts, consistent with token substitution. Entry points in both `pyproject.toml` files target `drm_harness_discovery.cli`; the package name and the root path-dependency key are `drm-harness-discovery`; the root project name became `drm-harness` (ED-10, a mapping match inside the surface). The D-A identifiers have equal counts at the merge base and head. `_resources/**` are 43 `R100` renames. No path outside the surface defined by `rename-surfaces.json` changed.

**Top 3 risks:**
1. At the reviewed head, `scripts/dev_tools/skill_bundle_contract_cli.py` and `scripts/dev_tools/generate_codex_agent_variants.py` point at `extensions/drm-harness/**`, which does not exist until the extension child merges; their covering tests fail and their per-file coverage is below threshold (F1).
2. The `poetry.lock` diff includes Poetry 2.5.1 serialization changes beyond the spec S5 limit (F2).
3. Existing developer virtual environments keep the old `drm-copilot` and `drm-copilot-discovery` distributions after `poetry install`; `poetry sync` is required (ED-11).

**PR readiness recommendation:** **Needs Revision** — F2 has an autonomous fix; F1 resolves only on the integration pull request after sibling children merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `scripts/dev_tools/skill_bundle_contract_cli.py`, `scripts/dev_tools/generate_codex_agent_variants.py` | line 42; line 26 | Modified-file coverage below the 85% line and 75% branch thresholds in the single final-QC gate run: 51.72% / 18.18% and 76.38% / 47.73% (baseline 93.10% / 77.27% and 95.28% / 90.91%). The changed line in each is a module-level path constant that still executes; the drop is caused by covering tests that read `extensions/drm-harness/**`. | Keep the sweep as is (a hand edit or an edit of another surface is prohibited). Re-measure per-file coverage on the integration pull request after the extension (H-1) and harness (H-3) children merge, as OD-2 records. | The coverage policy applies to every modified file; the deferral is designed (spec D-E, OD-2) but the figure at this head is below the threshold. | `evidence/qa-gates/coverage-comparison.2026-12-06T09-28.md`; `git diff -U0 <merge base>..HEAD -- <file>` |
| Blocker | `poetry.lock` | lines 1, 1469-1475, 1773-1775, 3211, 3263 | Spec S5 limits the lock diff to the package name, content hash, and `python-versions`; the diff also changes the generator header (2.3.2 to 2.5.1), reorders the `numpy` and `typing-extensions` marker lists, and respells the `protobuf` and `gast` constraints. No package version or file hash changed. | Regenerate the lock with Poetry 2.3.2 (the generator recorded in the base lock header) using `poetry lock` without `--regenerate`, confirm the diff is limited to lines 599, 603, and the content hash, then run `env -u VIRTUAL_ENV poetry check --lock` with the CI-pinned Poetry 2.5.1. | The base lock was written by 2.3.2 and CI's 2.5.1 `poetry check --lock` accepted it, so the narrower diff remains acceptable to CI and meets S5 as written. OD-3's premise that an older Poetry diverges from CI is not supported by the base branch history. | `git diff -U0 <merge base>..HEAD -- poetry.lock`; `.github/workflows/_quality-checks.yml` line 44 (`version: 2.5.1`); `evidence/other/executor-decisions.2026-12-06T09-03.md` ED-9 |
| Minor | `pyproject.toml` | line 6 | The root project name changed from `drm-copilot` to `drm-harness` (ED-10). `poetry install` leaves the old root distribution and `drm-copilot-discovery` installed with stale console-script entries in any existing virtual environment; the executor needed `poetry sync`. | Record in the epic runbook (#1255 scope) that existing environments run `env -u VIRTUAL_ENV poetry sync` after this child merges. Not a branch fix. | Stale console scripts can mask the rename for developers. CI builds a new environment because the lock hash changed. | `evidence/other/poetry-install.post.2026-12-06T09-05.md`; ED-11 |
| Info | `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` | line 221 | The file still names `packages/discovery-runtime/src/drm_copilot_discovery/service_contracts.py`, so `test_gateway_operations_and_modes_match_the_service_contract` fails. The file is assigned to the extension surface by `rename-surfaces.json` and is owned by the extension child (#1256 plan item X-12). | None in this child. | Ownership is recorded; the transient failure is pending integration CI. | `scripts/product-rename/rename-surfaces.json` python `exclude`; `.dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md` |
| Info | `scripts/dev_tools/orchestration_handoff_contract_support.py` | n/a | Spec decision D-D expected `SERVER_ALIASES` to follow the sweep, but the delivered surface data excludes the file, so it is unchanged. | None in this child; the owning surface handles it. | The tool data supersedes the spec expectation; no criterion depends on it. | `rename-surfaces.json` python `exclude`; file absent from the branch diff |
| Info | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/` | n/a | 342 full-suite node ids fail outside selection S (327 by the listed-token rule, 15 by OD-1). OD-1 was checked: each of the 6 affected test files has a non-zero `drm-harness`/`drm_harness` count written by the sweep and a zero count at the merge base. | None in this child; verified on the integration pull request (spec S14, S15, U10). | Designed transient state under `child_ci: integration_only` (spec D-E). | `evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md`; `evidence/other/executor-decisions.2026-12-06T09-28.md` |

No covered file in the branch diff is at or above 700 logical lines, so no file-size Warning applies.

---

## Implementation Audit

### Python implementation audit

#### What changed well

- The sweep was produced by the tool in one apply run; the dry-run report was reviewed before the apply, and every changed path maps to the apply report (P1-T5 (d)).
- Stale-state risks were handled: `__pycache__` removal before the apply, file-system check of the old directory, removal of a stray pytest temp file before the manifest build, and `poetry sync` for stale distributions.
- D-A identifiers are preserved by protected spans; base and head counts are equal for all four.

#### Typing and API notes

- No new public Python API surface was added. The import name and the gateway module path change as the spec defines; console-script names are unchanged.

#### Error handling and logging

- No error-handling code changed. `build_identity` validates the swept package name against `packages/discovery-runtime/pyproject.toml`; `--check` exit 0.

---

## Test Quality Audit

No test was added or changed beyond token rewrites. Selection S (8171 tests) passed in one parallel run at the P1 gate; Pester `tests/scripts/product-rename` (457 tests) passed with the marker in place. The full final-QC run shows 342 failing node ids, all outside S and all tied to paths created by sibling children.

### Reviewed test and QA artifacts

- `evidence/qa-gates/phase-gate.P1.2026-12-06T09-17.md` — static, unit (S and Pester), and build contract stages in one clean pass.
- `evidence/qa-gates/final-qc-python-static.2026-12-06T09-18.md` — Black, Ruff, Pyright 0 findings, equal to baseline.
- `evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md` — full suite exit 1; per-file coverage table.
- `evidence/qa-gates/coverage-comparison.2026-12-06T09-28.md` — per-file comparison and failure classification under OD-1 and OD-2.
- `evidence/other/post-apply-verification.2026-12-06T09-01.md` — old directory absent; D-A identifiers intact; apply report covers the diff.

### Quality assessment prompts

- **Determinism:** baseline full suite had 0 failures; new failures are path-dependent, not flaky.
- **Isolation:** unchanged.
- **Speed:** S 44.16 s; full suite 174.70 s.
- **Diagnostics:** 15 failures assert counts or empty lists and carry no token; OD-1 classifies them by file content.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Token rewrites only; marker contains two keys. |
| No unsafe subprocess or command construction | ✅ PASS | No command construction changed. |
| Input validation at boundaries | ✅ PASS | Unchanged. |
| Error handling remains explicit | ✅ PASS | Unchanged. |
| Configuration / path handling is safe | ⚠️ PARTIAL | Two module-level path constants name `extensions/drm-harness/**`, which does not exist at this head (transient, owned by H-1). |

---

## Research Log

No external research was required. Poetry version facts were read from the lock header at the merge base and from `.github/workflows/_quality-checks.yml`.

---

## Verdict

The sweep itself is mechanical, tool-produced, and within the surface. Two blocking findings remain. F2 (lock diff beyond spec S5) has an autonomous fix: regenerate the lock with Poetry 2.3.2 and confirm `poetry check --lock` under 2.5.1. F1 (two modified files below the coverage thresholds) cannot be fixed inside this child and resolves on the integration pull request after the extension and harness children merge. The branch needs revision for F2; F1 is carried as a wait finding.
