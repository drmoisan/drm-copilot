# Build Manifest Regeneration (P1-T8)

Timestamp: 2026-12-06T09-06
Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.build_discovery_runtime --stage-only; then the same module with --check (both through SCRATCH/issue-1251-build.sh); git diff -M --name-status <merge base> limited to the old and new _resources paths, and git status --porcelain (SCRATCH/issue-1251-p1t8.sh)
EXIT_CODE: 0
Output Summary: first attempt of `--stage-only` exited 1 with `ValueError: Unexpected package member`: an ignored pytest assertion-rewrite temp file (`analyzer/__pycache__/test_references.cpython-313-pytest-9.0.2.pyc.40972`, left by the P1-T4 selection run) sat in the package directory. That one ignored file was removed (no tracked file involved), then `--stage-only` exit 0 and `--check` exit 0. All 43 `_resources` rows of the merge-base diff are `R100` (0 other rows), 0 untracked paths under `_resources`, and `git status --porcelain` lists only ` M packages/discovery-runtime/src/drm_harness_discovery/_build_manifest.json` (1 line changed). Task check: selection S (one parallel pytest -n auto run through the launcher), 8171 passed, 0 failed.
Written: 2026-12-06T09-07

Changed-behavior tests: `test_build_discovery_runtime.py::test_stage_then_check_is_idempotent_and_reports_closure`, `test_build_discovery_runtime_io.py`, and `test_discovery_build_identity.py` use in-memory file systems and are unchanged; they pass in S. No test pins the manifest digest.
