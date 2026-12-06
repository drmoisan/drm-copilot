# Task Check P1-T1

Timestamp: 2026-12-06T14-02
Command: sh SCRATCH/issue-1252-scoped.sh p1t1 HEAD (Invoke-Formatter check and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 over the changed .ps1/.psm1/.psd1 files; poetry run black --check, ruff check, pyright over the changed .py files)
EXIT_CODE: 0
Output Summary: changed files 473 tracked (plus untracked evidence); PowerShell 88 files, format findings 0, analyzer findings 0 (exit 0); Python 2 files (scripts/dev_tools/orchestration_handoff_contract_support.py, tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py), Black exit 0 "2 files would be left unchanged.", Ruff exit 0 "All checks passed!", Pyright exit 0 (0 errors).

Changed files: the 473 paths in the Files table of evidence/other/rename-apply.2026-12-06T14-01.md.

Test selection: the mirrored and reading test files of the 473 changed paths are the Pester folders tests/scripts/harness-generation, tests/scripts/claude-hooks, tests/scripts/codex-hooks, tests/scripts/claude-lib, tests/scripts/claude-runtime, tests/scripts/harness, tests/scripts/copilot-hooks, and the pytest files under tests/scripts/dev_tools that read a swept path. Rule: mirrored tests plus tests that read or name a changed file. The selection is not run after this task alone because the generated targets and bundle copies (written by P1-T2 and P1-T3) are inconsistent with their swept sources until those tasks run; RepoGate and generator parity cases would fail by construction. The selection runs in the P1-T6 phase-gate unit stage over the Phase 1 union, after P1-T2 and P1-T3 (decision D6 in evidence/other/executor-decisions.2026-12-06T13-34.md).

