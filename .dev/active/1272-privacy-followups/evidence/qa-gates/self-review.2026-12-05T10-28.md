# Self-Review: remediation R2 (P1-T12)

Timestamp: 2026-12-05T10-28
Plan: remediation-plan.2026-12-05T07-21.md
Command: resolve_policy_audit_template_asset with the selectors template, code-review-template, and feature-audit-template (bundled templates read; no returned path recorded); review of the diff from the merge base of origin/main and HEAD plus the uncommitted cycle changes; sh SCRATCH/issue-1272-r2-review-facts.sh (Python path counts, line counts, suppression and temporary-file greps, evidence change status, host-data grep over the R2 evidence, non-ASCII count)
EXIT_CODE: 0
Output Summary:
- Templates walked: policy-audit (selector template), code-review (selector code-review-template), and feature-audit (selector feature-audit-template).
- Rows: 0 FAIL. Every other row is PASS, or N/A with a reason.
- Static and test results are read from phase-gate.R2-P1.2026-12-05T10-26.md and are not re-run.

## Policy Audit (selector: template)

| Item | Result | Evidence |
|---|---|---|
| 1.1 Independence | PASS | Cases read tracked files only (the corpus, the config, and both data files). The generator test mocks node:fs and resets mocks per case. The gate runs in parallel with 0 failures. |
| 1.1 Isolation | PASS | Each new case targets one function: parseDerivedAge, findAgeSourceRuntimeMismatch, buildPrivacyNfcSkipData, serializePrivacyNfcSkipData, parsePrivacyNfcSkipData, holdsNfcSkipCodePoint, main, ConvertFrom-PushDownPrivacyNfcSkipData, or ConvertTo-PushDownPrivacyComparableText. |
| 1.1 Fast execution | PASS | The Jest union runs 285 tests and the Pester selection 134 tests, with no waits. The per-attempt times are dominated by the launcher queue, not by the tests. |
| 1.1 Determinism | PASS | No clock or randomness. No Jest case asserts a value produced by the running Node's normalization or category data (RD5); building is tested through stub seams. Pester normalization cases compare code units, because PowerShell string equality is culture-aware (deviation recorded in fail-before.R2.2026-12-05T08-24.md). |
| 1.1 Readability | PASS | Case names state the rule or the violation label; the new Jest and Pester cases carry AAA comments. |
| 1.2 Baseline coverage documented | PASS | remediation-baseline/phase-0-citation.R2.2026-12-05T08-06.md. |
| 1.2 No coverage regression | PASS | psm1 lines 100.00% before and after. The guard is 100% lines before and after, and its branches went from 93.93% to 96.07%. |
| 1.2 Changed files meet thresholds | PASS | psm1 100% lines. Guard 100/96.07; lowercase 100/100; nfc-skip 99.58/99; generator 98.98/95.23 (lines/branches, all at or above 85/75). |
| 1.2 New code coverage at least 90% | PASS | nfc-skip.ts 99.58% lines. Uncovered: lines 300-301, the surrogate skip in the Age loop, which the real age source cannot reach because surrogates have Age 2.0. The generator's uncovered lines 197-198 are the process-entry call. The new PowerShell function is covered within the module's 178 of 178 lines. |
| 1.2 Comprehensive coverage | PASS | Every RD3 check, every RD4 refusal, the range-search edges, and the skip rule have direct cases. |
| 1.2 Positive flows | PASS | Valid documents parse; the build produces merged ranges from stubs; the generator writes both files and the SHA-256; the B-witness vectors compose. |
| 1.2 Negative flows | PASS | 19 RD3 violation rows in each suite; 3 header and line rejections for parseDerivedAge; generator refusals for runtime, missing source, header, and mismatch. |
| 1.2 Edge cases | PASS | Unassigned code points, noncharacters, supplementary planes, adjacent-range merging, Age equal to B excluded, a trailing line feed, a BOM or NEL inside a path segment, and binary-search boundaries. |
| 1.2 Error handling | PASS | Prefixed errors in both parsers; the generator reports a message and returns 1 without writing. |
| 1.2 Concurrency | N/A | Pure functions and import-time constants. |
| 1.2 State transitions | N/A | Stateless. |
| 1.3 Clear failure messages | PASS | Code-unit renderings in Pester and -Because reasons; toThrow with the prefix and list equality in Jest. |
| 1.3 Arrange-Act-Assert | PASS | AAA comments in the new cases. |
| 1.3 Document intent | PASS | The file headers of the new test files state the RD5 rule. |
| 1.4 Avoid external dependencies | PASS | No network or process. The pin cases read tracked files only. |
| 1.4 Mocks and stubs | PASS | node:fs is mocked in the generator test; stub isUnassigned and normalizeToNfd seams in the build tests. |
| 1.4 Environment stability | PASS | 0 temporary-file APIs in the added test lines (grep count 0). |
| 1.5 Pre-submission review | PASS | This artifact. |
| 2.1 Objective and plan | PASS | remediation-inputs.2026-12-05T07-21.md; remediation-plan.2026-12-05T07-21.md. |
| 2.2 Simplicity | PASS | One pinned range file and one binary search, applied identically by both guards. |
| 2.2 Reusability | PASS | One generator writes both data files; one RD3 schema and one label list are shared by both parsers. |
| 2.2 Extensibility | PASS | A Unicode upgrade is a generator run with a new age source and a version constant change. |
| 2.2 Separation of concerns | PASS | Pure build, serialize, parse, and search in the module; I/O only in the generator's main, behind seams. |
| 2.3 Cohesive modules | PASS | NFC skip logic is in push-down-privacy-nfc-skip.ts; the guard only consumes it. |
| 2.3 At or below 800 lines | PASS | psm1 449, Pester test 438, guard 313, guard test 412, nfc-skip module 486, its test 423, lowercase test 253, generator 198, its test 347, vectors.json 345, config 46. None is at or above 500, except the generated data file (759 lines), which is JSON data outside the size policy's covered extensions. |
| 2.3 Public vs internal | PASS | The new exports are tested directly. hasNonZeroCombiningClass and mergeRanges stay internal. |
| 2.3 No circular dependencies | PASS | The guard imports the nfc-skip and lowercase modules; the nfc-skip module imports only its JSON; the generator imports both modules. |
| 2.4 Descriptive names | PASS | PRIVACY_NFC_SKIP_RANGES, holdsNfcSkipCodePoint, ConvertFrom-PushDownPrivacyNfcSkipData. |
| 2.4 Docs | PASS | TSDoc and invariants, the module .DESCRIPTION and help, the PD2, PD3, and PD5 config text, and the data file description. |
| 2.4 Comment why | PASS | Comments state why `\s` is replaced (the class differs between runtimes) and why the skip set exists (runtime normalization data differs). |
| 2.5 Toolchain | PASS | phase-gate.R2-P1.2026-12-05T10-26.md: stages 1 to 6 in one clean pass after the restart for the fixture fix. |
| 3A Python code change | N/A | 0 .py paths committed and 0 in the worktree. |
| 3B.1 Formatting and analyzer | PASS | 0 files would be rewritten over the repository, and PSScriptAnalyzer reports 0 findings. One PSUseSingularNouns finding on a test helper was fixed in P1-T7. |
| 3B.1 PowerShell version | N/A | The module requires PowerShell 7 at the merge base; unchanged. |
| 3B.2 Advanced functions and validation | PASS | The new function has CmdletBinding and OutputType, and a Mandatory Text parameter. |
| 3B.2 Avoid global state | PASS | One script-scope range array is loaded at import; there are no global writes. |
| 3B.2 Error handling | PASS | The parser throws on each violation; no error is swallowed. |
| 3B.3 Approved verbs | PASS | ConvertFrom, ConvertTo, Test, Find, Get. |
| 3B.4 Rerun loop | PASS | Task-check static restarts are recorded in the P1-T4, P1-T6, and P1-T7 task checks. |
| 3C Bash | N/A | No bash file changed; the SCRATCH sh scripts are not committed. |
| 3D JSON tooling | N/A | The changed JSON files are outside the governed JSON globs. All parse, are ASCII (0 non-ASCII lines), and pass prettier --check. |
| 3D Strict JSON | PASS | The generator writes deterministic two-space JSON with a final line feed, and regeneration reproduces the same hash. |
| 3E TypeScript | PASS | 0 `any` and 0 suppressions in the new files. The one grep match in the diff is the comment text "Arrange: any call". ESLint and both tsc runs exit 0. |
| 4A Python unit tests | N/A | No Python tests selected. |
| 4B Pester 6 and PoshQC | PASS | Describe/It with -ForEach, run through Invoke-PoshQCParallelTest via the launcher. |
| 4B Organization | PASS | Tests mirror source: tests/scripts/ci/ for the module, test/lib/push-down/ and test/tools/ for TypeScript. |
| 4B No alternative runners | PASS | Pester and Jest only, through the launcher. |
| 8 Gaps and exceptions | PASS | AC-1 is pending CI by design. Node 20, Node 18.0.0, and a Linux PowerShell were not probed or swept (reasons recorded; covered by the B cap of 14.0 and the CI-side B-witness case). No test was skipped or removed. |

