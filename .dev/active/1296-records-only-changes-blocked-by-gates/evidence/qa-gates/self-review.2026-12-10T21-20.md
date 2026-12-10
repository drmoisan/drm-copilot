# Self-Review, Remediation Cycle 1: Records-Only Changes Blocked by Gates (#1296)

Timestamp: 2026-12-10T21-20
Plan: remediation-plan.2026-12-10T20-02.md
Command: resolve_policy_audit_template_asset with the selectors `template`, `code-review-template`, and `feature-audit-template`; git diff of the working tree against the merge base of origin/main and HEAD (head 696eae661 plus the uncommitted changes of this cycle)
EXIT_CODE: 0
Output Summary: every checklist item of the three templates has a row; no FAIL row. Rows about code that this cycle did not change carry over the evidence of self-review.2026-12-10T19-36.md, whose suites the gate of this cycle ran again. That earlier record reported no defect while four repository guards failed in CI; its test selection did not include them, and the selection rule of this cycle does.

## Remediation Findings

| Finding | Status | Tests and evidence |
| --- | --- | --- |
| C1 | PASS | enforce-gate-suites.EpicStateIsolation.Discovery (683 tests); the `checkpoint read adapter (issue #1296)` context in both RecordsLeg suites; task-check.P1-T1.2026-12-10T20-41.md |
| C2 | PASS | development-docs-import-order; task-check.P1-T2.2026-12-10T20-47.md |
| C3 | PASS | ProcessReductionChain.Ledger and the ProcessReductionLedger suites, with no ledger file changed; task-check.P1-T3.2026-12-10T20-51.md |
| C4 | PASS | test-name-uniqueness; task-check.P1-T4.2026-12-10T20-54.md |
| CR-1 | PASS | records-only-route-skill-contract tokens `.dev/research/`, `docs/research/`, `(R5)`, and the removal row; task-check.P1-T5.2026-12-10T20-58.md |
| CR-2 | PASS | records-only-route-skill-contract token `R1 to R5 path classes`; task-check.P1-T5.2026-12-10T20-58.md |

## Policy Audit Template (selector `template`)

