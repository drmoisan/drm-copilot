# Policy Compliance Audit: agent-memory-commit-points (#1273)

**Audit Date:** 2026-12-05
**Code Under Test:** merge base `e06d47f8309d8756d4ecae5523040ad90c0eeaa0` of `origin/main` and reviewed head `0f3d15325890d25efeda62f8481f52e55d034768` of `bug/agent-memory-commit-points-1273`; the diff between them lists the changed files (238 files, 6168 insertions, 128 deletions)
**Audit Type:** Initial review

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 3 new production, 6 changed hook files in 4 copies, 1 changed module in 2 copies, 2 new and 20 changed test files | 33054 Pester testcases (full run) | PASS 33036 pass, 0 fail, 18 skipped | 96.96% lines | 96.96% lines | 100.00%, 94.00%, 92.45% lines (three new files) |
| Bash | 1 new library, 2 changed scripts (each in 2 copies), 1 new and 4 changed bats files | 815 bats cases (full run) | PASS 815 ok, 0 not ok | 95.0% lines | 95.0% lines | 97.2% lines (cleanup_worktrees_memory_lib.sh) |
| Python | 1 changed test expectations module | 17152 pytest cases (full run) | PASS 17146 pass, 0 fail, 6 skipped | 98.03% lines, 95.52% branches | 98.03% lines, 95.52% branches | N/A - no production Python file changed |
| TypeScript | 1 changed test file | 7096 Jest cases (full run) | PASS 7096 pass, 0 fail | 97.68% lines, 95.15% branches | 97.68% lines, 95.15% branches | N/A - no production TypeScript file changed |
| JSON | 11 files | N/A | PASS strict parse | N/A (config files) | N/A (config files) | N/A |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/pester-baseline.2026-12-05T03-50.md`
- PowerShell post-change coverage artifact: `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-pester.2026-12-05T10-40.md` with `artifacts/pester/powershell-coverage.xml` (reviewer parse: root LINE counter 50055 covered, 1568 missed)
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

The branch makes agent memory under `.claude/agent-memory/` committable at coordinator commit points. It adds a classification-time exemption for declared bookkeeping roots to the pre-implementation gate (Claude and Codex, one changed line in each gate file), treats memory paths as records in three diff-scope classifiers, adds a memory commit check with a privacy scan (`AgentMemoryCommit.psm1`, `Invoke-AgentMemoryCommitCheck.ps1`), adds a SubagentStop completion hook (`validate-agent-memory-committed.ps1`), adds an `AGENT_MEMORY` dirt verdict and verified clearing to the cleanup tool, and adds procedure text, a generated `agent-memory` rule, mirrors, manifests, and a release note.

Evidence read: the PR context summary and appendix (generated at the reviewed head), `spec.md`, `issue.md`, the plan, the research file, decisions D-1 to D-12 in `artifacts/orchestration/orchestrator-state.json`, and every evidence file under `evidence/`. Format, lint, and type results are read from the final-QC static artifacts and are not re-run. Check-only commands run by the reviewer: `Invoke-HarnessGeneration.ps1 -Check` (no drift), the Codex agent variant generator `--check` (exit 0), `validate_evidence_locations.py` (exit 0), `check_quality_tiers` against the worktree (exit 1, QT008), `git merge-tree` against `origin/main` and the two concurrent branches (no conflict), byte comparisons of every changed `.claude`, `.codex`, `.agents`, and `.github/instructions` file with its bundle copy, logical line counts, a privacy scan of every added line, and real-process probes of the commit check, the stop hook, and `Test-ImplementationCommand` (base against head).

Two blocking findings:

- P1: the branch adds the project folder `.claude/lib/agent-memory` without a `quality-tiers.yml` entry. `check_quality_tiers --repo-root <worktree>` fails with `QT008: discovered project '.claude/lib/agent-memory' has no entry`; the same check passes on `main`. CI runs this check in `_quality-checks.yml`, so the CI quality job will fail on the PR head.
- P2: the commit check reports `result: clean` and exits 0 for a memory note whose file name contains a non-ASCII character, even when the note contains a privacy finding. Under the Bash-launched `pwsh` console encoding (`ibm437`), the git status output is decoded with the wrong code page, the read of the decoded path returns no file, and the scan skips it silently while the path is still listed for staging.

**Policy documents evaluated:**
- FAIL `quality-tiers.md` (`quality-tiers.yml` exists; the new `.claude/lib/agent-memory` project has no entry, finding P1)
- PARTIAL `general-code-change.md` (fail-fast error handling: a listed file that cannot be read is skipped silently, finding P2)
- PASS `general-unit-test.md`
- PASS `tonality.md`

**Language-specific policies evaluated:**
- PASS `powershell.md` for format, analyzer, Pester, and per-file coverage
- PASS Bash: shfmt, shellcheck, and bats
- PASS `python.md` for the one changed test module (format, lint, type, pytest)
- PASS `typescript.md` for the one changed test file (Jest)
- PASS JSON: strict parse; layout matches the merge base
- N/A `csharp.md`: zero changed C# files

**Temporary artifacts cleanup:**
- PASS No temporary script is in the branch diff; executor scratch scripts lived under `SCRATCH/`; reviewer probes lived in a session scratch directory outside the repository.
- PASS `git status --porcelain` in the worktree was empty at the reviewed head before this review wrote its artifacts.
- Info: `evidence/other/probe-gate-check.2026-12-05T11-07.md` records `Command: none` and the one line `probe`; it is kept under the append-only evidence rule and is disclosed in `coverage-comparison.2026-12-05T11-07.md`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | Full Pester (8 workers), pytest `-n auto`, Jest, and bats runs passed; the Cleanup suite fixture captures the real docs-only function in `BeforeAll` and re-registers its mocks per row. |
| **Isolation** | PASS | One unit per `Describe`: parser, mode, privacy, and status functions; entry-point exit codes; stop-hook decisions; one bats case per classification shape. |
| **Fast Execution** | PASS | Pester 827 s over 8 workers for 33054 testcases; pytest 170 s; Jest 181 s; bats 341 s. No sleep in the new tests. |
| **Determinism** | PASS | git, file, and output access go through injected scriptblocks or the bats stub-git fixtures; no clock or randomness in the new code. |
| **Readability & Maintainability** | PASS | `It` names carry the AC id and the expected outcome; `-Because` clauses on contract rows. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | Phase 0 full runs: PowerShell 96.96% lines, bash 95.0% lines, Python 98.03% lines and 95.52% branches, TypeScript 97.68% lines and 95.15% branches. |
| **No Coverage Regression** | PASS | Final full runs equal the baselines repo-wide; per-file figures for every changed production file are equal or higher (`coverage-comparison.2026-12-05T11-07.md`; reviewer parse of the Pester XML reproduced each per-file figure). |
| **Changed Files Meet Thresholds** | PASS | Lowest changed PowerShell production file `.codex/hooks/enforce-epic-merge-gate-review.ps1` 93.25% (unchanged); bash `cleanup_worktrees_dirt_lib.sh` 94.5%. Pester and kcov measure no branch figure, so only the 85% line threshold applies to them. |
| **New Code Coverage ≥90%** | PASS | `AgentMemoryCommit.psm1` 132 of 132 lines; `Invoke-AgentMemoryCommitCheck.ps1` 47 of 50 (94.00%); `validate-agent-memory-committed.ps1` 49 of 53 (92.45%); `cleanup_worktrees_memory_lib.sh` 97.2%. |
| **Comprehensive Coverage** | PASS | Every exported function of the module has direct cases; the uncovered lines of the entry point and the hook are the default seam bodies and the entry tail. |
| **Positive Flows** | PASS | Tracked clean check exits 0 with JSON; ignored mode exits 0; MEMORY_ONLY clear after verification; declared-root staging rows ME-01 to ME-06 exempt. |
| **Negative Flows** | PASS | Invalid config and pattern files exit 2; findings exit 3; refusal rows ME-11 to ME-21 keep today's decision; stop hook blocks on uncommitted memory. |
| **Edge Cases** | PARTIAL | Bare root, sibling root, nested root, case variant, C-quoted path, rename records, and missing index lines are covered. No case covers a note whose name has a non-ASCII character, which is the path of finding P2. |
| **Error Handling** | PARTIAL | git failure, unreadable envelope, validator throw, and dependency-load failure are tested. A listed note that cannot be read is skipped without an error (finding P2). |
| **Concurrency** | N/A | The check and the hook are single reads of one checkout. |
| **State Transitions** | PASS | Cleanup transitions dirty memory-only to verified clear, and mixed dirt stays HAS_UNIQUE (`dirt_agent_memory_only`, `dirt_agent_memory_mixed`). |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.96% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.96% lines. Change: +0.00% lines. New/changed-code coverage: 100.00% lines for `AgentMemoryCommit.psm1`, 94.00% for `Invoke-AgentMemoryCommitCheck.ps1`, 92.45% for `validate-agent-memory-committed.ps1`; changed files equal or above their baselines (helpers 99.39% to 99.40%). Disposition: PASS. Evidence: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/pester-baseline.2026-12-05T03-50.md`, `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-pester.2026-12-05T10-40.md`, `artifacts/pester/powershell-coverage.xml`.
- Bash: Baseline: 95.0% lines (from the `Phase 0 baseline` artifact) -> Post-change: 95.0% lines. Change: +0.0% lines. New/changed-code coverage: 97.2% lines for `cleanup_worktrees_memory_lib.sh`; `cleanup_worktrees_dirt_lib.sh` 94.2% to 94.5%; `cleanup-worktrees.sh` 97.7% unchanged. Disposition: PASS. Evidence: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/bats-baseline.2026-12-05T04-22.md`, `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-bats.2026-12-05T11-05.md`.
- Python: Baseline: 98.03% lines and 95.52% branches (from the `Phase 0 baseline` artifact) -> Post-change: 98.03% lines and 95.52% branches. Change: +0.00% lines, +0.00% branches. New/changed-code coverage: no Python production file changed. Disposition: PASS. Evidence: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/pytest-baseline.2026-12-05T04-16.md`, `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-pytest.2026-12-05T10-57.md`, `artifacts/python/lcov.info`.
- TypeScript: Baseline: 97.68% lines and 95.15% branches (from the `Phase 0 baseline` artifact) -> Post-change: 97.68% lines and 95.15% branches. Change: +0.00% lines, +0.00% branches. New/changed-code coverage: no TypeScript production file changed. Disposition: PASS. Evidence: `.dev/active/1273-agent-memory-commit-points/evidence/baseline/jest-extension-baseline.2026-12-05T04-25.md`, `.dev/active/1273-agent-memory-commit-points/evidence/qa-gates/final-qc-jest-extension.2026-12-05T10-59.md`, `extensions/drm-copilot/coverage/lcov.info`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | Exit-code and token assertions name the expected code (`AGENT_MEMORY_PRIVACY_FINDING`, `AGENT_MEMORY_UNCOMMITTED`); row ids in `-Because`. |
| **Arrange-Act-Assert Pattern** | PASS | Seam state arranged in `BeforeEach` or the row table, one call, then assertions. |
| **Document Intent** | PASS | Suite headers name the issue, the AC ids, and the mocked seams. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | No real git in Pester; bats uses the checked-in stub-git and checked-in fixture directories. |
| **Use Mocks/Stubs** | PASS | Mocked: the git invocation seams, the config-text reader, `Get-DocsOnlyDiffTextViolation` in the Cleanup suite, the worktree-listing and transcript seams. |
| **Environment Stability** | PASS | Reviewer scan of added test lines found no `TestDrive`, `New-TemporaryFile`, `mktemp`, `BATS_TEST_TMPDIR`, `Set-Content`, `Out-File`, or sleep call; no test reads `.claude/agent-memory/` of the repository. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2026-12-05T11-12.md` has no FAIL row. It did not run `check_quality_tiers`, so it does not record P1. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | Issue #1273; `spec.md` AC-01 to AC-42; decisions D-1 to D-12. |
| **Read existing change plans** | PASS | `research/research.2026-12-04T12-40.md`, `plan.2026-12-04T07-33.md`, preflight-fix records. |
| **Document the plan** | PASS | Plan and one task-check record per task; cadence deviation D-11 recorded under `evidence/other/`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | The gate change is one argument on an existing call; the exemption reuses the issue #539 lexical rules. |
| **Reusability** | PARTIAL | The module and the stop hook each carry their own porcelain `-z` parser (`ConvertFrom-AgentMemoryStatusText`, `Get-AgentMemoryStopPath`) with the same rules; the duplication is non-blocking (code review F5). |
| **Extensibility** | PASS | Privacy patterns extend through the optional `config/agent-memory.json` pointer; declared roots through the existing `bookkeeping_roots`. |
| **Separation of concerns** | PASS | Pure parsing and scanning in the module; process and file reads in the entry point and the hook seams. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | FAIL | The new project folder `.claude/lib/agent-memory` is not classified in `quality-tiers.yml` (finding P1). |
| **At or below the 800-line hard limit** | PASS | Largest changed covered file `enforce-epic-merge-gate-review.ps1` (four copies) 699 logical lines, unchanged from the merge base and below the 700-line advisory tier. New files 373, 169, 118, 81 lines. `config/file-size-baseline.json` is not in the diff. |
| **Public vs internal** | PASS | The module exports seven functions; helpers stay private. |
| **No circular dependencies** | PASS | The module imports nothing; the entry point imports the module; the hook dot-sources hook helpers only. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | Approved verbs (`ConvertFrom`, `ConvertTo`, `Find`, `Get`, `Invoke`, `Test`); bash `clear_agent_memory_dirt`. |
| **Docs/docstrings** | PASS | Comment-based help on every new function and script. |
| **Comment why, not what** | PASS | Comments state the classification-time rationale and the strictly-longer-than-root rule. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | `final-qc-static-powershell` (55 files, drift 0) and its restart record (1 file, drift 0); black, prettier, and shfmt 0 changes. |
| **2. Linting** | PASS | PSScriptAnalyzer, ruff, eslint, and shellcheck 0 findings in the final-QC static artifacts. |
| **3. Type checking** | PASS | pyright and tsc 0 errors; PowerShell and bash have no type checker. |
| **4. Testing** | PASS | Final full runs of Pester, pytest, Jest, and bats exit 0. |
| **Full toolchain loop** | FAIL | The repository contract check `check_quality_tiers` fails at the head with QT008 (finding P1); the final-QC set did not run it. |
| **Explicit reporting** | PASS | Each evidence file carries Timestamp, Command, EXIT_CODE, and Output Summary. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | CHANGELOG `[Unreleased]` entry; commit messages. |
| **Design choices explained** | PASS | D-1 to D-12; the generated rule `agent-memory`. |
| **Update supporting documents** | PARTIAL | The release note says the cleanup tool "commits" memory-only dirt "instead of discarding it"; the implementation relocates the notes through preserve mode and then discards the worktree copy after verification (D-5). Non-blocking (code review F3). |
| **Provide next steps** | PASS | AC-42 pending the CI Required Gate. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Black** | PASS | `final-qc-static-python`: 1 file, 0 changes. |
| **Linting with Ruff** | PASS | 0 findings. |
| **Type checking with Pyright** | PASS | 0 errors. |
| **Testing with Pytest** | PASS | 17146 passed, 0 failed. |

#### 3A.2 Python Design & Typing

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | N/A | The change replaces two pinned hash strings and their comments in a test expectations module. |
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
| **Formatting with Invoke-Formatter** | PASS | Drift 0 on 55 files plus the restart file. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings with `pssa.settings.psd1`. |
| **Fix all findings** | PASS | No open analyzer findings. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | No 7-only operator in the new files; the entry point and hook document PowerShell 7+ as their host, as the existing hooks do. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | PASS | `CmdletBinding` and `OutputType` on every new function. |
| **Parameter validation** | PASS | Mandatory parameters on the entry points; config keys and values validated against closed sets. |
| **Avoid global state** | PASS | `$global:LASTEXITCODE` is only read after the git call; module constants are `$script:` values. |
| **Error handling** | PARTIAL | Exit codes 0, 1, 2, 3 documented and tested. A listed path whose file read returns no text is skipped with `continue`, which is correct for a deletion but silent for a decoding failure (finding P2). |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | 373, 169, 118 lines for the new files; 699 for the largest changed file. |
| **Approved verbs** | PASS | See 2.4. |
| **Comment why** | PASS | See 2.4. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Final-QC static artifact. |
| **Step 2: Analyze** | PASS | Final-QC static artifact. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | PASS | Full Pester exit 0 after one restart (Cleanup suite fixture). |
| **Rerun loop if needed** | PASS | Restart recorded in `final-qc-static-powershell.restart.2026-12-05T10-41.md` and `final-qc-pester.2026-12-05T10-40.md`. |

### Section 3C: Bash Script Policy Compliance

#### 3C.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with shfmt** | PASS | `final-qc-static-shell`: 0 diffs. |
| **Linting with shellcheck** | PASS | 0 findings. |
| **Testing with bats** | PASS | 815 ok, 0 not ok. |

#### 3C.2 Bash Script Design

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Portable shebang** | PASS | `#!/usr/bin/env bash` on the new library. |
| **Error handling** | PASS | The sourced library inherits `set -euo pipefail` from `cleanup-worktrees.sh`; every unverifiable shape refuses with the existing `REFUSED-UNIQUE` line. |
| **At or below the 800-line hard limit** | PASS | 81, 523, and 262 lines. |

