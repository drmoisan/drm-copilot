# Final-Phase Self-Review ([P4-T6])

Timestamp: 2026-12-06T07-44
Command: resolve_policy_audit_template_asset with the selectors `template`, `code-review-template`, and `feature-audit-template` (MCP); each template walked against `git diff --name-status B HEAD`, B = `git merge-base origin/epic/drm-harness-rename-integration HEAD`
EXIT_CODE: 0
Output Summary: 0 FAIL rows; every applicable item PASS; items for languages or surfaces outside the change are N/A with the reason. One informational item: AC-18 and US-10 depend on integration CI and are pending, as the plan states.

Scope reviewed: the 27 non-evidence paths listed in evidence/qa-gates/scope-and-ac.2026-12-06T07-43.md (5 new PowerShell production files, 2 data files, the marker directory, 8 new Pester test files plus the support file, 1 new workflow and its test, ci.yml, the WG02 test, the workflows README, quality-tiers.yml, the four brief copies, and the plan).

## Policy audit template (`template`)

### Header table and coverage evidence checklist

| Item | Result | Evidence |
| --- | --- | --- |
| Language table: Python | N/A | no Python file changed; pytest gate 17146 passed, line 98.03%, branch 95.52%, equal to baseline |
| Language table: PowerShell | PASS | 5 production + 10 test files; final Pester 33920 passed, 0 failed; repo-wide 97.00% to 97.04%; new files 96.82% to 100% |
| Language table: Bash | N/A | no shell file changed |
| Language table: JSON | PASS | 2 data files; validated by the module loaders (M1 to M6, S1 to S6) and the TG-D18 checks |
| TypeScript baseline and post-change coverage artifacts | N/A | no TypeScript file changed (Jest selections ran only to read the brief) |
| PowerShell baseline coverage artifact | PASS | evidence/baseline/pester.2026-12-06T05-41.md |
| PowerShell post-change coverage artifact | PASS | evidence/qa-gates/pester-final.2026-12-06T07-38.md |
| Per-language comparison summary | PASS | evidence/qa-gates/coverage-comparison.2026-12-06T07-42.md |
| Non-negotiable verdict, fail-closed, and evidence rules | PASS | every artifact above exists with numeric values; no figure is inferred |
| CI-proven checks recorded | PASS | see `## CI Cross-check` below |

### Executive summary checks

| Item | Result | Evidence |
| --- | --- | --- |
| general-code-change policy | PASS | sections 2.x below |
| general-unit-test policy | PASS | sections 1.x below |
| Python code and unit test policy | N/A | no Python change |
| PowerShell code and unit test policy | PASS | sections 3B and 4B below |
| Bash shfmt, shellcheck, bats | N/A | no shell change |
| JSON format and validation | PASS | section 3D below |
| Temporary scripts deleted | PASS | every helper (static check, formatter, leak scan, actionlint, coverage readers, TG-D18 check) lives under SCRATCH, outside the repository, and none is committed |
| Ongoing tooling scripts tested | PASS | the only committed tooling is the five product-rename scripts, tested at 96.82% to 100% line coverage |

### 1. General unit test policy

