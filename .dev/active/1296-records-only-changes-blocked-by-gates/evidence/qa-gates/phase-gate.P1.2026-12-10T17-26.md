# Phase Gate: Phase 1

Timestamp: 2026-12-10T17-26
Command: issue-1296-static.ps1 over the union (format and lint); env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the six union files>
EXIT_CODE: 0 (static); 1 (unit stage; only the nine expected failures)
Output Summary:
- Union rule: the union of the test selections of the Phase 1 tasks, which is the [P1-T1] selection alone.
- Union: tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.RecordsLeg.Tests.ps1, tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-records-leg.Tests.ps1, tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1, tests/scripts/claude-hooks/hook-docs-only-diff.MergeExemption.Tests.ps1, tests/scripts/claude-hooks/enforce-epic-merge-gate.DocsOnly.Tests.ps1, tests/scripts/codex-hooks/enforce-epic-merge-gate-docs-only.Tests.ps1.
- Stage 1 formatting: 0 differing files of 6.
- Stage 2 linting (PSScriptAnalyzer, repository settings): 0 findings.
- Stage 3 type checking: not applicable (PowerShell).
- Stage 4 architecture-boundary checks: none defined for PowerShell test files.
- Stage 5 unit (run 2026-12-10T17-24 to 17-26): passed 77, failed 9. The nine failures are exactly the [expect-fail] rows of [P1-T1], each confirmed failing:
  1. enforce-orchestration-preimplementation-gate.ps1 records-only leg: admits a directory operand add of .dev/potential
  2. enforce-orchestration-preimplementation-gate.ps1 records-only leg: admits a pathless commit -F over a records-only staged index
  3. enforce-orchestration-preimplementation-gate.ps1 records-only leg: admits the receipt Write beneath a checkpoint-free root with a records-only diff
  4. Codex records-only leg: admits a directory operand add of .dev/active/<F>
  5. Codex records-only leg: admits a pathless commit -F over a records-only staged index
  6. model-routing gate records-only delegation leg: admits a checkpoint-free pr-author delegation with a records-only diff
  7. Get-DocsOnlyMergeExemption M1 command shape: denies an --admin flag
  8. enforce-epic-merge-gate docs-only branch: denies an --admin flag
  9. Codex enforce-epic-merge-gate docs-only branch: denies an --admin flag
- Stage 6 contract and schema checks: no contract surface changed in Phase 1.
- Stage 7 integration: runs in CI.
- Result: the gate passes under its rule (the only failures are the nine expected rows); [P3-T2], [P3-T3], and [P3-T4] make them pass.
