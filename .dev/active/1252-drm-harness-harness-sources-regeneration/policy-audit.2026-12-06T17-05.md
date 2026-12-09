# Policy Compliance Audit: drm-harness-harness-sources-regeneration (#1252)

- Timestamp: 2026-12-06T17-05
- Branch: `feature/drm-harness-harness-sources-regeneration-1252` at `9610fdb313620d34bdfbe1b3495f1aa9e45ecde1`
- Reviewed code head: `fab8a83d5cadf593007149fef5c6ccb834542b29`; commits `611042196` and `9610fdb31` change only feature-folder files (verified with `git show --stat`). The last commit that changes a path outside the feature folder is `7a2e16b34`.
- Base: `origin/epic/drm-harness-rename-integration` (tip `1736801ac`), merge base `9c174e78a545781ddd76a1835ca65cd977c701ab`. Review range: merge base to `9610fdb31` (511 files: 34 added, 477 modified).
- Run context: epic #1249 child, surface `harness`, `child_ci: integration_only`; no child CI run exists, and the CI absence is not a finding.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|---------------|-------|-------------|-------------------|----------------------|-------------------|
| PowerShell | 89 (.ps1/.psm1/.psd1; 17 repository production files, 17 bundle copies, 55 test files incl. 1 new) | full Pester, 33983 tests | PASS under the pending-integration rule (302 failures, all listed) | 97.04% lines (51409/52978) | 96.92% lines (51347/52978) | 17 changed production files: 91.23% to 100% lines each, equal to baseline |
| Python | 3 (1 production, 2 test) | full pytest, 17132 collected | PASS (0 failed, 20 pending nodes deselected) | 98.03% lines, 95.52% branches | 98.03% lines, 95.52% branches | changed production file 92.13% lines, 81.58% branches, equal to baseline |
| Bash | 2 (`.github/codex/*.sh`) | bats selection reading the changed scripts (3 files in `tests/shell/`) | FAIL - not run in any gate; 2 cases fail at the head | N/A - no kcov run | N/A - no kcov run | N/A - no kcov run |
| TypeScript | 0 | not in scope | N/A - no changed files | N/A - no changed files | N/A - no changed files | N/A - no changed files |
| C# | 0 | not in scope | N/A - no changed files | N/A - no changed files | N/A - no changed files | N/A - no changed files |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - no TypeScript file changed on the branch.
- TypeScript post-change coverage artifact: N/A - no TypeScript file changed on the branch.
- PowerShell baseline coverage artifact: `.dev/active/1252-drm-harness-harness-sources-regeneration/evidence/baseline/pester-baseline.2026-12-06T13-54.md` (full run at `f1fd45a08`, tree equal to the merge base).
- PowerShell post-change coverage artifact: `.dev/active/1252-drm-harness-harness-sources-regeneration/evidence/qa-gates/final-pester.2026-12-06T16-41.md`; the reviewer merged the eight shard reports under `artifacts/pester/parallel/shard-*/powershell-coverage.xml` (written 16:26 to 16:38 UTC, the final run) and obtained 51347/52978 = 96.92%.
- Per-language comparison summary: section 1.2.1 below; Python evidence `evidence/baseline/pytest-baseline.2026-12-06T13-59.md` and `evidence/qa-gates/final-pytest.2026-12-06T16-44.md`, reviewer cross-read of `artifacts/python/coverage.json`.

## Executive Summary

The branch applies the epic mapping table to the `harness` surface with the delivered rename tool, adds one Pester matcher suite, re-baselines two frozen-surface digests, and adds the harness guard marker. The reviewer verified the following directly:

