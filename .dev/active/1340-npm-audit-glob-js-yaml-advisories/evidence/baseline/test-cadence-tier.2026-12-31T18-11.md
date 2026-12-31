Timestamp: 2026-12-31T18-11
Command: Invoke-TestCadence.ps1 resolve -Format evidence -ChildCi full -Suite jest,jest-extension -Runtime claude
EXIT_CODE: 0
Output Summary:
- run id: 52841640722; config state: present; record state: present-fresh; record detail: 
- jest: seconds 63; diagnostic not-run (); measured tier T0; caps applied ; effective cadence CURRENT; reason TIER_T0
- jest-extension: seconds 81; diagnostic not-run (); measured tier T0; caps applied ; effective cadence CURRENT; reason TIER_T0
Result JSON: {"schema_version":1,"command":"resolve","exit_code":0,"errors":[],"resolved_at":"2026-12-31T18:11:53Z","config_state":"present","record_state":"present-fresh","record_detail":null,"run_id":52841640722,"inputs":{"runtime":"claude","child_ci":"full","fast_mode":false},"suites":[{"suite":"jest","seconds":63,"measured_tier":"T0","diagnostic_required":false,"diagnostic":"not-run","diagnostic_reasons":[],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"local-full","final_qa":"local-full"},"reason":"TIER_T0"},{"suite":"jest-extension","seconds":81,"measured_tier":"T0","diagnostic_required":false,"diagnostic":"not-run","diagnostic_reasons":[],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"local-full","final_qa":"local-full"},"reason":"TIER_T0"}]}
