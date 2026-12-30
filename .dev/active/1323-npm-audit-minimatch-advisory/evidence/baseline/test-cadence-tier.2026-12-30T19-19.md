Timestamp: 2026-12-30T19-19
Command: Invoke-TestCadence.ps1 resolve -Suite jest,jest-extension -Runtime claude -ChildCi full -Format evidence
EXIT_CODE: 0
Output Summary:
- run id: 52614797857; config state: present; record state: present-fresh; record detail: 
- jest: seconds 93; diagnostic not-run (); measured tier T0; caps applied ; effective cadence CURRENT; reason TIER_T0
- jest-extension: seconds 86; diagnostic not-run (); measured tier T0; caps applied ; effective cadence CURRENT; reason TIER_T0
Result JSON: {"schema_version":1,"command":"resolve","exit_code":0,"errors":[],"resolved_at":"2026-12-30T19:19:50Z","config_state":"present","record_state":"present-fresh","record_detail":null,"run_id":52614797857,"inputs":{"runtime":"claude","child_ci":"full","fast_mode":false},"suites":[{"suite":"jest","seconds":93,"measured_tier":"T0","diagnostic_required":false,"diagnostic":"not-run","diagnostic_reasons":[],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"local-full","final_qa":"local-full"},"reason":"TIER_T0"},{"suite":"jest-extension","seconds":86,"measured_tier":"T0","diagnostic_required":false,"diagnostic":"not-run","diagnostic_reasons":[],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"local-full","final_qa":"local-full"},"reason":"TIER_T0"}]}
