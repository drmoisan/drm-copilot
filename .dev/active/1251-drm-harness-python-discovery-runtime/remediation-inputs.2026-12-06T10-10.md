# Remediation Inputs (Issue #1251), feature review 2026-12-06T10-10

Review-Verdict: AWAITING_CI
Remediation-Path: full

**Entry timestamp:** 2026-12-06T10-10
**Feature folder:** `.dev/active/1251-drm-harness-python-discovery-runtime`
**Base branch:** `origin/epic/drm-harness-rename-integration` (merge base `e866c466fe6eab1524b2ce60a8773a327213a9ba`; unchanged after `git fetch` at review time)
**Head reviewed:** `dfc81a6c554c4a5f70d55623f419391159c42a7d` on `feature/drm-harness-python-discovery-runtime-1251`
**Review type:** re-audit after remediation cycle 1
**Work mode:** `full-feature`; AC sources are `spec.md` and `user-story.md` (22 of 25 met; spec S14, S15 and user story U10 pending integration CI)
**Finding count:** 1 (awaiting_ci: 1)
**Target remediation plan:** none. No finding is `autonomous`, so this review triggers no remediation handoff and creates no plan target.
**Audit artifacts:**
- `.dev/active/1251-drm-harness-python-discovery-runtime/policy-audit.2026-12-06T10-10.md`
- `.dev/active/1251-drm-harness-python-discovery-runtime/code-review.2026-12-06T10-10.md`
- `.dev/active/1251-drm-harness-python-discovery-runtime/feature-audit.2026-12-06T10-10.md`

Path note: the path line reads `full` because the only finding is not `autonomous`, which rules out the light path. No remediation cycle is opened.

Prior-cycle status: F2 of `remediation-inputs.2026-12-06T09-40.md` (`poetry.lock` diff beyond spec S5) is resolved. The lock diff from the merge base is now the name, package `python-versions`, and content-hash lines only. `env -u VIRTUAL_ENV poetry check --lock` exits 0 under Poetry 2.5.1, and spec S5 is checked.

## Findings

### F1 - Two modified Python files below the modified-file coverage thresholds (carried forward)

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: The figures resolve only in the CI workflow named CI on the epic integration pull request into main (quality-checks jobs, step Enforce Python coverage thresholds, with per-file coverage), after the extension child (handoff H-1) and the harness child (handoff H-3) create extensions/drm-harness. The integration branch still sits at the merge base, so a sync cannot help. Orchestrator decision OD-2 assigns the judgement to that run, and no change inside the python surface can raise the figures without a hand edit of swept content or an edit of another surface.
Finding-Scope: contained

Files: `scripts/dev_tools/skill_bundle_contract_cli.py` (line 42, `BUNDLE_ROOT`), `scripts/dev_tools/generate_codex_agent_variants.py` (line 26, inside `BUNDLE_ROOT`).

Current state (unchanged by cycle 1, which changed no Python file): in the single final-QC gate run (`evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md`), `skill_bundle_contract_cli.py` is at 51.72% lines and 18.18% branches (baseline 93.10% / 77.27%). `generate_codex_agent_variants.py` is at 76.38% lines and 47.73% branches (baseline 95.28% / 90.91%). The thresholds are 85% line and 75% branch. The changed lines still execute on import, so the changed lines themselves have not regressed. The contract stage `generate_codex_agent_variants --check` fails for the same cause (D-R1 in `evidence/other/executor-decisions.2026-12-06T09-58.md`).

Action: none in this child. Re-measure per-file coverage of both files and re-run the Codex profile check on the integration pull request. Do not hand-edit the swept constants, add a coverage exclusion, or edit tests owned by other surfaces.

Process note for the epic orchestrator: the awaited run cannot start until this child merges into the integration branch, and under `review_mode: concurrent` the merge gate requires a `PASS` review at the current head. This ordering is circular at the child level, so the epic orchestrator has to resolve it. This review records only the finding and its class.

## Accepted non-blocking deviations (no action)

- 342 full-suite node ids failing outside selection S: pending integration CI under spec D-E and OD-1 (criteria S14, S15, U10 stay unchecked).
- D-R2: tier classification QT008 for three `extensions/drm-copilot/resources/` directories. The inputs have no diff from the merge base, so the findings predate the branch and are unrelated to this item. Route them at the epic level.
- Minor: the S5 check-off appended an evidence sentence to the criterion line in `spec.md`. Remove it at the next spec edit; no cycle is required.
- Root project rename `drm-copilot` to `drm-harness` (ED-10) and the stale-distribution note (ED-11): runbook child scope.

## Do not do

- Do not hand-edit `poetry.lock` or any swept file; do not run `poetry lock --regenerate`.
- Do not change any path outside the python surface, any test owned by another surface, any hook, validator, CI workflow, or generated harness file.
- Do not add new Python code, a coverage exclusion, or a lowered threshold.
- Do not run the full test suite outside the final QA loop; use launcher selections with `pytest -n auto` only.
- Write evidence only under `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/<kind>/`, append-only, with clock-read timestamps and no absolute paths.