## Code Review (selector: code-review-template)

| Item | Result | Evidence |
|---|---|---|
| Findings table: Blocker or Major | PASS | None found. |
| Finding (Info) | PASS | hasNonZeroCombiningClass also reports a decomposable code point as reordered. This affects only part (b), where such a code point is already in S by its decomposition, so S is unchanged. The sweep builder uses the exact mark test. |
| Finding (Info) | PASS | The P1-T10 gate first ran while the P1-T9 sweep was finishing. P1-T9 changed no tracked file, stages 1 to 4 and 6 were re-run after it, and the final gate (10-26) ran after the P1-T11 fix on the final tree. |
| Python implementation audit | N/A | No Python changed. |
| TypeScript: what changed well | PASS | The skip check uses pinned data, not runtime data. The PD2 and PD3 class is explicit, and the generator verifies the age source against the runtime before writing. |
| TypeScript: type safety and maintainability | PASS | parsePrivacyNfcSkipData takes unknown and narrows; the ranges are read-only; there is no `any`. |
| TypeScript: error handling | PASS | Each refusal returns 1 before any write, with a message naming the first mismatched code point. |
| PowerShell: what changed well | PASS | Same skip rule and binary search as TypeScript; supplementary code points are read through ConvertToUtf32; `\z` anchors. |
| PowerShell: API and safety | PASS | Analyzer-clean. The data path uses Join-Path with forward slashes and exact case. |
| PowerShell: error handling | PASS | Import fails fast on a malformed data file. |
| C# implementation audit | N/A | Not in scope. |
| Test quality | PASS | Fail-before (fail-before.R2.2026-12-05T08-24.md): Jest 9 failed and Pester 5 failed, as expected. All pass after. The renamed fixture vectors keep the same pre-fix discrimination. |
| Security: no secrets | PASS | The privacy scan finds 0 non-synthetic matches over 7317 added lines. |
| Security: no unsafe subprocess | PASS | No subprocess was added. The age source is read as data only and is never committed or executed. |
| Correctness: input validation | PASS | RD3 checks in both parsers; RD4 checks in the generator. |
| Correctness: configuration and paths | PASS | No absolute path is committed. The generator resolves both outputs from its script directory. |
| Research log | N/A | The Unicode facts come from the probe, generation, and sweep records. |
| Verdict | PASS | No blocking finding. |

