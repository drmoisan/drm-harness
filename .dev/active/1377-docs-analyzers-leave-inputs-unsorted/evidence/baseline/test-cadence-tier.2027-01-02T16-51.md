Timestamp: 2027-01-02T16-51
Command: Invoke-TestCadence.ps1 resolve -FeatureFolder .dev/active/1377-docs-analyzers-leave-inputs-unsorted -Suite pester -Format evidence -Runtime claude
EXIT_CODE: 0
Output Summary:
- run id: 53279076955; config state: present; record state: present-fresh; record detail: 
- pester: seconds 306; diagnostic fail (DIAGNOSTIC_OUTLIER); measured tier T4; caps applied ; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
Result JSON: {"schema_version":1,"command":"resolve","exit_code":0,"errors":[],"resolved_at":"2027-01-02T16:51:41Z","config_state":"present","record_state":"present-fresh","record_detail":null,"run_id":53279076955,"inputs":{"runtime":"claude","child_ci":"full","fast_mode":false},"suites":[{"suite":"pester","seconds":306,"measured_tier":"T4","diagnostic_required":true,"diagnostic":"fail","diagnostic_reasons":["DIAGNOSTIC_OUTLIER"],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"ci-merge-base","final_qa":"local-full"},"reason":"DIAGNOSTIC_FAILED"}]}
