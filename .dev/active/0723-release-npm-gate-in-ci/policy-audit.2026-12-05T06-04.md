# Policy Compliance Audit: release-npm-gate-in-ci (#723)

**Audit Date:** 2026-12-05
**Code Under Test:** merge base `19da8dc70f3b196c5fe9d4885634d00ed98ecee8` of `origin/main` and reviewed head `489e77bf57192b2b80be19426c2ec8f5a2f7f865` of `bug/release-npm-gate-in-ci-723`; the diff between them lists the changed files (52 files, 2590 insertions, 1142 deletions; 18 files outside `.dev`)

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 12 files (3 production plus 1 deleted production, 7 test plus 1 deleted test) | 32640 Pester tests | PASS 32622 pass, 0 fail, 18 skipped | 96.96% lines | 96.97% lines | 92.73% lines (Wait-PinnedMcpServerVersion.ps1) |
| GitHub Actions YAML | 2 workflow files | structural workflow suites and the token guard test (70) | PASS actionlint 0 findings; token guard 70 pass | N/A (workflow files) | N/A (workflow files) | N/A |
| JSON | 2 files (`.vscode/tasks.json`, `config/poshqc-shard-weights.json`) | N/A | PASS one detail string changed; one key removed | N/A (config files) | N/A (config files) | N/A |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: `.dev/active/0723-release-npm-gate-in-ci/evidence/baseline/pester-baseline.2026-12-04T13-14.md`
- PowerShell post-change coverage artifact: `.dev/active/0723-release-npm-gate-in-ci/evidence/qa-gates/final-qc-pester.2026-12-05T05-50.md` (full run, repo-wide figure) and `.dev/active/0723-release-npm-gate-in-ci/evidence/qa-gates/review-pester-selection.2026-12-05T06-36.md` with `artifacts/pester/powershell-coverage.xml` (reviewer selection run at the head, per-file figures only, equal to the full run)
- Python baseline coverage artifact: N/A - zero changed Python files on the branch
- Python post-change coverage artifact: N/A - zero changed Python files on the branch
- TypeScript baseline coverage artifact: N/A - zero changed TypeScript files on the branch
- TypeScript post-change coverage artifact: N/A - zero changed TypeScript files on the branch
- C# baseline coverage artifact: N/A - zero changed C# files on the branch
- C# post-change coverage artifact: N/A - zero changed C# files on the branch
- Per-language comparison summary: `### 1.2.1 Per-Language Coverage Comparison`

---

## Executive Summary

The branch moves the release ordering guarantee (the extension is published only after npm lists the MCP server version that the bundled Codex configuration pins) from the operator's local script into `publish-extension.yml`, makes the npm publish idempotent, turns the npm propagation timeout into a warning, rewrites `Invoke-ReleaseTagPush.ps1` to push both tags without waiting and to resume when only the MCP tag was pushed, trims the verification library, and updates the release documentation.

I read the PR context summary (collected at the reviewed head), the issue, the spec, the plan, the Phase 0 baseline, the final-QC and self-review evidence, and the full diff of every production file and of the new and rewritten test files. I did not re-run format, lint, actionlint, or the test suites, as the caller directed; their results are read from the recorded evidence. I ran these check-only probes: a parse of the existing coverage report, the evidence-location validator, a privacy scan of added lines, `git merge-tree` against `origin/main`, a real-process run of the gate script against the real bundled configuration and against a scratch configuration naming an unlisted version, and a read-only `git ls-remote` against origin to exercise the tag-push remote-state parser with real output.

The probes found two defects. The tag-push resume path cannot match HEAD for the annotated tags the script itself creates, because `git ls-remote` with exact ref patterns does not return the peeled `^{}` lines (code review F2, AC9). The gate's npm seam raises an `InvalidOperation` error record on every attempt where npm prints nothing, which is every attempt before the version is listed (code review F1). Both are blocking and autonomous.

**Policy documents evaluated:**
- PASS `general-code-change.md` with two blocking correctness findings recorded in the code review
- PASS `general-unit-test.md` coverage and structure rules; test discrimination gaps for the two findings recorded in the code review
- PASS `tonality.md`
- PASS `quality-tiers.md` (`quality-tiers.yml` exists; `scripts/ci` and `scripts/dev-tools` are classified T4; no new top-level folder)