- Tool-only sweep: the reviewer re-applied `Invoke-ProductRenameRewrite` with `rename-mapping.json` (token set and protected spans) to the merge-base bytes of all 474 modified non-feature-folder files. 471 files equal the tool output byte for byte. The remaining three are the recorded hand edits: `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` (two digests and a `RE-BASELINED by issue #1252` comment) and the two `.github/codex/*.sh` scripts (banner token plus the D8 `shfmt -w` whitespace rewrite; `git diff -w` shows only the token lines and the final newline). The only added non-feature files are `scripts/product-rename/enforced/harness.json` and `tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1`.
- Generated files equal their sources: `Invoke-HarnessGeneration.ps1 -Check` printed `harness-generation: no drift` (exit 0); `generate_codex_agent_variants --check` exit 0; `Invoke-ProductRename.ps1 -Surface harness -DryRun` reports 0 files, 0 occurrences, 0 path renames; `Invoke-ProductRenameGuard.ps1` prints `PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness; full=false`. All four were re-run by the reviewer at the head.
- AD1/AD2: the branch diff removes and adds zero lines containing `urn:drm-copilot:`, `drm-copilot.dev/schemas/`, `drm-copilot/test-execution`, `'drm-copilot', 'test-execution'`, `'drm-copilot', 'discovery'`, or `drmoisan/drm-copilot`.
- No `mcp__drm-copilot__` token remains in `.claude`, `.agents`, `.codex`, `.github/agents`, `.github/instructions`, `.github/hooks`, `.mcp.json`, `AGENTS.md`, `CLAUDE.md`, the bundle, the generator, or the parity matrix.
- Pending-integration classification: every one of the 322 nodes was checked against `rename-surfaces.json`. All are correctly classified (section 8). The reviewer parsed the eight final shard JUnit files: 33983 cases, 302 failures, 0 failures absent from the record.

One blocking finding exists (PA-1): the bats suite in `tests/shell/` reads both changed `.github/codex` scripts and was never run. Two of its cases assert the pre-rename banners (`drm-copilot setup:`, `drm-copilot [maintenance]`) and fail deterministically at the head (the reviewer confirmed with `grep -c`, 0 matches). Neither case appears in the pending-integration record. The self-review row 3C states that the scripts have no bats tests, which is incorrect. No kcov coverage figure exists for the two changed shell files.

## Rejected Scope Narrowing

None. The delegation named a reviewed code head and a set of later commits that change only feature-folder files; the reviewer audited the full range from the merge base to `9610fdb31`. The statement that child CI results are unavailable is a fact about `child_ci: integration_only`, not a narrowing of a language check.

## Evidence Location Compliance

