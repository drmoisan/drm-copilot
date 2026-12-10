# Self-Review (P3-T7)

Timestamp: 2026-12-10T17-58
Command: resolve_policy_audit_template_asset with the selectors `template`, `code-review-template`, and `feature-audit-template`; each checklist walked against `git diff 333a5990366fa9db71893a5ef03ae7241293f5b0 HEAD` (merge base of `origin/main` and `HEAD`) and the item evidence
EXIT_CODE: 0
Output Summary:
- Templates: selector `template` (policy audit), selector `code-review-template` (code review), selector `feature-audit-template` (feature audit).
- Scope: 64 changed files. Production code: `ProductRename.Mapping.psm1` (rule M7 and the M2 scope move), the package literals in three PowerShell scripts, three workflows, two TypeScript constants, and one TypeScript comment. Data: `rename-mapping.json`, `mcp-servers.json`, and the generated MCP configurations. Docs: the two runbooks, three READMEs, `PUBLISHING.md`, and the CHANGELOG. Tests: one new Pester file, scope-move cases in an existing Pester file, and literal updates in seven test files. Plus the feature evidence.
- Result: 0 FAIL rows.

## Selector `template` (policy audit)

| Item | Result | Evidence |
| --- | --- | --- |
| 1.1 Independence | PASS | The new Its build their inputs in place (`Get-ProductRenameSpecMappingObject` returns a fresh object per call; in-memory strings in `OwnerRunbookStartHere.Tests.ps1`) and share no mutable state. Parallel shard runs pass. |
| 1.1 Isolation | PASS | Each scope-move It targets one rule outcome (load, M2 without moves, M2 undeclared move, M7 per case, absent key). Each Start here It targets one helper behavior. |
| 1.1 Fast execution | PASS | The new Start here suite ran in under 1 s in its shard. The product-rename selection took 183 s wall-clock across 8 workers, dominated by existing repo-gate files. |
| 1.1 Determinism | PASS | No clock, randomness, network, or temporary file in the new tests. The repository cases read two tracked files. |
| 1.1 Readability | PASS | Its are named for behavior (for example `names M7 for <Case>`, `reports a one-character difference`). |
| 1.2 Baseline coverage documented | PASS | `pester-baseline.2026-12-10T16-23.md`, `pytest-baseline.2026-12-10T16-27.md`, `jest-extension-baseline.2026-12-10T16-29.md`. |
| 1.2 No coverage regression | PASS | Pester repo 97.05% both runs; pytest lines 98.03% and branches 95.52% both runs; Jest lines 97.73% and branches 95.25% both runs. |
| 1.2 Changed files meet thresholds | PASS | Mapping 100%; Wait-Pinned 92.73%; Invoke-FullRelease 91.35%; Invoke-ReleaseVerification 100%; the three TypeScript files at or above 96.5% lines and 94.11% branches. |
| 1.2 New code coverage at least 90% | PASS | The new Mapping lines (M7 helper and M2 scope-move loop): 0 uncovered of 221 module lines. The other production changes are literal replacements on lines covered before and after. |
| 1.2 Comprehensive coverage | PASS | `ConvertFrom-ProductRenameScopeMove` is covered by 13 Its (load, 11 M7 cases, and the absent and empty cases); the M2 scope-move loop by 2 Its (`loads a mapping whose scoped to follows a declared scope move` and `names M2 for a scoped to that no declared move produces`). |
| 1.2 Positive flows | PASS | `loads a mapping whose scoped to follows a declared scope move`; `validates a mapping without scope_moves as before`; the repository Start here cases. |
| 1.2 Negative flows | PASS | 11 M7 cases; 2 M2 cases; `fails with a clear message when neither release runbook path exists`. |
| 1.2 Edge cases | PASS | Empty `scope_moves` array; CRLF versus LF; fenced heading-like lines; section longer in one copy; title-only document. |
| 1.2 Error handling | PASS | Every M7 throw path asserts the rule label `M7`; the path resolver asserts `RELEASE_RUNBOOK_NOT_FOUND`. |
| 1.2 Concurrency | N/A | No concurrent code changed. |
| 1.2 State transitions | N/A | No stateful component changed. |
| 1.3 Clear failure messages | PASS | `Get-RunbookSectionDifference` names the first differing line; `-Because` texts name the runbook path. |
| 1.3 Arrange-Act-Assert | PASS | Each It arranges an object or string, calls one function, and asserts. |
| 1.3 Document intent | PASS | Header comment of the new test file; Describe comment of the scope-move block. |
| 1.4 Avoid external dependencies | PASS | No network or process; repository reads only. |
| 1.4 Use mocks or stubs | PASS | The release-runbook existence check is injected as a scriptblock instead of mocking `Test-Path`. |
| 1.4 Environment stability | PASS | No global state or temporary file; leak scan 0 failures. |
| 1.5 Pre-submission review | PASS | This file. |
| 2.1 Clarify the objective | PASS | Issue #1286, `spec.md`, `user-story.md`. |
| 2.1 Read existing change plans | PASS | `plan.2026-12-10T10-02.md` executed in order. |
| 2.1 Document the plan | PASS | Plan file with all tasks checked; commit messages per task. |
| 2.2 Simplicity first | PASS | M7 is one helper; the M2 change is a 6-line prefix substitution. |
| 2.2 Reusability | PASS | M7 reuses `New-ProductRenameError` and the existing rule-label convention. |
| 2.2 Extensibility | PASS | `scope_moves` is a list; `-ScopeMoves` defaults to an empty array, so existing callers are unchanged. |
| 2.2 Separation of concerns | PASS | Validation in the module; the JSON data in `rename-mapping.json`. |
| 2.3 Cohesive modules | PASS | M7 lives beside M1 to M6 in the mapping module. |
| 2.3 At or below the 800-line hard limit | PASS | Largest covered changed file: `ProductRename.Mapping.psm1` at 624 lines; `FileSizePolicy.RepoGate.Tests.ps1` passed. |
| 2.3 Public vs internal | PASS | `ConvertFrom-ProductRenameScopeMove` is a module-internal helper; the public output adds one property, `ScopeMoves`. |
| 2.3 No circular dependencies | PASS | No import added. |
| 2.4 Descriptive names | PASS | `ConvertFrom-ProductRenameScopeMove`, `ScopeMoves`, `Test-RunbookSectionFirst`. |
| 2.4 Docs | PASS | Comment-based help states M7, the rule order, and the `ScopeMoves` output. |
| 2.4 Comment why | PASS | Helper comments state the rule and why the move is ordinal and prefix-based. |
| 2.5 Formatting | PASS | `final-static-*.2026-12-10T17-34.md`: 0 drift in all three languages. |
| 2.5 Linting | PASS | PSSA and `Invoke-PoshQCAnalyze` 0; Ruff 0; ESLint 0; actionlint 0. |
| 2.5 Type checking | PASS | Pyright 0; tsc 0 for both projects. |
| 2.5 Testing | PASS | Pester 34041 tests, 0 failures; pytest 17147 passed; Jest 7375 passed. |
| 2.5 Full toolchain loop | PASS | Final loop passed in one pass (no restart). |
| 2.5 Explicit reporting | PASS | Evidence files under `evidence/baseline/`, `evidence/other/`, and `evidence/qa-gates/`. |
| 2.6 Summarize changes | PASS | Commit messages per task; this file. |
| 2.6 Design choices explained | PASS | PD-1 (mapping_version 1) and PD-2 (M7 after M4) followed; recorded in the module help. |
| 2.6 Update supporting documents | PASS | Both runbooks, three READMEs, `PUBLISHING.md`, and the CHANGELOG Unreleased entry. |
| 2.6 Provide next steps | PASS | CI-dependent AC items listed as pending in the final report. |
| 3A Black | PASS | 1072 files unchanged. |
| 3A Ruff | PASS | 0 findings. |
| 3A Pyright | PASS | 0 errors. |
| 3A Pytest | PASS | 17147 passed, 6 skipped. |
| 3A Strong typing | PASS | The one Python change is a string literal in an annotated function. |
| 3A Dataclasses | N/A | No Python value object added. |
| 3A Protocols | N/A | No Python interface added. |
| 3A Avoid utility classes | N/A | No Python class added. |
| 3A Specific exceptions | N/A | No Python error path changed. |
| 3A Logging over print | N/A | No Python logging changed. |
| 3A Invariants at construction | N/A | No Python constructor changed. |
| 3B Formatting with Invoke-Formatter | PASS | 11 files, 0 drift. |
| 3B Linting with PSScriptAnalyzer | PASS | 0 findings repo-wide. |
| 3B Fix all findings | PASS | Three warnings in the new test file were fixed during P2-T2 (singular noun; parameter use). |
| 3B PowerShell 5.1 and 7.6+ compatible | PASS | The M7 helper uses `HashSet[string]`, `List[object]`, `-cnotmatch`, and `StartsWith(..., Ordinal)`, all available in 5.1. |
| 3B Advanced functions | PASS | The new helper follows the module's existing non-exported helper pattern (typed `param`). |
| 3B Parameter validation | PASS | `[object] $Raw`, `[string[]] $Names`, `[object[]] $ScopeMoves = @()`; value rules enforced by M7. |
| 3B Avoid global state | PASS | No script- or global-scope variable added to the module. |
| 3B Error handling | PASS | Each invalid shape throws `PRODUCT_RENAME_MAPPING_INVALID: M7: <detail>`. |
| 3B Cohesive and at or below 800 lines | PASS | 624 lines. |
| 3B Approved verbs | PASS | `ConvertFrom`, `Get`, `Test`, `Resolve`, `Read` (all approved). |
| 3B Comment why | PASS | Helper comments state intent and rule. |
| 3B Step 1 Format | PASS | 0 drift. |
| 3B Step 2 Analyze | PASS | 0 findings. |
| 3B Step 3 Type check | N/A | Not applicable for PowerShell. |
| 3B Step 4 Test | PASS | Final Pester gate 0 failures. |
| 3B Rerun loop if needed | PASS | Final loop: one pass. P2-T2 needed two fix rounds within its task check (analyzer warnings; two failing Its). |
| 3C shfmt, shellcheck, bats, shebang, error handling, size | N/A | No bash file changed. |
| 3D jq formatting | N/A | The JSON files changed are a data file with its existing layout (`rename-mapping.json`), the generator source, lockfiles, and generated outputs written by the generator; no governed-schema JSON changed. |
| 3D Schema validation | PASS | `rename-mapping.json` validated by `ConvertFrom-ProductRenameMappingJson` (RepoGate) and the guard; generated configs by `-Check`. |
| 3D Required $schema | N/A | No governed schema file changed. |
| 3D Strict JSON only | PASS | All changed JSON parses (`ConvertFrom-Json`, npm `ci --dry-run`, the generator). |
| 3D Deterministic key order | N/A | Key order of the hand-maintained mapping follows its existing order; generated files come from the generator. |
| 4A Use Pytest | PASS | The changed Python test runs under pytest. |
| 4A Coverage expectation | PASS | No production Python changed; repo coverage unchanged. |
| 4A Focused unit tests | PASS | One assertion literal changed. |
| 4A Mocking sparingly | N/A | No mock added. |
| 4A Organization | PASS | Unchanged location. |
| 4A Naming conventions | PASS | Unchanged names. |
| 4A Docstrings | PASS | Unchanged docstring. |
| 4A Run with pytest -n auto | PASS | `final-pytest.2026-12-10T17-50.md`. |
| 4A No alternative test runners | PASS | Launcher pytest suite only. |
| 4B Use Pester v6.x | PASS | BeforeDiscovery, BeforeAll, `-ForEach`, and `Should -BeExactly` in the new file. |
| 4B Use PoshQC configuration | PASS | Launcher `pester` suite (Invoke-PoshQCParallelTest). |
| 4B PowerShell 5.1 and 7.6+ compatible | PASS | No 7-only syntax in the new tests (no ternary, no `??`). |
| 4B Focused unit tests | PASS | 12 Its in the new file; 5 Its in the new scope-move Describe, 15 test cases (11 M7 cases). |
| 4B Behavior over implementation | PASS | Assertions on rule labels, loaded values, and rewrite output. |
| 4B Mocking used sparingly | PASS | No `Mock`; one injected scriptblock. |
| 4B Organization | PASS | `tests/scripts/docs/` is under the scan folder `tests/scripts/`; it mirrors `docs/` for the rename runbook. Scope-move cases sit in the existing mirrored file `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1`. |
| 4B File naming | PASS | `OwnerRunbookStartHere.Tests.ps1`. |
| 4B Describe and It structure | PASS | Two Describes in the new file; one new Describe in the mapping tests. |
| 4B Logical grouping | PASS | In-memory helper cases and repository cases are separate Describes. |
| 4B Docstrings | PASS | Header comment and helper comments. |
| 4B Use PoshQCTest command | PASS | Launcher route. |
| 4B No alternative test runners | PASS | Pester only. |
| 7 Code quality checks | PASS | Generator `-Check`, product rename guard, leak scan, and actionlint all exit 0. |
| CI cross-check | N/A | CI runs after push; the pending CI items are listed in the final report. |
| 8 Gaps and exceptions | PASS | No suppression, skip, or coverage exclusion added. |

