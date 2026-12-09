# Remediation Inputs (Issue #1251), feature review 2026-12-06T09-40

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate

**Entry timestamp:** 2026-12-06T09-40
**Feature folder:** `.dev/active/1251-drm-harness-python-discovery-runtime`
**Base branch:** `origin/epic/drm-harness-rename-integration` (merge base `e866c466fe6eab1524b2ce60a8773a327213a9ba`)
**Head reviewed:** `d5e4e3d7a64ef79f450003d82f395a667b13e426` on `feature/drm-harness-python-discovery-runtime-1251`
**Work mode:** `full-feature`; AC sources are `spec.md` and `user-story.md` (21 of 25 met; spec S5 PARTIAL; spec S14, S15 and user story U10 pending integration CI)
**Finding count:** 2 (autonomous: 1, awaiting_ci: 1)
**Target remediation plan:** `.dev/active/1251-drm-harness-python-discovery-runtime/remediation-plan.2026-12-06T09-40.md` (template copy; to be authored by `atomic-planner`, scoped to F2 only)
**Audit artifacts:**
- `.dev/active/1251-drm-harness-python-discovery-runtime/policy-audit.2026-12-06T09-40.md`
- `.dev/active/1251-drm-harness-python-discovery-runtime/code-review.2026-12-06T09-40.md`
- `.dev/active/1251-drm-harness-python-discovery-runtime/feature-audit.2026-12-06T09-40.md`

Path note: the path is full because F1 is not `autonomous`, which rules out the light path. The remediation cycle covers F2 only and is proportionate: it changes no acceptance criterion, no public interface, and no file outside the branch diff (`poetry.lock` is already in it). F1 is carried forward unchanged.

## Findings

### F1 - Two modified Python files below the modified-file coverage thresholds

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: The figures resolve only in the CI workflow named CI on the epic integration pull request into main (quality-checks jobs, step Enforce Python coverage thresholds, with per-file coverage), after the extension child (handoff H-1) and the harness child (handoff H-3) create extensions/drm-harness; orchestrator decision OD-2 assigns the judgement to that run, and no change inside the python surface can raise the figures without a hand edit of swept content or an edit of another surface.
Finding-Scope: contained

Files: `scripts/dev_tools/skill_bundle_contract_cli.py` (line 42, `BUNDLE_ROOT`), `scripts/dev_tools/generate_codex_agent_variants.py` (line 26, inside `BUNDLE_ROOT`).

Current state: in the single final-QC gate run (`evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md`), `skill_bundle_contract_cli.py` is at 51.72% lines and 18.18% branches (baseline 93.10% / 77.27%), and `generate_codex_agent_variants.py` is at 76.38% lines and 47.73% branches (baseline 95.28% / 90.91%); thresholds are 85% line and 75% branch. Each file's diff is a one-line token rewrite of a module-level path constant that still executes on import, so there is no regression on the changed lines. The drop comes from the covering tests (`test_skill_bundle_contract_cli.py`, `test_skill_bundle_contract_repo.py`, `test_generate_codex_agent_variants.py`), which read `extensions/drm-harness/**`, a path that does not exist until the extension child merges.

Action: none in this child. Re-measure per-file coverage of both files on the integration pull request. Do not hand-edit the swept constants, add a coverage exclusion, or edit tests owned by other surfaces.

Process note for the orchestrator: the awaited run cannot start until this child merges into the integration branch, and under `review_mode: concurrent` the merge gate requires a `PASS` review at the current head. Resolving that ordering is an epic-level matter for the epic orchestrator; this review records the finding and its class only.

### F2 - poetry.lock diff exceeds the spec S5 limit

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The lock can be regenerated on this branch with the Poetry version recorded in the base lock header and checked with the CI-pinned Poetry; no external system, CI result, or owner decision is needed.
Finding-Scope: contained

Files: `poetry.lock`.

Current state: `git diff -U0 e866c466f..HEAD -- poetry.lock` shows, besides the permitted name (line 599), `python-versions` (line 603), and content-hash lines, a generator-header change (Poetry 2.3.2 to 2.5.1), reordered marker lists for `numpy` and `typing-extensions`, and respelled constraints for `protobuf` and `gast`. No package version or file hash changed. The base lock was written by Poetry 2.3.2 and passed `poetry check --lock` under the CI-pinned Poetry 2.5.1 (`.github/workflows/_quality-checks.yml` line 44).

Fix:
1. Restore `poetry.lock` to its merge-base content with git (`git checkout e866c466fe6eab1524b2ce60a8773a327213a9ba -- poetry.lock`), so the only input is the swept `pyproject.toml`.
2. Run `poetry lock` without `--regenerate` using Poetry 2.3.2 (for example `pipx run --spec poetry==2.3.2 poetry lock`, with `VIRTUAL_ENV` unset and the worktree's in-project environment), so that no hand edit occurs.
3. Confirm `git diff -U0 e866c466f -- poetry.lock` lists only the name line, the `python-versions` line, and the content-hash line.
4. Run `env -u VIRTUAL_ENV poetry check --lock` with the CI-pinned Poetry 2.5.1; it must exit 0. Run `env -u VIRTUAL_ENV poetry install` and confirm `dev.discovery.init --help` exits 0.
5. If Poetry 2.3.2 cannot be installed or does not produce the limited diff, stop and record the outcome as evidence; do not hand-edit the lock.
6. After verification, check off spec S5 in `spec.md` with the evidence path.

Verification: an evidence file `evidence/other/poetry-lock.<timestamp>.md` with the four required fields recording the diff and both exit codes; a remediation gate that re-runs `poetry check --lock` and selection S is sufficient, because no Python source changes.

## Accepted non-blocking deviations (no action)

- 342 full-suite node ids failing outside selection S: pending integration CI under spec D-E and OD-1 (criteria S14, S15, U10 stay unchecked).
- Root project rename `drm-copilot` to `drm-harness` (ED-10) and the stale-distribution note (ED-11): recorded as Minor in the code review for the runbook child; no branch change.

## Do not do

- Do not hand-edit `poetry.lock` or any swept file; do not run `poetry lock --regenerate`.
- Do not change any path outside the python surface, any test owned by another surface, any hook, validator, CI workflow, or generated harness file.
- Do not add new Python code, a coverage exclusion, or a lowered threshold.
- Do not run the full test suite; use the selection through the launcher with `pytest -n auto` only (no serial, single-process, shuffled, or reversed runs).
- Write evidence only under `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/<kind>/`, append-only, with clock-read timestamps and no absolute paths; do not modify or delete existing evidence files.
