Timestamp: 2027-01-01T03-40
Command: Invoke-TestCadence.ps1 resolve -Format evidence -Runtime claude -Suite jest-extension
EXIT_CODE: 0
Output Summary:
- run id: 53075439845; config state: present; record state: present-fresh; record detail: 
- jest-extension: seconds 94; diagnostic not-run (); measured tier T0; caps applied ; effective cadence CURRENT; reason TIER_T0
Result JSON: {"schema_version":1,"command":"resolve","exit_code":0,"errors":[],"resolved_at":"2027-01-01T03:40:37Z","config_state":"present","record_state":"present-fresh","record_detail":null,"run_id":53075439845,"inputs":{"runtime":"claude","child_ci":"full","fast_mode":false},"suites":[{"suite":"jest-extension","seconds":94,"measured_tier":"T0","diagnostic_required":false,"diagnostic":"not-run","diagnostic_reasons":[],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"ci-merge-base","final_qa":"local-full"},"reason":"TIER_T0"}]}
