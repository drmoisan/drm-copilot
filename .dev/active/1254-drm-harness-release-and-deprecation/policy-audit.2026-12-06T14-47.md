# Policy Compliance Audit: drm-harness release surface and deprecation procedure (#1254)

---

**Audit Date:** 2026-12-06  
**Code Under Test:** merge base `9c174e78a545781ddd76a1835ca65cd977c701ab` of the base branch `origin/epic/drm-harness-rename-integration` and reviewed head `6082967994cb416b04a4c331604405644e25a2d9` (`feature/drm-harness-release-and-deprecation-1254`); the diff between them lists the changed files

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
- PowerShell post-change coverage artifact: `artifacts/pester/powershell-coverage.xml` (written 2026-12-06 14:32 UTC by the final full gate run) and `.dev/active/1254-drm-harness-release-and-deprecation/evidence/qa-gates/final-pester.2026-12-06T14-34.md`
- Per-language comparison summary: Section 1.2.1

Baseline coverage is read from the plan's `Phase 0 baseline` artifact, one run of the language's gate.

**CI-proven checks:** Format and lint results are read from the final-QC static artifact (`evidence/qa-gates/final-static-powershell.2026-12-06T14-20.md`) and were not re-run. The product rename guard was re-run once by the reviewer as a check-only command.

---

## Executive Summary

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

Toolchain: format 0 rewrites, PSScriptAnalyzer 0 findings on 15 changed files, actionlint exit 0 on the three workflows, full Pester gate 33951 tests with 0 failures, product rename guard pass (reviewer re-run: `PRODUCT_RENAME_GUARD_PASS: enforced=extension,release; full=false`). Repo-wide PowerShell line coverage 97.04%, unchanged from the baseline. Every changed PowerShell production file is at or above 90.70% line coverage.

One blocking finding: the rule `modified-workflow-needs-green-run` fires because `.github/workflows/publish-extension.yml`, `publish-mcp-npm.yml`, and `verify-published-releases.yml` changed and no green run of those workflows exists against the reviewed head. The finding is classified `awaiting_ci`; the awaited runs are the integration pull request runs (`child_ci: integration_only`). The dispatched `CI` run 47661901917 on the reviewed head does not satisfy the rule: it is not a run of the affected workflows, and at review time it was in progress with failed jobs whose failures are attributable to other rename surfaces (see `## CI Cross-check` and Section 8).

**Temporary artifacts cleanup:**
- ✅ All temporary/one-time scripts created during development have been deleted (helper scripts lived under SCRATCH outside the repository; none is tracked)
- ✅ Any ongoing tooling scripts are fully tested and compliant with repo policies
- Reviewer scratch files: one guard wrapper script and CI log extracts under SCRATCH, outside the repository.

---

## Rejected Scope Narrowing

None detected. The caller statement "Acceptance criteria that depend on pull_request runs of the modified workflows are pending integration CI and do not block this child" was not treated as a narrowing: the audit covers the full branch diff, and the rule `modified-workflow-needs-green-run` is applied as written. Its outcome, a wait-class (`awaiting_ci`) finding, is consistent with the caller's pending-integration framing.

## Evidence Location Compliance

- `poetry run python scripts/dev_tools/validate_evidence_locations.py --root .`: exit 0, no violations reported.
- The branch diff adds no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence lives under `.dev/active/1254-drm-harness-release-and-deprecation/evidence/<kind>/`.
- A search of the feature folder for absolute host paths returned no match.
- Timestamp convention observation (non-blocking, see Section 8): three final-QA artifacts carry filename and `Timestamp:` stamps later than the commit that added them.

## Documentation Surface Check

`docs/documentation-estate/docs-profile.json` is absent on the branch head; the check is not applicable and produces no finding.

## Process-Reduction Ledger

`.dev/engineering/process-reductions/` exists. The branch changes no harness process file, skill, gate, or plan template. Executor decision 9 (per-task task-check files folded into phase gate artifacts) is a one-off waiver for this item and is not a ledger entry under the rule. No finding.

## Tier Classification

`quality-tiers.yml` exists at the repository root. The branch adds no project, so no classification change is required.

