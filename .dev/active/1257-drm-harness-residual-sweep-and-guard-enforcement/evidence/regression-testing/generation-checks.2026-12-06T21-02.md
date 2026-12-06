# Generation Checks [P2-T2]

Timestamp: 2026-12-06T21-02
Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.build_discovery_runtime --check; sh SCRATCH/issue-1257-harness-check.sh (scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check); git status --porcelain
EXIT_CODE: 0
Output Summary: Stage mode not required: the greatest dry-run report (rename-dry-run.2026-12-06T20-44.md) lists no path under `schemas/discovery` or `.dev/discovery/templates` in `## Files` or `## Path Renames`. Discovery check mode exit 0 (`build_manifest_changed: false`, `changed_paths: []`). Generator `-Check` exit 0 with `harness-generation: no drift`. `git status --porcelain` empty. No commit was needed.

## Steps

| Step | Exit code | Result |
| --- | --- | --- |
| Discovery build check mode (`--check`) | 0 | staged resources, manifest, and build identity match their sources; `changed_paths` empty |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | `harness-generation: no drift` |
| `git status --porcelain` | 0 | empty |

## Note

The first check-mode run exited 1 with `ValueError: Unexpected package member` from `select_build_paths`. The cause was four leftover pytest assertion-rewrite temporary files (`*.pyc.<pid>`) under the gitignored `packages/discovery-runtime/src/drm_harness_discovery/analyzer/__pycache__/`, written by the Phase 0 parallel pytest run. They are untracked local artifacts, not tree content; they were removed and the check re-run (exit 0). Tests asserting this task: `tests/scripts/dev_tools/test_build_discovery_runtime.py` and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` (both unchanged), run in the Phase 2 gate.
