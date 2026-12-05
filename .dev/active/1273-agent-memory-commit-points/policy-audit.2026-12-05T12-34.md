# Policy Compliance Audit: agent-memory-commit-points (#1273)

**Audit Date:** 2026-12-05
**Code Under Test:** merge base `8d1e71ce3b8ef7c72499f36fe3d6b798c3b37fda` of `origin/main` and reviewed head `f30b8d5361f504e855c7ac17be56d2a689ce3fe8` of `bug/agent-memory-commit-points-1273`; the diff between them lists the changed files (262 files, 7941 insertions, 128 deletions)
**Audit Type:** Re-audit after remediation cycle 1

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 3 new production, 6 changed hook files in 4 copies, 1 changed module in 2 copies, 2 new and 20 changed test files | 2939 Pester testcases (reviewer selection at the head) | FAIL 2938 pass, 1 fail (AC-15 parity case, finding P1) | 96.96% lines | 96.96% lines (final-QC full run; unchanged by cycle 1 and by the merges) | 100.00%, 97.30%, 92.45% lines (three new files) |
| Bash | 1 new library, 2 changed scripts (each in 2 copies), 1 new and 4 changed bats files | 815 bats cases (full run) | PASS 815 ok, 0 not ok | 95.0% lines | 95.0% lines | 97.2% lines (cleanup_worktrees_memory_lib.sh) |
| Python | 1 changed test expectations module | 17152 pytest cases (full run) | PASS 17146 pass, 0 fail, 6 skipped | 98.03% lines, 95.52% branches | 98.03% lines, 95.52% branches | N/A - no production Python file changed |
| TypeScript | 1 changed test file | 7096 Jest cases (full run) | PASS 7096 pass, 0 fail | 97.68% lines, 95.15% branches | 97.68% lines, 95.15% branches | N/A - no production TypeScript file changed |
| JSON and YAML | 11 JSON files, `quality-tiers.yml` | N/A | PASS strict parse; `check_quality_tiers` exit 0 | N/A (config files) | N/A (config files) | N/A |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/pester-baseline.2026-12-05T03-50.md`
- PowerShell post-change coverage artifact: `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-pester.2026-12-05T10-40.md` (repo-wide), `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/phase-gate.R1-P1.2026-12-05T12-28.md` (cycle 1 per-file), and `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/review-pester-selection.R1.2026-12-05T12-48.md` (reviewer selection at the head, union of the shard reports)
- Bash baseline coverage artifact: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/bats-baseline.2026-12-05T04-22.md`
- Bash post-change coverage artifact: `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-bats.2026-12-05T11-05.md`
- Python baseline coverage artifact: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/pytest-baseline.2026-12-05T04-16.md`
- Python post-change coverage artifact: `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-pytest.2026-12-05T10-57.md` with `artifacts/python/lcov.info`
- TypeScript baseline coverage artifact: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/jest-extension-baseline.2026-12-05T04-25.md`
- TypeScript post-change coverage artifact: `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-jest-extension.2026-12-05T10-59.md` with `extensions/drm-copilot/coverage/lcov.info`
- C# baseline coverage artifact: N/A - zero changed C# files on the branch
- C# post-change coverage artifact: N/A - zero changed C# files on the branch
- Per-language comparison summary: `### 1.2.1 Per-Language Coverage Comparison` and `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/coverage-comparison.2026-12-05T11-07.md`

---

## Executive Summary

