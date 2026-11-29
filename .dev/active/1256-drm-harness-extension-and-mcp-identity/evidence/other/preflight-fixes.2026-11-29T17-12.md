# Preflight Fixes

Timestamp: 2026-11-29T17-12
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md

## Fixes

1. [P2-T1] | incomplete derived list (D-18) | A D-18 search of the test tree for `jest.config.cjs` also matches `tests/scripts/claude-lib/blast-radius/BlastRadiusTokenShape.Tests.ps1`, `tests/scripts/dev_tools/test_blast_radius_extraction_rules.py`, `tests/scripts/dev_tools/test_blast_radius_token_shapes.py`, and the support file `tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Cases.ps1`. Each names the file only as an in-memory token or path fixture. Added them to the reader list with disposition `unchanged: hand-edited file not read`. No assertion changed.
2. [P1-T4] | test selection missing (D-18 consistency) | The task rewrites three lock files, which are non-test paths, but stated no test selection, while [P1-T5] takes the union of the [P1-T4] selection. Added the D-18 readers of the three lock files as its selection, recorded in the lock-regeneration artifact. This applies the plan's own D-18 rule.
3. [P2-T5] | union text narrower than D-18 | The parenthetical union listed only `extensions/drm-harness/test/` files plus two named files. Added the D-18 readers of the non-test paths each Phase 2 task creates or edits, as D-18 requires.
4. [P3-T5] | union text narrower than D-18 | The union named the D-18 readers of [P3-T3] and [P3-T4] only. Added the D-18 readers of [P3-T1] (`src/extension.ts`, the activation module, and `jest.legacy-identity-coverage.json`).
5. [P4-T2] | baseline comparison across the rename (Class B) | The Phase 0 baseline records pre-move `extensions/drm-copilot/` paths. Added that a file the diff records as a rename is compared with the baseline figures of its pre-rename path, so a moved file is not judged as a new file. The no-drop rule is unchanged.
6. Pre-Mortem `Mirror parity` | count correction | The X-10 pair `"extensions" / "drm-copilot"` occurs in eleven tracked files under `tests/scripts/dev_tools/` (ten tests and `typescript_twin_test_support.py`), not twelve. This now matches spec CC-g ("eleven tracked Python files").

## Validator Runs

- Branch CLI `scripts/dev_tools/validate_orchestration_artifacts.py plan` (module form, `env -u VIRTUAL_ENV poetry run python`): EXIT_CODE 0 before and after the fixes; 92 physical lines.
- MCP `validate_orchestration_artifacts` (plan): ok after the fixes.
