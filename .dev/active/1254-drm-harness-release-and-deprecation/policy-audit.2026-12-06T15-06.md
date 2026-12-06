# Policy Compliance Audit: drm-harness release surface and deprecation procedure (#1254)

---

**Audit Date:** 2026-12-06  
**Code Under Test:** merge base `9c174e78a545781ddd76a1835ca65cd977c701ab` of the base branch `origin/epic/drm-harness-rename-integration` and reviewed head `63075272e1c4ca7cdec1874fd9d664bce6a3be5b` (`feature/drm-harness-release-and-deprecation-1254`); the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 15 files (5 production, 10 test) | 33951 tests (full Pester gate) | ✅ 33933 pass, 0 fail, 18 skipped | 97.04% lines repo-wide (51409 of 52978); `Invoke-ReleaseReconciliation.ps1` 89.66% | 97.04% lines repo-wide (51422 of 52992); `Invoke-ReleaseReconciliation.ps1` 90.70% | 92.9% (13 of 14 added executable lines) |
PowerShell coverage verdict: PASS.

Other changed file types are not coverage languages and are verified by other means: 3 GitHub Actions workflow files (actionlint exit 0 on each; their invariant suites are PowerShell tests counted in the row above), 2 JSON data files (`config/release-reconciliation-floor.json`, parsed by the verify-workflow suite; `scripts/product-rename/enforced/release.json`, validated by the guard), and Markdown documentation. Python, TypeScript, C#, and Bash have zero changed files on the branch.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope` (zero changed TypeScript files)
- TypeScript post-change coverage artifact: `N/A - out of scope` (zero changed TypeScript files)
- PowerShell baseline coverage artifact: `.dev/active/1254-drm-harness-release-and-deprecation/evidence/baseline/pester.2026-12-06T13-40.md` (Phase 0 baseline, full run, merged across 8 shard coverage files)
- PowerShell post-change coverage artifact: `artifacts/pester/powershell-coverage.xml` (written 2026-12-06 14:32 UTC by the final full gate run; present at review time) and `.dev/active/1254-drm-harness-release-and-deprecation/evidence/qa-gates/final-pester.2026-12-06T14-34.md`
- Per-language comparison summary: Section 1.2.1

Baseline coverage is read from the plan's `Phase 0 baseline` artifact, one run of the language's gate.

**CI-proven checks:** Format and lint results are read from the final-QC static artifact (`evidence/qa-gates/final-static-powershell.2026-12-06T14-20.md`) and were not re-run. The code, test, and workflow files are unchanged since the prior review head `6082967994cb416b04a4c331604405644e25a2d9` (`git diff --stat 6082967994cb..HEAD -- ':!.dev'` is empty), so the final QC evidence remains valid for the reviewed head.

---

## Executive Summary

This is a re-review at head `63075272e1c4ca7cdec1874fd9d664bce6a3be5b`. Since the prior review head `6082967994cb416b04a4c331604405644e25a2d9`, the branch added only feature-folder records: the prior review artifacts, the CI classification `evidence/other/pending-integration.2026-12-06T14-59.md`, and the coordinator deferral `evidence/other/coordinator-deferral.2026-12-06T15-03.md`. The base branch tip is still the merge base.

The branch sweeps the release surface through the rename tool (dry run, then apply), adds an exclusive version floor to the release reconciliation (`Select-TagVersionAboveFloor`, a `-VersionFloor` parameter, a data file `config/release-reconciliation-floor.json`, and the workflow wiring), extends three Pester suites, adds the release surface guard marker, and documents the post-merge publish, verify, and deprecate procedure in a feature-folder runbook with `PUBLISHING.md` and `CHANGELOG.md` entries. Changed languages: PowerShell, workflow YAML, JSON, and Markdown.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md` (tiers adopted: `quality-tiers.yml` exists at the root; coverage thresholds are uniform)

**Language-specific policies evaluated:**
- N/A `.claude/rules/python.md` (no Python file changed)
- ✅ `.claude/rules/powershell.md`
- ✅ `.claude/rules/ci-workflows.md` (three workflows changed)
- N/A Bash
- ✅ JSON: strict JSON, parsed by tests and the guard

Toolchain: format 0 rewrites, PSScriptAnalyzer 0 findings on 15 changed files, actionlint exit 0 on the three workflows, full Pester gate 33951 tests with 0 failures, product rename guard pass. Repo-wide PowerShell line coverage 97.04%, unchanged from the baseline. Every changed PowerShell production file is at or above 90.70% line coverage.

The rule `modified-workflow-needs-green-run` (prior finding R1) is deferred by the epic coordinator decision recorded at 2026-12-06T15:02:07Z (`evidence/other/coordinator-deferral.2026-12-06T15-03.md`) to the integration pull request into `main`. Under that deferral the three workflow rows are recorded as UNVERIFIED, pending integration CI, unchecked, and not blocking. No blocking finding remains. The CI run 47661901917 failures were re-verified by this review: each failing node is in a file this branch does not change and does not read a file this branch changes (Section 8, PA-N1).

**Temporary artifacts cleanup:**
- ✅ All temporary/one-time scripts created during development have been deleted (helper scripts lived under SCRATCH outside the repository; none is tracked)
- ✅ Any ongoing tooling scripts are fully tested and compliant with repo policies
- Reviewer scratch files: one CI failed-log extract under SCRATCH, outside the repository.

---

## Rejected Scope Narrowing

None detected. The caller instruction to record the three `modified-workflow-needs-green-run` rows as UNVERIFIED and non-blocking is not a scope narrowing: it relays a recorded epic coordinator decision (`evidence/other/coordinator-deferral.2026-12-06T15-03.md`) that defers the rule's evidence to the integration pull request, consistent with `child_ci: integration_only`. The audit still covers the full branch diff, every changed language keeps an explicit coverage verdict, and the rule is recorded with its deferral and its carried-forward merge condition rather than omitted.

## Evidence Location Compliance

- `env -u VIRTUAL_ENV poetry -C <worktree> run python scripts/dev_tools/validate_evidence_locations.py --root <worktree>`: exit 0, no violations reported.
- The branch diff adds no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/` (`git diff --name-only` filtered by those prefixes returned no match).
- All evidence lives under `.dev/active/1254-drm-harness-release-and-deprecation/evidence/<kind>/`.
- Timestamp convention observation (non-blocking, see Section 8 PA-N2), carried forward from the prior review.

