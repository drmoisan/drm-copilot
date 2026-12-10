# Task Check: [P1-T1]

Timestamp: 2026-12-10T17-23
Command: issue-1296-static.ps1 over the six [P1-T1] files (Invoke-Formatter compare, Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1); then the launcher pester selection of the six files (see fail-before.2026-12-10T17-23.md)
EXIT_CODE: 0 (static); 1 (selection, expected for an [expect-fail] task)
Output Summary:
- Static: format_differs=0 and lint_findings=0 for each of the six files; line counts 126, 108, 76, 286, 256, 217.
- Selection: nine failures, exactly the nine named AC-19 rows; no other failure.
- Files created: tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.RecordsLeg.Tests.ps1, tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-records-leg.Tests.ps1, tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1.
- Files edited (one row each): tests/scripts/claude-hooks/hook-docs-only-diff.MergeExemption.Tests.ps1, tests/scripts/claude-hooks/enforce-epic-merge-gate.DocsOnly.Tests.ps1, tests/scripts/codex-hooks/enforce-epic-merge-gate-docs-only.Tests.ps1.