**Language-specific policies evaluated:**
- PASS `powershell.md` for format, analyzer, Pester, and coverage
- PASS `ci-workflows.md` for the two workflow files (ref guards, explicit exits, `$LASTEXITCODE` resets, timeouts, actionlint clean); green PR runs are pending CI
- N/A `python.md`, `typescript.md`, `csharp.md`: zero changed files under those scopes

**Temporary artifacts cleanup:**
- PASS No temporary script is in the branch diff; executor helpers lived under the issue scratch directory and are cited as `SCRATCH/...`.
- PASS `git status --porcelain` in the worktree is empty at the reviewed head before this review wrote its artifacts.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | Each suite resets its seam state in `BeforeEach`; the full parallel run (8 shards) passed. |
| **Isolation** | PASS | One behavior per `It`: pin parse cases, poll cases, remote-state cases, resume cases, workflow step shape. |
| **Fast Execution** | PASS | No test sleeps; the sleep cmdlet is reached only through mocked seams. |
| **Determinism** | PASS | git, gh, npm, sleep, and file-read seams are mocked; config text is supplied in memory. |
| **Readability & Maintainability** | PASS | Descriptive `It` names; comments cite requirement ids R1 to R8. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | Phase 0 full Pester run: 96.96% repo-wide lines; per-file figures for the three pre-existing production files. |
| **No Coverage Regression** | PASS | Final full run 96.97%; `Invoke-ReleaseTagPush.ps1` 97.40% to 98.13%; `Invoke-ReleaseVerification.ps1` 86.15% to 100%. |
| **Changed Files Meet Thresholds** | PASS | 92.73%, 98.13%, and 100% lines against the 85% line threshold; Pester measures no branch figure, so no branch threshold applies. |
| **New Code Coverage** | PASS | `scripts/ci/Wait-PinnedMcpServerVersion.ps1` 51 of 55 lines; the 4 uncovered lines are the entry block (lines 265 to 269). |
| **Comprehensive Coverage** | PARTIAL | Every function is exercised, but the empty-output path of the real `Invoke-PinnedMcpNpmView` body and the real `git ls-remote` output shape are not exercised (code review F1, F2). |
| **Positive Flows** | PASS | Pin on first and later attempts; fresh push of both tags; resume push; run URL returned. |
| **Negative Flows** | PASS | Missing, empty, unpinned, ambiguous, and malformed pins; registry mismatch; abort cases; seam failures. |
| **Edge Cases** | PARTIAL | Peeled-line parsing is tested only with synthetic output that the script's real command does not emit (code review F2). |
| **Error Handling** | PASS | Each failure path returns 1 or exits 1 with one message; asserted per path. |
| **Concurrency** | N/A | No concurrent code path. |
| **State Transitions** | PASS | Each remote tag state selects one path and each path has a test. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.96% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.97% lines. Change: +0.01% lines. New/changed-code coverage: 92.73% lines for the new `scripts/ci/Wait-PinnedMcpServerVersion.ps1`; `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` 97.40% to 98.13%; `scripts/dev-tools/Invoke-ReleaseVerification.ps1` 86.15% to 100%. Disposition: PASS. Evidence: `.dev/active/0723-release-npm-gate-in-ci/evidence/baseline/pester-baseline.2026-12-04T13-14.md`, `.dev/active/0723-release-npm-gate-in-ci/evidence/qa-gates/final-qc-pester.2026-12-05T05-50.md`, `artifacts/pester/powershell-coverage.xml` (reviewer parse: repo 49831 covered and 1556 missed; per-file 51/4, 105/2, 32/0).

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | Assertions compare exact push lines, error prefixes, and operands. |
| **Arrange-Act-Assert Pattern** | PASS | Seam state arranged in `BeforeEach` or at the top of the `It`, one call, then assertions. |
| **Document Intent** | PASS | Suite headers state the issue and the seams mocked. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | No real git, gh, or npm call in tests; seam-body tests use the in-process `Write-Output` cmdlet. |
| **Use Mocks/Stubs** | PASS | `Invoke-GitExe`, `Invoke-GhExe`, `Invoke-NpmExe`, `Invoke-Sleep`, the `Invoke-PinnedMcp*` seams, `Test-Path`, and `Write-Information` are mocked. |
| **Environment Stability** | PASS | No temporary file in tests; workflow and script files are read in place. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2026-12-05T05-53.md` with no FAIL row; this audit found two defects the self-review did not. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `issue.md` owner decision of 2026-12-04; `spec.md` R1 to R8 and AC1 to AC12. |
| **Read existing change plans** | PASS | `plan.2026-12-04T07-03.md`; two preflight rounds under `evidence/other/`. |
| **Document the plan** | PASS | Plan with one task-check record per task and five phase gates. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | The verification state machine is replaced by a run-existence wait; the gate is one script with four seams. |
| **Reusability** | PASS | The gate pin regex follows the `Set-CodexMcpVersionPin` line shape. |
| **Extensibility** | PASS | Gate parameters `-ConfigPath`, `-PackageName`, `-IntervalSeconds`, `-MaxAttempts`. |
| **Separation of concerns** | PASS | Parsing and polling are pure over seam results; I/O is confined to the seams. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | Gate, tag push, and verification library each hold one concern. |
| **At or below the 800-line hard limit** | PASS | Logical line counts of the added or modified covered files: largest `Invoke-ReleaseTagPush.ps1` 367 and `Invoke-ReleaseTagPush.Tests.ps1` 365. No covered file at or above 700 lines, so no Warning. `config/file-size-baseline.json` is not in the diff. |
| **Public vs internal** | PASS | Entry blocks are skipped when dot-sourced; the library has no entry point. |
| **No circular dependencies** | PASS | `Invoke-ReleaseTagPush.ps1` dot-sources `Invoke-ReleaseVerification.ps1`; nothing dot-sources back. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | Approved verbs: Get, Invoke, Write, Wait, ConvertFrom, Test. |
| **Docs/docstrings** | PARTIAL | Comment-based help on every function; the `.OUTPUTS` of `Invoke-PinnedMcpNpmView` promises an empty string for no output, which the body does not deliver (code review F1). |
| **Comment why, not what** | PASS | Workflow comments explain ordering, the exact-version operand, and the exit-code resets. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | `final-qc-static-powershell.2026-12-05T05-36.md`: 0 rewrites over ten files. |
| **2. Linting** | PASS | Same artifact: 0 PSScriptAnalyzer findings; `actionlint.2026-12-05T05-36.md`: 0 findings for both workflows. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | `final-qc-pester.2026-12-05T05-50.md`: 0 failed; `final-qc-pytest-token-guard.2026-12-05T05-52.md`: 70 passed. |
| **Full toolchain loop** | PASS | One pass of P6-T1 to P6-T3; ED5 applied before P6-T1. |
| **Explicit reporting** | PASS | Each evidence file carries Timestamp, Command, EXIT_CODE, and Output Summary. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Phase commit messages; section 9 below. |
| **Design choices explained** | PASS | `executor-decisions` ED1 to ED5. |
| **Update supporting documents** | PASS | `README.md`, `extensions/drm-copilot/PUBLISHING.md`, `.vscode/tasks.json`. |
| **Provide next steps** | PASS | AC12 at S9 after green PR runs. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: PowerShell Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | PASS | Final static artifact: 0 rewrites. |
| **Linting with PSScriptAnalyzer** | PASS | Final static artifact: 0 findings. |
| **Fix all findings** | PASS | No analyzer findings. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | No 7-only operators in the production files; the workflows run under `pwsh`. |

#### 3A.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | PASS | `CmdletBinding` and `OutputType` on every function. |
| **Parameter validation** | PASS | Mandatory parameters; `ValidateRange` on the poll budget. |
| **Avoid global state** | PASS | `$LASTEXITCODE` is the only global touched, through `Set-Variable` and `Get-Variable -Scope Global`. |
| **Error handling** | PARTIAL | Explicit exit codes on every path; the npm seam raises an uncaught statement error on empty output (code review F1). |

#### 3A.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | Largest changed PowerShell file 367 lines. |
| **Approved verbs** | PASS | See 2.4. |
| **Comment why** | PASS | See 2.4. |

#### 3A.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Static artifact. |
| **Step 2: Analyze** | PASS | Static artifact. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | PASS | Full parallel Pester gate, exit 0. |
| **Rerun loop if needed** | PASS | No restart was required. |

### Section 3B: GitHub Actions Workflow Policy Compliance

#### 3B.1 Workflow Rules

| Requirement | Status | Evidence |
|------------|--------|----------|
| **actionlint clean** | PASS | `actionlint.2026-12-05T05-36.md`: 0 findings for both workflows. |
| **Expected-failing native command resets exit code or exits explicitly** | PASS | `check-published` resets `$LASTEXITCODE` and ends `exit 0`; the poll step resets per call; the gate step ends `exit $LASTEXITCODE` from a child `pwsh -File` with explicit exits. |
| **Ref guards on tag-only steps** | PASS | Gate and Marketplace publish use `startsWith(github.ref, 'refs/tags/v')`; `check-published` and `Publish to npm` use the `mcp-server-v` guard. |
| **Timeouts bounded** | PASS | Gate step 300 minutes, job 330 minutes, both at most 360; schedule 244 minutes. |
| **No token secrets** | PASS | No `secrets.`, `NPM_TOKEN`, `NODE_AUTH_TOKEN`, or `_authToken` in either workflow; token guard pytest 70 passed. |
| **Green run of each modified workflow at the branch head** | PASS | Pending CI and not blocking: both workflows have `pull_request` path triggers that include their own file; no PR or run exists yet; tracked as AC12 for S9. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: PowerShell Unit Test Policy Compliance

#### 4A.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | PASS | `Describe`/`Context`/`It` with `Should -Invoke` and `-ParameterFilter`. |
| **Use PoshQC Configuration** | PASS | Launcher `run-test-suite.sh pester` over `Invoke-PoshQCParallelTest`. |
| **PowerShell 5.1 & 7.6+ Compatible** | PASS | See 3A.1. |

#### 4A.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | PASS | One behavior per `It`. |
| **Test Behavior Over Implementation** | PASS | Assertions on push lines, error prefixes, return codes, and step text. |
| **Mocking Used Sparingly** | PASS | Mocks only at process, clock, and file seams. |
| **Organization** | PASS | **Test file:** `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1`; **Code file:** `scripts/ci/Wait-PinnedMcpServerVersion.ps1`. |

#### 4A.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | Grouped by function and path. |
| **Logical Grouping** | PASS | Resume cases in a separate file to keep the main tag-push suite below the guidance tier. |
| **Docstrings/Comments** | PASS | File headers name the issue and the mocked seams. |

#### 4A.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | PASS | Launcher over `Invoke-PoshQCParallelTest`. |
| **No Alternative Test Runners** | PASS | Pester and the launcher pytest selection only. |

---

## 5. Test Coverage Detail

### Wait-PinnedMcpServerVersion.ps1 (Pester)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| release and prerelease pins | Positive | `Get-PinnedMcpServerVersion` | PASS |
| missing, empty, unpinned, ambiguous, malformed pins | Negative | `Get-PinnedMcpServerVersion`, gate error path | PASS |
| match on attempt 1 and attempt N | Positive | `Wait-PinnedMcpServerVersion` | PASS |
| exhaustion and unexpected version | Error Handling | `Wait-PinnedMcpServerVersion` | PASS |
| real seam bodies with in-process commands | Edge Case | `Invoke-PinnedMcpNpmView`, `Invoke-PinnedMcpSleep`, `Write-PinnedMcpLine` | PASS |

**Coverage:** 51 of 55 lines. **Not covered:** the entry block. **Not exercised:** the empty-output path of the real npm seam body (code review F1).

### Invoke-ReleaseTagPush.ps1 (Pester, three files)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| ls-remote parse: annotated, lightweight, non-tag lines, empty | Edge Case | `ConvertFrom-LsRemoteTagOutput` | PASS |
| remote state read failures | Error Handling | guarded function | PASS |
| RELEASE_ALREADY_TAGGED, MCP_TAG_COMMIT_MISMATCH | Negative | guarded function | PASS |
| resume path, local tag reuse and mismatch, run URL, RUN_NOT_FOUND | Positive, Negative | guarded function | PASS |
| fresh path ordering, pre-check, call-site budgets | Positive | guarded function | PASS |

**Coverage:** 105 of 107 lines; the uncovered lines are the `Invoke-GitExe` body.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | Pester 32640; pytest token guard 70 | PASS |
| Tests Passed | Pester 32622 (18 skipped); pytest 70 | PASS |
| Tests Failed | Pester 0; pytest 0 | PASS |
| Execution Time | Pester 768 s wall clock | PASS |
| Test File Size | largest changed test file 365 logical lines | PASS at or below 800 lines |
| Code Coverage | see the coverage table | PASS |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | PoshQC format with a non-writing seam | 0 rewrites | PASS |
| PSScriptAnalyzer | repository settings, three severities | 0 findings | PASS |
| Pester Tests | launcher `pester` | 32622 pass, 0 fail | PASS |

**For GitHub Actions:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| actionlint | `scripts/dev-tools/run-actionlint.ps1` on both workflows | 0 findings | PASS |
| Token guard | launcher `pytest` on `test_workflow_npm_token_guard.py` | 70 pass | PASS |

**Notes:**
- Coverage freshness: the newest commit touching `scripts/` or `.github/` is `98d9165b7` (05:09Z); the full-run coverage report was written 05:49Z, and the reviewer's parse of it reproduced the recorded repo-wide and per-file counters exactly. The last commit `489e77bf5` (05:54Z) adds the ED5 test file change, so the coverage Stop hook flagged the report as stale. The reviewer then ran the launcher Pester selection over the seven release test files at the head (`review-pester-selection.2026-12-05T06-36.md`: 104 pass, 0 fail). It reproduced the per-file figures exactly (51/4, 105/2, 32/0) and replaced the canonical report with a selection report. The repo-wide figure is read from the final-QC full run only.
- Coverage exclusion: no `exclude`, `omit`, or settings-file coverage path changed; `config/poshqc-shard-weights.json` lost only the key of the deleted test file. No `.push-down-manifest.json` or `vendored-coverage-exemptions.json` is in the diff.
- Generated files: no changed path is listed in `config/harness-parity-matrix.json`, and no changed path is a generator output; `README.md`, `PUBLISHING.md`, and `.vscode/tasks.json` are hand-authored.
- No new Python: `git diff --name-only` lists no `.py` file.
- Merge state: `origin/main` equals the merge base; `git merge-tree --write-tree origin/main HEAD` reports a clean merge.
- Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent at the head, so the check is not applicable.
- Reviewer real-process probes: see the code review for F1 and F2 reproduction.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| PowerShell QC (full Pester gate) | pass | 32622 pass, 0 fail, 96.97% lines | 489e77bf57192b2b80be19426c2ec8f5a2f7f865 | `evidence/qa-gates/final-qc-pester.2026-12-05T05-50.md` |
| PowerShell static (format, analyze) | pass | 0 rewrites, 0 findings | 489e77bf57192b2b80be19426c2ec8f5a2f7f865 | `evidence/qa-gates/final-qc-static-powershell.2026-12-05T05-36.md` |
| actionlint on both publish workflows | pass | 0 findings | 489e77bf57192b2b80be19426c2ec8f5a2f7f865 | `evidence/qa-gates/actionlint.2026-12-05T05-36.md` |
| Python token guard test | pass | 70 pass | 489e77bf57192b2b80be19426c2ec8f5a2f7f865 | `evidence/qa-gates/final-qc-pytest-token-guard.2026-12-05T05-52.md` |

No pull request and no CI run exist for the branch (`gh pr list` and `gh run list` for the branch returned empty). The PR runs of `publish-extension.yml` and `publish-mcp-npm.yml` (modified-workflow-needs-green-run) and the full CI are compared with these rows at S9.

---

## Evidence Location Compliance

`validate_evidence_locations.py --root .` in the worktree exited 0 with no output. The branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`; every evidence file is under `.dev/active/0723-release-npm-gate-in-ci/evidence/<kind>/` with status `A`.