## Documentation Surface Check

`docs/documentation-estate/docs-profile.json` is absent on the branch head; the check is not applicable and produces no finding.

## Process-Reduction Ledger

`.dev/engineering/process-reductions/` exists. The branch changes no harness process file, skill, gate, or plan template. No finding.

## Tier Classification

`quality-tiers.yml` exists at the repository root. The branch adds no project, so no classification change is required.

## Decision D2 Verification (no publish, tag, deprecation, or token change)

| Check | Result | Command |
|---|---|---|
| Release workflow runs from this branch | None. Latest `publish-extension.yml` run: push of tag `v2.0.4` at 2026-12-06T00:09Z; latest `publish-mcp-npm.yml` run: push of `mcp-server-v2.0.4` at 2026-12-06T00:09Z; latest `verify-published-releases.yml` run: scheduled on `main` at 2026-12-06T06:26Z. All precede the first branch commit. | `gh run list --workflow <file> --limit 1` (re-run by this review) |
| New release tags, npm publish, deprecation | None, per the prior review's read-only checks; the branch added no code or workflow change since then and no CI dispatch | prior review commands; `git diff --stat 6082967994cb..HEAD -- ':!.dev'` |
| Deprecation texts outside the runbook | None | `git grep -lE ... HEAD -- . ":!.dev"` (prior review; unchanged files) |

