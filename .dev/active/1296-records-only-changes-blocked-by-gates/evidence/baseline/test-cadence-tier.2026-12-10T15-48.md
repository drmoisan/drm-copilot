Timestamp: 2026-12-10T15-48
Command: Invoke-TestCadence.ps1 resolve -ChildCi full -Format evidence -Suite pester,pytest -Runtime claude
EXIT_CODE: 3
Output Summary:
- run id: ; config state: present; record state: missing; record detail: 
- pester: seconds ; diagnostic not-run (); measured tier none; caps applied ; effective cadence CURRENT; reason TIMING_RECORD_MISSING
- pytest: seconds ; diagnostic not-run (); measured tier none; caps applied ; effective cadence CURRENT; reason TIMING_RECORD_MISSING
Result JSON: {"schema_version":1,"command":"resolve","exit_code":3,"errors":[],"resolved_at":"2026-12-10T15:48:04Z","config_state":"present","record_state":"missing","record_detail":null,"run_id":null,"inputs":{"runtime":"claude","child_ci":"full","fast_mode":false},"suites":[{"suite":"pester","seconds":null,"measured_tier":"none","diagnostic_required":false,"diagnostic":"not-run","diagnostic_reasons":[],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"local-full","final_qa":"local-full"},"reason":"TIMING_RECORD_MISSING"},{"suite":"pytest","seconds":null,"measured_tier":"none","diagnostic_required":false,"diagnostic":"not-run","diagnostic_reasons":[],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"local-full","final_qa":"local-full"},"reason":"TIMING_RECORD_MISSING"}]}