| Item | Status | Evidence |
| --- | --- | --- |
| Language summary table | PASS | PowerShell only for code and tests; Markdown and JSON sources for documentation; no Python, TypeScript, Bash, or C# changes. |
| Coverage evidence checklist | PASS | Baselines `evidence/baseline/pester-baseline.2026-12-10T17-07.md` and `coverage-comparison.2026-12-10T19-30.md`; post-change `remediation-gate.2026-12-10T21-19.md`; TypeScript N/A (out of scope). |
| Temporary scripts deleted | PASS | All helper scripts and a prototype clone live under SCRATCH outside the repository; `git status` lists only plan-named files. |
| Ongoing tooling scripts tested | N/A | No tooling script added to the repository. |
| 1.1 Independence | PASS | Every row sets its own mocks; three parallel Pester runs, 27661 tests, 0 failures. |
| 1.1 Isolation | PASS | The adapter has direct rows apart from the gate-level rows; the checkpoint read goes through the isolated seam `Get-CheckpointContent`, and the EpicStateIsolation discovery guard passes. |
| 1.1 Fast execution | PASS | The gate ran in three parallel Pester runs on 8 workers; the pytest selection took 16 s. |
| 1.1 Determinism | PASS | Git, listing, checkpoint, and file facts come from seams; no clock, network, or random input. |
| 1.1 Readability | PASS | Arrange-Act-Assert comments and unique titles; the name-uniqueness guard passes after C4. |
| 1.2 Baseline coverage documented | PASS | [P0-T2] repo 97.05% and per-file figures. |
| 1.2 No coverage regression | PASS | 98.08% (was 98.02%) and 99.37% (unchanged) in both trees; the full-run comparison is left to CI under OD-1296-3. |
| 1.2 Changed files meet thresholds | PASS | Every changed-existing file at or above 85% in its targeted measurement. |
| 1.2 New code coverage at least 90% | PASS | 98.08% and 99.37% in both trees; the delegation leg is unchanged since the earlier record (100.00%). |
| 1.2 Comprehensive coverage | PASS | Every new function has direct rows in hook-records-only-context.Tests.ps1 and both RecordsLeg suites. |
| 1.2 Positive flows | PASS | R1 to R4 admitted; AC-1 to AC-6 allow rows. |
| 1.2 Negative flows | PASS | PATH_NOT_RECORD, EVIDENCE_NOT_APPEND, FOLDER_OPEN, LABEL_INVALID, and `--admin` deny rows. |
| 1.2 Edge cases | PASS | Earlier rows, plus missing file, null seam result, empty existing file, and a path that is not absolute. |
| 1.2 Error handling | PASS | Failed and throwing seams decline or give UNREADABLE or UNRESOLVED; the adapter propagates a read error and the leg declines. |
| 1.2 Concurrency | N/A | Hooks are single-invocation and stateless. |
| 1.2 State transitions | PASS | Open versus closed checkpoint states (item, epic, parallel, unparseable) covered. |
| 1.2.1 Per-language comparison | PASS | PowerShell in the coverage comparison; pytest N/A for coverage change (no Python file changed). |
| 1.3 Clear failure messages | PASS | `-Because` texts carry the decision reason. |
| 1.3 Arrange-Act-Assert | PASS | Section comments in every new row. |
| 1.3 Document intent | PASS | Suite `.DESCRIPTION` blocks state the seams and that no row writes a file. |
| 1.4 Avoid external dependencies | PASS | No process, network, or temporary file; the parity and contract suites read committed files only. |
| 1.4 Use mocks and stubs | PASS | Invoke-DocsOnlyGitExe by git arguments, the checkpoint and file-text seams, and the not-applicable leg mocks. |
| 1.4 Environment stability | PASS | Synthetic roots under `/synthetic-worktrees/`; no global state change. |
| 1.5 Pre-submission review | PASS | This record. |
| 2.1 Clarify the objective | PASS | spec.md of issue #1296. |
| 2.1 Read existing change plans | PASS | plan.2026-12-10T10-42.md and remediation-plan.2026-12-10T20-02.md executed in order. |
| 2.1 Document the plan | PASS | The remediation plan, its preflight fix record, and one task-check record per task. |
| 2.2 Simplicity first | PASS | One shared pure classifier; each gate gains one dot-source and one call line. |
| 2.2 Reusability | PASS | The records leg now reuses the checkpoint read seam of the gate in place of its own file read. |
| 2.2 Extensibility | PASS | Seams as scriptblock parameters with defaults. |
| 2.2 Separation of concerns | PASS | Classifier performs no I/O; legs do I/O through seams. |
| 2.3 Cohesive modules | PASS | Classifier, preimplementation leg, and delegation leg are separate files. |
| 2.3 At or below 800 lines | PASS | FileSizePolicy.RepoGate passes; records leg 345 lines, classifier 483, Codex gate 499. |
| 2.3 Public versus internal | PASS | Each leg exposes one decision function to its gate. |
| 2.3 No circular dependencies | PASS | Legs dot-source the classifier; the classifier loads nothing. |
| 2.4 Descriptive names | PASS | `Get-RecordsOnly*`, `Get-OrchestrationRecordsOnly*`, `Get-ModelRoutingRecordsOnly*`. |
| 2.4 Docs and docstrings | PASS | Comment-based help on every new function. |
| 2.4 Comment why | PASS | Wiring comments name issue #1296 and the reason. |
| 2.5 Formatting | PASS | 0 of 52 files differ. |
| 2.5 Linting | PASS | 0 findings. |
| 2.5 Type checking | N/A | PowerShell. |
| 2.5 Testing | PASS | 27661 Pester tests with 0 failures, 2271 pytest passed, 157 Jest passed. |
| 2.5 Full toolchain loop | PASS | Static stages and all test groups passed on one unchanged tree. |
| 2.5 Explicit reporting | PASS | Task-check records and `remediation-gate.2026-12-10T21-19.md`. |
| 2.6 Summarize changes | PASS | Task-check records of this cycle; the orchestrator makes the single commit. |
| 2.6 Design choices explained | PASS | RD-1 to RD-3 of the remediation plan, and preflight-fixes.2026-12-10T20-32.md entry 1 for the read order. |
| 2.6 Update supporting documents | PASS | Skills corrected for CR-1 and CR-2; generator check reports no drift. |
| 2.6 Provide next steps | PASS | CI full run on the pull request under OD-1296-3. |
| 3A Python rows | N/A | No Python change. |
| 3B.1 Formatting with Invoke-Formatter | PASS | `remediation-gate.2026-12-10T21-19.md`. |
| 3B.1 Linting with PSScriptAnalyzer | PASS | 0 findings. |
| 3B.1 Fix all findings | PASS | PSReviewUnusedParameter and PSUseShouldProcess findings fixed, none suppressed. |
| 3B.1 PowerShell 5.1 and 7.6+ compatible | PASS | No `??`, `?.`, ternary, or pipeline-chain operators in the new hooks; the hooks run under pwsh 7 as every repository hook does. |
| 3B.2 Advanced functions | PASS | `[CmdletBinding()]` and `[OutputType()]` on new functions. |
| 3B.2 Parameter validation | PASS | Mandatory and AllowNull attributes. |
| 3B.2 Avoid global state | PASS | Script-scope constants only. |
| 3B.2 Error handling | PASS | Legs decline instead of throwing; a checkpoint read error counts as a checkpoint being present. |
| 3B.3 Cohesive and at or below 800 lines | PASS | See 2.3. |
| 3B.3 Approved verbs | PASS | Get, Test, ConvertFrom, ConvertTo, New. |
| 3B.3 Comment why | PASS | See 2.4. |
| 3B.4 Steps 1 to 4 and rerun | PASS | `remediation-gate.2026-12-10T21-19.md`. |
| 3C Bash rows | N/A | No Bash change. |
| 3D JSON rows | PASS | `core.json` and `orchestrator-state.json` edits keep strict JSON and existing key order; generator check no drift. |
| 4A Python unit test rows | N/A | No Python test change. |
| 4B.1 Pester v6.x | PASS | Run through the launcher on the repository Pester; new suite headers follow the repository's existing `#Requires` form. |
| 4B.1 PoshQC configuration | PASS | Launcher `pester` suite (Invoke-PoshQCParallelTest). |
| 4B.1 5.1 and 7.6+ compatible | PASS | Suites require 7.0, as the neighbouring hook suites do. |
| 4B.2 Focused, behavior, sparse mocks, organization | PASS | Rows assert decisions and texts; mocks only at seams. |
| 4B.3 File naming, structure, grouping, comments | PASS | `.Tests.ps1` under the mirrored tests tree; Describe and Context per surface. |
| 4B.4 PoshQC test command and no alternative runner | PASS | Launcher only, parallel only. |
| 5 Test coverage detail | PASS | Rows listed in the task checks of both plans. |
| 6 Test execution metrics | PASS | `remediation-gate.2026-12-10T21-19.md`. |
| 7 Code quality checks | PASS | Leak scan 0 failures. |
| CI cross-check | N/A | CI at c62240426 failed on the four guards of C1 to C4; all four pass locally. The CI run of the new head follows the commit of the orchestrator. |
| 8 Gaps and exceptions | PASS | One recorded waiver: OD-1296-3 targeted final suite. No test removed or skipped. |
| 9 Summary, 10 Verdict | PASS | Compliant; no blocking finding. |

