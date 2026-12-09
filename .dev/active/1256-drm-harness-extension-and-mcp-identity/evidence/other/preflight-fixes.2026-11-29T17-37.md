# Preflight Fixes

Timestamp: 2026-11-29T17-37
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md

## Fixes

1. [P1-T2] | unsatisfiable count equality whose correction keeps the assertion's meaning | The reference-completeness row required each listed file's report `Occurrences` to equal its found old-folder forms. For a `## Files` row the #1250 report (`### Report Format`, item 3) counts every mapping token in the file, so an extension file holding non-folder tokens cannot meet equality (for example `extensions/drm-copilot/package.json`: one folder form among 91 tokens). The row now requires `Occurrences` at least the found-form count for a `## Files` row, because the full mapping rewrites every token there, and equality, summed over the file's rows, for a `## Cross-Surface References` row, which counts only `reference_rewrites` matches. A found form inside a committed protected span is not counted (previously exempted only when every occurrence was inside a span). The check still fails when a found form is not rewritten.
2. D-18 | recording location unstated | D-18 required the helper to record one row per matched test with its matching form but named the destination only for [P1-T3]. Added the destination per task: `tool-data-edits` evidence ([P1-T1]), the apply record `## Union Derivation` ([P1-T3]), the lock-regeneration artifact ([P1-T4]), and the task-check evidence of every other task.
3. [P3-T1] | test selection missing (D-18 consistency) | The task hand-edits `src/extension.ts` and creates the activation module and a coverage-map entry, but stated no test selection. Added a selection: the new and updated test files and the D-18 readers of `src/extension.ts`, `src/legacy-identity/legacy-identity-activation.ts`, and `jest.legacy-identity-coverage.json`. [P3-T5] already includes these readers in its union.

## Verification Notes (no change made)

- D-19 pair `/ "drm-copilot"`: whole-tree `git grep -F` outside rules X1, X3 evidence, and X4 gives 54 matches in 40 files; every match has `"extensions"` on the same or the previous line.
- D-19 pair `-AdditionalChildPath 'drm-copilot'`: 3 matches, all old-folder segments.
- D-19 pair `'drm-copilot', 'resources'`: 4 grep matches in 3 files, all old-folder segments; two of them start after the committed pair `'extensions', 'drm-copilot'`, which the longest-match scan consumes first, so the tool reports them under that pair with the same result.
- D-19 pair `  "drm-copilot",`: 9 tracked matches. Two are in plan and spec records of this child (X4), two in `.dev/completed/` (X1), `prepack.cjs` (extension surface, full mapping), the two push-down test files (`extensions/*/test/lib/push-down/**`, push-down surface; old-folder segments), and `pyproject.toml` with `test_pyright_config_alignment.py` (python surface; the pyright nested-mirror exclude entry and its asserted literal, accepted by D-19 and expected to change together by the #1251 plan).
- No other split old-folder spelling outside the excluded areas was found by searches for quoted `drm-copilot` tokens and for `extensions` tokens followed within two lines by `drm-copilot`; the `"extensions":{"drm-copilot.generation"` JSON form in `examples/discovery/v2/**` is protected span 13 and matches no pair.

## Validator Runs

- MCP `validate_orchestration_artifacts` (plan): ok after the fixes.
- Branch CLI `scripts/dev_tools/validate_orchestration_artifacts.py plan` (module form, `env -u VIRTUAL_ENV poetry run python`): EXIT_CODE 0 after the fixes; 93 physical lines.
