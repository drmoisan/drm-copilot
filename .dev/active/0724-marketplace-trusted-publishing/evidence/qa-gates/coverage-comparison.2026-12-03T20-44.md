# Baseline comparison: final Pester gate versus Phase 0 baseline (second remediation)

Timestamp: 2026-12-03T20-44
Command: comparison of evidence/qa-gates/final-qc-pester.2026-12-03T20-44.md with evidence/baseline/pester-baseline.2026-12-03T20-21.md
EXIT_CODE: 0
Output Summary:
- Failures: baseline 0, final 0; no new failing test.
- Pass count: baseline 32485, final 32488 (the three new cases of PublishExtensionWorkflow.Tests.ps1).
- Repo-wide line coverage: baseline 96.95 percent (49741 covered, 1563 missed), final 96.95 percent (49741 covered, 1563 missed); no drop, and above the 85 percent threshold.
- No production source file changed (the changes are one workflow YAML, one Pester test, and feature-folder documents), so no per-file coverage applies; PowerShell has no branch gate.
