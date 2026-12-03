# Policy Compliance Audit: marketplace-trusted-publishing (#724), reaudit after remediation cycle 1

**Audit Date:** 2026-12-03
**Code Under Test:** merge base `7946c1f073150d3d2050e2aa36bb39f7940796f4` of `origin/main` and reviewed head `9a44f1d128d24f0e7c4f37c12a8735b1e56daf52`; the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 1 file (new test, 118 lines, unchanged since the prior review) | 32507 tests, 7 new | PASS 32485 pass, 0 fail | 96.95% lines | 96.95% lines | N/A - no production file changed |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - zero changed TypeScript files in the branch diff (the three changed lockfiles are JSON data, not TypeScript)
- TypeScript post-change coverage artifact: N/A - zero changed TypeScript files in the branch diff
- PowerShell baseline coverage artifact: `.dev/active/0724-marketplace-trusted-publishing/evidence/baseline/pester-baseline.2026-12-03T18-04.md`
- PowerShell post-change coverage artifact: `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/final-qc-pester.2026-12-03T18-32.md`
- Per-language comparison summary: `### 1.2.1 Per-Language Coverage Comparison` and `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/coverage-comparison.2026-12-03T18-33.md`

Remediation cycle 1 (commit `9a44f1d12`) changed only three lockfiles and feature-folder evidence. No source or test file changed, so the full gate figures at the earlier head remain the governing coverage figures; `evidence/remediation-baseline/phase-0-citation.2026-12-03T18-52.md` cites them.

---

## Executive Summary

This is the reaudit after remediation cycle 1, which resolved finding F-1 of `remediation-inputs.2026-12-03T18-46.md` (NPM Audit Gate failing in all three manifests). Commit `9a44f1d12` updates `package-lock.json`, `extensions/drm-copilot/package-lock.json`, and `packages/mcp-server/package-lock.json`. The resolved versions are cross-spawn 7.1.2 in all three, and minimatch 11.0.10 and glob 14.0.7 in the root and extension manifests; I read each lockfile at the head and each has a single `node_modules/` entry for those packages, at the patched version (mcp-server has cross-spawn only). The earlier PASS for the unchanged files (the `publish` workflow, the two documents, the Pester suite) holds: `git diff --name-status d8ec28f60..HEAD` lists no modified or deleted path other than the three lockfiles; every other path is an added feature-folder file.

**Policy documents evaluated:**
- PASS `general-code-change.md`
- PASS `general-unit-test.md`
- PASS `tonality.md`
- PASS `quality-tiers.md` (no project added, no classification change)

**Language-specific policies evaluated:**
- PASS `powershell.md` (one test file, unchanged)
- PASS `ci-workflows.md` (workflow unchanged in this cycle)
- N/A Python, TypeScript, C#, Bash: zero changed source files in those languages

**Temporary artifacts cleanup:**
- PASS No temporary or one-time scripts are in the branch diff; the executor audit-gate helper script lived under the scratch directory and is not in the diff.
- PASS No ongoing tooling script was added.