## Privacy and Release Safety Review

- Added lines searched for drive-letter paths, `/Users/`, `/home/`, `AppData`, and the owner's name and mail domains: the only matches are the published npm package name `@danmoisan/drm-copilot-mcp` and the repository issue URL, both present on `main` before this change, plus the self-review sentence that names the searched patterns. Tests use synthetic values (`/repo`, `github.example`, repeated-digit commits).
- No release tag was pushed: no tag on origin points at any branch commit, and `git tag --points-at HEAD` is empty. The reviewer's `git ls-remote` probe was read-only.

## Rejected Scope Narrowing

None detected. The caller named the full branch diff against `main` and directed evidence reads for format, lint, type, test, and coverage results, which matches the evidence model. AC12 is CI-dependent per the spec.

---

## 8. Gaps and Exceptions

### Identified Gaps
- Code review F1 (blocking): the gate's npm seam raises `InvalidOperation` on empty npm output.
- Code review F2 (blocking): the tag-push resume path never matches HEAD for annotated tags; AC9 FAIL.
- AC12 is pending CI and is not a blocking finding.

### Approved Exceptions
- ED1 to ED5 record autonomous deviations from plan wording (`Write-Information` in place of `Write-Host`; run-budget assertion by behavior; empty-output handling in the tag-push reads; coverage test added before the final run). Each keeps the spec behavior.