### Section 3D: JSON Configuration Policy Compliance

#### 3D.1 JSON Tooling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with jq** | PASS | Self-review 3D: new files formatted; the other changed files keep their merge-base layout. |
| **Schema validation** | PASS | `settings.json` copies, `agent-memory.json`, and `epic-plan.substitutions.json` validate; the parity matrix structure is enforced by the parity tests. |
| **Required $schema** | PASS | `agent-memory.json` carries `$schema`; files without one at the merge base are unchanged in that respect. |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | PASS | All changed JSON files parse strictly. |
| **Deterministic key order** | PASS | New entries placed in the existing ordinal order. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

#### 4A.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | PASS | `test_parallel_orchestrator_surface_contracts.py` reads the updated pins. |
| **Coverage expectation** | PASS | Repo-wide 98.03% lines and 95.52% branches from the final-QC full run; the CI `Enforce Python coverage thresholds` result is compared at S9. |

#### 4A.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused unit tests** | PASS | One pin row per surface. |
| **Mocking sparingly** | N/A | No Python test added. |
| **Organization** | PASS | `tests/scripts/dev_tools` mirrors `scripts/dev_tools`. |

#### 4A.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Naming conventions** | N/A | No Python test added. |
| **Docstrings/comments** | PASS | The re-baseline comments name issue #1273 and the moved digests. |

