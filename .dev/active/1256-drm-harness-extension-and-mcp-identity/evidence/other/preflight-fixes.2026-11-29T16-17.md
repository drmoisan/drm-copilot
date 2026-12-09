# Preflight Fixes

Timestamp: 2026-11-29T16-17
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md

## Fixes

1. [P2-T1] | stale enumeration (derivation result incomplete) | The listed `jest.config.cjs` readers omitted three files that the stated search of `extensions/drm-harness/test/` and `tests/unit/` returns. Added `tests/unit/jest-config-resolution.test.ts` (reads the root `jest.config.cjs`, disposition unchanged, in the selection) and recorded `test/lib/validate/parallel-kickoff-fixtures.ts` and `test/lib/validate/parallel-state-test-support.ts` as comment-only support files (disposition unchanged). The derivation rule and the assertions are unchanged.
2. [P1-T1] | literal-formatting ambiguity | The X-12 span insertion position was unstated while the D-13 expected span table is compared in order. Stated that the spans are appended after span 17 in the listed order, the same order the expected table uses. What is asserted is unchanged.

## Validator Runs

- MCP `validate_orchestration_artifacts` (plan): ok.
- Branch CLI `scripts/dev_tools/validate_orchestration_artifacts.py plan`: EXIT_CODE 0; 17 canonical tasks, 87 physical lines (within 20 / 250).
