Timestamp: 2026-12-31T01-24
Command: Invoke-TestCadence.ps1 resolve -Runtime claude -Suite pester,pytest -Format evidence
EXIT_CODE: 0
Output Summary:
- refresh: exit 0, REFRESH_OK, run id 52841640722, record written.
- run id: 52841640722; config state: present; record state: present-fresh
- pester: seconds 1046; diagnostic fail (DIAGNOSTIC_LANE_IN_UNIT_RUN, DIAGNOSTIC_OUTLIER); measured tier T6; caps applied none; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
- pytest: seconds 571; diagnostic fail (DIAGNOSTIC_LANE_IN_UNIT_RUN, DIAGNOSTIC_OUTLIER); measured tier T6; caps applied none; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
- Planner line: Runtime tiers: pester=CURRENT, pytest=CURRENT
Result JSON: {"schema_version":1,"command":"resolve","exit_code":0,"errors":[],"resolved_at":"2026-12-31T01:24:22Z","config_state":"present","record_state":"present-fresh","record_detail":null,"run_id":52841640722,"inputs":{"runtime":"claude","child_ci":"full","fast_mode":false},"suites":[{"suite":"pester","seconds":1046,"measured_tier":"T6","diagnostic_required":true,"diagnostic":"fail","diagnostic_reasons":["DIAGNOSTIC_LANE_IN_UNIT_RUN","DIAGNOSTIC_OUTLIER"],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"local-full","final_qa":"local-full"},"reason":"DIAGNOSTIC_FAILED"},{"suite":"pytest","seconds":571,"measured_tier":"T6","diagnostic_required":true,"diagnostic":"fail","diagnostic_reasons":["DIAGNOSTIC_LANE_IN_UNIT_RUN","DIAGNOSTIC_OUTLIER"],"caps_applied":[],"effective_cadence":"CURRENT","cadence":{"phase_gates":"selection","phase0_baseline":"local-full","final_qa":"local-full"},"reason":"DIAGNOSTIC_FAILED"}]}