### Removed/Skipped Tests
- `Invoke-ReleaseVerificationHelpers.Tests.ps1` deleted with its production file; the two `ConvertFrom-JsonSafely` cases moved to `Invoke-ReleaseVerification.Tests.ps1`. State-machine, classification, and check (b)/(c) cases removed with the removed functions, as `## Test Impact` of the spec lists.

---

## 9. Summary of Changes

`publish-extension.yml` gains a tag-only gate step that waits up to 244 minutes for npm to list the pinned MCP version before the Marketplace publish. `publish-mcp-npm.yml` skips `npm publish` when the version already resolves and reports a propagation timeout as a warning. `Invoke-ReleaseTagPush.ps1` pushes both tags without waiting, confirms each workflow run, and adds a resume path. The verification library is reduced to six functions. Release documentation describes the new flow and the gate-timeout recovery.

---

## 10. Compliance Verdict

### Overall Status: REMEDIATION REQUIRED

Toolchain, coverage, file-size, evidence-location, privacy, and workflow rules pass. Two blocking correctness findings (F1, F2) require a fix before PR authoring.

### Metrics Summary

- PASS Pester 32622 of 32622 counted passing; token guard 70 of 70
- PASS repo-wide PowerShell coverage 96.97% (baseline 96.96%)
- PASS new gate script 92.73% lines; changed files 98.13% and 100%
- PASS actionlint 0 findings; no token reference in either workflow
- FAIL two blocking correctness findings found by real-process probes

