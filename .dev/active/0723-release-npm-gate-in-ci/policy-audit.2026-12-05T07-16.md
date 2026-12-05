# Policy Compliance Audit: release-npm-gate-in-ci (#723)

**Audit Date:** 2026-12-05
**Code Under Test:** merge base `19da8dc70f3b196c5fe9d4885634d00ed98ecee8` of `origin/main` and reviewed head `72321c70aa3b4407ea9ca68d8764d062a46cb937` of `bug/release-npm-gate-in-ci-723`; the diff between them lists the changed files (62 files, 3489 insertions, 1142 deletions; 18 files outside `.dev`)
**Audit Type:** Re-audit after light remediation cycle 1 (findings R1 and R2 of `remediation-inputs.2026-12-05T06-04.md`)

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 12 files (3 production plus 1 deleted production, 7 test plus 1 deleted test) | 32640 Pester tests (full run) plus 139 (cycle selection) | PASS 32622 pass, 0 fail, 18 skipped; selection 139 pass, 0 fail | 96.96% lines | 96.97% lines | 92.73% lines (Wait-PinnedMcpServerVersion.ps1) |
| GitHub Actions YAML | 2 workflow files | structural workflow suites and the token guard test (70) | PASS actionlint 0 findings; token guard 70 pass | N/A (workflow files) | N/A (workflow files) | N/A |
| JSON | 2 files (`.vscode/tasks.json`, `config/poshqc-shard-weights.json`) | N/A | PASS one detail string changed; one key removed | N/A (config files) | N/A (config files) | N/A |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: `.dev/active/0723-release-npm-gate-in-ci/evidence/baseline/pester-baseline.2026-12-04T13-14.md`
- PowerShell post-change coverage artifact: `.dev/active/0723-release-npm-gate-in-ci/evidence/qa-gates/final-qc-pester.2026-12-05T05-50.md` (full run, repo-wide figure) and `.dev/active/0723-release-npm-gate-in-ci/evidence/qa-gates/light-remediation-qc.2026-12-05T07-11.md` and `.dev/active/0723-release-npm-gate-in-ci/evidence/qa-gates/review-pester-selection.2026-12-05T07-26.md` with `artifacts/pester/powershell-coverage.xml` (selection runs after the fix, per-file figures only)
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

The previous review (stamp `2026-12-05T06-04`) found two blocking defects. Fix commit `72321c70a` changes one line in each of two production files and adds one test in each of two test files:

- R1: the `ls-remote` call of `Invoke-ReleaseTagPushGuarded` now requests `refs/tags/<tag>^{}` for both tags. Reviewer real-process probe: the shipped argument list run through the script's own `Invoke-GitExe` and `ConvertFrom-LsRemoteTagOutput` against origin maps `mcp-server-v2.0.3` to `a70c40cf` and `v2.0.3` to `fe64e5d9`, equal to `git rev-parse <tag>^{commit}`; the previous argument list still maps `mcp-server-v2.0.3` to the tag object `a806f8ea`. Closed.
- R2: `Invoke-PinnedMcpNpmView` now returns `('' + $firstLine).Trim()`. Reviewer probe: for a command that emits nothing, the new expression yields a `String` of length 0, and the previous expression raises `You cannot call a method on a null-valued expression.` Executor real-process gate run against an unlisted version exited 1 with 0 bytes on stderr. Closed.

I read the PR context summary (collected at `72321c70a`), the fix diff `489e77bf5..72321c70a`, the cycle evidence (`task-check.P0-T1`, `task-check.P0-T2`, `light-remediation-qc`, `r1-ls-remote-real-git`, `r2-gate-real-process`), and re-checked the full branch diff. As directed, I did not re-run format, lint, or test suites. Check-only probes: the two real-process probes above, a parse of `artifacts/pester/powershell-coverage.xml`, logical line counts, the evidence-location validator, `git merge-tree` against `origin/main`, and PR and run state. No new defect was found.

**Policy documents evaluated:**
- PASS `general-code-change.md`
- PASS `general-unit-test.md`
- PASS `tonality.md`
- PASS `quality-tiers.md` (`quality-tiers.yml` exists; `scripts/ci` and `scripts/dev-tools` are classified T4; no new top-level folder)