#### 4A.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | PASS | Launcher `pytest -n auto`. |
| **No Alternative Test Runners** | PASS | Pytest only. |

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | PASS | `BeforeDiscovery` row tables, `Mock -ParameterFilter`, `Should -Invoke`. |
| **Use PoshQC Configuration** | PASS | Launcher `run-test-suite.sh pester` over `Invoke-PoshQCParallelTest`. |
| **PowerShell 5.1 & 7.6+ Compatible** | PASS | No version-specific syntax added in tests. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | PASS | Row-driven cases per admitted and refused shape. |
| **Test Behavior Over Implementation** | PASS | Assertions on exit codes, emitted tokens, and hook decisions. |
| **Mocking Used Sparingly** | PASS | Mocks only at I/O seams and at the docs-only check in the Cleanup suite. |
| **Organization** | PASS | **Test file:** `tests/scripts/claude-lib/agent-memory/AgentMemoryCommit.Tests.ps1`; **Code file:** `.claude/lib/agent-memory/AgentMemoryCommit.psm1`. The hook suite sits in `tests/scripts/claude-hooks/`. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | One `Describe` per unit, `Context` per AC group. |
| **Logical Grouping** | PASS | Grouped by AC id. |
| **Docstrings/Comments** | PASS | Suite headers name the unit and the seams. |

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
| status parsing, rename records, root and sibling paths | Positive, Edge Case | `ConvertFrom-AgentMemoryStatusText`, `Test-AgentMemoryPath` | PASS |
| config pointer validation (extra key, version, leading slash, dot-dot, backslash) | Negative | `ConvertFrom-AgentMemoryConfig` | PASS |
| pattern file validation (unknown kind, key, version, allow rule) | Negative | `ConvertFrom-AgentMemoryPatternText` | PASS |
| baseline ids equal `preserve_scan_host_tokens`; parity with `ConvertFrom-PushDownPrivacyPatternText` | Positive | `Get-AgentMemoryBaselinePattern` | PASS |
| findings carry path and id only; noreply allow rule | Positive, Edge Case | `Find-AgentMemoryPrivacyFinding` | PASS |