## Code Review Template (selector `code-review-template`)

| Item | Status | Evidence |
| --- | --- | --- |
| Findings table | PASS | No Blocker or Major finding. Info: `.claude/hooks/hook-docs-only-diff.ps1` is 522 lines (guidance tier only). |
| PowerShell implementation audit | PASS | Diff of this cycle read: the adapter separates absent from empty; the read moved behind text-only checks, so a declined command keeps its result and its text. |
| Python, TypeScript, C# audits | N/A | Not in scope. |
| Test quality audit | PASS | Fail-before and pass-after evidence for the nine AC-19 rows. |
| No secrets in code | PASS | No credential or token text added. |
| No unsafe subprocess or command construction | PASS | Git arguments passed as arrays through Invoke-DocsOnlyGitExe; no string-built command. |
| Input validation at boundaries | PASS | Plain-path check rejects `..`, absolute, backslash, and control-character paths. |
| Error handling remains explicit | PASS | UNREADABLE and UNRESOLVED codes. |
| Configuration and path handling is safe | PASS | Roots normalized with forward slashes; checkpoint paths built from fixed relative paths. |
| Research log and verdict | PASS | Spec research reused; verdict PASS. |

## Feature Audit Template (selector `feature-audit-template`)

| AC | Status | Tests and evidence |
| --- | --- | --- |
| AC-1 | PASS | `admits a directory operand add of .dev/potential` (Claude), `admits a directory operand add of .dev/active/<F>` (Codex); fail-before and pass-after rows 1 and 4. |
| AC-2 | PASS | `admits a pathless commit -F over a records-only staged index` (both), `allows the AC-1 and AC-2 form <Name>` rows (`--message`, `--file`, `--trailer`). |
| AC-3 | PASS | `admits a checkpoint-free pr-author delegation with a records-only diff`. |
| AC-4 | PASS | `admits the receipt Write beneath a checkpoint-free root with a records-only diff`; `<Outcome> the receipt Write with a <Kind> diff` (mixed diff denied). |
| AC-5 | PASS | `admits a records-only diff through E1 to E7`; `allows a records-only diff with a matching --match-head-commit`. |
| AC-6 | PASS | `admits an AC-6 follow-up for <Name>`, the receipt and delegation follow-up rows, and the classifier PATH_NOT_RECORD and EVIDENCE_NOT_APPEND rows. |
| AC-7 | PASS | `denies an AC-7 follow-up in a folder an open live checkpoint holds`, delegation FOLDER_OPEN row, classifier `returns open for <Name>` (item, epic, parallel, unparseable). |
| AC-8 | PASS | Classifier `refuses <Path> with PATH_NOT_RECORD` and the mixed-set row; `keeps the base deny text with no records suffix for a code-path commit`. |
| AC-9 | PASS | Earlier rows, plus the rows for a checkpoint read that throws at the root and in another live worktree. |
| AC-10 | PASS | `keeps the decision and text when a checkpoint exists at the root`; the adapter rows for empty and null text, which count as a checkpoint; the unchanged gate suites that assert call counts. |
| AC-11 | PASS | release-pull-request.Parity and the existing gate suites pass with only not-applicable mocks added and no expected-text edit; suffix-order row. |
| AC-12 | PASS | Three `denies an --admin flag` rows; `allows a NUL-terminated docs-only diff` keeps the head pin optional. |
| AC-13 | PASS | `PromotionPr admits an issue-first folder`, `PromotionPr admits a multi-folder intake batch`; [P2-T2] removal of the module's records constants. |
| AC-14 | PASS | Both parity suites; SHA-256 equality of four copies of each hook; push-down pytest and Jest suites. |
| AC-15 | PASS | Codex gate 499 lines (legacy-codex-hook-contracts); enforcement-hooks-no-python-invocation passes. |
| AC-16 | PASS | `remediation-gate.2026-12-10T21-19.md` coverage table; new rows use seams and create no temporary file. |
| AC-17 | PASS | records-only-route-skill-contract.Tests.ps1 with the R5 and R1 to R5 tokens; generator `-Check` no drift; ledger chain suite passes. |
| AC-18 | PASS | E7 header rows of the contract suite. |
| AC-19 | PASS | `evidence/regression-testing/fail-before.2026-12-10T17-23.md` and `pass-after.2026-12-10T19-02.md`. |

### AC Status Summary

19 of 19 acceptance criteria PASS; 0 FAIL.
