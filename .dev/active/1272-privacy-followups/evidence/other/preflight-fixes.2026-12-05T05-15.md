# Preflight Fixes: remediation plan R1 (#1272), confirming round

Timestamp: 2026-12-05T05-15
Plan: .dev/active/1272-privacy-followups/remediation-plan.2026-12-05T04-34.md

Round 1 record: preflight-fixes.2026-12-05T05-09.md (read-only; not edited).

## Fixes (task text only; no task added, removed, or reordered)

1. [P1-T4] Vacuous assertion. The data file is a new untracked file, so `git status --porcelain` stays `??` whether or not a third generator run changes its content, and the regeneration check could not fail. The check now compares the SHA-256 after the third run with the first-run hash, and the porcelain observation lists the data file and the evidence file as the only new paths.
2. [P1-T8] RD5 consistency. RD5 places the regeneration check in the P1-T4 task check and the remediation gate, but the gate text did not run it. Added the regeneration check (SHA-256 equal to the P1-T4 hash) to stage 6 of the gate.
3. [P1-T2] RD5 guard. Added that no case asserts a literal mapping entry produced by the running Node's case data and that a default-seam case asserts structure only, so no Jest case depends on the Node Unicode version on the Node 20 publish jobs.
4. [P1-T3] RD5 guard. The expected text of the matching-version generator case is the output of the same module functions on the same runtime or of a stub seam, never a literal mapping entry.

## Verification observed

- Probe under the local toolchain: .NET lowercase of U+10D50 and U+1C89 is unchanged (so the Pester fail-before claims hold), String.Normalize with U+FFFE throws, Node 26.13.0 reports Unicode 17.0 with U+10D50 to U+10D70 and U+1C89 to U+1C8A.
- Tree anchors re-derived: guard `UNPAIRED_SURROGATE` and `lowerPrivacyCodePoint`; module `Test-PushDownPrivacyUnpairedSurrogate` (no test references it) and `Rune.ToLowerInvariant`; the Jest case `keeps a code point whose lowercase is more than one code point`; `sync-ci-workflow-bundle.ts`; `jest.push-down-coverage.json`; the four tsconfig files (esModuleInterop true everywhere, `resolveJsonModule` absent).
- Plan validators: installed MCP validator and the branch-current Python CLI route both pass after the fixes.