**Coverage:** 132 of 132 lines.

### Invoke-AgentMemoryCommitCheck.ps1 and validate-agent-memory-committed.ps1 (Pester)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| ignored mode, tracked mode JSON, exit 1, 2, 3 | Positive, Negative, Error Handling | check core | PASS |
| matched value absent from all output; zero staging calls | Negative | check core | PASS |
| block with AGENT_MEMORY_UNCOMMITTED; stop_hook_active; git failure; envelope anomaly | Positive, Error Handling | hook validation | PASS |
| registration matcher in both settings copies | Positive | settings | PASS |

**Coverage:** 47 of 50 and 49 of 53 lines. **Not covered:** the default seam bodies and the entry tail. No case drives a non-ASCII note name (finding P2).

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | Pester 33054; pytest 17152; Jest 7096; bats 815 | PASS |
| Tests Passed | Pester 33036 (18 skipped); pytest 17146 (6 skipped); Jest 7096; bats 815 | PASS |
| Tests Failed | 0 in each final run | PASS |
| Execution Time | Pester 827 s (8 workers); pytest 170 s; Jest 181 s; bats 341 s | PASS |
| Functions/Classes Tested | 20 of 20 functions in the three new PowerShell files | PASS |
| Test File Size | largest changed test file 562 logical lines (`additive-index-union.test.ts`) | PASS at or below 800 lines |
| Code Coverage | see the coverage table | PASS |