| Item | Result | Evidence |
| --- | --- | --- |
| 1.1 Independence | PASS | each `It` builds its own in-memory world (`Get-ProductRenameTestWorld`); fixture functions return new data per call; suites ran in parallel shards |
| 1.1 Isolation | PASS | one behavior per `It`; files mirror the modules (Mapping, Surface, Report, tool, guard, repository gate) |
| 1.1 Fast execution | PASS | the 457 product-rename cases run in about 190 s wall clock across 7 shards, dominated by shard start-up; the slowest file is the repository gate (about 21 s, one `git ls-files` of about 44,000 paths) |
| 1.1 Determinism | PASS | no clock, randomness, network, or process in unit cases; git and gh are mocked through the wrappers; the repository gate reads the local tracked list only |
| 1.1 Readability | PASS | descriptive `It` names, header comment per file stating rule source (R1 to R10, TG-D19) |
| 1.2 Baseline coverage documented | PASS | Pester 97.00%, pytest 98.03% line / 95.52% branch, Phase 0 artifacts |
| 1.2 No coverage regression | PASS | Pester 97.04% (+0.04), pytest unchanged |
| 1.2 Changed files meet thresholds | PASS | lowest new file 96.82% against 85% |
| 1.2 New code coverage at least 90% | PASS | 199/199, 286/286, 128/129, 152/157, 63/64 |
| 1.2 Comprehensive coverage | PASS | every exported function has cases; untested lines are the guarded entry blocks and the default store's write closures (writing files is prohibited in tests) |
| 1.2 Positive flows | PASS | rewrite rows per mapping entry, claim rows, apply sequence, guard pass and findings |
| 1.2 Negative flows | PASS | every M1 to M6 and S1 to S6 rule, every marker rule, every tool exit code 2 to 7, guard exits 2, 3, 4, 7 |
| 1.2 Edge cases | PASS | NUL at byte 7999 and 8000, BOM and mixed endings, CRLF line and column, two-byte character column, overlapping span, empty token set |
| 1.2 Error handling | PASS | named-error line and exit code mapping; rethrow of an unnamed error; failing write, directory creation, move, and git calls |
| 1.2 Concurrency | N/A | no concurrent code path |
| 1.2 State transitions | PASS | folder resolution states (PENDING to OPEN, CLOSED, LOOKUP_FAILED; UNRESOLVED; MISMATCH; epic-child) and apply then re-run idempotency |
| 1.2.1 Per-language comparison | PASS | PowerShell 97.00% to 97.04%, new-code 96.82% to 100%; Python 98.03% unchanged, new-code N/A (out of scope) |
| 1.3 Clear failure messages | PASS | `-Because` texts and violation strings that name the failing path or rule (for example "is claimed by extension, not push-down") |
| 1.3 Arrange-Act-Assert | PASS | world setup, one tool or guard call, assertions |
| 1.3 Document intent | PASS | file header comments and test names |
| 1.4 Avoid external dependencies | PASS | no network or gh; the repository gate's local read-only git call is the one the spec permits |
| 1.4 Use mocks and stubs | PASS | `Invoke-GitExe` and `Invoke-GhExe` mocked with production parameter names; wrapper bodies run against a command double |
| 1.4 Environment stability | PASS | no temporary file, no `TestDrive:`, no `Set-Location`, no `$env:` write, no global variable; the leak scan reports 0 failures |
| 1.5 Pre-submission review | PASS | this file |

### 2. General code change policy

| Item | Result | Evidence |
| --- | --- | --- |
| 2.1 Clarify the objective | PASS | issue #1250, spec.md, epic #1249 |
| 2.1 Read existing change plans | PASS | plan.2026-11-28T21-22.md, epic manifest Cross-Child Contracts |
| 2.1 Document the plan | PASS | plan checked task by task; one commit per task |
| 2.2 Simplicity first | PASS | three pure modules and two wiring scripts; one regex alternation for tokens |
| 2.2 Reusability | PASS | `Test-GlobMatch` translation reused (TG-D24); shared loaders, tracked-list parser, and exit-code map used by both entry scripts |
| 2.2 Extensibility | PASS | all data in JSON (surfaces, spans, pairs, markers); later children edit rows only |
| 2.2 Separation of concerns | PASS | I/O only in the entry scripts' wrappers and store; modules are pure |
| 2.3 Cohesive modules | PASS | Mapping (tokens and bytes), Surface (claims, exclusions, resolution, moves, markers), Report (rendering) |
| 2.3 At or below the 800-line hard limit | PASS | largest file 693 lines (`ProductRename.Surface.psm1`); no file at or above 700; `ProductRename.Mapping.psm1` 585 and `ProductRename.Surface.psm1` 693 are above the 500-line guidance tier, which no gate enforces (TG-D25) |
| 2.3 Public vs internal | PASS | `Export-ModuleMember` lists the public functions; helpers are unexported |
| 2.3 No circular dependencies | PASS | Mapping imports BlastRadiusGlob; Surface and Report import Mapping; entry scripts import all three |
| 2.4 Descriptive names | PASS | approved verbs, `ProductRename` noun prefix |
| 2.4 Docs and docstrings | PASS | comment-based help on every exported function and script |
| 2.4 Comment why | PASS | comments explain the UTF-16 check order, encoding restore, closure capture, and simple-function hot path |
| 2.5 Formatting | PASS | evidence/qa-gates/final-qc-powershell-static.2026-12-06T07-25.md: 0 differing files |
| 2.5 Linting | PASS | same artifact: 0 findings; actionlint 0 findings |
| 2.5 Type checking | N/A | PowerShell has no type-check stage; no Python or TypeScript change |
| 2.5 Testing | PASS | Pester 33920 passed / 0 failed; pytest 17146 passed |
| 2.5 Full toolchain loop | PASS | final static loop completed in one pass; test gates each one run |
| 2.5 Explicit reporting | PASS | task-check, phase-gate, and final-QC artifacts record every command and exit code |
| 2.6 Summarize changes | PASS | commit messages per task; scope-and-ac artifact |
| 2.6 Design choices explained | PASS | evidence/other/executor-decisions.2026-12-06T06-17.md and executor-decisions.2026-12-06T06-58.md (TG-D20 to TG-D27); TG-D28 in task-check.P3-T1 |
| 2.6 Update supporting documents | PASS | workflows README and the four execution-environment brief copies |
| 2.6 Provide next steps | PASS | AC-18 and US-10 verified by the integration pull request CI |