- `git diff --name-only 9c174e78a..HEAD` lists no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`.
- `env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .` exit 0.
- All feature evidence is under `.dev/active/1252-drm-harness-harness-sources-regeneration/evidence/{baseline,other,qa-gates}/`. PASS.

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Principle | Status | Evidence |
|---|---|---|
| Independence | PASS | New suite uses in-memory payloads; module imports removed in `AfterAll`; full Pester run is parallel (8 shards) |
| Isolation | PASS | One behavior per `It`; each Describe targets one matcher |
| Fast execution | PASS | 47 tests in the new suite (local-qc record) |
| Determinism | PASS | No clock, network, lock, or file write; the busy-lock path uses injected seams |
| Readability | PASS | Descriptive `It` names with labels; 356 lines |

### 1.2 Coverage and Scenarios

- Positive, old-prefix negative, and foreign-server negative cases exist for every matcher that research section 4 marks as needing a test (registries and bundle copies, both `enforce-test-execution-policy` twins, `validate-executor-output`, `Resolve-DiscoveryToolName`, the three Codex epic hooks, and the settings/agent tool-list sweep). PASS.
- Per-file coverage of the 17 changed production PowerShell files is equal at baseline and post-change (lowest `enforce-pr-author-skill.ps1` 91.23%); reviewer confirmed three of them from the merged shard reports (`enforce-test-execution-policy.ps1` 121/132, `validate-executor-output.ps1` 167/167, `DiscoveryToolRouting.psm1` 70/71). The 17 bundle copies are outside the coverage population at baseline and at the head; the coverage configuration is unchanged on the branch.
- Bash: no coverage run (PA-1).

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.04% lines (51409/52978). Post-change: 96.92% lines (51347/52978), reviewer merge of the eight final shard reports. Change: -0.12 points (62 lines), all in two unchanged files, `.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1` (233/281 at the head) and `Invoke-TestCadence.ps1` (168/195 at the head), whose table suites stop early on the 290 pending-integration cadence failures; every changed production file is equal to its baseline. New/changed-code coverage: 91.23% to 100% lines across the 17 changed production files (lowest `enforce-pr-author-skill.ps1` 91.23%), each equal to its Phase 0 figure. Pester measures no branch coverage. Disposition: PASS (repo-wide above 85%; no changed-line regression). Evidence: `evidence/baseline/pester-baseline.2026-12-06T13-54.md`, `evidence/qa-gates/final-pester.2026-12-06T16-41.md`.
- Python: Baseline: 98.03% lines, 95.52% branches. Post-change: 98.03% lines, 95.52% branches. Change: 0.00 points. New/changed-code coverage: 92.13% lines, 81.58% branches. Changed production file `scripts/dev_tools/orchestration_handoff_contract_support.py`: 92.13% lines (82/89), 81.58% branches (31/38) at baseline and at the head, read by the reviewer from `artifacts/python/coverage.json`. Disposition: PASS. Evidence: `evidence/baseline/pytest-baseline.2026-12-06T13-59.md`, `evidence/qa-gates/final-pytest.2026-12-06T16-44.md`.

### 1.3 Test Structure and Diagnostics

PASS. Arrange-Act-Assert is visible in each case; assertions carry `-Because` text where the subject is computed.

### 1.4 External Dependencies and Environment

PASS. The new suite reads committed registries and configuration in place and writes no file. No temporary file is used.

### 1.5 Policy Audit Requirement

This artifact.

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

PASS. Phase 0 baselines (static, Pester, pytest, harness check, Codex variants check, rename dry run) exist under `evidence/baseline/`.

### 2.2 Design Principles

PASS. No new production logic; the generator path rewrite is a length-preserving token change.

### 2.3 Module and File Structure

PASS. Test file at `tests/scripts/claude-hooks/`. File sizes: no covered file on the branch is at or above 700 logical lines (largest `parallel_orchestrator_surface_expectations.py` 552; `DiscoveryCapability.psm1` and its two bundle copies 501). `config/file-size-baseline.json` is unchanged.

### 2.4 Naming, Docs, and Comments

PASS. The re-baseline comment names the prefix descriptively so the guard sees no old-name token (decision D7).

### 2.5 After Making Changes - Toolchain Execution

- PowerShell: format check and PSScriptAnalyzer 0 findings; leak scan 0 failures (`final-static-powershell.2026-12-06T16-26.md`).
- Python: Black, Ruff, Pyright 0 findings (`final-static-python.2026-12-06T16-26.md`).
- Shell: shfmt and ShellCheck 0 findings (`final-static-shell.2026-12-06T16-26.md`); bats not run (PA-1).
- Contracts: harness generation and Codex variants checks pass (`final-contracts.2026-12-06T16-46.md`, reviewer re-run).

### 2.6 Summarize and Document

PASS with exception: the self-review row 3C (`self-review.2026-12-06T16-50.md`) states that the two `.github/codex` scripts have no bats tests; three bats files in `tests/shell/` reference them.

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: PowerShell Code Change Policy Compliance

PASS. No production logic change; analyzer clean; new test requires PowerShell 7.0.

### Section 3B: Python Code Change Policy Compliance

PASS. Three files, token rewrite plus the digest constants; no new Python file.

### Section 3C: Shell Code Change Policy Compliance

PARTIAL. shfmt and ShellCheck are clean after the D8 formatter rewrite. The bats tests that read the scripts were not run (PA-1).

### Section 3D: JSON, TOML, and Markdown Configuration

PASS. `.mcp.json`, `.codex/config.toml` `[mcp_servers.drm-harness]`, `scripts/harness-generation/sources/mcp-servers.json`, and the parity-matrix entries carry `drm-harness` and `@danmoisan/drm-harness-mcp`. `.claude/settings.json` holds 13 `mcp__drm-harness__` allow entries.

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: PowerShell Unit Test Policy Compliance

PASS. Launcher `pester` suite (one parallel `Invoke-PoshQCParallelTest`); the epic-state baseline mocks are registered in the outermost `BeforeAll` (D11).

### Section 4B: Python Unit Test Policy Compliance

PASS. Launcher `pytest -n auto`; pinned-digest test passes.

### Section 4C: Shell Unit Test Policy Compliance

FAIL. PA-1.

## 5. Test Coverage Detail

### tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1 (356 lines, new)

Seven Describe blocks: registry matchers (Claude and Codex, repository and bundle), both `enforce-test-execution-policy` twins under a busy lock, `validate-executor-output` command evidence, `Resolve-DiscoveryToolName`, the Codex child-binding, wave-barrier, and planning-only hooks, and the tool-list sweep over `.claude/settings.json`, `.claude/agents/*.md`, and `.codex/agents/*.toml`. Each tested matcher has a `mcp__drm-harness__` positive case, an old-prefix negative case, and a foreign-server negative case.

## 6. Test Execution Metrics

| Suite | Head | Total | Passed / Failed / Skipped | Evidence |
|---|---|---|---|---|
| Pester full | `7a2e16b34` | 33983 | 33663 / 302 (all listed) / 18 | `final-pester.2026-12-06T16-41.md`; reviewer JUnit parse |
| pytest full | `7a2e16b34` | 17132 | 17126 / 0 / 6 | `final-pytest.2026-12-06T16-44.md` |
| bats (`tests/shell/`) | none | not run | 2 failures known by inspection | PA-1 |

## 7. Code Quality Checks

| Check | Result | Evidence |
|---|---|---|
| PowerShell format and analyzer | 0 findings | `final-static-powershell.2026-12-06T16-26.md` |
| Python Black, Ruff, Pyright | 0 findings | `final-static-python.2026-12-06T16-26.md` |
| shfmt, ShellCheck | 0 findings | `final-static-shell.2026-12-06T16-26.md` |
| Harness generation `-Check` | no drift | reviewer re-run, exit 0 |
| Codex variants `--check` | exit 0 | reviewer re-run |
| Rename dry run `-Surface harness` | 0 / 0 / 0 | reviewer re-run |
| Rename guard | PASS | reviewer re-run |
| Evidence location validator | exit 0 | reviewer run |
| Merge with integration tip `1736801ac` | clean | `git merge-tree --write-tree` exit 0 |

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| PowerShell format (Invoke-Formatter) | pass | 0 findings | `7a2e16b34` | `final-static-powershell.2026-12-06T16-26.md` |
| PowerShell lint (PSScriptAnalyzer) | pass | 0 findings | `7a2e16b34` | `final-static-powershell.2026-12-06T16-26.md` |
| Pester tests and coverage | pass | 302 listed failures; 96.92% lines | `7a2e16b34` | `final-pester.2026-12-06T16-41.md` |
| Python format (Black) | pass | 0 | `7a2e16b34` | `final-static-python.2026-12-06T16-26.md` |
| Python lint (Ruff) | pass | 0 | `7a2e16b34` | `final-static-python.2026-12-06T16-26.md` |
| Python type (Pyright) | pass | 0 errors | `7a2e16b34` | `final-static-python.2026-12-06T16-26.md` |
| pytest and `quality-checks7 / Code Quality & Tests (3.13)` (Python total; `Enforce Python coverage thresholds` has no CI run under integration_only) | pass | 98.03% lines, 95.52% branches | `7a2e16b34` | `final-pytest.2026-12-06T16-44.md` |
| Shell format and lint (shfmt, ShellCheck) | pass | 0 | `7a2e16b34` | `final-static-shell.2026-12-06T16-26.md` |
| `shell-coverage / Shell Coverage (Bats + kcov)` | fail | 2 bats cases fail by inspection; no kcov figure | `9610fdb31` | reviewer `grep -c` over `.github/codex/*.sh`; PA-1 |
| `poshqc / PowerShell hook suites (Linux)` | pass | pending integration CI; Windows hook suites pass | `7a2e16b34` | `local-qc.2026-12-06T16-48.md` |

## 8. Gaps and Exceptions

### Identified Gaps

- PA-1 (blocking): bats suite `tests/shell/` reads both changed `.github/codex` scripts and was not run. Cases `codex-web-setup.sh naming banner uses drm-copilot` (`test_codex_web_setup_source_safety.bats`) and `codex-web-maintenance.sh naming banner uses drm-copilot` (`test_codex_web_setup_pypi_connectivity.bats`) fail at the head. `tests/shell/**` is claimed by no surface in `rename-surfaces.json`, so it falls to the `residual` fallback surface; the two cases meet the pending-integration rule but are not in the record, and no kcov figure exists for the two changed scripts.

### Pending-Integration Classification (verified)

| Group | Nodes | Test file owner | Data owner | Verdict |
|---|---|---|---|---|
| A pytest | 19 | python (`tests/scripts/dev_tools/**`) | harness text | Correct. On the integration tip the python child (#1251) has merged these files with `mcp__drm-harness__` literals (for example `test_completion_gate_documentation_contracts.py` line 345). |
| B pytest | 1 | extension (`test_discovery_documentation_contracts.py` is listed under extension) | python package directory | Correct; fails at the Phase 0 baseline. |
| C Pester | 294 | harness (`tests/scripts/claude-lib/**`, `claude-runtime/**`, `claude-skills/**`) | residual: `config/test-cadence.json` (jobNamePrefixes still `drm-copilot-extension-tests / drm-copilot Extension Tests (`, matching the unrenamed workflow job names), `schemas/docs/v1`, `examples/docs/v1`, ledger 0016 | Correct. The failures are not fixable in the harness surface without editing residual-owned data or reverting tool output. Failure messages (`TIMING_RECORD_UNPARSEABLE`, `REFRESH_NO_QUALIFYING_RUN`) match a job-name-prefix mismatch. |
| D Pester | 4 | extension and release | - | Correct; all four fail at the Phase 0 baseline. |
| E Pester | 4 | residual (`tests/scripts/ci/`, `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`) | residual ledger 0017 | Correct; fix lies in residual-owned files. |

D12 (AC check-offs with exclusions) is consistent with this classification. The repo-wide Pester drop (97.04% to 96.92%) is confirmed to lie in the two unchanged cadence files.

### Approved Exceptions

- D8 `shfmt -w` rewrite of `.github/codex/*.sh` (formatter rewrite of a harness-owned, non-generated file, under the owner directive to fix related findings inside the item).
- D9 Pester union split into three parallel launcher runs; D10 pending-integration handling relayed by the delegation.

### Removed/Skipped Tests

None removed. 20 pytest nodes deselected and 302 Pester cases accepted, each listed.

## 9. Summary of Changes

473 files rewritten by the rename tool (harness surface, including bundle copies under `extensions/drm-harness/resources/`); 1 hand-edited digest file; 1 new Pester suite; 1 guard marker; feature-folder evidence and check-offs. Tier classification: `quality-tiers.yml` exists; the branch adds no project, so no classification change is required. Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent, so the check is not applicable. Process-reduction ledger: no reduction is made. Workflow green-run rule: no path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changes.

## 10. Compliance Verdict

### Overall Status: REMEDIATION_REQUIRED

### Policy-by-Policy Summary

| Policy | Verdict |
|---|---|
| General code change | PASS |
| General unit test | PARTIAL (bats selection not run) |
| PowerShell | PASS |
| Python | PASS |
| Shell | FAIL (PA-1) |
| Evidence locations | PASS |
| File size | PASS |

### Recommendation

Run the bats files that read the changed scripts with kcov through a `sh` script (WSL route), append the two failing cases to the pending-integration record as a residual-owned addendum, record kcov line coverage of the two scripts, and correct the self-review statement in a new append-only evidence file. Sync with the integration tip (merge is clean) before the epic integration PR so groups A and D can be re-checked against the merged siblings.

## Appendix A: Test Inventory

- New: `tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1` (47 tests).
- Tool-rewritten: harness-owned suites under `tests/scripts/claude-hooks`, `codex-hooks`, `copilot-hooks`, `claude-lib`, `claude-runtime`, `claude-skills`, `harness`, `harness-generation`, `tests/fixtures/` (four AD3a fixtures), and `tests/scripts/dev_tools/test_orchestration_handoff_schema.py`.
- Hand-edited: `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` (digests).

## Appendix B: Toolchain Commands Reference

```text
# Re-run by this review (check-only)
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface harness -DryRun
env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
In-memory Invoke-ProductRenameRewrite over merge-base blobs of the 474 modified files, compared with the head bytes
Shard coverage merge of artifacts/pester/parallel/shard-*/powershell-coverage.xml; JUnit parse of the shard pester-junit.xml files
git merge-tree --write-tree HEAD origin/epic/drm-harness-rename-integration

# Recorded in evidence (final QA loop)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch ... --deselect=<20 nodes>
```