---

## 7. Code Quality Checks

**For Python:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Black Formatting | `poetry run black --check` on the changed file | 0 changes | PASS |
| Ruff Linting | `poetry run ruff check` | 0 findings | PASS |
| Pyright Type Checking | `poetry run pyright` | 0 errors | PASS |
| Pytest Tests | launcher `pytest -n auto` with coverage | 17146 pass, 0 fail | PASS |

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | PoshQC format check on 55 files plus the restart file | drift 0 | PASS |
| PSScriptAnalyzer | repository settings on the same files | 0 findings | PASS |
| Pester Tests | launcher `pester` full run with coverage | 33036 pass, 0 fail | PASS |

**For repository contract checks:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Tier classification | `check_quality_tiers --repo-root <worktree>` (reviewer run) | QT008 for `.claude/lib/agent-memory` | FAIL |
| Harness generation drift | `Invoke-HarnessGeneration.ps1 -Check` (reviewer run) | no drift | PASS |
| Codex agent variants | `generate_codex_agent_variants.py --check` (reviewer run) | exit 0 | PASS |

**Notes:**
- Merge neutrality: the per-path numstat of `19da8dc70..19d8ec4d8` (branch before the sync) equals that of `e06d47f83..0f3d15325` (branch after the sync), so the `origin/main` merge changed no branch hunk and the final-QC artifacts (run on the pre-merge tree) apply to the reviewed head. `origin/main` brought only the #723 release files.
- Concurrent work: `git merge-tree --write-tree` of the head with `origin/bug/epic-child-resume-1274` and with `origin/bug/privacy-followups-1272` both exit 0. The two gate files change by exactly one line each (numstat 1 added, 1 removed in all four copies). `scripts/ci/PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json`, `push-down-privacy-guard.ts`, `.gitignore`, `.gitattributes`, `hook-epic-fan-in.ps1`, and `config/file-size-baseline.json` are not in the diff.
- Coverage freshness: the review Stop hook graded the full-run `artifacts/pester/powershell-coverage.xml` (10:40:16Z) as stale against the merge commit (11:15:20Z). The reviewer re-ran a 31-file Pester selection at the committed head (`evidence/qa-gates/review-pester-selection.2026-12-05T11-41.md`: 2848 testcases, 0 failures, report written 11:41:04Z). It reproduces the new-file figures exactly (100.00%, 94.00%, 92.45%) and covers every changed executable line of the changed production files. Its root counter is a selection figure and is not read as repo-wide; the repo-wide figure stays the final-QC full run (96.96%), which the merge cannot change because it changed no branch hunk.
- Coverage exclusion: no `exclude`, `omit`, or settings-file coverage path changed; no `.push-down-manifest.json` or `vendored-coverage-exemptions.json` is in the diff.
- Generated files: the generator check reports no drift after the merge; each of the 49 changed `.claude`, `.codex`, `.agents`, and `.github/instructions` files is byte-identical to its bundle copy, and the five shared hook files are byte-identical between `.claude/hooks/` and `.codex/hooks/`.
- No new Python: `git diff --diff-filter=A --name-only` lists no `.py` file.
- Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent at the head, so the check is not applicable.
- Process-reduction ledger: entries 0010, 0011, 0014, 0015, 0016, and 0017 gain the new skill sentences in their Current and Prior text; this keeps the ledger revert patches aligned and is recorded in commit `796325f96`.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| PowerShell format and analyzer | pass | drift 0, 0 findings | 19d8ec4d84e4ae57091e6d80074c0f18cda26099 | `evidence/qa-gates/final-qc-static-powershell.2026-12-05T09-24.md` and `.restart.2026-12-05T10-41.md` |
| PowerShell Pester full gate | pass | 33036 pass, 0 fail, 96.96% lines | 19d8ec4d84e4ae57091e6d80074c0f18cda26099 | `evidence/qa-gates/final-qc-pester.2026-12-05T10-40.md` |
| PowerShell review selection at the committed head | pass | 2848 pass, 0 fail; new files 100.00%, 94.00%, 92.45% | 0f3d15325890d25efeda62f8481f52e55d034768 | `evidence/qa-gates/review-pester-selection.2026-12-05T11-41.md` |
| Python format, lint, type | pass | 0 changes, 0 findings, 0 errors | 19d8ec4d84e4ae57091e6d80074c0f18cda26099 | `evidence/qa-gates/final-qc-static-python.2026-12-05T09-24.md` |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 17146 pass; 98.03% lines, 95.52% branches | 19d8ec4d84e4ae57091e6d80074c0f18cda26099 | `evidence/qa-gates/final-qc-pytest.2026-12-05T10-57.md` |
| TypeScript lint, type, Jest | pass | 0 findings, 0 errors, 7096 pass | 19d8ec4d84e4ae57091e6d80074c0f18cda26099 | `evidence/qa-gates/final-qc-static-typescript.2026-12-05T09-24.md`, `final-qc-jest-extension.2026-12-05T10-59.md` |
| Shell format, lint, bats | pass | 0 diffs, 0 findings, 815 ok | 19d8ec4d84e4ae57091e6d80074c0f18cda26099 | `evidence/qa-gates/final-qc-static-shell.2026-12-05T09-24.md`, `final-qc-bats.2026-12-05T11-05.md` |
| tier-classification (check_quality_tiers) | fail | QT008 for .claude/lib/agent-memory | 0f3d15325890d25efeda62f8481f52e55d034768 | reviewer run of `scripts.dev_tools.check_quality_tiers` against the worktree |