## Decision D2 Verification (no publish, tag, deprecation, or token change)

| Check | Result | Command |
|---|---|---|
| Release workflow runs from this branch | None. Latest `publish-extension.yml` run: push of tag `v2.0.4` at 2026-12-06T00:09Z; latest `publish-mcp-npm.yml` run: push of `mcp-server-v2.0.4` at 2026-12-06T00:09Z; both precede the first branch commit (13:41Z). | `gh run list --workflow <file> --limit 3` |
| New release tags on the remote | None for `v2.0.5*`, `mcp-server-v2.0.5*`, or any tag containing `harness` | `git ls-remote --tags origin ...` |
| New npm package published | No. `npm view @danmoisan/drm-harness-mcp versions` returns E404 | read-only registry query |
| Old npm package deprecated | No `deprecated` value on `@danmoisan/drm-copilot-mcp` | `npm view @danmoisan/drm-copilot-mcp deprecated` |
| Deprecation texts outside the runbook | None. `git grep` for `This package was renamed`, `npm deprecate`, and `Please mark DanMoisan` outside `.dev/` returned no match | `git grep -lE ... HEAD -- . ":!.dev"` |

Result: PASS.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** - Tests run in any order | ✅ PASS | The added reconciliation cases dot-source the script once in `BeforeAll` and pass in-memory literals; no shared mutable state. The full gate ran in parallel across 8 workers with 0 failures. |
| **Isolation** - Each test targets single behavior | ✅ PASS | Each added `It` targets one behavior: equal floor, floor above all tags, empty list, invalid floor, blank floor, mixed numeric ordering, unparseable tag, report with and without floor, and each workflow invariant. |
| **Fast Execution** - Tests complete quickly | ✅ PASS | Full gate 843 s for 33951 tests on 8 workers; P2 phase gate 78 tests. No slow test was introduced. |
| **Determinism** - Consistent results | ✅ PASS | No clock, randomness, network, or process use in the added tests. The workflow suites read tracked repository files. |
| **Readability & Maintainability** - Clear structure | ✅ PASS | Descriptive `It` names, an issue comment heading each added block, and `-Because` text on key assertions. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | ✅ PASS | **Baseline:** 97.04% lines repo-wide (51409 of 52978, 515 files); `Invoke-ReleaseReconciliation.ps1` 89.66% (26 of 29)<br>**Command:** `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (one `Invoke-PoshQCParallelTest` run)<br>**Artifact:** `evidence/baseline/pester.2026-12-06T13-40.md`<br>**Timestamp:** 2026-12-06 13:40 UTC |
| **No Coverage Regression** | ✅ PASS | **Post-change coverage:** 97.04% lines repo-wide (51422 of 52992), read from the final full gate run<br>**Change:** +0.00% lines repo-wide; `Invoke-ReleaseReconciliation.ps1` +1.04% (89.66% to 90.70%); the other four changed production files unchanged<br>**Status:** No regression. The changed entry-block lines 244 and 245 of `Invoke-ReleaseReconciliation.ps1` are uncovered, as the replaced entry-block line was at baseline. |
| **Changed Files Meet Thresholds** | ✅ PASS | **Post-change coverage (reviewer-computed from `artifacts/pester/powershell-coverage.xml`):** `Invoke-FullRelease.ps1` 91.35% (95/104), `Invoke-ReleaseReconciliation.ps1` 90.70% (39/43), `Invoke-ReleaseVerification.ps1` 100% (32/32), `SideloadedExtensionPublish.psm1` 97.86% (137/140), `Publish-DrmHarnessExtension.ps1` 93.97% (109/116)<br>**Thresholds:** line >= 85% (root `CLAUDE.md` states no thresholds; defaults govern); no branch threshold for PowerShell<br>**Status:** All changed files meet the threshold. |
| **New Code Coverage ≥90%** | ✅ PASS | **New/modified files:** `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`<br>**New code coverage:** 92.9% (13 of 14 added executable lines covered)<br>**Calculation method:** coverage-file lines inside `Select-TagVersionAboveFloor` (lines 119-175), the floor branch of `Get-ReconciliationReport` (226-229), and the added entry line 244; the uncovered added line is 244 (entry-block forwarding, skipped when dot-sourced). The other changed production files carry string-only sweep edits on already-covered lines. |
| **Comprehensive Coverage** | ✅ PASS | **All functions tested:**<br>- `Select-TagVersionAboveFloor`: 7 direct tests<br>- `Get-ReconciliationReport` floor branch: 4 tests<br>**Untested code:** the script entry block (lines 243-248), a wiring-only block that is skipped when dot-sourced (pre-existing design). |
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
| **Clear Failure Messages** | ✅ PASS | `Should -Be` with explicit expected values; `-Because` text on the `needs` and floor-file assertions; `-ExpectedMessage 'INVALID_VERSION_FLOOR:*'` on throws. |
| **Arrange-Act-Assert Pattern** | ✅ PASS | Each case builds literals, calls the function once, and asserts the result. |
| **Document Intent** | ✅ PASS | Issue-referenced comments head each added `Describe` block and `It`. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | ✅ PASS | No network, registry, or process call in the added tests. |
| **Use Mocks/Stubs** | N/A | Pure functions; no mock required. |
| **Environment Stability** | ✅ PASS | The workflow suites read tracked files (`.github/workflows/*.yml`, `config/release-reconciliation-floor.json`, `packages/mcp-server/package.json`) through `$PSScriptRoot`-relative paths. No temporary file is created. |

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
| **Separation of concerns** | ✅ PASS | Decisions stay in pure functions; the workflow reads the data file and passes the value. The workflow also checks for a blank value, which duplicates the script's own validation (Minor note in the code review). |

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
| **Full toolchain loop** | ✅ PASS | One clean final pass recorded in `evidence/qa-gates/final-qc-summary.2026-12-06T14-34.md`. |
| **Explicit reporting** | ✅ PASS | Commands and results recorded in the evidence artifacts. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | ✅ PASS | Commit subjects reference plan task ids. |
| **Design choices explained** | ✅ PASS | Floor design (data file copied from the manifest at execution) recorded in the runbook decisions and executor decisions 10 and 11. |
| **Update supporting documents** | ✅ PASS | `PUBLISHING.md`, `CHANGELOG.md`, feature-folder runbook. |
| **Provide next steps** | ✅ PASS | Runbook ordered procedure; AC15 left pending integration CI. |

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
| **Approved verbs** | ✅ PASS | `Select`, `Get`. The renamed script `Publish-DrmHarnessExtension.ps1` uses `Publish`. |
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
| **Schema validation** | ✅ PASS | The marker is validated by the guard (`Test-ProductRenameMarker`; guard pass). The floor file is parsed by `VerifyPublishedReleasesWorkflow.Tests.ps1`, which asserts a parseable version not above the manifest version. |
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
| Exit-code reset after deliberately failing nested commands | ✅ PASS | `$LASTEXITCODE = 0` kept after `git ls-remote` and `npm view` in the sweep step; existing suite case green |
| No secret token references added | ✅ PASS | No `VSCE_PAT`, `NPM_TOKEN`, or `NODE_AUTH_TOKEN` text; token guard 70 passed |
| Green run of each modified workflow on the reviewed head (`modified-workflow-needs-green-run`) | ❌ FAIL (awaiting_ci) | No run of `publish-extension.yml`, `publish-mcp-npm.yml`, or `verify-published-releases.yml` exists on the reviewed head. The awaited runs are the integration pull request runs. See Section 8. |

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
| **Test Behavior Over Implementation** | ✅ PASS | Cases assert outputs and messages, and workflow invariants. |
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

**Coverage:** 100% of the function's executable lines (reviewer-computed from the coverage file).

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
| Tests Passed | 33933 (99.95%; 18 skipped, same set as baseline) | ✅ |
| Tests Failed | 0 | ✅ |
| Execution Time | 843 s total (8 workers) | ✅ Fast for a full suite |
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
| Product rename guard | `scripts/product-rename/Invoke-ProductRenameGuard.ps1` (reviewer re-run through a SCRATCH `sh` wrapper) | `PRODUCT_RENAME_GUARD_PASS: enforced=extension,release; full=false`, exit 0 | ✅ |
| pytest token guard | `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py` | 70 passed | ✅ |

**Notes:**
The Phase 0 baseline had 4 failing Pester tests, all in release-surface test files, all caused by pre-rename tokens left by the merged extension move; the sweep fixed them and the final run has 0 failures.

---

## CI Cross-check

Reviewed head from `git log` of the branch: `6082967994cb416b04a4c331604405644e25a2d9`. CI source: `workflow_dispatch` run 47661901917 of `CI` on that head, in progress when this audit was written (2026-12-06 14:47 UTC).

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC static | pass | format 0 rewrites, analyzer 0 findings | 6082967994cb416b04a4c331604405644e25a2d9 | `evidence/qa-gates/final-static-powershell.2026-12-06T14-20.md`; CI job completed success |
| poshqc / PowerShell QC shard 1-6 (Pester) | pass | 33951 tests, 0 failed; 97.04% lines repo-wide | 6082967994cb416b04a4c331604405644e25a2d9 | `evidence/qa-gates/final-pester.2026-12-06T14-34.md`; CI shard 2 success, shards 1 and 3-6 in progress at review time |
| poshqc / PowerShell hook suites (Linux) | pass | N/A | 6082967994cb416b04a4c331604405644e25a2d9 | local full gate; CI job completed success |
| product-rename-guard / Product Rename Guard | pass | guard pass, enforced=extension,release | 6082967994cb416b04a4c331604405644e25a2d9 | reviewer re-run; `evidence/other/guard-release-surface.2026-12-06T14-12.md`; CI job completed success |
| quality-checks7 / Code Quality & Tests (3.13) | fail | 1 failed test in shard 2: `tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract` | 6082967994cb416b04a4c331604405644e25a2d9 | CI run 47661901917 job logs; not attributable to this branch (no Python file changed; cross-surface pre-rename path, see Section 8) |

Python has zero changed files on this branch; the `Enforce Python coverage thresholds` step was not reached because the coverage shard failed. TypeScript has zero changed files; the TypeScript CI failures are recorded in Section 8 and are not rows this review relies on.

---

## 8. Gaps and Exceptions

### Identified Gaps

- **PA-1 (Blocking, awaiting_ci) - `modified-workflow-needs-green-run`.** The branch modifies `.github/workflows/publish-extension.yml`, `.github/workflows/publish-mcp-npm.yml`, and `.github/workflows/verify-published-releases.yml`. No run of any of these workflows exists on the reviewed head or on a qualifying predecessor head. The dispatched `CI` run 47661901917 is a different workflow and, at review time, had failed jobs (see PA-N1), so it cannot serve as the green-run evidence. The awaited runs are the `pull_request` runs of the three workflows and the `CI` run on the integration pull request into `main` (`child_ci: integration_only`). No code change on this branch can produce them, so the class is `awaiting_ci`. The orchestrator's S9 CI green gate remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head before DONE.
- **PA-N1 (non-blocking, cross-surface) - failures in dispatched CI run 47661901917.** Failed jobs: `root-typescript-tests (ubuntu-latest)` and `drm-copilot-extension-tests (ubuntu-latest)` (5 suites, 23 tests: `additive-index-wiring.test.ts`, `extension.push-down-claude-customizations.test.ts`, `repo-automation-command-registration-admin.push-down.test.ts`, `orchestration-handoff-authority-service-binding.test.ts`, `semantic-mcp-identity.test.ts`); `quality-checks7 / Python 3.13 coverage shard 2` and `Code Quality & Tests (3.12)` (1 test: `test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract`, `FileNotFoundError` for `packages/discovery-runtime/src/drm_harness_discovery/service_contracts.py` while the tree holds `drm_copilot_discovery/`). Each failing test file is owned by another rename surface (extension, push-down, or harness data files) and each failure is a pre-rename or mixed-token mismatch. None of the failing tests reads a file changed by this branch (`grep` of the five TypeScript test files for release-surface paths returned no match), and this branch changes no TypeScript or Python file. Classified pending integration for the owning children; it does not block this child. The run will conclude `failure`, which matters to any gate that reads the newest `CI` run on this head.
- **PA-N2 (non-blocking) - evidence timestamp convention.** `evidence/qa-gates/final-pytest-guard.2026-12-06T14-35.md` and `self-review.2026-12-06T14-36.md` were committed in `7c7729404` at 14:34:45 UTC, and `final-pester.2026-12-06T14-34.md` with them, so at least two stamps are later than the write time. The evidence convention requires the stamp to be read from the clock immediately before the write. The deviation is disclosed in `final-qc-summary.2026-12-06T14-34.md`, the recorded commands and results are not affected, and the append-only rule forbids renaming or rewriting the artifacts. Recommendation: read the clock immediately before each evidence write in later cycles.

### Approved Exceptions

- **Executor decision 4 (H3 exclusion mechanism).** The spec's precondition required a stop and report when the tool lacked an apply-side exclusion for the released CHANGELOG section. Under the autonomous-mode owner directive the executor recorded a decision instead: after apply, the one rewritten line of the released `[0.0.1]` section was restored to its pre-sweep text, and the release marker excludes `extensions/*/CHANGELOG.md` from the guard. Reviewer verification: the md5 of the `[0.0.1]` section is `301f899513093947d1924974ccd02159` at both the merge base and the reviewed head, so the released section is byte-identical to the base and the final diff carries no hand edit of swept content.
- **Executor decisions 10 and 11 (floor source).** The floor value `2.0.4` was copied from `packages/mcp-server/package.json` at execution into `config/release-reconciliation-floor.json`; it is not written in the script, workflow, or tests. The runbook records why a run-time read of the manifest would be wrong (the floor would rise with every release bump). Reviewer verification: the base manifest version is `2.0.4` and the highest tag is `mcp-server-v2.0.4`.

### Removed/Skipped Tests

**None.** All planned tests implemented. The 18 skipped tests equal the baseline skip set.

---

## 9. Summary of Changes

The branch prepares the release surface for the renamed listings (tool sweep, reconciliation version floor, publish workflow job identity, guard marker) and records the post-merge publish, verify, and deprecate procedure, without performing any publish, tag, deprecation, or token action.

---

## 10. Compliance Verdict

### Overall Status: ⚠️ PARTIALLY COMPLIANT

All code, test, coverage, toolchain, evidence-location, and D2 requirements pass. The one open item is the wait-class finding PA-1: the modified release workflows have no green run on the reviewed head, and the awaited runs exist only on the integration pull request.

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
- ⚠️ Green run of each modified workflow: awaiting integration CI (PA-1)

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

**Blocked (awaiting CI only)**

No code remediation is required. The child waits for the integration pull request runs of `publish-extension.yml`, `publish-mcp-npm.yml`, `verify-published-releases.yml`, and `CI`. The cross-surface CI failures in PA-N1 belong to the owning rename children and must be cleared before the integration pull request can be green.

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

**Commands run or read by this review:**
```bash
git diff --name-status 9c174e78a545781ddd76a1835ca65cd977c701ab..HEAD
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester            # read from final-pester evidence
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py   # read from evidence
sh SCRATCH/r1254-guard.sh        # runs scripts/product-rename/Invoke-ProductRenameGuard.ps1, exit 0
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .   # exit 0
gh run view 47661901917 --json status,conclusion,jobs
gh api repos/drmoisan/drm-copilot/actions/jobs/<job-id>/logs --allow-escape-sequences
gh run list --workflow publish-extension.yml --limit 3
gh run list --workflow publish-mcp-npm.yml --limit 3
git ls-remote --tags origin "refs/tags/v2.0.5*" "refs/tags/mcp-server-v2.0.5*" "refs/tags/*harness*"
npm view @danmoisan/drm-harness-mcp versions --json
npm view @danmoisan/drm-copilot-mcp deprecated
git show 9c174e78a545781ddd76a1835ca65cd977c701ab:extensions/drm-harness/CHANGELOG.md | sed -n '/^## \[0.0.1\]/,$p' | md5sum
```

---

**Audit Completed By:** feature-review agent  
**Audit Date:** 2026-12-06  
**Policy Version:** Current (as of audit date)
