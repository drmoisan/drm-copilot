# Preflight Fixes

Timestamp: 2026-11-29T01-26
Plan: .dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T19-07.md

## Fixes

1. `[P3-T5]` | validator-blind literal scope defect (AC-28 host-path search) | The search for drive-letter or home-directory paths covered the data files and every new file. Spec rows TRS-68, TRS-69, SRN-22, SRN-23, and SRN-30 require drive-form or rooted path strings as invalid inputs, and rule ND makes each data file mirror its table, so `tier-resolution.json` and `restart-path-normalization.json` necessarily carry those strings. The path-rejection tests (`ITC-PATH-PARAM-INVALID-*`, `ITC-NO-HOST-PATH`) may carry the same kind of input, so the condition could never pass. AC-28 and CN-5 govern result objects, records, and evidence files. The condition now requires no such path in the four new scripts, `config/test-cadence.json`, and `FEATURE/evidence/`, and allows one in the seven data files and six new test files only as the invalid input of a named path-rejection case. The assertion of AC-28 is unchanged. This record quotes no path literal, so it does not trip the evidence-folder search.

## Validation

After the fix, the plan was re-validated with `mcp__drm-copilot__validate_orchestration_artifacts` (artifact_type plan) and with `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan .dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T19-07.md`.