The merge commit `0f3d15325` changed no branch hunk, so the rows at `19d8ec4d8` apply to the reviewed head. No CI run on the PR head was consulted; the orchestrator compares these rows with CI at S9.

---

## Evidence Location Compliance

`validate_evidence_locations.py --root <worktree>` exited 0 with no output. The branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. Every evidence file is under `.dev/active/1273-agent-memory-commit-points/evidence/<kind>/`.

## Privacy Review

- Reviewer scan of all 6168 added lines for HT1 to HT6 shapes, home and drive paths, the host user name, and email addresses: the only email is the synthetic `user@example.invalid` (4 occurrences in spec, research, and one test); absolute paths are synthetic (`/synthetic-worktrees/...`, `/repo-wt/dirt`, `/nonexistent-memory-home`). The `Owner:` field and the issue URL in `spec.md` and the promoted record carry the repository owner handle, as 895 and 812 existing `.dev` files on `main` do; this is the repository convention and not a destination-specific name.
- The release note and the destination statement name no destination; `config/agent-memory.json` is not added.
- The commit check never prints the matched text (reviewer real-process probe: findings print path and pattern id only). Finding P2 concerns notes the check does not scan.

## Rejected Scope Narrowing

None detected. The caller directed a full review of the branch against the merge base of `origin/main` and evidence reads for format, lint, and type results, which matches the evidence model. AC-42 is CI-dependent per the spec.

