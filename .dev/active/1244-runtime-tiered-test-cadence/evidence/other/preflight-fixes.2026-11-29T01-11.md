# Preflight Fixes

Timestamp: 2026-11-29T01-11
Plan: .dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T19-07.md

## Fixes

1. `[P2-T8]` | validator-blind comparison defect (literal set definition) | The LG-3 derivation excludes the ledger folder, while the DEC-61 list carries every changed path of the LK rows other than LK-10, which includes LK-52 (`.dev/engineering/process-reductions/README.md`) and the entry itself (LK-53), as entry 0015 lists both under `## Files Changed`. As written, the derived set could never equal the list, and the task's difference path would have removed both paths from the list and from the LK data file, contrary to DEC-61. The comparison now adds those two ledger-folder paths to the derived set before the set equality is checked. The asserted property (the diff-derived path set confirms the DEC-61 list) is unchanged.

## Validation

The plan was re-validated after the fix with `env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_orchestration_artifacts.py plan .dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T19-07.md`.