## Feature Audit (selector: feature-audit-template)

| Item | Result | Evidence |
|---|---|---|
| Scope and baseline | PASS | RD8 scope check: 0 excluded paths. The baselines are under evidence/remediation-baseline/. |
| AC inventory | PASS | spec.md `## Acceptance Criteria`, 8 checkbox items. |
| AC evaluation | PASS | ac-verification.R2.2026-12-05T10-27.md, one row per criterion. |
| AC check-off | PASS | AC-3 was checked in P1-T11. 7 criteria are checked and AC-1 is unchecked (pending CI); the text is unchanged. |
| AC status summary | PASS | Total 8, checked 7, unchecked 1. |

## Plan-Specific Rows

| Item | Result | Evidence |
|---|---|---|
| F3 (runtime normalization data) | PASS | Both guards skip NFC for the pinned set. The sweep shows 0 mismatches over 4.45 million inputs across three runtimes, and every P1-T2 case passes in both suites. |
| `\z` note | PASS | Both PowerShell parsers use `\z`. The trailing line feed rows pass in both suites. |
| AC-3 note | PASS | AC-3 was re-checked only after the P1-T10 gate showed every P1-T2 case passing. |
| Inventory: trim | PASS | Explicit set compared per code unit; sweep F6 0 mismatches. |
| Inventory: length, index, containment | PASS | UTF-16 code-unit operations in both guards; covered by F1 to F7. |
| Inventory: surrogate handling | PASS | Sweep F2 0 mismatches. |
| Inventory: NFC skip rule | PASS | Pinned set (RD1, RD3); data file pin cases in both suites. |
| Inventory: NFC | PASS | Sweep F1 and F3 to F5 0 mismatches, both inside and outside the skip rule. |
| Inventory: lowering | PASS | Pinned lowercase data, byte-identical; sweep F1 0 mismatches. |
| Inventory: PD1 to PD4 classes | PASS | ASCII literal ranges; sweep F7 0 mismatches. |
| Inventory: `\s` in PD2, PD3 | PASS | Replaced by the explicit 26-entry class; class assertions in both suites. |
| Inventory: pattern flags | PASS | Empty-flags assertions in both suites. |
| Inventory: noreply allow | PASS | Unchanged; the F7 noreply position shows 0 mismatches. |
| Inventory: JSON reads | PASS | Both data files are ASCII and parse identically; pin cases in both suites. |
| B's evidence | PASS | nfc-baseline-probe.R2.2026-12-05T08-12.md: B = 14.0. Behavior-derived versions are 17.0 for Node 26 and Electron and 15.1 for .NET 10. B is capped at 14.0 for the runtimes that were not probed. |
| Sweep result | PASS | nfc-cross-runtime-sweep.R2.2026-12-05T09-38.md: TOTAL_MISMATCH 0. |
| Synthetic-only data | PASS | The privacy scan finds 0 non-synthetic matches after the fixture rename. The R2 evidence files contain no drive root, user-profile segment, or host path (grep count 0). Scratch is recorded as SCRATCH. |
| No new Python | PASS | 0 .py paths; the generator and the module are TypeScript. |
| Append-only evidence | PASS | 0 tracked evidence files are modified or deleted against the merge base, and 0 non-new entries under evidence/ in the porcelain status. The superseded gate file phase-gate.R2-P1.2026-12-05T10-04.md is kept. |
| Historical 1270 records unchanged | PASS | 0 changed paths under .dev/active/1270-push-down-privacy-leaks/. |
| No hook bypass, no hand-authored checkpoint | PASS | Hook denials were resolved with literal paths; no checkpoint was written. |

## Pre-Mortem Labels

- Review checklists: PASS. The three templates are walked above with rows for F3, both notes, and the inventory. Static results are read from the P1-T10 gate.
- Coverage: PASS. The per-file figures meet 85/75 with no drop from P0-T3, and nfc-skip.ts has its own entry in jest.push-down-coverage.json.
- Mirror parity: PASS. Invoke-HarnessGeneration.ps1 -Check reports no drift, and 0 excluded paths changed.
- File size: PASS. Every changed code and test file is under 500 lines; the largest is the nfc-skip module at 486.
- Test isolation: PASS. No test creates a file, node:fs is mocked, and the pin cases read tracked files.
- CI-only behavior: PASS locally. No Jest case depends on the running Node's data. The B-witness Pester case is the CI-side proof for the windows-latest shards. AC-1 remains pending CI for S9.
- Evidence: PASS. Every record is a new file with a clock-read stamp, a real exit code, and the Plan: field, and none contains host data.