**Language-specific policies evaluated:**
- PASS `powershell.md` for format, analyzer, Pester, and coverage
- PASS `ci-workflows.md` for the two workflow files; green PR runs are pending CI
- N/A `python.md`, `typescript.md`, `csharp.md`: zero changed files under those scopes

**Temporary artifacts cleanup:**
- PASS No temporary script is in the branch diff; executor and reviewer probes lived under scratch directories outside the repository.
- PASS `git status --porcelain` in the worktree was empty at the reviewed head before this review wrote its artifacts.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | Each suite resets its seam state in `BeforeEach`; the parallel cycle selection (8 workers) and the earlier full run passed. |
| **Isolation** | PASS | One behavior per `It`; the two new cases each assert one behavior (argv patterns; empty-output return). |
| **Fast Execution** | PASS | No test sleeps; the new seam test uses an in-process function. |
| **Determinism** | PASS | git, gh, npm, sleep, and file-read seams are mocked; the new seam test uses an in-process command with no output. |
| **Readability & Maintainability** | PASS | Descriptive `It` names; `-Because` clauses on the new assertions. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | Phase 0 full Pester run: 96.96% repo-wide lines; per-file figures for the pre-existing production files. |
| **No Coverage Regression** | PASS | Final full run 96.97%; the fix replaces one covered line with one covered line in each file; per-file figures at the fixed head equal the pre-fix figures. |
| **Changed Files Meet Thresholds** | PASS | 92.73%, 98.13%, and 100% lines against the 85% line threshold; Pester measures no branch figure, so no branch threshold applies. |
| **New Code Coverage** | PASS | `scripts/ci/Wait-PinnedMcpServerVersion.ps1` 51 of 55 lines; the 4 uncovered lines are the entry block (265, 266, 267, 269). Fixed line 95 has 2 hits. |
| **Comprehensive Coverage** | PASS | The empty-output path of the real `Invoke-PinnedMcpNpmView` body is now exercised; the `ls-remote` argv is asserted to request the peeled patterns, and the parser tests cover the peeled shape. |
| **Positive Flows** | PASS | Pin on first and later attempts; fresh push of both tags; resume push; run URL returned. |
| **Negative Flows** | PASS | Absent, empty, unpinned, ambiguous, and malformed pins; registry mismatch; abort cases; seam failures. |
| **Edge Cases** | PASS | Empty npm output; annotated and lightweight tags; blank and non-tag lines. |
| **Error Handling** | PASS | Each failure path returns 1 or exits 1 with one message; the empty-output path writes no error record. |
| **Concurrency** | N/A | No concurrent code path. |
| **State Transitions** | PASS | Each remote tag state selects one path and each path has a test. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.96% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.97% lines. Change: +0.01% lines. New/changed-code coverage: 92.73% lines for the new `scripts/ci/Wait-PinnedMcpServerVersion.ps1`; `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` 97.40% to 98.13%; `scripts/dev-tools/Invoke-ReleaseVerification.ps1` 86.15% to 100%. Disposition: PASS. Evidence: `.dev/active/0723-release-npm-gate-in-ci/evidence/baseline/pester-baseline.2026-12-04T13-14.md`, `.dev/active/0723-release-npm-gate-in-ci/evidence/qa-gates/final-qc-pester.2026-12-05T05-50.md`, `.dev/active/0723-release-npm-gate-in-ci/evidence/qa-gates/light-remediation-qc.2026-12-05T07-11.md`, `artifacts/pester/powershell-coverage.xml` (reviewer parse at the fixed head: per-file 51/4, 105/2, 32/0; fixed lines 95 and 271 each covered).

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | Assertions compare exact argv entries, push lines, error prefixes, and operands. |
| **Arrange-Act-Assert Pattern** | PASS | Seam state arranged in `BeforeEach` or at the top of the `It`, one call, then assertions. |
| **Document Intent** | PASS | Suite headers state the issue and the seams mocked. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | No real git, gh, or npm call in tests; seam-body tests use in-process commands. |
| **Use Mocks/Stubs** | PASS | `Invoke-GitExe`, `Invoke-GhExe`, `Invoke-NpmExe`, `Invoke-Sleep`, the `Invoke-PinnedMcp*` seams, `Test-Path`, and `Write-Information` are mocked. |
| **Environment Stability** | PASS | No temporary file in tests. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2026-12-05T05-53.md`; the cycle adds task-check and QC records for each fix. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `issue.md` owner decision of 2026-12-04; `spec.md` R1 to R8 and AC1 to AC12; the remediation inputs name the exact fix for each finding. |
| **Read existing change plans** | PASS | `plan.2026-12-04T07-03.md`; light path tasks P0-T1 and P0-T2 in the inputs file. |
| **Document the plan** | PASS | One task-check record per light task. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | Each fix is a one-line change. |
| **Reusability** | PASS | The R2 expression matches the empty-output form already used in `Invoke-ReleaseTagPush.ps1`. |
| **Extensibility** | PASS | No parameter or interface change. |
| **Separation of concerns** | PASS | The fixes stay inside the I/O seam and the remote-state read. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | Unchanged by the cycle. |
| **At or below the 800-line hard limit** | PASS | Logical line counts at the head: `Invoke-ReleaseTagPush.ps1` 367, `Invoke-ReleaseTagPush.Tests.ps1` 365, `PublishMcpNpmWorkflow.Tests.ps1` 321, `Wait-PinnedMcpServerVersion.ps1` 270, `Wait-PinnedMcpServerVersion.Tests.ps1` 227, `Invoke-ReleaseTagPush.Resume.Tests.ps1` 202. No covered file at or above 700 lines. `config/file-size-baseline.json` is not in the diff. |
| **Public vs internal** | PASS | Entry blocks are skipped when dot-sourced. |
| **No circular dependencies** | PASS | `Invoke-ReleaseTagPush.ps1` dot-sources `Invoke-ReleaseVerification.ps1`; nothing dot-sources back. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | Approved verbs; new test names describe the behavior. |
| **Docs/docstrings** | PASS | The `.OUTPUTS` of `Invoke-PinnedMcpNpmView` (empty string for no output) now matches the body; the inline comment was updated with the expression. |
| **Comment why, not what** | PASS | The new comment states why concatenation is used. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | `light-remediation-qc.2026-12-05T07-11.md`: 0 rewrites over the four changed files. |
| **2. Linting** | PASS | Same artifact: 0 PSScriptAnalyzer findings; no workflow changed in the cycle. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | Cycle selection 139 pass, 0 fail (ten files including the name-uniqueness suite); fail-before of the R2 test recorded in `task-check.P0-T2`. |
| **Full toolchain loop** | PASS | One clean pass after the fix; full suite not re-run per the targeted-test cadence for remediation cycles. |
| **Explicit reporting** | PASS | Each evidence file carries Timestamp, Command, EXIT_CODE, and Output Summary. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Fix commit message; section 9 below. |
| **Design choices explained** | PASS | `executor-decisions` ED1 to ED5; the inputs file names each fix. |
| **Update supporting documents** | PASS | AC9 checked in `spec.md` after the R1 real-git check. |
| **Provide next steps** | PASS | AC12 at S9 after green PR runs. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: PowerShell Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | PASS | Cycle static loop: 0 rewrites. |
| **Linting with PSScriptAnalyzer** | PASS | Cycle static loop: 0 findings. |
| **Fix all findings** | PASS | No analyzer findings. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | String concatenation and `^{}` in an expandable string are valid in both. |

#### 3A.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | PASS | `CmdletBinding` and `OutputType` on every function. |
| **Parameter validation** | PASS | Mandatory parameters; `ValidateRange` on the poll budget. |
| **Avoid global state** | PASS | `$LASTEXITCODE` is the only global touched. |
| **Error handling** | PASS | The npm seam no longer raises on empty output; explicit exit codes on every path. |

#### 3A.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | Largest changed PowerShell file 367 lines. |
| **Approved verbs** | PASS | See 2.4. |
| **Comment why** | PASS | See 2.4. |

#### 3A.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Cycle static loop. |
| **Step 2: Analyze** | PASS | Cycle static loop. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | PASS | Parallel Pester selection, exit 0. |
| **Rerun loop if needed** | PASS | No restart was required after the fix. |

### Section 3B: GitHub Actions Workflow Policy Compliance

#### 3B.1 Workflow Rules

| Requirement | Status | Evidence |
|------------|--------|----------|
| **actionlint clean** | PASS | `actionlint.2026-12-05T05-36.md`: 0 findings; no workflow changed after it. |
| **Expected-failing native command resets exit code or exits explicitly** | PASS | `check-published` resets `$LASTEXITCODE` and ends `exit 0`; the poll step resets per call; the gate step propagates the child's explicit exit. |
| **Ref guards on tag-only steps** | PASS | Gate and Marketplace publish use `startsWith(github.ref, 'refs/tags/v')`; `check-published` and `Publish to npm` use the `mcp-server-v` guard. |
| **Timeouts bounded** | PASS | Gate step 300 minutes, job 330 minutes, both at most 360; schedule 244 minutes. |
| **No token secrets** | PASS | No token reference in either workflow; token guard pytest 70 passed. |
| **Green run of each modified workflow at the branch head** | PASS | Pending CI and not blocking: the branch is pushed at `72321c70a` and no PR exists yet; tracked as AC12 for S9. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: PowerShell Unit Test Policy Compliance

#### 4A.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | PASS | `Describe`/`Context`/`It` with `Should -Invoke`, `-Contain`, and `-Because`. |
| **Use PoshQC Configuration** | PASS | Launcher `run-test-suite.sh pester` over `Invoke-PoshQCParallelTest`. |
| **PowerShell 5.1 & 7.6+ Compatible** | PASS | See 3A.1. |

#### 4A.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | PASS | One behavior per `It`. |
| **Test Behavior Over Implementation** | PASS | The R2 test asserts the return value and the error stream; the R1 test asserts the command requested from git. |
| **Mocking Used Sparingly** | PASS | Mocks only at process, clock, and file seams. |
| **Organization** | PASS | **Test file:** `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1`; **Code file:** `scripts/ci/Wait-PinnedMcpServerVersion.ps1`. |

#### 4A.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | New cases placed in the existing `seam bodies` and `remote state reads` groups. |
| **Logical Grouping** | PASS | Unchanged. |
| **Docstrings/Comments** | PASS | File headers name the issue and the mocked seams. |

#### 4A.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | PASS | Launcher over `Invoke-PoshQCParallelTest`. |
| **No Alternative Test Runners** | PASS | Pester through the launcher only. |

---

## 5. Test Coverage Detail

### Wait-PinnedMcpServerVersion.ps1 (Pester)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| release and prerelease pins | Positive | `Get-PinnedMcpServerVersion` | PASS |
| absent, empty, unpinned, ambiguous, malformed pins | Negative | `Get-PinnedMcpServerVersion`, gate error path | PASS |
| match on attempt 1 and attempt N | Positive | `Wait-PinnedMcpServerVersion` | PASS |
| exhaustion and unexpected version | Error Handling | `Wait-PinnedMcpServerVersion` | PASS |
| real seam bodies, including empty npm output | Edge Case | `Invoke-PinnedMcpNpmView`, `Invoke-PinnedMcpSleep`, `Write-PinnedMcpLine` | PASS |

**Coverage:** 51 of 55 lines. **Not covered:** the entry block.

### Invoke-ReleaseTagPush.ps1 (Pester, three files)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| ls-remote parse: annotated, lightweight, non-tag lines, empty | Edge Case | `ConvertFrom-LsRemoteTagOutput` | PASS |
| ls-remote argv requests direct and peeled patterns | Positive | guarded function, step 4 | PASS |
| remote state read failures | Error Handling | guarded function | PASS |
| RELEASE_ALREADY_TAGGED, MCP_TAG_COMMIT_MISMATCH | Negative | guarded function | PASS |
| resume path, local tag reuse and mismatch, run URL, RUN_NOT_FOUND | Positive, Negative | guarded function | PASS |
| fresh path ordering, pre-check, call-site budgets | Positive | guarded function | PASS |

**Coverage:** 105 of 107 lines; the uncovered lines are the `Invoke-GitExe` body (80, 81).

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | Pester full run 32640; cycle selection 139; pytest token guard 70 | PASS |
| Tests Passed | full run 32622 (18 skipped); selection 139; pytest 70 | PASS |
| Tests Failed | 0 in each run | PASS |
| Execution Time | full run 768 s; selection 196 s wall clock | PASS |
| Test File Size | largest changed test file 365 logical lines | PASS at or below 800 lines |
| Code Coverage | see the coverage table | PASS |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | PoshQC format with a non-writing seam over the four cycle files | 0 rewrites | PASS |
| PSScriptAnalyzer | repository settings over the four cycle files | 0 findings | PASS |
| Pester Tests | launcher `pester` over the ten-file cycle selection | 139 pass, 0 fail | PASS |

**For GitHub Actions:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| actionlint | `scripts/dev-tools/run-actionlint.ps1` on both workflows | 0 findings | PASS |
| Token guard | launcher `pytest` on `test_workflow_npm_token_guard.py` | 70 pass | PASS |

**Notes:**
- Coverage freshness: the production files were last written at 06:40Z (`Invoke-ReleaseTagPush.ps1`) and 06:59Z (`Wait-PinnedMcpServerVersion.ps1`); the cycle QC run wrote `artifacts/pester/powershell-coverage.xml` at 07:10:48Z, before commit `72321c70a` (07:12:12Z), and the review coverage Stop hook graded it stale on commit time. The reviewer re-ran the same ten-file selection at the clean committed head (`evidence/qa-gates/review-pester-selection.2026-12-05T07-26.md`: 139 pass, 0 fail, report written 07:26:03Z, run scope `selection`); it reproduced the per-file figures exactly (51/4, 105/2, 32/0). The report was left in place, not restored. Its root counter is a selection figure and is not read as repo-wide; the repo-wide figure is the final-QC full run (96.97%). The fix replaces one covered line with one covered line in each file, so the repo-wide ratio is unchanged.
- Coverage exclusion: no `exclude`, `omit`, or settings-file coverage path changed; no `.push-down-manifest.json` or `vendored-coverage-exemptions.json` is in the diff.
- Generated files: no changed path is a generator output.
- No new Python: `git diff --name-only` lists no `.py` file.
- Merge state: `origin/main` equals the merge base after a fresh fetch; `git merge-tree --write-tree origin/main HEAD` exits 0.
- Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent at the head, so the check is not applicable.
- Light-path bookkeeping: the executor ticked both `## Light Fix Tasks` boxes of the earlier inputs file after the task-check evidence was written; accepted as Info.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| PowerShell QC (full Pester gate) | pass | 32622 pass, 0 fail, 96.97% lines | 489e77bf57192b2b80be19426c2ec8f5a2f7f865 | `evidence/qa-gates/final-qc-pester.2026-12-05T05-50.md` |
| PowerShell cycle selection and static loop | pass | 139 pass, 0 fail; 0 rewrites, 0 findings | 72321c70aa3b4407ea9ca68d8764d062a46cb937 | `evidence/qa-gates/light-remediation-qc.2026-12-05T07-11.md` |
| PowerShell review selection at the committed head | pass | 139 pass, 0 fail; per-file 92.73%, 98.13%, 100% | 72321c70aa3b4407ea9ca68d8764d062a46cb937 | `evidence/qa-gates/review-pester-selection.2026-12-05T07-26.md` |
| actionlint on both publish workflows | pass | 0 findings | 489e77bf57192b2b80be19426c2ec8f5a2f7f865 | `evidence/qa-gates/actionlint.2026-12-05T05-36.md` |
| Python token guard test | pass | 70 pass | 489e77bf57192b2b80be19426c2ec8f5a2f7f865 | `evidence/qa-gates/final-qc-pytest-token-guard.2026-12-05T05-52.md` |

