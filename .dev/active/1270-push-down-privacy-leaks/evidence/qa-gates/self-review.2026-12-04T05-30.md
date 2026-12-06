# Self-Review: push-down-privacy-leaks (#1270)

Timestamp: 2026-12-04T05-30
Command: walk of .dev/templates/policy_audit/policy-audit.yyyy-MM-ddTHH-mm.md, code-review.yyyy-MM-ddTHH-mm.md, and feature-audit.yyyy-MM-ddTHH-mm.md (read from the repository, the stated P5-T8 exception) against the branch diff from the merge base of origin/main and HEAD; sh SCRATCH/issue-1270-privacy-review.sh for the untracked-file recheck row
EXIT_CODE: 0
Output Summary:
- Rows: 74; PASS 67, N/A 7, FAIL 0. No FAIL row, so the QA loop is not re-run.
- Supersedes self-review.2026-12-04T05-29.md, whose summary line and closing note miscounted the PASS and N/A rows (61 and 13); the 74 rows are unchanged.
- Reviewed head: the Phase 4 commit plus the uncommitted P5 restart edit (src/repo-automation-service-push-down.ts) and the P5 evidence; branch base: merge base of origin/main and HEAD; origin/main had not advanced at the last fetch.

## Policy Audit Template

| # | Checklist item | Result | Evidence |
|---|---|---|---|
| 1 | Coverage metrics by language present (baseline, post-change, new code) | PASS | evidence/qa-gates/coverage-comparison.* (PowerShell, Python, TypeScript; numeric values) |
| 2 | Coverage evidence checklist (baseline and post-change artifacts per language) | PASS | evidence/baseline/pester-baseline.*, pytest-baseline.*, jest-extension-baseline.*; evidence/qa-gates/final-pester.*, final-pytest.*, final-jest-extension.* |
| 3 | Fail-closed and evidence rules (no synthesized evidence) | PASS | every figure read from a gate artifact of this run; no value back-filled |
| 4 | CI-proven checks recorded from final-QC static artifacts | PASS | final-static-typescript.* (two passes), final-static-python.*, final-static-powershell.* |
| 5 | Temporary artifacts cleanup | PASS | helper scripts live only under SCRATCH; no temporary script in the tree |
| 6 | Independence | PASS | new Pester, Jest, and pytest cases share no state; parallel gates (Invoke-PoshQCParallelTest, pytest -n auto, Jest workers) passed |
| 7 | Isolation | PASS | one behavior per It/it (vectors, rejections, record roots, guard ordering) |
| 8 | Fast execution | PASS | Pester 676 s full, pytest 159 s, Jest 12 s; new suites run in under 2 s each |
| 9 | Determinism | PASS | fixed clocks, in-memory filesystems, injected runners; no wall clock or random input |
| 10 | Readability and maintainability | PASS | Arrange-Act-Assert comments and descriptive names in the new tests |
| 11 | Baseline coverage documented | PASS | Phase 0 baseline artifacts with repo-wide and per-file values |
| 12 | No coverage regression | PASS | coverage-comparison.*: every repo-wide and per-file value equal or higher |
| 13 | Changed files meet thresholds | PASS | coverage-comparison.*: all changed Python and TypeScript files at or above 85 line and 75 branch; PowerShell at or above 85 line; the type-only contract file stays declarations only |
| 14 | New code coverage at or above 90 percent | PASS | PushDownPrivacyScan.psm1 100 percent; push-down-privacy-guard.ts 100 percent line, 93.93 percent branch; no changed file's uncovered-line count grew |
| 15 | Comprehensive coverage of new functions | PASS | every exported function of both new modules has direct tests |
| 16 | Positive flows | PASS | vector corpus positives, default and override author, record placeholders |
| 17 | Negative flows | PASS | author rejections (empty, CR, LF, angle brackets) in TypeScript, MCP, and PowerShell; pattern-file parse failures |
| 18 | Edge cases | PASS | placeholder segments, lower-case /users/ URL, regex source text, noreply local part and domain, padded override |
| 19 | Error handling | PASS | guard throws before any write; messages omit matched and supplied values |
| 20 | Concurrency | N/A | no concurrent code path was added |
| 21 | State transitions | N/A | no stateful component was added |
| 22 | Clear failure messages | PASS | -Because text and finding lists name relative path and pattern id |
| 23 | Arrange-Act-Assert pattern | PASS | new tests carry the three sections |
| 24 | Document intent | PASS | suite headers and test names state the issue and scenario |
| 25 | Avoid external dependencies | PASS | the two service push-down suites now inject a fake runner, so no test starts a real git process; tests read tracked files only |
| 26 | Use mocks or stubs | PASS | fake CommandRunner, in-memory filesystems, Pester mocks of file cmdlets |
| 27 | Environment stability (no temporary files) | PASS | no test creates a file; Invoke-PoshQCLeakScan 0 failures |
| 28 | Pre-submission review | PASS | this artifact |
| 29 | Clarify the objective | PASS | spec.md items 1 to 8 |
| 30 | Read existing change plans | PASS | plan.2026-12-03T20-23.md executed in order |
| 31 | Document the plan | PASS | plan and per-task task-check evidence |
| 32 | Simplicity first | PASS | one pure guard module per runtime; record change limited to three written values |
| 33 | Reusability | PASS | one pattern file and one vector corpus shared by both runtimes; record tests reuse findPrivacyFindings |
| 34 | Extensibility | PASS | optional gitUserName provider and runner seams; allow rules data-driven |
| 35 | Separation of concerns | PASS | pure scan functions separate from file enumeration (PowerShell seam) and from the git lookup (TypeScript runner) |
| 36 | Cohesive modules | PASS | PushDownPrivacyScan.psm1 and push-down-privacy-guard.ts each hold one concern |
| 37 | At or below the 800-line hard limit | PASS | largest changed code file 554 lines (repo-automation-service.ts); no changed file at or above 700 lines; FileSizePolicy.RepoGate passed |
| 38 | Public vs internal | PASS | only the guard API and the record placeholder constant are exported |
| 39 | No circular dependencies | PASS | the guard imports only subprocess-runner types; new-potential-bug-entry imports workflow-command-arguments, as three other lib modules already do |
| 40 | Descriptive names | PASS | Find-PushDownPrivacyFinding, assertNoPrivacyFindings, resolveAuthor, validateAuthorOverride |
| 41 | Docs and docstrings | PASS | comment-based help and TSDoc on every new public function |
| 42 | Comment why | PASS | issue-tagged comments explain the record placeholders and the scan point |
| 43 | Toolchain formatting | PASS | prettier, black, PoshQC format: 0 drift |
| 44 | Toolchain linting | PASS | eslint, ruff, PSScriptAnalyzer: 0 findings (analyzer retry recorded in final-static-powershell.*) |
| 45 | Toolchain type checking | PASS | tsc (two configs), pyright: 0 errors |
| 46 | Toolchain testing | PASS | final Pester 0 failures, pytest 0 failures, Jest only the baseline failure |
| 47 | Full toolchain loop | PASS | one restart (TypeScript branch drop) followed by a clean static and Jest pass |
| 48 | Explicit reporting | PASS | commands and exit codes in every evidence file |
| 49 | Summarize changes and design choices | PASS | phase commit messages |
| 50 | Update supporting documents | PASS | skills, rule, agent, brief, and feature-folder records updated through sources and the generator |
| 51 | Python language section (Black, Ruff, Pyright, Pytest, typing, errors) | PASS | final-static-python.*, final-pytest.*; get_author keeps its typed signature |
| 52 | PowerShell language section (format, analyze, advanced functions, validation, global state, verbs) | PASS | final-static-powershell.*; CmdletBinding and OutputType on every new function; approved verbs Find, Get, Test, ConvertFrom |
| 53 | PowerShell 5.1 and 7.6 compatibility | N/A | the new module and gate require PowerShell 7 (#Requires -Version 7.0), as the existing scripts/ci gates do |
| 54 | Bash section | N/A | no shell script changed; two bats fixture inputs changed and their suites ran (task-check.P1-T4.*) |
| 55 | JSON section (strict JSON, schema) | PASS | config/push-down-privacy-patterns.json and the vector corpus parse; prettier clean |
| 56 | Python unit test section (Pytest, focus, organization) | PASS | tests mirror scripts/dev_tools |
| 57 | PowerShell unit test section (Pester 6, PoshQC parallel run, mirrored location) | PASS | tests/scripts/ci mirrors scripts/ci; one Invoke-PoshQCParallelTest gate |
| 58 | CI cross-check section | N/A | CI has not run on this head; the orchestrator records it at S9 |
| 59 | Gaps and exceptions | PASS | only the pending-CI criteria AC-31 and AC-38 and the recorded check (b) category deviation |

## Code Review Template

| # | Checklist item | Result | Evidence |
|---|---|---|---|
| 60 | Findings table (no Blocker or Major) | PASS | no Blocker or Major found; Info: three synthetic account names in the committed research artifact (privacy-review.*) |
| 61 | TypeScript implementation audit | PASS | guard is pure; apply scans payload entries only; exactOptionalPropertyTypes respected |
| 62 | PowerShell implementation audit | PASS | finding objects carry two properties; enumeration includes dot-entries through -Force |
| 63 | Python implementation audit | PASS | default-only change; no new public surface |
| 64 | C# implementation audit | N/A | no C# change |
| 65 | Test quality audit | PASS | vector parity across runtimes; discrimination rows in both wording suites |
| 66 | No secrets in code | PASS | no credential or token added |
| 67 | No unsafe subprocess or command construction | PASS | git config user.name runs through the CommandRunner argv form; -Author is passed as one argv element |
| 68 | Input validation at boundaries | PASS | author validated in the MCP parser, the VS Code invocation, and the PowerShell script |
| 69 | Configuration and path handling | PASS | records write placeholders; the repository gate uses Join-Path with forward-slash relative paths |
| 70 | Research log | N/A | no external research was needed |

## Feature Audit Template

| # | Checklist item | Result | Evidence |
|---|---|---|---|
| 71 | Acceptance criteria inventory from the authoritative source | PASS | spec.md AC-1 to AC-39 (full-bug) |
| 72 | Acceptance criteria evaluation | PASS | 37 PASS with evidence; AC-31 and AC-38 pending CI (ac-status.*) |
| 73 | AC check-off per tracking rules | PASS | one-at-a-time check-offs; pending-CI items unchecked |

## Privacy Recheck (P5-T8)

| # | Checklist item | Result | Evidence |
|---|---|---|---|
| 74 | Check (b) over untracked files written since P5-T6 | PASS | sh SCRATCH/issue-1270-privacy-review.sh: 10 untracked files, 154 lines; PD1 to PD4 matches 0; git user name 0; home-account segment 0 (counts only) |

N/A rows: 20, 21, 53, 54, 58, 64, 70 (7 rows). Template sections for languages not in scope (C# and Bash policy detail rows) were folded into rows 53, 54, and 64.
