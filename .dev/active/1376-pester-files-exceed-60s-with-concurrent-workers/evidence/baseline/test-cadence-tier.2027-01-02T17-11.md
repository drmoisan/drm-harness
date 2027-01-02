Timestamp: 2027-01-02T17-12
Command: Invoke-TestCadence.ps1 resolve -Suite pester -Runtime claude -Format evidence
EXIT_CODE: 0
Output Summary:
- run id: 53327032536; config state: present; record state: present-fresh; record detail: 
- pester: seconds 393; diagnostic fail (DIAGNOSTIC_OUTLIER); measured tier T6; caps applied ; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
Result JSON: {"schema_version":1,"command":"resolve","exit_code":0,"errors":[],"resolved_at":"2027-01-02T17:11:54Z","config_state":"present","record_state":"present-fresh","record_detail":null,"run_id":53327032536,"inputs":{"runtime":"claude","child_ci":"full","fast_mode":false},"suites":[{"suite":"pester","seconds":393,"measured_tier":"T6","diagnostic_required":true,"diagnostic":"fail","diagnostic_reasons":["DIAGNOSTIC_OUTLIER"],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"ci-merge-base","final_qa":"local-full"},"reason":"DIAGNOSTIC_FAILED"}]}