This re-audit covers the full branch diff after remediation cycle 1 (commit `7f44f99d6`) and the second `origin/main` merge (commit `f30b8d536`, which brought issue #1272). Both first-review findings are fixed and verified:

- R1: `quality-tiers.yml` now classifies `.claude/lib/agent-memory` as T3. Reviewer run of `check_quality_tiers --repo-root <worktree>` with the main checkout's environment: `quality-tiers: OK (39 entries, 39 discovered projects)`, exit 0.
- R2: the default git seam starts git through a `ProcessStartInfo` with UTF-8 output decoding, and a listed non-deleted note that cannot be read exits 1. Reviewer real-process probes from a Bash-launched `pwsh` (console `ibm437`, not forced): a note named `café.md` holding a synthetic address exits 3 with the finding line; a worktree deletion is listed and skipped with exit 0; a note held open with `FileShare.None` exits 1 with `AGENT_MEMORY_CHECK_FAILED: <path> could not be read.`
- The CHANGELOG sentence now describes the relocate-then-clear disposition.

One new blocking finding:

- P1: the second `origin/main` merge brought commit `1eef84d19` (#1272), which added the key `normalization` to pattern PD5 of `config/push-down-privacy-patterns.json`. The branch's `ConvertFrom-AgentMemoryPatternText` accepts only the entry keys `id`, `kind`, `source`, `flags`, and `description`, so it rejects the repository's own canonical pattern file. The AC-15 parity case fails at the head (reviewer Pester selection: 2939 testcases, 1 failure), so the CI Pester job fails on this head. A checkout whose `config/agent-memory.json` points at the current canonical file gets exit 2 (`AGENT_MEMORY_PRIVACY_CONFIG_INVALID: patterns entry 4 has the unknown key 'normalization'.`) at every commit point (reviewer probe; the pre-merge copy of the same file is applied and exits 0).

**Policy documents evaluated:**
- PASS `quality-tiers.md` (`quality-tiers.yml` classifies every discovered project; reviewer `check_quality_tiers` exit 0)
- PARTIAL `general-code-change.md` (full toolchain loop: the unit test stage fails at the head, finding P1)
- PARTIAL `general-unit-test.md` (a branch test fails at the head, finding P1; coverage thresholds met)
- PASS `tonality.md`

**Language-specific policies evaluated:**
- PARTIAL `powershell.md`: format and analyzer clean (cycle 1 gate); Pester selection at the head has one failure (P1); per-file coverage thresholds met
- PASS Bash: shfmt, shellcheck, and bats (unchanged since the final-QC run; neither later commit touches a bash file)
- PASS `python.md` for the one changed test module (format, lint, type, pytest)
- PASS `typescript.md` for the one changed test file (Jest)
- PASS JSON: strict parse; layout matches the merge base
- N/A `csharp.md`: zero changed C# files

**Temporary artifacts cleanup:**
- PASS No temporary script is in the branch diff; executor scratch scripts lived under `SCRATCH/`; reviewer probes and scratch repositories lived in a session scratch directory outside the repository.
- PASS `git status --porcelain` in the worktree was empty at the reviewed head before this review wrote its artifacts, its evidence record, and the spec.md check-off reversal.
- PASS The reviewer Pester run wrote shard reports under `artifacts/pester/parallel/` (gitignored); the merged `artifacts/pester/powershell-coverage.xml` and `pester-junit.xml` are byte-identical to a pre-run snapshot.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | Reviewer selection ran in 8 parallel workers; the one failure is a deterministic schema rejection, reproduced by a direct real-process probe, not an order effect. |
| **Isolation** | PASS | One unit per `Describe`; the new R2 rows target the status-record parser, the entry-point scan loop, and the default git seam separately. |
| **Fast Execution** | PASS | Reviewer selection wall-clock 172.56 s for 2939 testcases over 8 workers; no sleep in the new tests. |
| **Determinism** | PASS | The new rows use in-memory seams and a fake process (`StringReader` streams, recorded `ProcessStartInfo`); no process starts and no file is written. |
| **Readability & Maintainability** | PASS | `It` names state the scenario and outcome; `-Because` clauses on the encoding and disposal assertions. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | Phase 0 full runs: PowerShell 96.96% lines, bash 95.0% lines, Python 98.03% lines and 95.52% branches, TypeScript 97.68% lines and 95.15% branches. |
| **No Coverage Regression** | PASS | Reviewer selection at the head: every added line of the 13 modified PowerShell production files is covered; new-file figures equal the cycle 1 gate. Repo-wide figures stand from the final-QC full runs (neither later commit changes a bash, Python, or TypeScript production file; the two merges changed no branch hunk). |
| **Changed Files Meet Thresholds** | PASS | Lowest changed PowerShell production file in the full run `.codex/hooks/enforce-epic-merge-gate-review.ps1` 93.25%; bash `cleanup_worktrees_dirt_lib.sh` 94.5%. Pester and kcov measure no branch figure, so only the 85% line threshold applies to them. |
| **New Code Coverage ≥90%** | PASS | `AgentMemoryCommit.psm1` 137 of 137 lines; `Invoke-AgentMemoryCommitCheck.ps1` 72 of 74 (97.30%); `validate-agent-memory-committed.ps1` 49 of 53 (92.45%); `cleanup_worktrees_memory_lib.sh` 97.2%. |
| **Comprehensive Coverage** | PASS | Uncovered lines of the entry point are the default `-StartProcess` and `-ReadFile` bodies only. |
| **Positive Flows** | PASS | Non-ASCII note scanned and reported; deletion listed and skipped; tracked and ignored JSON. |
| **Negative Flows** | PARTIAL | Unreadable note exits 1; invalid config exits 2. The canonical pattern file with the `normalization` key is rejected as invalid (finding P1). |
| **Edge Cases** | PASS | RD2 rows (` D`, `D `, `DD`, `AD`, mixed `D ` and `??`), rename source, empty and null input, run-time-built non-ASCII path. |
| **Error Handling** | PASS | git status failure, unreadable note, and the RD3 ordering (failure line replaces earlier findings) are tested. A git start failure is not tested (code review F3, Minor). |
| **Concurrency** | N/A | The check and the hook are single reads of one checkout; the git seam drains stderr concurrently with stdout, as asserted. |
| **State Transitions** | PASS | Cleanup transitions dirty memory-only to verified clear (unchanged since the first review). |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.96% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.96% lines. Change: +0.00% lines. New/changed-code coverage: 100.00% lines for `AgentMemoryCommit.psm1`, 97.30% for `Invoke-AgentMemoryCommitCheck.ps1`, 92.45% for `validate-agent-memory-committed.ps1`; every changed line covered in the reviewer selection at the head. Disposition: PASS. Evidence: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/pester-baseline.2026-12-05T03-50.md`, `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-pester.2026-12-05T10-40.md`, `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/review-pester-selection.R1.2026-12-05T12-48.md`.
- Bash: Baseline: 95.0% lines (from the `Phase 0 baseline` artifact) -> Post-change: 95.0% lines. Change: +0.0% lines. New/changed-code coverage: 97.2% lines for `cleanup_worktrees_memory_lib.sh`; `cleanup_worktrees_dirt_lib.sh` 94.2% to 94.5%; `cleanup-worktrees.sh` 97.7% unchanged. Disposition: PASS. Evidence: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/bats-baseline.2026-12-05T04-22.md`, `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-bats.2026-12-05T11-05.md`.
- Python: Baseline: 98.03% lines and 95.52% branches (from the `Phase 0 baseline` artifact) -> Post-change: 98.03% lines and 95.52% branches. Change: +0.00% lines, +0.00% branches. New/changed-code coverage: no Python production file changed. Disposition: PASS. Evidence: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/pytest-baseline.2026-12-05T04-16.md`, `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-pytest.2026-12-05T10-57.md`, `artifacts/python/lcov.info`.
- TypeScript: Baseline: 97.68% lines and 95.15% branches (from the `Phase 0 baseline` artifact) -> Post-change: 97.68% lines and 95.15% branches. Change: +0.00% lines, +0.00% branches. New/changed-code coverage: no TypeScript production file changed. Disposition: PASS. Evidence: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/jest-extension-baseline.2026-12-05T04-25.md`, `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-jest-extension.2026-12-05T10-59.md`, `extensions/drm-copilot/coverage/lcov.info`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | The failing parity row reports the rejected key and entry (`patterns entry 4 has the unknown key 'normalization'`) through `-Because`. |
| **Arrange-Act-Assert Pattern** | PASS | The new rows mark Arrange, Act, and Assert. |
| **Document Intent** | PASS | Describe names cite review finding R2 and the spec AC. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | No real git or process start in Pester; the default git seam is driven through a fake `-StartProcess`. The AC-15 parity row reads the tracked `config/push-down-privacy-patterns.json` read-only, as specified. |
| **Use Mocks/Stubs** | PASS | Mocked: git, file, output, and process-start seams. |
| **Environment Stability** | PASS | Reviewer scan of the branch test files found no `TestDrive`, `New-TemporaryFile`, `GetTempPath`, `mktemp`, `BATS_TEST_TMPDIR`, `Set-Content`, `Out-File`, or `New-Item` call (one `Set-Content` hit is a string in a forbidden-token list). |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2026-12-05T12-30.md` and `self-review.2026-12-05T11-12.md` both report 0 FAIL rows. Both precede the second merge, so neither could observe P1. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | Issue #1273; `spec.md` AC-01 to AC-42; decisions D-1 to D-13. |
| **Read existing change plans** | PASS | `remediation-plan.2026-12-05T11-29.md` with premise corrections PC-1 to PC-3 and decisions RD1 to RD3. |
| **Document the plan** | PASS | One task-check record per remediation task (R1-P1-T1 to T7), a remediation gate, and AC verification. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | RD1 changes no process-wide setting; the status-record parser is shared by `ConvertFrom-AgentMemoryStatusText`. |
| **Reusability** | PARTIAL | The stop hook still carries its own porcelain parser (first-review F5, Info). |
| **Extensibility** | PARTIAL | The pattern-file parser rejects any entry key outside a fixed set, so a schema addition in the canonical push-down file (here `normalization`) breaks parity (finding P1). |
| **Separation of concerns** | PASS | Process start is a seam; parsing stays pure in the module. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | `.claude/lib/agent-memory` is classified T3 in `quality-tiers.yml`. |
| **At or below the 800-line hard limit** | PASS | Largest changed covered file `enforce-epic-merge-gate-review.ps1` 699 logical lines (four copies, unchanged); module 400, entry point 169, test files 307 and 300. `config/file-size-baseline.json` is not in the diff. |
| **Public vs internal** | PASS | The module adds one export, `ConvertFrom-AgentMemoryStatusRecord`. |
| **No circular dependencies** | PASS | Unchanged import structure. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | `ConvertFrom-AgentMemoryStatusRecord`, `Invoke-AgentMemoryGitProcess`. |
| **Docs/docstrings** | PASS | Help text names the new exit 1 case, the `-StartProcess` seam, and the UTF-8 decoding; the execution-environment brief matches. |
| **Comment why, not what** | PASS | The fail-closed comment states the reason. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | Cycle 1 gate: `Invoke-PoshQCFormat` rewrite count 0; black, Prettier clean. The merge brought no branch hunk. |
| **2. Linting** | PASS | Cycle 1 gate: `Invoke-PoshQCAnalyze` 0 findings; ruff and ESLint clean. |
| **3. Type checking** | PASS | Cycle 1 gate: pyright and tsc 0 errors. |
| **4. Testing** | FAIL | Reviewer Pester selection at the head: 1 failure (AC-15 parity, finding P1). |
| **Full toolchain loop** | FAIL | The unit stage fails at the head; contract checks (`check_quality_tiers`, generator `-Check`, Codex variant `--check`) pass. |
| **Explicit reporting** | PASS | Each evidence file carries Timestamp, Command, EXIT_CODE, and Output Summary. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | CHANGELOG `[Unreleased]` entry; commit `7f44f99d6` message. |
| **Design choices explained** | PASS | RD1 to RD3 in the remediation plan; D-13. |
| **Update supporting documents** | PASS | The CHANGELOG disposition sentence is corrected (`instead of discarding` no longer present); the brief bullet names both exit 1 causes. |
| **Provide next steps** | PASS | AC-42 pending the CI Required Gate. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Black** | PASS | Cycle 1 gate: 1072 files unchanged. |
| **Linting with Ruff** | PASS | 0 findings. |
| **Type checking with Pyright** | PASS | 0 errors. |
| **Testing with Pytest** | PASS | Final-QC full run 17146 passed; cycle 1 selection 172 passed. |

#### 3A.2 Python Design & Typing

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | N/A | Only a test expectations module changed (two pinned digests). |
| **Dataclasses for value objects** | N/A | No Python code structure changed. |
| **Protocols/ABCs for interfaces** | N/A | No Python code structure changed. |
| **Avoid utility classes** | N/A | No Python code structure changed. |

#### 3A.3 Python Error Handling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Specific exceptions** | N/A | No Python code structure changed. |
| **Logging over print** | N/A | No Python code structure changed. |
| **Invariants at construction** | N/A | No Python code structure changed. |

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | PASS | Cycle 1 gate rewrite count 0. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings (the `PSReviewUnusedParameter` warning for `-StartProcess` was fixed before the final pass, recorded in task-check R1-P1-T4). |
| **Fix all findings** | PASS | No open analyzer findings. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | `ProcessStartInfo.ArgumentList` needs .NET Core 2.1 or later; the entry point documents PowerShell 7+ as its host, as the existing hooks do. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | PASS | `CmdletBinding` and `OutputType` on the new functions. |
| **Parameter validation** | PARTIAL | The pattern-file entry key set lacks `normalization`, which the canonical file now carries (finding P1). |
| **Avoid global state** | PASS | No process-wide encoding change (RD1). |
| **Error handling** | PASS | Unreadable non-deletion exits 1 (reviewer probe with an exclusively locked note: exit 1). A git start failure prints PowerShell errors and exits 0 with an empty clean result (code review F3, Minor, pre-existing since the first review). |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | 400, 169, 118 lines for the new files. |
| **Approved verbs** | PASS | `ConvertFrom`, `Invoke`. |
| **Comment why** | PASS | See 2.4. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Cycle 1 gate. |
| **Step 2: Analyze** | PASS | Cycle 1 gate. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | FAIL | Reviewer selection at the head: 1 failure (P1). |
| **Rerun loop if needed** | PASS | Cycle 1 task-check R1-P1-T4 records one analyzer restart. |

### Section 3C: Bash Script Policy Compliance

#### 3C.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with shfmt** | PASS | `final-qc-static-shell`: 0 diffs; no bash file changed after it. |
| **Linting with shellcheck** | PASS | 0 findings. |
| **Testing with bats** | PASS | 815 ok, 0 not ok. |

#### 3C.2 Bash Script Design

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Portable shebang** | PASS | `#!/usr/bin/env bash` on the new library. |
| **Error handling** | PASS | Unverifiable shapes refuse with the existing `REFUSED-UNIQUE` line. |
| **At or below the 800-line hard limit** | PASS | 81, 523, and 262 lines. |

### Section 3D: JSON Configuration Policy Compliance

#### 3D.1 JSON Tooling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with jq** | PASS | No JSON file changed after the first review. |
| **Schema validation** | PASS | `quality-tiers.yml` validated by `check_quality_tiers` (exit 0). |
| **Required $schema** | PASS | Unchanged since the first review. |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | PASS | All changed JSON files parse strictly. |
| **Deterministic key order** | PASS | The new tier entry is placed before `.claude/lib/bash`, in the existing order. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

#### 4A.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | PASS | Quality-tiers and resource-contract suites in the cycle 1 gate. |
| **Coverage expectation** | PASS | Repo-wide 98.03% lines and 95.52% branches from the final-QC full run; the CI `Enforce Python coverage thresholds` result is compared at S9. |

#### 4A.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused unit tests** | PASS | Unchanged since the first review. |
| **Mocking sparingly** | N/A | No Python test added. |
| **Organization** | PASS | `tests/scripts/dev_tools` mirrors `scripts/dev_tools`. |

#### 4A.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Naming conventions** | N/A | No Python test added. |
| **Docstrings/comments** | PASS | Unchanged since the first review. |

#### 4A.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | PASS | Launcher `pytest`. |
| **No Alternative Test Runners** | PASS | Pytest only. |

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | PASS | `-ForEach` row tables and `Should` assertions. |
| **Use PoshQC Configuration** | PASS | Launcher `run-test-suite.sh pester` over `Invoke-PoshQCParallelTest`. |
| **PowerShell 5.1 & 7.6+ Compatible** | PASS | No version-specific syntax added in tests beyond the documented PowerShell 7 host. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | PASS | One scenario per new row. |
| **Test Behavior Over Implementation** | PASS | Exit codes, emitted lines, and recorded process start descriptions. |
| **Mocking Used Sparingly** | PASS | Seams only. |
| **Organization** | PASS | **Test file:** `tests/scripts/claude-lib/agent-memory/Invoke-AgentMemoryCommitCheck.Tests.ps1`; **Code file:** `.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1`. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | One `Describe` per concern. |
| **Logical Grouping** | PASS | R2 rows grouped under two Describe blocks. |
| **Docstrings/Comments** | PASS | Arrange comments state that no process starts. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | PASS | Launcher over `Invoke-PoshQCParallelTest`. |
| **No Alternative Test Runners** | PASS | Pester through the launcher only. |

---

## 5. Test Coverage Detail

### AgentMemoryCommit.psm1 (Pester)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| `ConvertFrom-AgentMemoryStatusRecord` deletion rows (` D`, `D `, `DD`, `AD`) and non-deletion rows (`??`, ` M`, `R `) | Positive, Edge Case | status-record parser | PASS |
| mixed `D ` and `??` records for one path; rename source unlisted; empty and null input; non-ASCII path | Edge Case | status-record parser | PASS |
| push-down privacy pattern parity (spec AC-15) | Positive | `ConvertFrom-AgentMemoryPatternText` | FAIL (P1) |

**Coverage:** 137 of 137 lines.

### Invoke-AgentMemoryCommitCheck.ps1 (Pester)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| scans and reports a note whose name holds a non-ASCII character | Positive | scan loop | PASS |
| unreadable untracked note exits 1; unreadable staged deletion skipped; unreadable note after a finding reports only the failure line | Negative, Error Handling | scan loop | PASS |
| default git seam: no shell, UTF-8 without BOM, trimmed output, disposal | Positive | `Invoke-AgentMemoryGitProcess` | PASS |

**Coverage:** 72 of 74 lines. **Not covered:** the default `-StartProcess` and `-ReadFile` bodies.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | Reviewer Pester selection 2939; final-QC full runs pytest 17152, Jest 7096, bats 815 | PASS |
| Tests Passed | Pester selection 2938; pytest 17146 (6 skipped); Jest 7096; bats 815 | PASS |
| Tests Failed | Pester selection 1 (AC-15 parity, P1) | FAIL |
| Execution Time | Pester selection 172.56 s (8 workers) | PASS |
| Functions/Classes Tested | 22 of 22 functions in the three new PowerShell files | PASS |
| Test File Size | largest changed test file 562 logical lines (`additive-index-union.test.ts`) | PASS at or below 800 lines |
| Code Coverage | see the coverage table | PASS |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | `Invoke-PoshQCFormat -Root` (cycle 1 gate) | rewrite count 0 | PASS |
| PSScriptAnalyzer | `Invoke-PoshQCAnalyze -Root` (cycle 1 gate) | 0 findings | PASS |
| Pester Tests | launcher `pester` selection at the head (reviewer run) | 2938 pass, 1 fail | FAIL |

**For repository contract checks:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Tier classification | `check_quality_tiers --repo-root <worktree>` (reviewer run) | `quality-tiers: OK (39 entries, 39 discovered projects)`, exit 0 | PASS |
| Harness generation drift | `Invoke-HarnessGeneration.ps1 -Check` (reviewer run) | `harness-generation: no drift`, exit 0 | PASS |
| Codex agent variants | `generate_codex_agent_variants.py --check` (reviewer run) | exit 0 | PASS |
| Evidence locations | `validate_evidence_locations.py --root <worktree>` (reviewer run) | exit 0 | PASS |

**Notes:**
- Merge neutrality: the per-path numstat of `e06d47f83..7f44f99d6` (branch before the second sync) equals that of `8d1e71ce3..f30b8d536` (262 paths), so the merge changed no branch hunk. It did change a file a branch test reads (`config/push-down-privacy-patterns.json`), which is finding P1. `git merge-tree --write-tree origin/main HEAD` exits 0.
- Gate change: both `enforce-orchestration-preimplementation-gate.ps1` files have numstat 1 added, 1 removed; the changed line is the index-0 line of `Test-ImplementationCommand`. No hook file changed between `0f3d15325` and the head.
- Issue #1272 files: `scripts/ci/PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json`, `push-down-privacy-guard.ts`, `.gitignore`, and `.gitattributes` are not in the branch diff.
- Coverage exclusion: no `exclude`, `omit`, or settings-file coverage path changed; no `.push-down-manifest.json` or `vendored-coverage-exemptions.json` is in the diff.
- Generated files and mirrors: generator check reports no drift; each of the 49 changed `.claude`, `.codex`, `.agents`, and `.github/instructions` files is byte-identical to its bundle copy; the four execution-environment brief copies share SHA-256 `0b26b5fd...`; both lib bundle copies match their roots.
- No new Python: `git diff --diff-filter=A --name-only -- '*.py'` lists nothing.
- Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent at the head, so the check is not applicable.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| PowerShell format and analyzer | pass | rewrite count 0, 0 findings | 7f44f99d67c8f02d76a60e6c078fafded3e12e21 | `evidence/qa-gates/phase-gate.R1-P1.2026-12-05T12-28.md` |
| PowerShell Pester full gate | pass | 33036 pass, 0 fail, 96.96% lines | 19d8ec4d84e4ae57091e6d80074c0f18cda26099 | `evidence/qa-gates/final-qc-pester.2026-12-05T10-40.md` |
| PowerShell Pester remediation gate | pass | 1604 pass, 0 fail; new files 100.00%, 97.30% | 7f44f99d67c8f02d76a60e6c078fafded3e12e21 | `evidence/qa-gates/phase-gate.R1-P1.2026-12-05T12-28.md` |
| PowerShell Pester review selection at the head | fail | 2938 pass, 1 fail (AC-15 parity) | f30b8d5361f504e855c7ac17be56d2a689ce3fe8 | `evidence/qa-gates/review-pester-selection.R1.2026-12-05T12-48.md` |
| Python format, lint, type, pytest | pass | 0 changes, 0 findings, 0 errors; 17146 pass; 98.03% lines, 95.52% branches | 19d8ec4d84e4ae57091e6d80074c0f18cda26099 | `evidence/qa-gates/final-qc-static-python.2026-12-05T09-24.md`, `final-qc-pytest.2026-12-05T10-57.md` |
| TypeScript lint, type, Jest | pass | 0 findings, 0 errors, 7096 pass | 19d8ec4d84e4ae57091e6d80074c0f18cda26099 | `evidence/qa-gates/final-qc-static-typescript.2026-12-05T09-24.md`, `final-qc-jest-extension.2026-12-05T10-59.md` |
| Shell format, lint, bats | pass | 0 diffs, 0 findings, 815 ok | 19d8ec4d84e4ae57091e6d80074c0f18cda26099 | `evidence/qa-gates/final-qc-static-shell.2026-12-05T09-24.md`, `final-qc-bats.2026-12-05T11-05.md` |
| tier-classification (check_quality_tiers) | pass | 39 entries, 39 discovered projects | f30b8d5361f504e855c7ac17be56d2a689ce3fe8 | reviewer run against the worktree |

No CI run on the PR head was consulted. The Pester row at the head predicts a failing CI Pester job for this head; the orchestrator compares these rows with CI at S9.

---

## Evidence Location Compliance

`validate_evidence_locations.py --root <worktree>` exited 0 with no output. The branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. The reviewer evidence record is written to `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/`.

## Privacy Review

- Reviewer scan of the 4520 added non-`.dev` lines for home and drive paths, the host user name, and email addresses outside synthetic domains: no match. Scan of the added `.dev` lines for host paths: no match; the `Owner:` handle and issue URL follow the repository convention (897 existing `.dev` files on `main` carry the same `Owner:` field).
- The cycle 1 probe and gate records use the tokens `SCRATCH`, `<this worktree>`, and `<main checkout>`; none names a host path.
- The release note and the destination statement name no destination; `config/agent-memory.json` is not added.

## Rejected Scope Narrowing

None detected. The caller directed a full re-audit of the branch against the merge base of `origin/main` and `HEAD`. The caller's statement that the branch does not edit the #1272 files is accurate; it did not narrow scope, and this review still evaluated the effect of those files on the branch's tests (finding P1).

---

## 8. Gaps and Exceptions

### Identified Gaps
- P1 (blocking): `ConvertFrom-AgentMemoryPatternText` rejects the `normalization` entry key that the canonical `config/push-down-privacy-patterns.json` now carries; the AC-15 parity case fails at the head and a pointer to the canonical file halts every commit point with exit 2.
- Minor (non-blocking): a git start failure yields exit 0 with an empty clean result instead of exit 1 (code review F3).

### Approved Exceptions
- D-11: bats task checks run the whole bats suite because the launcher has no bats selection.
- D-12: one extra planner round under the owner's standing autonomous instruction.
- D-13: cycle 1 ran proportionate.

### Removed/Skipped Tests
- **None.** No test was removed or skipped by the branch.

---

## 9. Summary of Changes

Cycle 1 added the tier entry, made the commit check decode git output as UTF-8 through a process-start seam, made an unreadable non-deleted note fail closed, updated the brief, and corrected the release note. The second `origin/main` merge brought a pattern-file schema addition that the branch's strict parser rejects.

---

## 10. Compliance Verdict

### Overall Status: ❌ NON-COMPLIANT

R1, R2, and F3 from the first review are fixed and verified by reviewer runs and real-process probes. The unit test stage fails at the head because of finding P1, a one-key schema gap introduced by the interaction of the branch with the merged #1272 change. The fix is autonomous and contained.

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ Before Making Changes: remediation plan and decisions recorded
- ⚠️ Design Principles: closed entry-key set breaks on a canonical schema addition (P1)
- ✅ Module & File Structure: tier entry present; sizes within limits
- ✅ Naming, Docs, Comments: complete
- ❌ Toolchain Execution: unit stage fails at the head (P1)
- ✅ Summarize & Document: release note corrected

#### Language-Specific Code Change Policy (Section 3)

**For PowerShell:**
- ✅ Tooling & Baseline: clean
- ⚠️ PowerShell Design & Safety: entry-key set (P1); git start failure exit code (Minor)
- ✅ Structure & Naming: within limits
- ❌ Toolchain: Pester selection fails at the head (P1)

#### General Unit Test Policy (Section 1)
- ✅ Core Principles: met
- ✅ Coverage & Scenarios: thresholds met; changed lines covered
- ✅ Test Structure: met
- ✅ External Dependencies: no temporary files, no real process in Pester
- ✅ Policy Audit: self-review present

#### Language-Specific Unit Test Policy (Section 4)

**For PowerShell:**
- ✅ Framework & Scope: Pester 6 through PoshQC
- ✅ Test Style & Structure: row-driven
- ✅ Naming & Readability: finding ids in Describe names
- ✅ Toolchain: launcher only, parallel

### Metrics Summary

- ❌ Pester selection at the head 2938 of 2939
- ✅ PowerShell 96.96% lines repo-wide (final-QC); new files 100.00%, 97.30%, 92.45%
- ✅ bash 95.0% lines; new library 97.2%
- ✅ No covered file at or above 700 lines
- ✅ `check_quality_tiers` exit 0

### Recommendation

**Needs revision.** Add `normalization` to the pattern-file entry key set in `AgentMemoryCommit.psm1` (root and bundle copy), add a row that accepts an entry carrying `normalization`, and re-run the AC-15 parity case and the branch Pester selection at the new head.

---

## Appendix A: Test Inventory

### Complete Test List

1. AgentMemoryCommit › status-record parser rows; parser, mode, config, pattern, baseline parity, finding cases; AC-15 parity (failing at the head)
2. Invoke-AgentMemoryCommitCheck › exit 0, 1, 2, 3; non-ASCII and unreadable paths; default git seam
3. validate-agent-memory-committed › registration, block, allow, unavailable, stop_hook_active
4. Gate, docs-only, review guard, planner removal, and skill-contract suites › unchanged since the first review; all pass in the reviewer selection
5. PushDownPrivacyScan and PushDownPrivacy.RepoGate (#1272 suites) › pass in the reviewer selection
6. bats cleanup suites and the Jest additive-index case › unchanged since the final-QC runs

---

## Appendix B: Toolchain Commands Reference

```text
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <28 files>
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python scripts/dev_tools/generate_codex_agent_variants.py --check
poetry run python -m scripts.dev_tools.check_quality_tiers --repo-root <worktree>
poetry run python scripts/dev_tools/validate_evidence_locations.py --root <worktree>
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-05
**Policy Version:** Current (as of audit date)
