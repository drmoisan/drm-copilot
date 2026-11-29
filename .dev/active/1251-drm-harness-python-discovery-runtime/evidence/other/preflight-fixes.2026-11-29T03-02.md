Timestamp: 2026-11-29T03-02
Plan: .dev/active/1251-drm-harness-python-discovery-runtime/plan.2026-11-28T21-23.md

## Fixes

1. P1-T5 (d): the merge-base derivation names a `$(...)` substitution that the Bash hooks deny in direct commands. Added "(run from a `SCRATCH` script)", matching P1-T6, P1-T8, and P2-T4. The assertion is unchanged.