### Recommendation

**Remediate F1 and F2** through the light path in `remediation-inputs.2026-12-05T06-04.md`, then re-review.

---

## Appendix A: Test Inventory

### Complete Test List

1. Wait-PinnedMcpServerVersion › pin parsing: release, prerelease, missing config, empty, absent entry, unpinned, ambiguous, malformed
2. Wait-PinnedMcpServerVersion › pin errors make zero npm calls and one error line
3. Wait-PinnedMcpServerVersion › polling: exact operand, match on attempt 1 and N, exhaustion, unexpected version
4. Wait-PinnedMcpServerVersion › real seam bodies, entry function with absent config, entry guard text
5. PublishExtensionWorkflow › gate step order, guard, arguments, explicit exit, schedule, timeouts, failure blocks publish, existing assertions
6. PublishMcpNpmWorkflow › check-published order, guard, operand, reset, output, notice, exit; publish condition; poll warning and mismatch error
7. Invoke-ReleaseTagPush › guard, manifests, derivation, ordering, pre-check, run confirmation
8. Invoke-ReleaseTagPush.Resume › ls-remote parse, remote-state failures, abort cases, resume path, fresh-path RUN_NOT_FOUND
9. Invoke-ReleaseTagPushCallSiteBudgets › run-existence budget per tag, one npm call, no publish wait
10. Invoke-ReleaseVerification › seams, registry check, run wait with URL, JSON helper, module surface

---

## Appendix B: Toolchain Commands Reference

```text
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py
pwsh -NoProfile -File scripts/dev-tools/run-actionlint.ps1 .github/workflows/publish-extension.yml .github/workflows/publish-mcp-npm.yml
poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-05
**Policy Version:** Current (as of audit date)
