# Acceptance Criteria Verification: remediation R1 (P1-T9)

Timestamp: 2026-12-05T06-52
Plan: remediation-plan.2026-12-05T04-34.md
Command: sh SCRATCH/issue-1272-ac-scan.sh (runs pwsh -NoProfile -File SCRATCH/issue-1272-ac-scan.ps1, the [P3-T6] derivation of plan.2026-12-04T06-32.md); pwsh -NoProfile -File SCRATCH/issue-1272-ac-scan-discrim.ps1; git status --porcelain --untracked-files=all
EXIT_CODE: 0
Output Summary:
- Findings: F1, F2, and the minor note are implemented and verified by the P1-T8 remediation gate (phase-gate.R1-P1.2026-12-05T06-51.md).
- Privacy scan (PD1 to PD4) over the cycle's added lines and new files: fileCount 25, addedLineCount 4160, matchCount 0, nonSyntheticCount 0 (untracked inputs outside <FEATURE>/evidence/: 5, the five new files of this cycle).
- Discrimination check with the changed module: 34 corpus vectors, 34 of 34 id sets agree with their expected PD1 to PD4 ids, 10 vectors with counted matches.
- Criteria: AC-3 checked off in spec.md; the section now shows seven checked criteria (AC-2 to AC-8) with unchanged text; AC-1 stays unchecked, pending CI for S9.

## Findings

| Finding | Implementing tasks | Verification (P1-T8 results) |
|---|---|---|
| F1 (U+FFFE makes the PD5 NFC step diverge) | P1-T1 (vectors noncharacter-skips-nfc, pd5-nfc-name-nfd-text-noncharacter; -ErrorAction Stop), P1-T5 (NFC_SKIPPED), P1-T6 (Test-PushDownPrivacyNfcSkipped), P1-T7 (normalization text) | Pester 99 passed, 0 failed (the corpus cases with -ErrorAction Stop and "normalizes text holding U+FFFE without an error record"); Jest 211 passed, 0 failed ("skips NFC for text holding U+FFFE" and the corpus cases). Fail-before: fail-before.R1.2026-12-05T05-52.md. |
| F2 (lowering depends on runtime case data) | P1-T1 (vectors added-capital-u1c89-lowered, added-capital-u10d50-lowered, pd5-added-capital-u10d50), P1-T2 to P1-T4 (module, generator, pinned Unicode 17.0 data file), P1-T5 and P1-T6 (both guards read the data file), P1-T7 (normalization text) | Pester: corpus cases, "pins the lowercase data to Unicode 17.0", "lowers without runtime case data", 15 parse-violation cases; Jest: "lowers through the pinned data without String.prototype.toLowerCase", "pins the committed data file facts", the runtime comparison (ran and passed under Unicode 17.0); regeneration hash equal to the P1-T4 hash. |
| Minor note (PD5 selected by position) | P1-T1 | "declares PD5 as the git-user-name kind with no source" and "declares the PD5 normalization" select PD5 by id and pass. |

## Privacy Scan

- Input (a): the added lines of `git diff -U0 MB -- . ':!.dev/active/1272-privacy-followups/evidence'`, MB the merge base of origin/main and HEAD, against the working tree. Input (b): the full text of each `??` path outside <FEATURE>/evidence/: extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.json, extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.ts, extensions/drm-copilot/src/tools/generate-privacy-lowercase-data.ts, extensions/drm-copilot/test/lib/push-down/push-down-privacy-lowercase.test.ts, extensions/drm-copilot/test/tools/generate-privacy-lowercase-data.test.ts.
- Method and allowance: unchanged from the [P3-T6] derivation (PD1 to PD4 pattern objects, Find-PushDownPrivacyFinding without -GitUserName, Regex.Matches per pattern, noreply PD4 matches skipped; synthetic when a segment equals example, a segment begins with <, or the domain is example.invalid).
- Counts: files 25, added lines 4160, matches 0, non-synthetic matches 0.

## Criteria

| AC | Criterion | Result | Evidence |
|---|---|---|---|
| AC-1 | Repro steps now produce the expected behavior in all documented environments. | pending-CI | Local: both suites pass every vector, including the F1 and F2 reproductions (pd5-nfc-name-nfd-text-noncharacter, pd5-added-capital-u10d50). The ubuntu-latest Jest leg, the Node 20 publish jobs, and the PowerShell shards are verified at S9. |
| AC-2 | Regression test(s) added and passing (list file path and test name). | PASS (checked earlier; unchanged) | Added in this cycle: tests/fixtures/push-down-privacy/vectors.json (five vectors run by both corpus suites); tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 ("normalizes text holding U+FFFE without an error record", "lowers without runtime case data", "rejects <Label>", "pins the lowercase data to Unicode 17.0"); extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts ("lowers through the pinned data without String.prototype.toLowerCase", "skips NFC for text holding U+FFFE"); extensions/drm-copilot/test/lib/push-down/push-down-privacy-lowercase.test.ts; extensions/drm-copilot/test/tools/generate-privacy-lowercase-data.test.ts. |
| AC-3 | Edge cases and invalid inputs are handled with correct errors or fallbacks. | PASS (checked off in this task) | U+FFFE now skips NFC in both runtimes with no error record (F1); code points added in Unicode 16 and 17 lower identically in both runtimes through the pinned data (F2); each RD3 violation of the data file throws a message beginning "push-down privacy lowercase data:" in both parsers; the generator refuses a runtime whose Unicode version is not 17.0. The new vectors pass in both suites (P1-T8). |
| AC-4 | No unintended behavior changes outside the defined scope. | PASS (checked earlier; unchanged) | RD7 scope check of P1-T8: 0 paths under the excluded roots; existing cases named in the plan dispositions pass unchanged. |
| AC-5 | Required logs/telemetry updated and validated (if applicable). | PASS (not applicable; unchanged) | The finding shape is unchanged. |
| AC-6 | Performance constraints met or explicitly waived with rationale. | PASS (waived; unchanged) | The lowering is a map lookup per code point; the normalization stays linear in text length. |
| AC-7 | Full toolchain pass completed (format, lint, type-check, test). | PASS (checked earlier) | This cycle: remediation gate phase-gate.R1-P1.2026-12-05T06-51.md, one clean pass of stages 1 to 6. |
| AC-8 | Docs/config references updated to match the new behavior. | PASS (checked earlier) | PD5 normalization text in config/push-down-privacy-patterns.json, module .DESCRIPTION and function help, guard invariants and TSDoc, and the data file's description updated in this cycle. |
