# Remediation Gate, Cycle 1

Timestamp: 2026-12-10T21-19
Plan: remediation-plan.2026-12-10T20-02.md
Command: the static, Pester, pytest, and Jest commands in the tables below, run on one unchanged working tree (the SHA-256 of "git diff" is equal before the static stages and after the last test run)
EXIT_CODE: 0
Output Summary: every stage exited 0; 27661 Pester tests with 0 failures and 0 errors, 2271 pytest tests passed, 157 Jest tests passed; the four hook files are at or above 98.08% line coverage with no drop.

## Waiver

The full suite was skipped by owner directive OD-1296-3 (a one-off waiver for this item). CI on the pull request runs the full suite.

## Static stages

| Stage | Command | Exit | Result |
| --- | --- | --- | --- |
| Format check | Invoke-Formatter in memory with the repository settings (SCRATCH/issue-1296-static.ps1), 52 changed .ps1 and .psm1 files against the merge base, working tree included | 0 | 0 differing files |
| Lint | Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1, the same 52 files | 0 | 0 findings |
| Leak scan | Invoke-PoshQCLeakScan -Root <worktree> | 0 | 987 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures |
| Generator | pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check | 0 | no drift |
| Codex agents | poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check | 0 | no drift |
| Python and TypeScript static | not applicable | - | no .py, .ts, .js, .cjs, or .sh file differs from the merge base |

No stage changed a file (git status and git diff equal before and after).

## Selection rule

Every suite that enumerates a repository folder holding a file this branch adds or edits, or that reads such a file by path, plus the suites of every file this cycle edits. Where most suites of a folder qualify, the whole folder is selected.

## Test stages

Pester command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <paths>, 8 parallel workers, coverage mode (the launcher default). Paths are under tests/scripts/.

| Group | Paths | Exit | Tests | Failures | Errors | Skipped or not run |
| --- | --- | --- | --- | --- | --- | --- |
| C | codex-hooks, claude-runtime, dev-tools, harness, harness-generation, ci, product-rename, powershell/PoshQC, claude-lib/review-verdict, claude-lib/ClaudeLibModuleConvention.Tests.ps1 | 0 | 11799 | 0 | 0 | 12 |
| A | claude-hooks | 0 | 13052 | 0 | 0 | 8 |
| B | claude-lib/docs | 0 | 2810 | 0 | 0 | 0 |

The 20 skipped or not-run rows are in suites this branch does not change: hook-dispatch (1), Measure-HookProcessCost (2), new-claude-worktree-session (2), PoshQC.Comprehensive (7), PreToolUseDispatch.Parity (6), and test-execution-policy.Registration (2). The full-suite baseline evidence/baseline/pester-baseline.2026-12-10T17-07.md records 22 disabled rows.

| Suite kind | Command | Exit | Result |
| --- | --- | --- | --- |
| pytest | env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest -n auto <104 files>: under tests/scripts/dev_tools/, test_push_down_*.py, test_*_contract*.py, test_*_docs.py, test_*manifest*.py, test_discovery_*.py, test_claude_rules_frontmatter.py, test_codex_full_migration_inventory.py, test_epic_skill_script_citations_shipped.py, test_bash_command_shape_surfaces.py, test_orchestrator_state_blocked_reason.py; no _integration.py file is among them | 0 | 2271 passed, 0 failed, 5 skipped |
| Jest | npm --prefix extensions/drm-harness ci (exit 0), then env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --runTestsByPath <7 files named in the plan> | 0 | 7 suites, 157 passed, 0 failed |

## The guards that failed in CI at c62240426

enforce-gate-suites.EpicStateIsolation.Discovery (group A), development-docs-import-order, ProcessReductionChain.Ledger, and test-name-uniqueness (group C) ran in this gate with 0 failures. No guard, census, ledger entry, stored patch, or allowlist was changed. No baseline failure was used as an exception.

## Coverage (line)

| File | Covered | Missed | Percent | coverage-comparison.2026-12-10T19-30 | Source run |
| --- | --- | --- | --- | --- | --- |
| .claude/hooks/enforce-orchestration-preimplementation-gate-records.ps1 | 102 | 2 | 98.08% | 98.02% | A |
| .codex/hooks/enforce-orchestration-preimplementation-gate-records.ps1 | 102 | 2 | 98.08% | 98.02% | C |
| .claude/hooks/hook-records-only-context.ps1 | 157 | 1 | 99.37% | 99.37% | A |
| .codex/hooks/hook-records-only-context.ps1 | 157 | 1 | 99.37% | 99.37% | A (C alone: 94.30%) |

## Not verified here

The Linux hook suites and the rest of the full suite were not run on this machine; CI on the pull request runs them.