### 3. Language code policy

| Item | Result | Evidence |
| --- | --- | --- |
| 3A Python items (Black, Ruff, Pyright, Pytest, typing, dataclasses, protocols, utility classes, exceptions, logging, invariants) | N/A | no Python file changed |
| 3B Formatting with Invoke-Formatter | PASS | 0 differing files |
| 3B Linting with PSScriptAnalyzer | PASS | 0 findings; suppressions carry justifications (pure `New-*` builders, closure-captured `Root`) |
| 3B Fix all findings | PASS | all findings found during task checks were fixed before commit |
| 3B PowerShell 5.1 and 7.6+ compatible | PASS (7.x) / N/A (5.1) | the repository rule and the plan require PowerShell 7; the scripts run on pwsh 7 (CI step `shell: pwsh`) |
| 3B Advanced functions | PASS | `[CmdletBinding()]` on every exported function and both scripts |
| 3B Parameter validation | PASS | mandatory parameters, `ValidateSet` for exclusion mode, in-code validation of `-Surface` (named errors by design) |
| 3B Avoid global state | PASS | only read-only script constants; no global variable |
| 3B Error handling | PASS | named errors with codes; unknown errors rethrown |
| 3B Cohesive and at or below 800 lines | PASS | largest 693 |
| 3B Approved verbs | PASS | analyzer reports no unapproved verb |
| 3B Comment why | PASS | as in 2.4 |
| 3B Steps 1 to 4 and rerun loop | PASS | format, analyze, (no type check), test; loops restarted after each rewrite |
| 3C Bash items | N/A | no shell change |
| 3D JSON formatting, deterministic key order, strict JSON | PASS | two-space JSON with fixed key order; both files parse under `ConvertFrom-Json` |
| 3D Schema validation and required `$schema` | N/A | the data files are validated by the module loaders (`schema_version` rules M4 and S1); the repository has no JSON schema for them |

### 4. Language unit test policy

| Item | Result | Evidence |
| --- | --- | --- |
| 4A Python unit test items | N/A | no Python test changed |
| 4B Use Pester v6.x | PASS | launcher `pester` suite |
| 4B Use PoshQC configuration and the PoshQC test command | PASS | `Invoke-PoshQCParallelTest` through the launcher |
| 4B PowerShell 5.1 and 7.6+ compatible | PASS (7.x) / N/A (5.1) | as 3B |
| 4B Focused unit tests | PASS | one behavior per `It` |
| 4B Test behavior over implementation | PASS | assertions on reports, exit codes, error lines, store writes, and git argument lists |
| 4B Mocking used sparingly | PASS | only the two executable wrappers and two store factories are mocked |
| 4B Organization and file naming | PASS | `tests/scripts/product-rename/*.Tests.ps1` mirror `scripts/product-rename/`; workflow test under `tests/scripts/workflows/` |
| 4B Describe/Context/It structure and logical grouping | PASS | Describe per unit, Context per concern |
| 4B Docstrings and comments | PASS | file headers |
| 4B No alternative test runners | PASS | launcher only |

### 5 to 10

| Item | Result | Evidence |
| --- | --- | --- |
| 5 Test coverage detail | PASS | per-file table in coverage-comparison; test inventory per file in the task checks |
| 6 Total, passed, failed | PASS | 33938 total, 33920 passed, 0 failed, 18 skipped |
| 6 Execution time | PASS | 740 s wall clock for the full Pester gate (baseline 780 s) |
| 6 Test file size | PASS | largest test file 400 lines |
| 6 Code coverage | PASS | 97.04% Pester lines; new files 96.82% to 100% |
| 7 Python checks | N/A | no Python change; pytest gate passed |
| 7 PowerShell checks | PASS | formatter, analyzer, Pester as above |
| 8 Identified gaps | PASS | none blocking; AC-18 and US-10 pending integration CI by design |
| 8 Approved exceptions | PASS | TG-D25 (500-line guidance tier), TG-D28 (WG02 count) recorded |
| 8 Removed or skipped tests | PASS | none removed; the 18 skipped Pester tests are pre-existing (same count at baseline) |
| 9 Summary of changes | PASS | scope-and-ac artifact |
| 10 Compliance verdict | PASS | no FAIL row |

### CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
| --- | --- | --- | --- | --- |
| poshqc / PowerShell QC | pending integration CI | local 33920 passed, 0 failed | this child's final head | evidence/qa-gates/pester-final.2026-12-06T07-38.md |
| quality-checks7 / Code Quality & Tests (3.13) | pending integration CI | local 17146 passed | this child's final head | evidence/qa-gates/pytest-final.2026-12-06T07-42.md |
| product-rename-guard / Product Rename Guard | pending integration CI (AC-18) | local guard exit 0 in `ProductRename.RepoGate.Tests.ps1` | this child's final head | evidence/other/task-check.P2-T3.2026-12-06T06-58.md |
| CI Required Gate | pending integration CI | WG01 to WG05 pass locally | this child's final head | evidence/other/task-check.P3-T1.2026-12-06T07-11.md |

Fast-mode child under `child_ci: integration_only`: no child pull request and no child CI run exist; the rows are compared by the integration pull request.

## Code review template (`code-review-template`)

| Item | Result | Evidence |
| --- | --- | --- |
| Findings table | PASS | no Blocker or Major finding; Info: `ProductRename.Mapping.psm1` and `ProductRename.Surface.psm1` exceed the 500-line guidance tier (TG-D25) |
| Python implementation audit | N/A | no Python change |
| TypeScript implementation audit | N/A | no TypeScript change |
| PowerShell: what changed well | PASS | pure modules with byte-level I/O seams; one compiled alternation per token set and glob set |
| PowerShell: API and safety notes | PASS | `SupportsShouldProcess` on the tool and its apply step, honored by `-WhatIf` (tested); analyzer clean |
| PowerShell: error handling and logging | PASS | named error lines on the error stream with exit codes; report as the only log |
| C# implementation audit | N/A | no C# change |
| Reviewed test and QA artifacts | PASS | task checks P1-T1 to P3-T2, phase gates P1 to P3, final static, Pester, pytest, coverage, scope |
| Determinism | PASS | as 1.1 |
| Isolation | PASS | as 1.1 |
| Speed | PASS | as 1.1 |
| Diagnostics | PASS | as 1.3 |
| No secrets in code | PASS | no credential, token, or host path in any changed file |
| No unsafe subprocess or command construction | PASS | git and gh run through wrappers with argument arrays; the gh shape is fixed to `issue view <N> --json state [--repo <owner>/<name>]` (tested) |
| Input validation at boundaries | PASS | every CLI parameter, both data files, every marker, every `issue.md` binding |
| Error handling remains explicit | PASS | no empty catch except the documented JSON parse fallbacks that map to named states |
| Configuration and path handling is safe | PASS | `-ReportPath` rejects absolute, drive, backslash, and `..` forms; store paths are tracked repository-relative paths |
| Research log | PASS | spec, research file, epic manifest |
| Verdict | PASS | approve for integration, AC-18 pending CI |

## Feature audit template (`feature-audit-template`)

| Item | Result | Evidence |
| --- | --- | --- |
| Scope and baseline | PASS | B derivation and Phase 0 artifacts |
| Acceptance criteria inventory | PASS | spec.md AC-01 to AC-19 (19), user-story.md US-01 to US-10 (10) |
| AC-01 to AC-17, AC-19 evaluation | PASS | per-criterion evidence in evidence/qa-gates/scope-and-ac.2026-12-06T07-43.md |
| AC-18 evaluation | N/A (pending) | integration CI under `child_ci: integration_only`; left unchecked |
| US-01 to US-09 evaluation | PASS | via the spec criteria they name |
| US-10 evaluation | N/A (pending) | integration CI; left unchecked |
| Summary | PASS | 18 of 19 spec criteria and 9 of 10 story criteria checked |
| Acceptance criteria check-off | PASS | checked in spec.md and user-story.md in [P4-T5] |
| AC status summary | PASS | spec.md 19 total, 18 checked, 1 unchecked (AC-18); user-story.md 10 total, 9 checked, 1 unchecked (US-10) |