No workflow file and no Python file changed between `489e77bf5` and `72321c70a`, so the actionlint and token-guard rows apply to the fixed head. No pull request exists for the branch; `gh run list` for the branch returned no run. The PR runs of `publish-extension.yml` and `publish-mcp-npm.yml` and the full CI are compared with these rows at S9.

---

## Evidence Location Compliance

`validate_evidence_locations.py --root <worktree>` exited 0 with no output. The branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`; every evidence file, including the five cycle records, is under `.dev/active/0723-release-npm-gate-in-ci/evidence/<kind>/`.

## Privacy and Release Safety Review

- The cycle evidence cites scratch locations as `SCRATCH/...` and names only the published package and the existing release tags; no host path or personal data was added.
- No release tag was pushed: the R1 probes are read-only `git ls-remote` and `git rev-parse`; the R2 gate run queried npm for an unlisted version and published nothing.

## Rejected Scope Narrowing

None detected. The caller directed a full re-audit of the branch diff against `main` and evidence reads for format, lint, and test results, which matches the evidence model. AC12 is CI-dependent per the spec.

---

## 8. Gaps and Exceptions

### Identified Gaps
- None blocking. AC12 is pending CI and is not a blocking finding.

### Approved Exceptions
- ED1 to ED5 record autonomous deviations from plan wording; each keeps the spec behavior.

### Removed/Skipped Tests
- `Invoke-ReleaseVerificationHelpers.Tests.ps1` deleted with its production file; the two `ConvertFrom-JsonSafely` cases moved to `Invoke-ReleaseVerification.Tests.ps1`. The cycle removed no test.

---

## 9. Summary of Changes

`publish-extension.yml` gains a tag-only gate step that waits up to 244 minutes for npm to list the pinned MCP version before the Marketplace publish. `publish-mcp-npm.yml` skips `npm publish` when the version already resolves and reports a propagation timeout as a warning. `Invoke-ReleaseTagPush.ps1` pushes both tags without waiting, confirms each workflow run, and adds a resume path that now reads the peeled tag commits. The gate's npm seam returns an empty string for empty output. The verification library is reduced to six functions. Release documentation describes the new flow and the gate-timeout recovery.

---

## 10. Compliance Verdict

### Overall Status: PASS

Toolchain, coverage, file-size, evidence-location, privacy, and workflow rules pass. R1 and R2 are closed with real-process evidence. AC12 is pending CI.

### Metrics Summary

- PASS Pester full run 32622 of 32622 counted passing; cycle selection 139 of 139; token guard 70 of 70
- PASS repo-wide PowerShell coverage 96.97% (baseline 96.96%)
- PASS new gate script 92.73% lines; changed files 98.13% and 100%
- PASS actionlint 0 findings; no token reference in either workflow
- PASS R1 and R2 closed by reviewer real-process probes

### Recommendation

**Proceed to PR authoring.** Check off AC12 at S9 after green PR runs of both publish workflows and the full CI.

---

## Appendix A: Test Inventory

### Complete Test List

1. Wait-PinnedMcpServerVersion › pin parsing: release, prerelease, absent config, empty, absent entry, unpinned, ambiguous, malformed
2. Wait-PinnedMcpServerVersion › pin errors make zero npm calls and one error line
3. Wait-PinnedMcpServerVersion › polling: exact operand, match on attempt 1 and N, exhaustion, unexpected version
4. Wait-PinnedMcpServerVersion › real seam bodies (including empty npm output), entry function with absent config, entry guard text
5. PublishExtensionWorkflow › gate step order, guard, arguments, explicit exit, schedule, timeouts, failure blocks publish, existing assertions
6. PublishMcpNpmWorkflow › check-published order, guard, operand, reset, output, notice, exit; publish condition; poll warning and mismatch error
7. Invoke-ReleaseTagPush › guard, manifests, derivation, ordering, pre-check, run confirmation
8. Invoke-ReleaseTagPush.Resume › ls-remote parse, ls-remote argv peeled patterns, remote-state failures, abort cases, resume path, fresh-path RUN_NOT_FOUND
9. Invoke-ReleaseTagPushCallSiteBudgets › run-existence budget per tag, one npm call, no publish wait
10. Invoke-ReleaseVerification › seams, registry check, run wait with URL, JSON helper, module surface

---

## Appendix B: Toolchain Commands Reference

```text
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <ten cycle files>
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py
pwsh -NoProfile -File scripts/dev-tools/run-actionlint.ps1 .github/workflows/publish-extension.yml .github/workflows/publish-mcp-npm.yml
poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-05
**Policy Version:** Current (as of audit date)
