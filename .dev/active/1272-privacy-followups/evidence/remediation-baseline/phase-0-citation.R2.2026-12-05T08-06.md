# Remediation Baseline: Phase 0 baseline citation (R2 P0-T3)

Timestamp: 2026-12-05T08-06
Plan: remediation-plan.2026-12-05T07-21.md
Command: none (citation record; no test suite is re-run in this remediation cycle)
EXIT_CODE: 0
Output Summary:
- No suite is re-run. Per the Remediation gate bullet of ## Test Cadence (Mandatory), the remediation plan's Phase 0 captures static baselines only and cites the orchestration's Phase 0 baseline artifacts.
- Cited Pester baseline (greatest evidence/baseline/pester-baseline.*.md): pester-baseline.2026-12-04T12-23.md (EXIT_CODE 0; 32598 passed, 0 failed; repo-wide line coverage 96.96%).
- Cited Jest extension baseline (greatest evidence/baseline/jest-extension-baseline.*.md): jest-extension-baseline.2026-12-04T12-28.md (EXIT_CODE 0; 7095 passed, 0 failed; extension lines 97.68%, branches 95.14%).
- Cited pytest baseline (greatest evidence/baseline/pytest-baseline.*.md): pytest-baseline.2026-12-04T12-27.md (EXIT_CODE 0; 17146 passed, 0 failed; lines 98.03%, branches 95.52%).
- Cited cycle 1 coverage record (greatest evidence/qa-gates/phase-gate.R1-P1.*.md): phase-gate.R1-P1.2026-12-05T06-51.md.
- Phase 0 comparison figures for the remediation gate:
  - scripts/ci/PushDownPrivacyScan.psm1: line coverage 100.00 percent.
  - extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts: line coverage 100 percent, branch coverage 93.93 percent.
- Cycle 1 reference values for feature-created files (no pre-change run; judged against the thresholds of 85% lines and 75% branches):
  - extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.ts: lines 240/240 (100%), branches 50/50 (100%).
  - extensions/drm-copilot/src/tools/generate-privacy-lowercase-data.ts: lines 109/111 (98.19%), branches 12/13 (92.3%).
  - Cycle 1 figures for the changed files: PushDownPrivacyScan.psm1 132 covered, 0 missed (100.00%); push-down-privacy-guard.ts lines 293/293 (100%), branches 48/50 (96%).
- New in this cycle: extensions/drm-copilot/src/lib/push-down/push-down-privacy-nfc-skip.ts has no pre-change run and is judged against the thresholds (85% lines, 75% branches). The data file push-down-privacy-nfc-skip.json has no executable lines.