---

## 8. Gaps and Exceptions

### Identified Gaps
- P1 (blocking): `.claude/lib/agent-memory` has no `quality-tiers.yml` entry; QT008.
- P2 (blocking): the commit check skips the privacy scan for a note whose name contains a non-ASCII character under the Bash-launched `pwsh` console encoding and reports `clean`.

### Approved Exceptions
- D-11: bats task checks run the whole bats suite because the launcher has no bats selection.
- D-12: one extra planner round, recorded under the owner's standing autonomous instruction.
- Recorded scope deviation: `tests/scripts/claude-hooks/enforce-pr-author-skill.Cleanup.Tests.ps1` was changed outside the plan's file set to keep its rows reaching the cleanup leg after AC-09.

### Removed/Skipped Tests
- **None.** No test was removed or skipped by the branch.

---

## 9. Summary of Changes

The branch lets coordinators commit agent memory notes at defined commit points, with a privacy check before staging, a completion hook that reports uncommitted notes, a gate exemption for the declared memory root, and a cleanup path that relocates memory-only dirt before clearing it.

---

## 10. Compliance Verdict

### Overall Status: ❌ NON-COMPLIANT

Toolchain, test, per-file and repo-wide coverage, file-size, evidence-location, generation, mirror, and gate-exemption checks pass. The tier-classification contract check fails (P1), and the privacy scan has a silent skip path (P2). Both are autonomous fixes.

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ Before Making Changes: plan, research, decisions recorded
- ⚠️ Design Principles: duplicated status parser (non-blocking)
- ❌ Module & File Structure: new project folder unclassified (P1)
- ✅ Naming, Docs, Comments: complete
- ❌ Toolchain Execution: contract check fails (P1)
- ⚠️ Summarize & Document: release note misdescribes the cleanup disposition (non-blocking)

