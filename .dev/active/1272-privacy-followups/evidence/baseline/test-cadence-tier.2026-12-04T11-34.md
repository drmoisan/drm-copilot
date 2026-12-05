Timestamp: 2026-12-04T11-34
Command: Invoke-TestCadence.ps1 resolve -Format evidence -Runtime claude -Suite pester,pytest,jest,jest-extension
EXIT_CODE: 0
Output Summary:
- run id: 47283642619; config state: present; record state: present-fresh; record detail: 
- pester: seconds 921; diagnostic fail (DIAGNOSTIC_LANE_IN_UNIT_RUN, DIAGNOSTIC_OUTLIER); measured tier T6; caps applied ; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
- pytest: seconds 615; diagnostic fail (DIAGNOSTIC_LANE_IN_UNIT_RUN, DIAGNOSTIC_OUTLIER); measured tier T6; caps applied ; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
- jest: seconds 76; diagnostic not-run (); measured tier T0; caps applied ; effective cadence CURRENT; reason TIER_T0
- jest-extension: seconds 74; diagnostic not-run (); measured tier T0; caps applied ; effective cadence CURRENT; reason TIER_T0
