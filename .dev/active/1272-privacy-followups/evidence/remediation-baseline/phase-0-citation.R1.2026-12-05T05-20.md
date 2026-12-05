# Remediation Baseline: Phase 0 baseline citation (R1 P0-T3)

Timestamp: 2026-12-05T05-20
Plan: remediation-plan.2026-12-05T04-34.md
Command: none (citation record; no test suite is re-run in this remediation cycle)
EXIT_CODE: 0
Output Summary:
- No suite is re-run. Per the Remediation gate bullet of ## Test Cadence (Mandatory), the remediation plan's Phase 0 captures static baselines only and cites the orchestration's Phase 0 baseline artifacts.
- Cited Pester baseline (greatest evidence/baseline/pester-baseline.*.md): pester-baseline.2026-12-04T12-23.md (EXIT_CODE 0; 32598 passed, 0 failed; repo-wide line coverage 96.96%).
- Cited Jest extension baseline (greatest evidence/baseline/jest-extension-baseline.*.md): jest-extension-baseline.2026-12-04T12-28.md (EXIT_CODE 0; 7095 passed, 0 failed; extension lines 97.68%, branches 95.14%).
- Cited pytest baseline (greatest evidence/baseline/pytest-baseline.*.md): pytest-baseline.2026-12-04T12-27.md (EXIT_CODE 0; 17146 passed, 0 failed; lines 98.03%, branches 95.52%).
- Comparison figures for the remediation gate:
  - scripts/ci/PushDownPrivacyScan.psm1: line coverage 100.00 percent (58 covered, 0 missed).
  - extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts: line coverage 100 percent (199/199), branch coverage 93.93 percent (31/33).
- New files with no pre-change run, judged against the thresholds (85% lines, 75% branches): extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.ts, extensions/drm-copilot/src/tools/generate-privacy-lowercase-data.ts, and the data file extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.json (data, no executable lines).
