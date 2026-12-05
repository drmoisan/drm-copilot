# Phase Gate: Remediation R2 (P1-T10 re-run after the P1-T11 fix)

Timestamp: 2026-12-05T10-26
Plan: remediation-plan.2026-12-05T07-21.md
Command:
- `sh SCRATCH/issue-1272-r2-gate-static.sh r2-gate3` (stages 1 to 4 and 6, 10-05 to 10-08).
- `sh SCRATCH/issue-1272-r2-gate-tests.sh r2-gate3` (stage 5, 10-08 to 10-26).
EXIT_CODE: 0
Output Summary:
- Why re-run: the P1-T11 privacy scan found 2 matches outside the synthetic allowance. Both were in tests/fixtures/push-down-privacy/vectors.json: the texts of `pd2-nel-in-segment` and `pd3-bom-in-segment`, whose raw escaped form `/Users/ab\u0085c/` and `/home/ab﻿c/` has no `example` segment.
  - The name segment `ab` was renamed to `example` in both texts. The texts are now `/Users/example` U+0085 `c/x` and `/home/example` U+FEFF `c/x`; expected ids are unchanged (none).
  - The vectors still discriminate. Under the pre-fix `\s` sources, JavaScript matches the NEL text (true) but not the BOM text (false), and .NET matches the BOM text (True) but not the NEL text (False). This is the same profile as fail-before.R2.2026-12-05T08-24.md, where Jest failed on `pd2-nel-in-segment` and Pester on `pd3-bom-in-segment`.
  - Because a tracked file changed, the gate restarted from stage 1. This file supersedes phase-gate.R2-P1.2026-12-05T10-04.md for the final tree; that file is kept unchanged.
- Every stage passed in one clean pass, with zero failures and zero rewrites.

## Stages 1 to 3

| Step | Exit | Findings |
|---|---|---|
| PowerShell format (PoshQC, non-writing seam, repository) | 0 | 0 files would be rewritten |
| PowerShell lint (PSScriptAnalyzer) | 0 | 0 |
| Extension Prettier check | 0 | 0 files with drift |
| Extension ESLint | 0 | 0 |
| Extension `tsc -p ./ --noEmit` | 0 | 0 errors |
| Extension `tsc -p tsconfig.jest.json --noEmit` | 0 | 0 errors |
| Root `npm run format:check` | 0 | 0 files with drift |
| Root `npm run lint` | 0 | 0 |
| Root `npm run typecheck` | 0 | 0 errors |

## Stage 4

- Architecture-boundary checks: not applicable, because no architecture-boundary tool is configured in this repository.

## Stage 6

- `Invoke-HarnessGeneration.ps1 -Check`: exit 0, no drift.
- Codex variant check: exit 0.
- Quality tiers check: exit 0, 38 of 38 projects.
- RD4 regeneration check under Node v26.13.0, run with the SCRATCH age source (SHA-256 f8ecdf768bdc210f201abd271d9bc587825618a86a7046a8146cc816393f1998):
  - Run exit 0.
  - The lowercase file (d51caa87cdcca02b9be90ebeed97deac789d75f02fff847ad024fc10f9a84b46) and the NFC skip file (4224d0813ec1dcd00674f2b023e92e6349a32b04f19b22480baefaffc6684677) are at their P1-T5 hashes.
  - The skip data is 748 ranges covering 814822 code points.
- Scope check (RD8):
  - The merge-base diff lists 110 paths, and `git status --porcelain` lists 28 paths.
  - 0 paths are under the excluded roots, whether committed, in the worktree, or in the cycle.

## Stage 5

- Union and rule: the plan's `## Test Selection` union (as in phase-gate.R2-P1.2026-12-05T10-04.md). The changed fixture is read by both corpus suites, PushDownPrivacyScan.Tests.ps1 and push-down-privacy-guard.test.ts, which are in the union.
- Pester (attempt 8, after seven queue timeouts):
  - Exit 0 in 132 s.
  - 134 tests, 0 failures, 0 errors.
  - The PushDownPrivacyScan.psm1 coverage figure is in the table below.
- jest-extension in coverage mode, with collection limited to the four files and a run-level threshold of 85% lines and 75% branches (attempt 1):
  - Exit 0, 10 suites, 285 passed.
  - Run total: 99.67% lines and 98.19% branches.
- Root jest (attempt 2, after one queue timeout): exit 0, 10 suites, 285 passed.

## Coverage Against P0-T3

| File | Lines | Branches | P0-T3 value | Uncovered | Result |
|---|---|---|---|---|---|
| scripts/ci/PushDownPrivacyScan.psm1 | 178/178 (100.00%) | n/a (Pester) | 100.00% lines | none | PASS, no drop |
| push-down-privacy-guard.ts | 313/313 (100%) | 49/51 (96.07%) | 100% lines, 93.93% branches | none (lines) | PASS, no drop |
| push-down-privacy-lowercase.ts | 240/240 (100%) | 50/50 (100%) | reference 240/240 and 50/50 | none | PASS |
| push-down-privacy-nfc-skip.ts (new) | 484/486 (99.58%) | 99/100 (99%) | new; 85/75 | 300-301: the surrogate skip in the Age loop, unreachable with the real age source because surrogates have Age 2.0 | PASS |
| generate-privacy-lowercase-data.ts | 196/198 (98.98%) | 20/21 (95.23%) | reference 98.19% and 92.3% | 197-198: the process-entry call | PASS |

- Result: PASS.
