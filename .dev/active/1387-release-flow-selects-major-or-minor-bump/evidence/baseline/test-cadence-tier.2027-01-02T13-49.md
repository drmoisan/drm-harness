Timestamp: 2027-01-02T13-49
Command: Invoke-TestCadence.ps1 resolve -Suite pester,pytest -Runtime claude -Format evidence
EXIT_CODE: 0
Output Summary:
- run id: 53279076955; config state: present; record state: present-fresh; record detail: 
- pester: seconds 306; diagnostic fail (DIAGNOSTIC_OUTLIER); measured tier T4; caps applied ; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
- pytest: seconds 427; diagnostic fail (DIAGNOSTIC_LANE_IN_UNIT_RUN, DIAGNOSTIC_OUTLIER); measured tier T6; caps applied ; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
Result JSON: {"schema_version":1,"command":"resolve","exit_code":0,"errors":[],"resolved_at":"2027-01-02T13:49:41Z","config_state":"present","record_state":"present-fresh","record_detail":null,"run_id":53279076955,"inputs":{"runtime":"claude","child_ci":"full","fast_mode":false},"suites":[{"suite":"pester","seconds":306,"measured_tier":"T4","diagnostic_required":true,"diagnostic":"fail","diagnostic_reasons":["DIAGNOSTIC_OUTLIER"],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"ci-merge-base","final_qa":"local-full"},"reason":"DIAGNOSTIC_FAILED"},{"suite":"pytest","seconds":427,"measured_tier":"T6","diagnostic_required":true,"diagnostic":"fail","diagnostic_reasons":["DIAGNOSTIC_LANE_IN_UNIT_RUN","DIAGNOSTIC_OUTLIER"],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"ci-merge-base","final_qa":"local-full"},"reason":"DIAGNOSTIC_FAILED"}]}