## Selector `code-review-template` (code review)

| Item | Result | Evidence |
| --- | --- | --- |
| Findings table | PASS | No Blocking or Warning finding. The scope-move Its select the entry by the old package literal, which adds 7 `@danmoisan/drm-copilot-mcp` hits in a guard-tolerated test file (recorded in `scope-verification.2026-12-10T17-55.md`); not a defect. |
| Python implementation audit | PASS | One literal; typing unchanged. |
| TypeScript implementation audit | PASS | Two string constants changed in place; no type or API change; tsc clean. |
| PowerShell implementation audit | PASS | M7 runs after M4 and before M1 (PD-2). M2 applies the first matching move only (ordinal `StartsWith`, then `break`), so undeclared scope changes still fail M2. The three scripts change only package literals; the `Invoke-FullRelease.ps1` pin regex keeps its anchors and escapes. |
| C# implementation audit | N/A | No C# change. |
| Test quality audit | PASS | Each new rule branch has a failing-input case. A wrong rule label or a missing move fails an It. The Start here identity test fails on a one-character edit of either copy (the in-memory case proves the detector). |
| No secrets in code | PASS | No credential, token value, or host path added; the evidence uses `SCRATCH` and repository-relative paths. |
| No unsafe subprocess or command construction | PASS | No command string built; the workflow edits change a package literal inside existing quoted operands. |
| Input validation at boundaries | PASS | `scope_moves` is validated for type, pattern, uniqueness, and `from` not equal to `to` before use. |
| Error handling remains explicit | PASS | M7 throws coded errors; no catch added. |
| Configuration and path handling is safe | PASS | The release runbook path is resolved from two fixed repository-relative candidates; generated configs only through the generator. |
| Verdict | PASS | Ready for feature review. |

