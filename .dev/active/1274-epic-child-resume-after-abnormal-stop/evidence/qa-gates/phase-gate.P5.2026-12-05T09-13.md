# Phase Gate P5 (issue #1274)

- Timestamp (UTC): 2026-12-05T09-13
- Branch: bug/epic-child-resume-1274
- Head at gate: c5c585be3 plus the uncommitted test-row fix recorded below (committed with this evidence)

## Stages

| Stage | Command | Exit | Findings |
|---|---|---|---|
| 1 Format | Phase 5 production changes are Markdown, JSON, and generated TOML; `Invoke-HarnessGeneration.ps1 -Check` and `generate_codex_agent_variants.py --check` (SCRATCH generator script); Invoke-Formatter check over the one changed test file (SCRATCH static script) | 0 | no drift; 0 format drift |
| 2 Lint | Invoke-ScriptAnalyzer with the repository settings over the changed test file; JSON parse of `config/harness-parity-matrix.json`, `<CORE>`, and `scripts/harness-generation/sources/rules/orchestrator-state.json` | 0 | 0 findings; 3 parse |
| 3 Type check | not applicable (Markdown, JSON, PowerShell) | n/a | n/a |
| 4 Architecture | bundle byte parity of the 7 Claude and 3 `.agents` Phase 5 surfaces | 0 | 10 identical |
| 5 Unit (Pester) | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <27 files below>` | 0 | 2343 passed, 0 failed, 2 skipped |
| 6 Contract | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <18 files below>` | 0 | 316 passed |

## Attempt 1 (2026-12-05T09-01, superseded)

The first run of the same gate reported Pester 1 failed (shard 6): `CWR-PRIVACY finds no PD1 to PD4 match in the new files and the #1274 sections` threw `RuntimeException: You cannot call a method on a null-valued expression` at `PushDownPrivacyScan.psm1:113`. Pytest passed 316 and every other stage passed.

Cause: `ConvertFrom-PushDownPrivacyPatternText` returns its array with a comma-return, so piping the call directly into `Where-Object` passed the whole array as one object; the filter kept it, and the row then called `.Matches` on the array of five regexes, whose PD5 entry is null. The defect was in the test row authored in [P1-T8], not in any scanned text.

Fix: the call is parenthesized so the array is enumerated before `Where-Object`, in `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1`. The gate restarted from stage 1 (attempt 2 above).

## Pester Selection

- `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`
- `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1`
- `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`
- `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`
- `tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1`
- `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`
- `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`
- `tests/scripts/claude-runtime/NestingDepthContract.Tests.ps1`
- `tests/scripts/claude-runtime/concurrent-review-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/light-remediation-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/early-start-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/cross-epic-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/claude-architecture-doc.Tests.ps1`
- `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`
- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`
- `tests/scripts/claude-runtime/documentation-workflow.CommitStage.Tests.ps1`
- `tests/scripts/claude-runtime/documentation-workflow.EpicRouting.Tests.ps1`
- `tests/scripts/claude-runtime/pr-author-docs-estate-delegation-contract.Tests.ps1`
- `tests/scripts/claude-hooks/test-execution-policy.Registration.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1`
- `tests/scripts/claude-hooks/release-merge.Parity.Tests.ps1`
- `tests/scripts/claude-hooks/release-pull-request.Parity.Tests.ps1`

## Pytest Selection

`tests/scripts/dev_tools/` files: `test_scratch_location_contracts.py`, `test_orchestrator_state_blocked_reason.py`, `test_execution_environment_brief_contracts.py`, `test_epic_skill_script_citations_shipped.py`, `test_epic_run_kickoff_discovery_contract.py`, `test_parallel_orchestrator_surface_contracts.py`, `test_parallel_orchestrator_permission_contracts.py`, `test_codex_agent_wrapper_contracts.py`, `test_claude_rules_frontmatter.py`, `test_codex_handoff_contract_parity.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_issue_824_follow_ups.py`, `test_push_down_pack_manifest_dependency_closure.py`, `test_quality_checks_workflow_contracts.py`, `test_typescript_toolchain_instruction_contracts.py`.

## Shard Summaries (attempt 2)

| Shard | Summary |
|---|---|
| 1 | Tests Passed: 804, Failed: 0 |
| 2 | Tests Passed: 5, Failed: 0 |
| 3 | Tests Passed: 261, Failed: 0 |
| 4 | Tests Passed: 221, Failed: 0 |
| 5 | Tests Passed: 224, Failed: 0 |
| 6 | Tests Passed: 600, Failed: 0 |
| 7 | Tests Passed: 95, Failed: 0 |
| 8 | Tests Passed: 133, Failed: 0 (2 skipped) |

## Result

PASS. The skill-contract suite `child-worktree-resume-recovery-skill-contract.Tests.ps1` passes with 0 failures.