#### Language-Specific Code Change Policy (Section 3)

**For PowerShell:**
- ✅ Tooling & Baseline: clean
- ⚠️ PowerShell Design & Safety: silent skip of an unreadable listed note (P2)
- ✅ Structure & Naming: within limits
- ✅ Toolchain: one restart, then clean

#### General Unit Test Policy (Section 1)
- ✅ Core Principles: met
- ⚠️ Coverage & Scenarios: thresholds met; no non-ASCII name case (P2)
- ✅ Test Structure: met
- ✅ External Dependencies: no temporary files, no real git in Pester
- ✅ Policy Audit: self-review present

#### Language-Specific Unit Test Policy (Section 4)

**For PowerShell:**
- ✅ Framework & Scope: Pester 6 through PoshQC
- ✅ Test Style & Structure: row-driven
- ✅ Naming & Readability: AC ids in names
- ✅ Toolchain: launcher only

### Metrics Summary

- ✅ Pester 33036 of 33036 counted passing; pytest 17146; Jest 7096; bats 815
- ✅ PowerShell 96.96% lines repo-wide; new files 100.00%, 94.00%, 92.45%
- ✅ bash 95.0% lines; new library 97.2%
- ✅ No covered file at or above 700 lines
- ❌ `check_quality_tiers` QT008

### Recommendation

**Needs revision.** Add the `.claude/lib/agent-memory` entry to `quality-tiers.yml` and re-run `check_quality_tiers`. Make the commit check decode git output as UTF-8 and fail closed for a listed non-deleted path it cannot read, with a non-ASCII name test and a real-process probe. Correct the release-note sentence about the cleanup disposition in the same cycle.

---

## Appendix A: Test Inventory

### Complete Test List

1. enforce-orchestration-preimplementation-gate-bookkeeping (Claude and Codex copies) › declared-root exemption rows ME-01 to ME-21; refusal without `-AdditionalTree`; strictly-longer operand rule; declared-root reader (valid, absent, invalid, throwing, empty, default seam)
2. enforce-orchestration-preimplementation-gate.Classification › memory rows classified as the inverse of the exemption; decisions with a not-ready checkpoint
3. enforce-orchestration-preimplementation-gate.EpicFanIn › memory staging allowed with merge-in-progress; production path denied with the unchanged text
4. enforce-epic-merge-gate.ReviewGuard › memory-only change keeps the head Current; other paths Stale
5. ReviewVerdictEligibility.PullRequest › memory path is records-only
6. hook-docs-only-diff and MergeExemption › memory paths admitted; bare root and other paths rejected
7. hook-planner-worktree-removal › memory-only status names the paths
8. AgentMemoryCommit › parser, mode, config, pattern, baseline parity, finding cases
9. Invoke-AgentMemoryCommitCheck › exit 0, 1, 2, 3 and output contracts
10. validate-agent-memory-committed › registration, block, allow, unavailable, stop_hook_active
11. agent-memory-skill-contract, owner-directives-skill-contract, parallel-orchestrate-run-closing, cleanup-merged-worktrees.SkillText › skill and agent text assertions
12. bats test_cleanup_worktrees_dirt_agent_memory, dirt_classify, dirt_clear, dirt_content_locations, preserve › AGENT_MEMORY, MEMORY_ONLY, verified clear, refusal, integration-worktree preserve
13. Jest additive-index-union › two memory index branches keep both entries and drop the duplicate link target

---

## Appendix B: Toolchain Commands Reference

```text
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh bats --coverage
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python scripts/dev_tools/generate_codex_agent_variants.py --check
poetry run python -m scripts.dev_tools.check_quality_tiers --repo-root <worktree>
poetry run python scripts/dev_tools/validate_evidence_locations.py --root <worktree>
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-05
**Policy Version:** Current (as of audit date)
