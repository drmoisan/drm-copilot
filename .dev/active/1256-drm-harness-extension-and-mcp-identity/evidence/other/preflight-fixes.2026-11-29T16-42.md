# Preflight Fixes

Timestamp: 2026-11-29T16-42
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md

## Fixes

1. [P2-T1] and [P2-T3] | citation correction (AC mapping) | US-AC-7 ("no activation writes or clears an old key") was mapped to the settings suffix-set test of [P2-T1], which does not assert it. Removed US-AC-7 from that test's label and attached it to the AC-24 adapter case of [P2-T3] ("no `update` names an old key"), which is the test that fails when an old key is written or cleared. No assertion changed.
2. Pre-Mortem `Mirror parity` Class A sweep | stale enumeration | The per-occurrence list of the X-12 wheel literal omitted the f-string template in `scripts/dev_tools/build_discovery_runtime.py` (python surface) and the records of the open `.dev/active/1020-*`, `1021-*`, and `1251-*` folders. Added both with their outcome (python child mapping; D1a or X4). No task, file set, or assertion changed.

## Validator Runs

- MCP `validate_orchestration_artifacts` (plan): ok.
- Branch CLI `scripts/dev_tools/validate_orchestration_artifacts.py plan`: EXIT_CODE 0 after the fixes; 17 canonical tasks, 90 physical lines (within 20 / 250).