Result: PASS.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** - Tests run in any order | ✅ PASS | The added reconciliation cases dot-source the script once in `BeforeAll` and pass in-memory literals; no shared mutable state. The full gate ran in parallel across 8 workers with 0 failures. |
| **Isolation** - Each test targets single behavior | ✅ PASS | Each added `It` targets one behavior: equal floor, floor above all tags, empty list, invalid floor, blank floor, mixed numeric ordering, unparseable tag, report with and without floor, and each workflow invariant. |
| **Fast Execution** - Tests complete quickly | ✅ PASS | Full gate 843 s for 33951 tests on 8 workers. No slow test was introduced. |
| **Determinism** - Consistent results | ✅ PASS | No clock, randomness, network, or process use in the added tests. The workflow suites read tracked repository files. |
| **Readability & Maintainability** - Clear structure | ✅ PASS | Descriptive `It` names, an issue comment heading each added block, and `-Because` text on key assertions. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | ✅ PASS | **Baseline:** 97.04% lines repo-wide (51409 of 52978, 515 files); `Invoke-ReleaseReconciliation.ps1` 89.66% (26 of 29)<br>**Command:** `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (one `Invoke-PoshQCParallelTest` run)<br>**Artifact:** `evidence/baseline/pester.2026-12-06T13-40.md`<br>**Timestamp:** 2026-12-06 13:40 UTC |
| **No Coverage Regression** | ✅ PASS | **Post-change coverage:** 97.04% lines repo-wide (51422 of 52992), read from the final full gate run<br>**Change:** +0.00% lines repo-wide; `Invoke-ReleaseReconciliation.ps1` +1.04% (89.66% to 90.70%); the other four changed production files unchanged<br>**Status:** No regression. |
| **Changed Files Meet Thresholds** | ✅ PASS | **Post-change coverage (from `artifacts/pester/powershell-coverage.xml`):** `Invoke-FullRelease.ps1` 91.35% (95/104), `Invoke-ReleaseReconciliation.ps1` 90.70% (39/43), `Invoke-ReleaseVerification.ps1` 100% (32/32), `SideloadedExtensionPublish.psm1` 97.86% (137/140), `Publish-DrmHarnessExtension.ps1` 93.97% (109/116)<br>**Thresholds:** line >= 85% (root `CLAUDE.md` states no thresholds; defaults govern); no branch threshold for PowerShell<br>**Status:** All changed files meet the threshold. |
| **New Code Coverage ≥90%** | ✅ PASS | **New/modified files:** `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`<br>**New code coverage:** 92.9% (13 of 14 added executable lines covered)<br>**Calculation method:** coverage-file lines inside `Select-TagVersionAboveFloor` (lines 119-175), the floor branch of `Get-ReconciliationReport` (226-229), and the added entry line 244; the uncovered added line is 244 (entry-block forwarding, skipped when dot-sourced). |
| **Comprehensive Coverage** | ✅ PASS | **All functions tested:**<br>- `Select-TagVersionAboveFloor`: 7 direct tests<br>- `Get-ReconciliationReport` floor branch: 4 tests<br>**Untested code:** the script entry block (lines 243-248), a wiring-only block skipped when dot-sourced (pre-existing design). |
| **Positive Flows** - Valid inputs | ✅ PASS | Mixed tags above and below the floor; report with a floor and an unpublished tag; report clean when all tags above the floor are published; no-floor comparison. **Total positive tests:** 4 |
| **Negative Flows** - Invalid inputs | ✅ PASS | Floor `not-a-version` throws `INVALID_VERSION_FLOOR:`; blank and whitespace floors throw; report with a blank floor throws. **Total negative tests:** 3 |
| **Edge Cases** - Boundary conditions | ✅ PASS | Floor equal to a tag (exclusive); floor above all tags; empty tag list; numeric versus string ordering (`1.10.0` above `1.9.0`); unparseable tag kept. **Total edge case tests:** 5 |
| **Error Handling** - Error paths | ✅ PASS | The `INVALID_VERSION_FLOOR:` throw is asserted for the function and the report; the workflow suite asserts the `::error::` annotation for a blank floor value. **Total error handling tests:** 3 |
| **Concurrency** - If applicable | N/A | Pure functions with no shared state. |
| **State Transitions** - If applicable | N/A | No stateful component changed. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.04% lines (from the `Phase 0 baseline` artifact) -> Post-change: 97.04% lines. Change: +0.00% lines repo-wide. New/changed-code coverage: 92.9% of added executable lines; every changed production file at or above 90.70%. Disposition: PASS. Evidence: `evidence/baseline/pester.2026-12-06T13-40.md`, `evidence/qa-gates/final-pester.2026-12-06T14-34.md`, `artifacts/pester/powershell-coverage.xml`.
- Python: N/A - zero changed files. The token guard selection (`test_workflow_npm_token_guard.py`, 70 passed) is recorded in `evidence/qa-gates/final-pytest-guard.2026-12-06T14-35.md`.
- TypeScript: N/A - zero changed files.
- C#: N/A - zero changed files.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | ✅ PASS | `Should -Be` with explicit expected values; `-Because` text on key assertions; `-ExpectedMessage 'INVALID_VERSION_FLOOR:*'` on throws. |
| **Arrange-Act-Assert Pattern** | ✅ PASS | Each case builds literals, calls the function once, and asserts the result. |
| **Document Intent** | ✅ PASS | Issue-referenced comments head each added `Describe` block and `It`. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | ✅ PASS | No network, registry, or process call in the added tests. |
| **Use Mocks/Stubs** | N/A | Pure functions; no mock required. |
| **Environment Stability** | ✅ PASS | The workflow suites read tracked files through `$PSScriptRoot`-relative paths. No temporary file is created. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | ✅ PASS | This audit is the required review. The executor self-review is `evidence/qa-gates/self-review.2026-12-06T14-36.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | ✅ PASS | `issue.md`, `spec.md`, `user-story.md` (issue #1254, epic #1249). |
| **Read existing change plans** | ✅ PASS | `plan.2026-11-28T21-24.md` (20 tasks, all checked); preflight evidence present. |
| **Document the plan** | ✅ PASS | The plan and two executor-decision records (`evidence/other/executor-decisions.*.md`). |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | ✅ PASS | One pure filter function and an optional parameter; the floor is a one-key data file. |
| **Reusability** | ✅ PASS | The existing pure `Get-UnpublishedTagVersion` is reused unchanged. |
| **Extensibility** | ✅ PASS | `-VersionFloor` is optional; omitting it keeps the prior behavior, which a test asserts. |
| **Separation of concerns** | ✅ PASS | Decisions stay in pure functions; the workflow reads the data file and passes the value. The workflow's inline blank check duplicates the script's validation (Minor note in the code review). |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | ✅ PASS | The floor logic lives in the reconciliation script it serves. |
| **At or below the 800-line hard limit** | ✅ PASS | Logical line counts: largest changed file `SideloadedExtensionPublish.psm1` 456, `Invoke-FullRelease.Tests.ps1` 452; all 15 changed PowerShell files are below 500. No file is at or above 700. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | ✅ PASS | The script's public surface gains one optional parameter. |
| **No circular dependencies** | ✅ PASS | No new dependency. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | ✅ PASS | `Select-TagVersionAboveFloor`, `VersionFloor`, `version_floor`. |
| **Docs/docstrings** | ✅ PASS | Comment-based help for the new function and parameter. |
| **Comment why, not what** | ✅ PASS | The workflow comment states why the floor is read from a data file. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | ✅ PASS | **Command:** MCP `run_poshqc_format`; `Invoke-Formatter` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1` on 15 files<br>**Result:** 0 files rewritten |
| **2. Linting** | ✅ PASS | **Command:** `Invoke-ScriptAnalyzer` with the repository settings on 15 files; `scripts/dev-tools/run-actionlint.ps1` on 3 workflows<br>**Result:** 0 findings; actionlint exit 0 each |
| **3. Type checking** | N/A | Not applicable to PowerShell. |
| **4. Testing** | ✅ PASS | **Command:** `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`<br>**Result:** 33951 tests, 0 failed, 18 skipped (same skips as baseline) |
| **Full toolchain loop** | ✅ PASS | One clean final pass recorded in `evidence/qa-gates/final-qc-summary.2026-12-06T14-34.md`; no code change since. |
| **Explicit reporting** | ✅ PASS | Commands and results recorded in the evidence artifacts. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | ✅ PASS | Commit subjects reference plan task ids. |
| **Design choices explained** | ✅ PASS | Floor design recorded in the runbook decisions and executor decisions 10 and 11. |
| **Update supporting documents** | ✅ PASS | `PUBLISHING.md`, `CHANGELOG.md`, feature-folder runbook. |
| **Provide next steps** | ✅ PASS | Runbook ordered procedure; the deferral record carries the integration merge condition. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | ✅ PASS | **Command:** MCP `run_poshqc_format` and direct `Invoke-Formatter`<br>**Result:** unchanged, 0 findings (`final-static-powershell.2026-12-06T14-20.md`) |
| **Linting with PSScriptAnalyzer** | ✅ PASS | **Command:** `Invoke-ScriptAnalyzer` with `pssa.settings.psd1`<br>**Result:** 0 findings on 15 files |
| **Fix all findings** | ✅ PASS | No findings. |
| **PowerShell 5.1 & 7.6+ compatible** | ✅ PASS | `[System.Version]::TryParse`, generic `List[string]`, and splatting are available in both. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | ✅ PASS | `Select-TagVersionAboveFloor` uses `[CmdletBinding()]` and `[OutputType([string[]])]`. |
| **Parameter validation** | ✅ PASS | Mandatory parameters with explicit `AllowNull`/`AllowEmptyString`; the floor is validated in the body with a specific error. |
| **Avoid global state** | ✅ PASS | No global state. |
| **Error handling** | ✅ PASS | Fails fast with `INVALID_VERSION_FLOOR:`; an invalid floor never disables the filter. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | ✅ PASS | Largest changed file 456 logical lines. |
| **Approved verbs** | ✅ PASS | `Select`, `Get`, `Publish`. |
| **Comment why** | ✅ PASS | Comments state why the floor is exclusive and why unparseable tags are kept. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | ✅ PASS | 0 rewrites. |
| **Step 2: Analyze** | ✅ PASS | 0 findings. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | ✅ PASS | Full gate, 0 failures. |
| **Rerun loop if needed** | ✅ PASS | Final pass clean; no restart recorded. |

### Section 3D: JSON Configuration Policy Compliance

#### 3D.1 JSON Tooling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with jq** | N/A | The repository applies no JSON formatter gate to these two files; both are two-space indented strict JSON. |
| **Schema validation** | ✅ PASS | The marker is validated by the guard; the floor file is parsed by `VerifyPublishedReleasesWorkflow.Tests.ps1`. |
| **Required $schema** | N/A | Neither file is a governed schema-bearing JSON file. |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | ✅ PASS | No comments or trailing commas. |
| **Deterministic key order** | ✅ PASS | One key in the floor file; the marker follows the tool's documented key order. |

### GitHub Actions workflows (`.claude/rules/ci-workflows.md`)

| Requirement | Status | Evidence |
|------------|--------|----------|
| actionlint clean | ✅ PASS | `evidence/other/actionlint.2026-12-06T13-57.md`, `actionlint.2026-12-06T14-11.md`, final static artifact |
| Exit-code reset after deliberately failing nested commands | ✅ PASS | `$LASTEXITCODE = 0` kept after `git ls-remote` and `npm view` in the sweep step |
| No secret token references added | ✅ PASS | No `VSCE_PAT`, `NPM_TOKEN`, or `NODE_AUTH_TOKEN` text; token guard 70 passed |
| `modified-workflow-needs-green-run`: `.github/workflows/publish-extension.yml` | UNVERIFIED (pending integration CI, not blocking) | Latest run is the `v2.0.4` tag push at 2026-12-06T00:09Z, before the branch. Deferred to the integration pull request into `main` by the coordinator decision of 2026-12-06T15:02:07Z (`evidence/other/coordinator-deferral.2026-12-06T15-03.md`). |
| `modified-workflow-needs-green-run`: `.github/workflows/publish-mcp-npm.yml` | UNVERIFIED (pending integration CI, not blocking) | Latest run is the `mcp-server-v2.0.4` tag push at 2026-12-06T00:09Z, before the branch. Same deferral. |
| `modified-workflow-needs-green-run`: `.github/workflows/verify-published-releases.yml` | UNVERIFIED (pending integration CI, not blocking) | Latest run is a scheduled run on `main` at 2026-12-06T06:26Z (conclusion failure, on `main` content, not this branch). Same deferral. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | ✅ PASS | `BeforeAll`, `Describe`/`It`, modern `Should` syntax. |
| **Use PoshQC Configuration** | ✅ PASS | **Command:** `Invoke-PoshQCParallelTest` through the launcher `pester` suite<br>**Config:** `scripts/powershell/PoshQC/settings/pester.runsettings.psd1` (unchanged) |
| **PowerShell 5.1 & 7.6+ Compatible** | ✅ PASS | No version-specific syntax in the added tests. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | ✅ PASS | 11 reconciliation cases, 5 verify-workflow cases, 1 publish-workflow case. |
| **Test Behavior Over Implementation** | ✅ PASS | Cases assert outputs, messages, and workflow invariants. |
| **Mocking Used Sparingly** | ✅ PASS | No mocks added. |
| **Organization** | ✅ PASS | **Test file:** `tests/scripts/dev-tools/Invoke-ReleaseReconciliation.Tests.ps1`<br>**Code file:** `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`<br>The renamed pair `scripts/powershell/Publish-DrmHarnessExtension.ps1` and `tests/scripts/powershell/Publish-DrmHarnessExtension.Tests.ps1` mirrors. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** - *.Tests.ps1 | ✅ PASS | All test files end in `.Tests.ps1`. |
| **Describe/Context/It Structure** | ✅ PASS | One added `Describe` (11 `It`); 5 `It` added to the verify suite; 1 `It` to the publish suite. |
| **Logical Grouping** | ✅ PASS | Floor cases grouped in one `Describe`. |
| **Docstrings/Comments** | ✅ PASS | Issue-referenced comments. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | ✅ PASS | **Command:** `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`<br>**Result:** 33951 tests, 0 failed |
| **No Alternative Test Runners** | ✅ PASS | Pester through PoshQC only. |

---

## 5. Test Coverage Detail

### `Select-TagVersionAboveFloor` (7 tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| drops a tag whose version equals the floor because the floor is exclusive | Edge Case | 119-175 | ✅ |
| returns an empty result when the floor is above every tag version | Edge Case | 119-175 | ✅ |
| returns an empty result for an empty tag list | Edge Case | 119-175 | ✅ |
| throws INVALID_VERSION_FLOOR for a floor that is not a version | Error Handling | throw branch | ✅ |
| throws INVALID_VERSION_FLOOR for a blank floor instead of disabling the filter | Negative | throw branch | ✅ |
| keeps only the tags above the floor from a mix and compares versions numerically | Positive | loop and comparison | ✅ |
| keeps a tag that does not parse as a version | Edge Case | keep branch | ✅ |

**Coverage:** 100% of the function's executable lines (from the coverage file).

**Not covered:** None.

---

### `Get-ReconciliationReport` floor branch and entry block (4 tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| excludes tags at or below the floor from the report when a floor is supplied | Positive | 226-229 | ✅ |
| reports a floor-only comparison as clean when every tag above the floor is published | Positive | 226-229 | ✅ |
| compares every tag version when no floor is supplied | Positive | omitted-floor path | ✅ |
| throws INVALID_VERSION_FLOOR from the report when a blank floor is supplied | Error Handling | 226-229 | ✅ |

**Not covered:** entry-block lines 244-247 (wiring skipped when dot-sourced; line 244 is new). Recorded as a Minor note in the code review.

---

### Workflow suites (6 added tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| passes the version floor read from the data file to the reconciliation script | Positive | workflow text | ✅ |
| never writes a numeric version literal after -VersionFloor | Negative | workflow text | ✅ |
| fails the sweep with an error annotation when the floor is missing or blank | Error Handling | workflow text | ✅ |
| runs the workflow when the floor data file changes | Positive | trigger paths | ✅ |
| keeps a floor data file that parses and does not exceed the mcp-server manifest version | Edge Case | data files | ✅ |
| publish job needs names an existing job | Positive | publish-extension.yml | ✅ |

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | 33951 | ✅ |
| Tests Passed | 33933 (18 skipped, same set as baseline) | ✅ |
| Tests Failed | 0 | ✅ |
| Execution Time | 843 s total (8 workers) | ✅ |
| Average Time per Test | about 25 ms (wall clock over all tests) | ✅ |
| Discovery Time | not recorded by the launcher artifact | N/A |
| Functions/Classes Tested | 2/2 changed functions (100%) | ✅ |
| Test File Size | largest changed test file 452 logical lines | ✅ PASS |
| Code Coverage (if applicable) | 97.04% lines repo-wide; no PowerShell branch metric | ✅ |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | MCP `run_poshqc_format`; direct `Invoke-Formatter` on 15 files | 0 rewrites | ✅ |
| PSScriptAnalyzer | `Invoke-ScriptAnalyzer` with `pssa.settings.psd1` on 15 files | 0 findings | ✅ |
| Pester Tests | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | 33951 tests, 0 failed | ✅ |
| actionlint | `scripts/dev-tools/run-actionlint.ps1` on 3 workflows | exit 0 each | ✅ |
| Product rename guard | `scripts/product-rename/Invoke-ProductRenameGuard.ps1` (prior review re-run; files unchanged since) | `PRODUCT_RENAME_GUARD_PASS: enforced=extension,release; full=false`, exit 0; CI job success on run 47661901917 | ✅ |
| pytest token guard | `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py` | 70 passed | ✅ |

**Notes:**
The Phase 0 baseline had 4 failing Pester tests, all in release-surface test files, caused by pre-rename tokens left by the merged extension move; the sweep fixed them and the final run has 0 failures.

---

## CI Cross-check

Reviewed head from `git log` of the branch: `63075272e1c4ca7cdec1874fd9d664bce6a3be5b`. The only CI run is the coordinator-dispatched `workflow_dispatch` run 47661901917 of `CI` on the predecessor head `6082967994cb416b04a4c331604405644e25a2d9`, which differs from the reviewed head only in feature-folder records. That run completed with conclusion `failure`. No further child CI dispatch is made, per the coordinator deferral.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC static | pass | format 0 rewrites, analyzer 0 findings | 6082967994cb416b04a4c331604405644e25a2d9 | `evidence/qa-gates/final-static-powershell.2026-12-06T14-20.md`; CI job success |
| poshqc / PowerShell QC shards (Pester) | pass | 33951 tests, 0 failed; 97.04% lines repo-wide | 6082967994cb416b04a4c331604405644e25a2d9 | `evidence/qa-gates/final-pester.2026-12-06T14-34.md`; CI shard jobs success |
| poshqc / PowerShell hook suites (Linux) | pass | N/A | 6082967994cb416b04a4c331604405644e25a2d9 | CI job success |
| product-rename-guard / Product Rename Guard | pass | guard pass, enforced=extension,release | 6082967994cb416b04a4c331604405644e25a2d9 | `evidence/other/guard-release-surface.2026-12-06T14-12.md`; CI job success |
| quality-checks7 / Code Quality & Tests (3.12, 3.13) | fail | 1 failed test: `test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract` | 6082967994cb416b04a4c331604405644e25a2d9 | `gh run view 47661901917 --log-failed`; not attributable to this branch (PA-N1) |
| root-typescript-tests, drm-copilot-extension-tests (ubuntu) | fail | 5 suites, 23 tests | 6082967994cb416b04a4c331604405644e25a2d9 | `gh run view 47661901917 --log-failed`; not attributable to this branch (PA-N1) |

Python has zero changed files on this branch; the `Enforce Python coverage thresholds` step was not reached because the coverage shard failed. TypeScript has zero changed files.

---

## 8. Gaps and Exceptions

### Identified Gaps

- **PA-1 (deferred, UNVERIFIED, not blocking) - `modified-workflow-needs-green-run`.** The branch modifies `.github/workflows/publish-extension.yml`, `.github/workflows/publish-mcp-npm.yml`, and `.github/workflows/verify-published-releases.yml`, and no green run of them exists on the reviewed head. The epic coordinator decision recorded in the epic checkpoint at 2026-12-06T15:02:07Z defers the rule to the integration pull request into `main`, whose diff touches the three workflow files so their `pull_request` triggers run there, and states that the integration pull request may not merge without those runs green. Under the deferral the three rows in Section 3 are UNVERIFIED, pending integration CI, unchecked, and not in the blocking list. The prior review's `awaiting_ci` finding R1 is superseded by this deferral.
- **PA-N1 (non-blocking, cross-surface) - failures in CI run 47661901917, re-verified by this review.** The failed log (`gh run view 47661901917 --log-failed`) lists exactly these nodes, which match `evidence/other/pending-integration.2026-12-06T14-59.md`:
  - `tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract` - `FileNotFoundError` for `packages/discovery-runtime/src/drm_harness_discovery/service_contracts.py`; the path belongs to the Python surface.
  - `extensions/drm-harness/test/packaging/additive-index-wiring.test.ts` (AC-47 to AC-50) - skill and agent text owned by the harness surface.
  - `extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts` (4 cases) and `extensions/drm-harness/test/repo-automation-command-registration-admin.push-down.test.ts` (5 cases, issue #1029) - push-down surface.
  - `extensions/drm-harness/test/lib/validate/semantic-mcp-identity.test.ts` (8 parity-fixture cases for `mcp__drm-copilot__*` and `mcp__drm_copilot__*` identities) - Python parity fixtures.
  - `extensions/drm-harness/test/lib/validate/orchestration-handoff-authority-service-binding.test.ts` (2 cases, expected `HANDOFF_BRANCH_LINEAGE_MISMATCH`, received `HANDOFF_WORKSPACE_MISMATCH`). The test file at the merge base carries mixed tokens (`repositoryId: "github.com/drmoisan/drm-copilot"` beside `workspaceRoot: "C:/Users/operator/drm-harness"`), so the mismatch is base content from the merged extension rename, not this branch.

  Reviewer verification: this branch changes no TypeScript or Python file and none of the six test files; `git grep` of the six test files at the reviewed head for `PUBLISHING`, `CHANGELOG`, `publish-extension`, `publish-mcp-npm`, `verify-published`, `release-reconciliation`, `Publish-Drm`, `product-rename`, `ReleaseReconciliation`, `FullRelease`, `ReleaseVerification`, `SideloadedExtensionPublish`, and `enforced/release` returned no match (exit 1). The sibling child #1250 CI run 47625310934 was green on a head that is an ancestor of the merge base, and the merge base adds the merged extension and identity children. No failing node is caused by this child's diff. The owning children clear them before the integration pull request into `main` can be green.
- **PA-N2 (non-blocking) - evidence timestamp convention.** `evidence/qa-gates/final-pytest-guard.2026-12-06T14-35.md` and `self-review.2026-12-06T14-36.md` were committed in `7c7729404` at 14:34:45 UTC, so their stamps are later than the write time. The deviation is disclosed in `final-qc-summary.2026-12-06T14-34.md`; the recorded results are not affected, and the append-only rule forbids rewriting the artifacts.

### Approved Exceptions

- **Coordinator deferral of `modified-workflow-needs-green-run`.** Recorded in `evidence/other/coordinator-deferral.2026-12-06T15-03.md`, consistent with `child_ci: integration_only`. Merge condition carried forward: the integration pull request into `main` may not merge until each of the three workflows has a green run on its head.
- **Executor decision 4 (H3 exclusion mechanism).** After apply, the one rewritten line of the released `[0.0.1]` CHANGELOG section was restored, and the release marker excludes `extensions/*/CHANGELOG.md` from the guard. The `[0.0.1]` section md5 is `301f899513093947d1924974ccd02159` at both the merge base and the head (prior review; file unchanged since).
- **Executor decisions 10 and 11 (floor source).** The floor value `2.0.4` was copied from `packages/mcp-server/package.json` at execution into `config/release-reconciliation-floor.json`; it is not written in the script, workflow, or tests.

### Removed/Skipped Tests

**None.** All planned tests implemented. The 18 skipped tests equal the baseline skip set.

---

## 9. Summary of Changes

The branch prepares the release surface for the renamed listings (tool sweep, reconciliation version floor, publish workflow job identity, guard marker) and records the post-merge publish, verify, and deprecate procedure, without performing any publish, tag, deprecation, or token action. Since the prior review, only feature-folder records were added.

---

## 10. Compliance Verdict

### Overall Status: ✅ COMPLIANT (with deferred CI items)

All code, test, coverage, toolchain, evidence-location, and D2 requirements pass. The three workflow green-run rows are UNVERIFIED under the recorded coordinator deferral and are not blocking. No blocking finding remains.

---

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ Before Making Changes: plan and decisions recorded
- ✅ Design Principles: pure filter, optional parameter, data-file floor
- ✅ Module & File Structure: all changed files below 500 lines
- ✅ Naming, Docs, Comments: comment-based help present
- ✅ Toolchain Execution: one clean final pass
- ✅ Summarize & Document: runbook, PUBLISHING, CHANGELOG

#### Language-Specific Code Change Policy (Section 3)

**For PowerShell:**
- ✅ Tooling & Baseline: format and analyzer clean
- ✅ PowerShell Design & Safety: fail-fast floor validation
- ✅ Structure & Naming: approved verbs
- ✅ Toolchain: clean

**For GitHub Actions workflows:**
- ⚠️ Green run of each modified workflow: UNVERIFIED, deferred to integration CI (PA-1, not blocking)

#### General Unit Test Policy (Section 1)
- ✅ Core Principles: deterministic, isolated, parallel
- ✅ Coverage & Scenarios: 97.04% repo-wide, changed files at or above 90.70%, new code 92.9%
- ✅ Test Structure: AAA, clear names
- ✅ External Dependencies: none
- ✅ Policy Audit: this document

#### Language-Specific Unit Test Policy (Section 4)

**For PowerShell:**
- ✅ Framework & Scope: Pester through PoshQC
- ✅ Test Style & Structure: focused cases
- ✅ Naming & Readability: clear
- ✅ Toolchain: full gate green

---

### Metrics Summary

- ✅ 33933/33951 tests passing, 0 failing, 18 skipped (baseline skip set)
- ✅ 2/2 changed functions tested
- ✅ 97.04% line coverage repo-wide (PowerShell); no regression
- ✅ Proper file organization: tests mirror sources
- ✅ All local code quality checks passing
- ✅ Test execution time: 843 seconds for the full suite on 8 workers

---

### Recommendation

**Ready for integration (child scope)**

No remediation is required on this branch. The integration pull request into `main` carries two conditions: green `pull_request` runs of `publish-extension.yml`, `publish-mcp-npm.yml`, and `verify-published-releases.yml`, and a green `CI` run after the owning children clear the PA-N1 failures.

---

## Appendix A: Test Inventory

### Complete Test List (tests added or changed by this branch)

1. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › drops a tag whose version equals the floor because the floor is exclusive
2. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › returns an empty result when the floor is above every tag version
3. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › returns an empty result for an empty tag list
4. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › throws INVALID_VERSION_FLOOR for a floor that is not a version
5. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › throws INVALID_VERSION_FLOOR for a blank floor instead of disabling the filter
6. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › keeps only the tags above the floor from a mix and compares versions numerically
7. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › keeps a tag that does not parse as a version
8. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › excludes tags at or below the floor from the report when a floor is supplied
9. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › reports a floor-only comparison as clean when every tag above the floor is published
10. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › compares every tag version when no floor is supplied
11. Invoke-ReleaseReconciliation.ps1 - exclusive version floor › throws INVALID_VERSION_FLOOR from the report when a blank floor is supplied
12. verify-published-releases.yml workflow invariants › passes the version floor read from the data file to the reconciliation script
13. verify-published-releases.yml workflow invariants › never writes a numeric version literal after -VersionFloor
14. verify-published-releases.yml workflow invariants › fails the sweep with an error annotation when the floor is missing or blank
15. verify-published-releases.yml workflow invariants › runs the workflow when the floor data file changes
16. verify-published-releases.yml workflow invariants › keeps a floor data file that parses and does not exceed the mcp-server manifest version
17. publish-extension.yml workflow invariants › publish job needs names an existing job
18. Mechanical sweep updates (string operands only): `Invoke-FullRelease.Tests.ps1`, `Invoke-MarketplacePublish.Tests.ps1`, `Invoke-ReleaseVerification.Tests.ps1`, `SideloadedExtensionPublish.Tests.ps1`, `SideloadedExtensionPublish.Invoke.Tests.ps1`, `Publish-DrmHarnessExtension.Tests.ps1` (renamed), `PublishMcpNpmWorkflow.Tests.ps1`

---

## Appendix B: Toolchain Commands Reference

**For PowerShell:**
```powershell
# Formatting
Import-Module ./scripts/powershell/PoshQC; Invoke-PoshQCFormat -Root .

# Linting
Import-Module ./scripts/powershell/PoshQC; Invoke-PoshQCAnalyze -Root .

# Testing
Import-Module ./scripts/powershell/PoshQC; Invoke-PoshQCParallelTest -Root .
```

**Commands run by this review:**
```bash
git fetch origin epic/drm-harness-rename-integration; git merge-base HEAD origin/epic/drm-harness-rename-integration
git diff --name-status 9c174e78a545781ddd76a1835ca65cd977c701ab..HEAD -- . ':!.dev'
git diff --stat 6082967994cb416b04a4c331604405644e25a2d9..HEAD -- ':!.dev'      # empty
gh run view 47661901917 --json status,conclusion,headSha,jobs
gh run view 47661901917 --log-failed                                             # saved to SCRATCH
git grep -nE "<release-surface paths>" HEAD -- <six failing test files>          # exit 1, no match
git grep -nE "drm-copilot|drm-harness" 9c174e78a5 -- extensions/drm-harness/test/lib/validate/orchestration-handoff-authority-service-binding.test.ts
gh run list --workflow ci.yml --limit 20
gh run list --workflow <publish-extension.yml|publish-mcp-npm.yml|verify-published-releases.yml> --limit 1
env -u VIRTUAL_ENV poetry -C <worktree> run python scripts/dev_tools/validate_evidence_locations.py --root <worktree>   # exit 0
```

---

**Audit Completed By:** feature-review agent  
**Audit Date:** 2026-12-06  
**Policy Version:** Current (as of audit date)