## Selector `feature-audit-template` (feature audit)

| Item | Result | Evidence |
| --- | --- | --- |
| Scope and baseline | PASS | Base `main`; head `feature/move-mcp-package-to-dmoisan-npm-scope-1286`; merge base `333a5990366fa9db71893a5ef03ae7241293f5b0`; requirements from `spec.md` and `user-story.md`. |
| AC-1 | PASS | `scope-verification.2026-12-10T17-55.md`: 0 matches; generator `-Check` no drift. |
| AC-2 | PASS | Hits match research sections 2 and 3, plus the scope-move fixture hits; `manifest.bin` Jest assertion passed. |
| AC-3 | PASS | Scope-move Its, RepoGate, guard exit 0, and the `LEGACY_NAME_TOKENS parity with the rename tool` Jest test (final Jest gate) passed. |
| AC-4 | PASS (local) | Guard exit 0 locally; the CI job `product-rename-guard / Product Rename Guard` is pending CI. |
| AC-5 | PASS | Task check P1-T4 and the final Pester gate; floor file absent from the diff. |
| AC-6 | PASS (local) | `ci --dry-run` exit 0; root lockfile absent from the diff; the CI job `NPM Audit Gate / npm audit (packages/mcp-server)` is pending CI. |
| AC-7 | PASS | `-Check` no drift; RepoGate and both push-down contract tests passed. |
| AC-8 | PASS | P2-T1 task check: every `danmoisan` hit classified. |
| AC-9 | PASS | Reviewed: step 1 status 2026-12-09 with the evidence path; step 2 status 2026-12-10 with registry facts and consequence; owner step 2 opens with the completed-status line, then the status paragraph, then items (a) to (h) in order with email verification, the authenticator app, the D-1286-6 synced-passkey fallback, the recovery codes, and each command. |
| AC-10 | PASS | Reviewed: owner step 3 signs in as `dmoisan`, opens the `@dmoisan/drm-harness-mcp` package URL, keeps the field table with npm publish enabled, and its repository note names rename Stage 2; owner step 4 states that rename Stage 2 replaces its policy. |
| AC-11 | PASS | Reviewed: step 10 and owner step 10 are deferred until the `danmoisan` account is regained; the message names `@dmoisan/drm-harness-mcp`; `npm login` as `danmoisan`; step 9 and `Order and timing` state the deferral and that `Start here` decides the order. |
| AC-12 | PASS | Reviewed: the `## Decisions and context` scope-move record states the date, the lost account, scope ownership, no prior publish of either name, and the 2026-12-10 availability check. |
| AC-13 | PASS | No tag on a range commit; no publish, deprecation, dispatch, rename, or record change. |
| AC-14 | PASS | Final static and test gates; Mapping 100%; FileSizePolicy RepoGate passed. |
| AC-15 | PASS | `runbook-consistency.2026-12-10T17-56.md`. |
| AC-16 | PASS (local) | Identical sections, first after the title in both files; the test passed locally; the CI run of the test is pending CI. |
| AC-17 | PASS | Zero-match searches and `## Terms` in both files. |
| AC-18 | PASS | Stage 2 order, Verify, and Rollback; release step 12 and owner step 12 are pointers. |
| AC-19 | PASS | All RN and RL rows applied; zero-match searches. |
| AC-20 | PASS | Stage 1 step 8 matches the migration code. |
| AC-21 | PASS | Stage 0 `dist-tags.latest` checks, step 3 pointer, step 8 rulesets. |
| AC-22 | PASS (final-phase task) | `runbook-consistency.2026-12-10T17-56.md` records each check; the feature review's repeat reading is pending. |
| AC check-off | PASS | Items verified locally are checked off in `spec.md` and `user-story.md`; AC-4, AC-6, and AC-16 stay unchecked pending CI, and AC-22 stays unchecked pending the feature review. |
