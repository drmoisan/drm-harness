Timestamp: 2027-01-01T15-37
Command: Invoke-TestCadence.ps1 resolve -Suite pester,pytest -Format evidence -Runtime claude -ChildCi full
EXIT_CODE: 0
Output Summary:
- run id: 53130342968; config state: present; record state: present-fresh; record detail: 
- pester: seconds 1266; diagnostic fail (DIAGNOSTIC_LANE_IN_UNIT_RUN, DIAGNOSTIC_OUTLIER); measured tier T6; caps applied ; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
- pytest: seconds 502; diagnostic fail (DIAGNOSTIC_LANE_IN_UNIT_RUN, DIAGNOSTIC_OUTLIER); measured tier T6; caps applied ; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
Result JSON: {"schema_version":1,"command":"resolve","exit_code":0,"errors":[],"resolved_at":"2027-01-01T15:37:11Z","config_state":"present","record_state":"present-fresh","record_detail":null,"run_id":53130342968,"inputs":{"runtime":"claude","child_ci":"full","fast_mode":false},"suites":[{"suite":"pester","seconds":1266,"measured_tier":"T6","diagnostic_required":true,"diagnostic":"fail","diagnostic_reasons":["DIAGNOSTIC_LANE_IN_UNIT_RUN","DIAGNOSTIC_OUTLIER"],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"ci-merge-base","final_qa":"local-full"},"reason":"DIAGNOSTIC_FAILED"},{"suite":"pytest","seconds":502,"measured_tier":"T6","diagnostic_required":true,"diagnostic":"fail","diagnostic_reasons":["DIAGNOSTIC_LANE_IN_UNIT_RUN","DIAGNOSTIC_OUTLIER"],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"ci-merge-base","final_qa":"local-full"},"reason":"DIAGNOSTIC_FAILED"}]}
