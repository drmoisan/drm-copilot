# Static Baseline, Remediation Cycle 1

Timestamp: 2026-12-10T20-33
Plan: remediation-plan.2026-12-10T20-02.md
Command: sh SCRATCH/issue-1296-static-p1.sh <the 12 PowerShell files Phase 1 edits> (Invoke-Formatter in memory, no write; Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1); pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; line counts with Get-Content and wc -l
EXIT_CODE: 0
Output Summary:
- Head: 696eae661, with the remediation plan and the preflight record untracked.
- Format check: 0 of 12 files differ. Analyzer: 0 findings. Generator check: no drift, exit 0.
- Lines: enforce-orchestration-preimplementation-gate-records.ps1 320 and hook-records-only-context.ps1 483 (four copies each); RecordsLeg suite 397 (Claude) and 368 (Codex); hook-records-only-context.Tests.ps1 463; records-only-route-skill-contract.Tests.ps1 241; orchestrator-state.md source 587; orchestrator-state.json 82; execution-environment skill 281; feature-promotion-lifecycle skill 175; orchestrate skill 645 (.claude) and 653 (.agents).
- No test suite was run. Test and coverage baselines are cited: evidence/baseline/pester-baseline.2026-12-10T17-07.md (34014 tests, 0 failures), evidence/baseline/pytest-baseline.2026-12-10T17-12.md (17147 passed, 0 failed), evidence/baseline/static-powershell-format.2026-12-10T16-53.md, evidence/baseline/static-powershell-lint.2026-12-10T16-53.md, and evidence/qa-gates/coverage-comparison.2026-12-10T19-30.md for per-file coverage (records leg 98.02% and classifier 99.37% in both trees).
