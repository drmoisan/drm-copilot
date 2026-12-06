# Remediation Gate (Remediation Cycle 1, F2) [P2-T1]

Timestamp: 2026-12-06T10-03
Command: env -u VIRTUAL_ENV sh SCRATCH/issue-1251-gate.sh (stages 1 to 3 and 6); env -u VIRTUAL_ENV sh SCRATCH/issue-1251-remediation-s.sh (stage 5: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/discovery_runtime tests/scripts/dev_tools/discovery tests/scripts/dev_tools/test_build_discovery_runtime.py tests/scripts/dev_tools/test_build_discovery_runtime_io.py tests/scripts/dev_tools/test_discovery_build_identity.py tests/scripts/dev_tools/test_validate_discovery_artifacts_dispatch.py tests/scripts/dev_tools/test_validate_discovery_schema_artifacts.py tests/scripts/dev_tools/test_acceptance_generation_projection.py tests/scripts/dev_tools/test_pyright_config_alignment.py --ignore=tests/scripts/dev_tools/test_discovery_documentation_contracts.py --cov=drm_harness_discovery --cov=scripts.dev_tools --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1251-remediation-coverage.json --junitxml=SCRATCH/issue-1251-remediation-junit.xml`, which the launcher runs as one `pytest -n auto` run)
EXIT_CODE: 0
Output Summary: stages 1 to 3 clean; lock contract stage clean; unit stage 6830 passed, 0 failed (JUnit); two contract stages exit 1 for causes outside this cycle (D-R1, D-R2 in `evidence/other/executor-decisions.2026-12-06T09-58.md`).

Union and rule: the union of the cycle's task-check selections is empty (only `poetry.lock`, `spec.md`, the plan, and Markdown evidence changed). The plan fixes the unit stage as selection S of `plan.2026-11-28T21-23.md` (`## Conventions and Decisions`), with `test_discovery_documentation_contracts.py` ignored entirely, in coverage mode.

| Stage | Command | Exit | Findings |
|---|---|---|---|
| 1 Format | `env -u VIRTUAL_ENV poetry run black --check packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools` | 0 | 0 (`992 files would be left unchanged.`) |
| 2 Lint | `env -u VIRTUAL_ENV poetry run ruff check --no-fix <same paths>` | 0 | 0 (`All checks passed!`) |
| 3 Type check | `env -u VIRTUAL_ENV poetry run pyright <same paths>` | 0 | 0 (`0 errors, 0 warnings, 0 informations`) |
| 4 Architecture | none defined for Python | n/a | n/a |
| 5 Unit (selection S, coverage) | launcher `pytest` as in Command | 0 | JUnit `tests="6830" failures="0" errors="0" skipped="0"`; `6830 passed in 124.59s` |
| 6 Contract: lock sync | `env -u VIRTUAL_ENV poetry check --lock`; `git diff --exit-code poetry.lock` | 0; 0 | 0 stale-lock messages |
| 6 Contract: Codex profiles | `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 1 | missing `extensions/drm-harness/` tree (D-R1; pending integration CI, same class as F1) |
| 6 Contract: tiers | `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.check_quality_tiers` | 1 | 3 QT008, inputs identical to the merge base (D-R2; pre-existing) |

- Coverage: the run's TOTAL row over `drm_harness_discovery` and `scripts.dev_tools` is 34223 statements, 17055 missed, 12866 branches, 104 partial, 50% (`scripts.dev_tools` holds many modules outside selection S, so the total is not a threshold figure).
- Per-file coverage of changed files: none changed. This cycle changed no production or test file (only `poetry.lock`, `spec.md`, the plan, and Markdown evidence), so no per-file figure can move. The F1 figures are not re-judged here; F1 stays awaiting_ci.
- Phase 0 baseline (cited, not re-run): `evidence/baseline/pytest-baseline.2026-12-06T08-42.md`.
- `git status --porcelain` before and after every stage: empty (no rewrite, no auto-fix).
- Result: one clean pass for every stage this cycle can affect. The recorded EXIT_CODE 0 is the gate verdict for this cycle's changes; the two exit-1 contract stages are listed with their classification and are not hidden.
