# Preflight Fixes

Timestamp: 2026-11-29T00-57
Plan: .dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T19-07.md

## Fixes

1. `## Standing Constraints`, autonomous-mode bullet | decision-number collision | P1-T4 appends a spec decision with the fixed number DEC-59, which `TCC-COMPARE-BASELINE-FALLBACK` and `## Rule-to-Test Traceability` cite, while P0-T4, P0-T5, and P1-T15 may append decision lines earlier without a stated number, so the first of those would take DEC-59. The bullet now reserves DEC-59 for the P1-T4 rule and gives every other appended decision the next free number above DEC-59. No assertion changes.

## Validation

The plan was re-validated after the fix with `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan .dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T19-07.md`.
