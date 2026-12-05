# Acceptance Criteria Verification: remediation R2 (P1-T11)

Timestamp: 2026-12-05T10-27
Plan: remediation-plan.2026-12-05T07-21.md
Command: sh SCRATCH/issue-1272-ac-scan.sh (runs pwsh -NoProfile -File SCRATCH/issue-1272-ac-scan.ps1, the [P3-T6] derivation of plan.2026-12-04T06-32.md), run at 10-04 and again at 10-27 on the final tree; git status --porcelain --untracked-files=all; edit of the AC-3 checkbox in spec.md
EXIT_CODE: 0
Output Summary:
- Remediation inputs: F3, the `\z` note, and the AC-3 note are implemented. Each is verified by the re-run remediation gate phase-gate.R2-P1.2026-12-05T10-26.md, in which every P1-T2 case passes in both suites.
- Privacy scan, first run (10-04):
  - Found 2 matches outside the synthetic allowance, both in tests/fixtures/push-down-privacy/vectors.json: pattern PD2 in `pd2-nel-in-segment` and pattern PD3 in `pd3-bom-in-segment`. These were this cycle's new P1-T2 regex vectors, whose name segment was `ab`.
  - The segment was renamed to `example`, keeping the NEL and BOM characters. The vectors' discrimination under the pre-fix sources was re-confirmed, the gate re-ran from stage 1, and the new gate file is phase-gate.R2-P1.2026-12-05T10-26.md.
- Privacy scan, final run (10-27):
  - fileCount 33, addedLineCount 7317, matchCount 2, nonSyntheticCount 0.
  - The 2 matches are the renamed vectors, which are now synthetic by the `example` segment.
  - Untracked inputs outside <FEATURE>/evidence/: 3, the new files push-down-privacy-nfc-skip.json, push-down-privacy-nfc-skip.ts, and push-down-privacy-nfc-skip.test.ts.
- Criteria: AC-3 is checked off in spec.md. The section now shows exactly seven checked criteria (AC-2 to AC-8) with unchanged text. AC-1 stays unchecked, pending CI for S9.

## Remediation Inputs

| Input | Tasks | Tests | Evidence |
|---|---|---|---|
| F3 (NFC result depends on the runtime's normalization data) | P1-T1 (B = 14.0), P1-T2 (vectors, B-witness case, trim-set class and empty-flags assertions), P1-T3 to P1-T5 (skip-set module, generator, data file), P1-T6 and P1-T7 (both guards skip NFC for the set; PD2 and PD3 explicit class), P1-T8 (normalization text), P1-T9 (sweep) | Jest: the P1-T2 vector and normalization cases, `privacy pattern constants`, every `push-down-privacy-nfc-skip.test.ts` case including `pins the committed NFC skip data facts`. Pester: the corpus cases, `normalizes the B-witness vectors as the shared corpus expects`, `declares PD1 to PD4 as regex patterns with a source and flags`, the `ConvertFrom-PushDownPrivacyNfcSkipData` Describe. | nfc-baseline-probe.R2.2026-12-05T08-12.md; fail-before.R2.2026-12-05T08-24.md; nfc-data-generation.R2.2026-12-05T08-38.md; nfc-cross-runtime-sweep.R2.2026-12-05T09-38.md (0 mismatches); phase-gate.R2-P1.2026-12-05T10-26.md |
| `\z` note (a key with a trailing line feed passes `$` in .NET) | P1-T2 (rows), P1-T7 (`\z` anchors in both PowerShell parsers) | Pester `rejects a key with a trailing line feed` (failed before, passes after) and `rejects a range with a trailing line feed`; Jest `throws for a key with a trailing line feed` and `throws for a range with a trailing line feed` | fail-before.R2.2026-12-05T08-24.md; task-check.R2-P1-T7.2026-12-05T09-01.md |
| AC-3 note (AC-3 re-checked only after the new vectors pass in both suites) | P1-T11 | Every P1-T2 case passes in both suites in the P1-T10 gate | phase-gate.R2-P1.2026-12-05T10-26.md; this file |

## Privacy Scan

- Input (a): the added lines of `git diff -U0 MB -- . ':!.dev/active/1272-privacy-followups/evidence'`, where MB is the merge base of origin/main and HEAD, compared against the working tree. This covers every added line of the feature, a superset of this cycle's added lines.
- Input (b): the full text of each `??` path outside <FEATURE>/evidence/, which are the three new files of this cycle.
- Method and allowance: unchanged from [P3-T6].
- Counts: files 33, added lines 7317, matches 2, non-synthetic matches 0.

## Criteria

| AC | Criterion | Result | Evidence |
|---|---|---|---|
| AC-1 | Repro steps now produce the expected behavior in all documented environments. | pending-CI | Local: both suites pass every vector, and the sweep shows 0 mismatches across Node 26, Electron, and .NET 10. The ubuntu-latest Jest leg, the Node 20 publish jobs, and the windows-latest PowerShell shards are verified at S9; the B-witness Pester case is the CI-side proof for those shards. |
| AC-2 | Regression test(s) added and passing (list file path and test name). | PASS (checked earlier; unchanged) | This cycle adds: tests/fixtures/push-down-privacy/vectors.json (5 PD vectors, 4 normalization vectors, 3 B-witness vectors); tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 (`normalizes the B-witness vectors as the shared corpus expects`, the `ConvertFrom-PushDownPrivacyNfcSkipData` Describe, the trailing line feed row); push-down-privacy-nfc-skip.test.ts; and the new generator and guard cases. All pass. |
| AC-3 | Edge cases and invalid inputs are handled with correct errors or fallbacks. | PASS (checked off in this task) | Text holding a code point of the skip set, an unpaired surrogate, or U+FFFE skips NFC identically in both guards. PD2 and PD3 treat NEL and BOM identically. Each RD3 violation throws with the prefix `push-down privacy NFC skip data:` in both parsers. A trailing line feed is rejected in both lowercase parsers. The generator refuses a wrong runtime, a missing or wrong-header age source, and a listed-set mismatch. |
| AC-4 | No unintended behavior changes outside the defined scope. | PASS (checked earlier; unchanged) | RD8 scope check: 0 paths under the excluded roots. The guard importers and the RepoGate suite pass unchanged. |
| AC-5 | Required logs/telemetry updated and validated (if applicable). | PASS (not applicable; unchanged) | The finding shape is unchanged. |
| AC-6 | Performance constraints met or explicitly waived with rationale. | PASS (waived; unchanged) | The skip check is a binary search over 748 ranges per code point, and normalization stays linear in text length. |
| AC-7 | Full toolchain pass completed (format, lint, type-check, test). | PASS (checked earlier) | This cycle: phase-gate.R2-P1.2026-12-05T10-26.md, with one clean pass of stages 1 to 6. |
| AC-8 | Docs/config references updated to match the new behavior. | PASS (checked earlier) | Updated: the PD5 normalization text, the PD2 and PD3 sources and descriptions, the module `.DESCRIPTION` and function help, the guard invariants and TSDoc, and the data file description. |