Evidence-location compliance, documentation-surface, file-size, and vendored-coverage checks produced no finding.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | No test file changed in the cycle; the seven-case suite is unchanged. |
| **Isolation** | PASS | Unchanged. |
| **Fast Execution** | PASS | Unchanged; cycle selection run was 111 Pester tests plus 65 Jest tests (`task-check.R1-P1-T8`). |
| **Determinism** | PASS | Unchanged. |
| **Readability & Maintainability** | PASS | Unchanged. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | **Baseline:** 96.95% lines from `evidence/baseline/pester-baseline.2026-12-03T18-04.md`. |
| **No Coverage Regression** | PASS | **Post-change coverage:** 96.95% lines, read from the single full gate run `final-qc-pester.2026-12-03T18-32.md`. **Change:** 0.00%. The cycle changed no executable file, so the figure carries to the head. |
| **Changed Files Meet Thresholds** | PASS | Repo-wide 96.95% against the 85% line threshold. PowerShell has no branch figure and no branch threshold applies. No production file changed. |
| **New Code Coverage** | PASS | No production code added; the only new code file is a test. |
| **Comprehensive Coverage** | PASS | Unchanged seven invariants. |
| **Positive Flows** | PASS | Unchanged. |
| **Negative Flows** | PASS | Unchanged. |
| **Edge Cases** | PASS | Unchanged. |
| **Error Handling** | PASS | Unchanged. |
| **Concurrency** | N/A | Text assertion suite. |
| **State Transitions** | N/A | Stateless. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.95% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.95% lines. Change: 0.00% lines. New/changed-code coverage: 96.95% (repo-wide gate figure; the only new file is a test and cycle 1 changed no executable file). Disposition: PASS. Evidence: `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/coverage-comparison.2026-12-03T18-33.md`, `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/final-qc-pester.2026-12-03T18-32.md`, `.dev/active/0724-marketplace-trusted-publishing/evidence/remediation-baseline/phase-0-citation.2026-12-03T18-52.md`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | Unchanged suite. |
| **Arrange-Act-Assert Pattern** | PASS | Unchanged suite. |
| **Document Intent** | PASS | Unchanged suite. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | Unchanged. |
| **Use Mocks/Stubs** | N/A | Nothing to mock. |
| **Environment Stability** | PASS | No temporary file creation. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | Cycle self-review `evidence/qa-gates/self-review.2026-12-03T19-01.md` has no FAIL row; this audit repeats the checks against the tree. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `remediation-inputs.2026-12-03T18-46.md` F-1 names the advisories and the required change. |
| **Read existing change plans** | PASS | `remediation-plan.2026-12-03T18-46.md`; cycle tasks R1-P1-T1 to T8 each have a task-check record. |
| **Document the plan** | PASS | Remediation plan plus `evidence/other/preflight-fixes.2026-12-03T18-51.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | Lockfile-only resolution update through `npm audit fix` without `--force`. |
| **Reusability** | PASS | Uses the repository audit gate script `scripts/ci/Invoke-NpmAuditGate.ps1` to verify. |
| **Extensibility** | N/A | No code. |
| **Separation of concerns** | PASS | Dependency fix kept apart from the workflow change in its own commit. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | No module change. |
| **At or below the 800-line hard limit** | PASS | Logical lines: test file 118; lockfiles are generated data and not covered file types; `config/file-size-baseline.json` is not in the diff. |
| **Public vs internal** | N/A | No public API. |
| **No circular dependencies** | N/A | No module imports. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | Evidence files named `task-check.R1-P1-T<n>`, `phase-gate.R1-P1`. |
| **Docs/docstrings** | PASS | Evidence records carry Timestamp, Command, EXIT_CODE, Output Summary. |
| **Comment why, not what** | N/A | No code comment added. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | `phase-gate.R1-P1.2026-12-03T19-00.md`: root prettier check clean. |
| **2. Linting** | PASS | Same artifact: root and extension eslint exit 0. |
| **3. Type checking** | PASS | Same artifact: root and extension tsc exit 0. |
| **4. Testing** | PASS | Same artifact: Pester audit-gate selection and three Jest suites exit 0; `task-check.R1-P1-T8` records 111 Pester tests and 65 Jest tests, 0 failures. |
| **Full toolchain loop** | PASS | One clean pass, no auto-fix rewrite, EXIT_CODE 0. |
| **Explicit reporting** | PASS | Each cycle artifact carries the four required fields. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Section 9. |
| **Design choices explained** | PASS | The remediation plan states the no-`--force` and no-waiver decisions. |
| **Update supporting documents** | PASS | No document change needed in this cycle. Tonality of the new evidence prose is factual and neutral. |
| **Provide next steps** | PASS | The PR run on Linux is the final confirmation (AC-7). |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | PASS | `final-qc-static-powershell.2026-12-03T18-18.md`; no PowerShell file changed in the cycle. |
| **Linting with PSScriptAnalyzer** | PASS | Same artifact. |
| **Fix all findings** | PASS | No findings. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | Test file unchanged; no 7-only syntax. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | N/A | Test file. |
| **Parameter validation** | N/A | Test file. |
| **Avoid global state** | PASS | `$script:` scope only. |
| **Error handling** | PASS | `Resolve-Path` throws on a moved workflow. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | 118 logical lines. |
| **Approved verbs** | N/A | No function defined. |
| **Comment why** | PASS | Unchanged. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Static artifact. |
| **Step 2: Analyze** | PASS | Static artifact. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | PASS | Full gate at the earlier head and the cycle selection, exit 0. |
| **Rerun loop if needed** | PASS | One pass recorded. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | PASS | Unchanged suite. |
| **Use PoshQC Configuration** | PASS | Launcher used for the cycle selection (`task-check.R1-P1-T8`). |
| **PowerShell 5.1 & 7.6+ Compatible** | PASS | See 3B.1. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | PASS | 7 cases. |
| **Test Behavior Over Implementation** | PASS | Asserts the authentication contract. |
| **Mocking Used Sparingly** | PASS | No mocks. |
| **Organization** | PASS | **Test file:** `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1`; **Code file:** `.github/workflows/publish-extension.yml`. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | 1 Describe, 7 It. |
| **Logical Grouping** | PASS | Single Describe. |
| **Docstrings/Comments** | PASS | Header block. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | PASS | Launcher over `Invoke-PoshQCParallelTest`. |
| **No Alternative Test Runners** | PASS | Pester only. |

---

## 5. Test Coverage Detail

### publish-extension.yml invariants (7 tests, unchanged)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| publish job declares permissions contents read | Positive | n/a (text assertion) | PASS |
| publish job declares permissions id-token write | Positive | n/a | PASS |
| workflow declares no top-level permissions key | Negative | n/a | PASS |
| publish step runs vsce publish --oidc | Positive | n/a | PASS |
| workflow contains neither --pat nor VSCE_PAT | Negative | n/a | PASS |
| publish step keeps the tag guard | Positive | n/a | PASS |
| publish job declares no environment key | Negative | n/a | PASS |

**Discrimination evidence:** unchanged since the prior audit; `evidence/regression-testing/fail-before.2026-12-03T18-09.md` records 3 pass and 4 fail against the unfixed workflow.

**Cycle verification of the lockfile fix:** `evidence/remediation-baseline/audit-gate-before-{root,extension,mcp-server}.2026-12-03T18-52.md` record the repository audit gate failing (EXIT_CODE 1, expected 1) on cross-spawn GHSA-ghv9-86vm-4v8m before the change; `task-check.R1-P1-T1` to `T3` record `NPM Audit Gate: PASS` (exit 0) in each manifest after it.

**Not covered:** None applicable.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | 32507 (22 disabled), full gate at the earlier head | PASS |
| Tests Passed | 32485 | PASS |
| Tests Failed | 0 | PASS |
| Cycle selection | 111 Pester tests and 65 Jest tests, 0 failures | PASS |
| Test File Size | 118 logical lines | PASS at or below 800 lines |
| Code Coverage | 96.95% lines; no branch figure for PowerShell | PASS |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | `run_poshqc_format` | exit 0, 0 changes (earlier head; no PowerShell file changed since) | PASS |
| PSScriptAnalyzer | `Invoke-ScriptAnalyzer -Recurse` over `tests/scripts/workflows` | 0 findings | PASS |
| Pester Tests | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | exit 0, 32485 pass, 0 fail | PASS |

**For dependency manifests (this cycle):**

| Check | Result | Status |
|-------|--------|--------|
| Resolved versions read from the three lockfiles at the head | cross-spawn 7.1.2 (all three), minimatch 11.0.10 and glob 14.0.7 (root and extension), one entry each | PASS |
| `package.json` ranges | No `package.json` is in the branch diff | PASS |
| `config/npm-audit-exceptions.json` | Not in the branch diff; no waiver added | PASS |
| Repository audit gate per manifest | Read from `task-check.R1-P1-T1` to `T3` (EXIT_CODE 0, PASS in each). This reviewer had no shell, so no `npm audit` was run; the result is taken from the evidence artifacts. | PASS (evidence-read) |

**Notes:** Evidence-location scan: the branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. A search of the feature evidence for absolute user paths and `/home/` paths returned no match. Evidence is append-only: `git diff --name-status d8ec28f60..HEAD` lists status `M` for the three lockfiles only; every evidence file is status `A`. Each new cycle evidence file carries a `Timestamp` field equal to its filename stamp (checked for all `R1` and `remediation-baseline` files; no mismatch). `docs/documentation-estate/docs-profile.json` is absent, so the documentation-surface check does not apply. `.push-down-manifest.json` is not in the diff. Observation: in the extension and root lockfiles one transitive package changed its declared `engines.node` from `18 || 20 || >=22` to `20 || >=22`; the publish job uses Node 20 and the extension test workflow Node 26, and neither root nor extension `package.json` declares a Node engine, so this is informational.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| Pester full gate (local launcher) | pass | 32485 pass, 0 fail, 96.95% lines | d8ec28f60700b0a010ba9425993d618ba135ae2f (no executable file changed through 9a44f1d128d24f0e7c4f37c12a8735b1e56daf52) | `evidence/qa-gates/final-qc-pester.2026-12-03T18-32.md` |
| Remediation gate R1-P1 (format, lint, type check, selection tests) | pass | exit 0, one pass | 9a44f1d128d24f0e7c4f37c12a8735b1e56daf52 | `evidence/qa-gates/phase-gate.R1-P1.2026-12-03T19-00.md` |
| NPM Audit Gate, root, extension, mcp-server (local) | pass | `NPM Audit Gate: PASS` in each | 9a44f1d128d24f0e7c4f37c12a8735b1e56daf52 | `evidence/other/task-check.R1-P1-T1.2026-12-03T18-53.md`, `T2`, `T3` |
| NPM Audit Gate (CI, PR #1267) | fail at `f22f067c0`; pending at the reviewed head | CI run 47177119103 failed before the fix | f22f067c0032e3678120b802e075887d60940448 | `remediation-inputs.2026-12-03T18-46.md`; PR run at the reviewed head is pending-CI |
| `publish-extension.yml` PR run | pass (pending) | no result read for the reviewed head | 9a44f1d128d24f0e7c4f37c12a8735b1e56daf52 | AC-7; pending-CI, resolved at S9 |

---

## 8. Gaps and Exceptions

### Identified Gaps
- AC-7 green PR run is CI-dependent and pending. The NPM Audit Gate on the Linux runner at the new head is the final confirmation of F-1; the lockfiles were regenerated on Windows. This is pending-CI, not a blocking finding.
- Observation D-5 (non-blocking, from the prior audit): `evidence/other/preflight-fixes.2026-12-03T17-52.md` carries stamp 17-52 while the recorded write time was 17:49Z; evidence is append-only so it stays.
- Observation: the `config/npm-audit-exceptions.json` picomatch entry is reported unused by the gate (informational, from the self-review); no change made.

### Approved Exceptions
**None.** No exceptions needed.

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

The `publish` job authenticates with Marketplace Trusted Publishing, the two documents describe the flow, a seven-case Pester suite pins the invariants, and cycle 1 moved the lockfile resolutions of cross-spawn, minimatch, and glob to patched versions in three manifests so the NPM Audit Gate passes.

---

## 10. Compliance Verdict

### Overall Status: FULLY COMPLIANT

Every audited policy passes. No blocking finding. F-1 of the prior cycle is resolved per the lockfile content and the evidence records.

### Metrics Summary

- PASS 32485 of 32485 counted passing, 0 failing
- PASS 96.95% repo-wide line coverage, unchanged from baseline
- PASS no `package.json` range change, no waiver, no `--force`
- PASS format, lint, and type check clean in the remediation gate

### Recommendation

**Ready for merge** after the PR runs (NPM Audit Gate and `publish-extension.yml`) are green at the head.

---

## Appendix A: Test Inventory

### Complete Test List

1. publish-extension.yml workflow invariants › publish job declares permissions contents read
2. publish-extension.yml workflow invariants › publish job declares permissions id-token write
3. publish-extension.yml workflow invariants › workflow declares no top-level permissions key
4. publish-extension.yml workflow invariants › publish step runs vsce publish --oidc
5. publish-extension.yml workflow invariants › workflow contains neither --pat nor VSCE_PAT
6. publish-extension.yml workflow invariants › publish step keeps the tag guard
7. publish-extension.yml workflow invariants › publish job declares no environment key

---

## Appendix B: Toolchain Commands Reference

**For PowerShell:**
```powershell
# Testing (through the launcher)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-03
**Policy Version:** Current (as of audit date)
