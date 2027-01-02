Timestamp: 2027-01-01T06-48
Command: Invoke-TestCadence.ps1 refresh; Invoke-TestCadence.ps1 resolve -Suite pester,pytest -Runtime claude; Invoke-TestCadence.ps1 baseline -Suite pester,pytest -Runtime claude
EXIT_CODE: 0
Output Summary: Runtime tiers: pester=CURRENT pytest=CURRENT. Both suites measure T6 (pester 1157 s, pytest 487 s, run 53097571034) and stay at CURRENT with reason DIAGNOSTIC_FAILED. cadence.phase0_baseline is ci-merge-base and final_qa is local-full. baseline at merge base 49c91879d reports source ci-merge-base, reason CI_BASELINE_OK for pester (36115 passed, 0 failed, 97.23% lines).
Baseline pester: source=ci-merge-base reason=CI_BASELINE_OK run_id=53097571034 passed=36115 failed=0 line=97.23 branch=None
Baseline pytest: source=ci-merge-base reason=CI_BASELINE_OK run_id=53097571034 passed=17554 failed=0 line=98.01 branch=95.54

```json
{
 "schema_version": 1,
 "command": "resolve",
 "exit_code": 0,
 "errors": [],
 "resolved_at": "2027-01-01T06:24:20Z",
 "config_state": "present",
 "record_state": "present-fresh",
 "record_detail": null,
 "run_id": 53097571034,
 "inputs": {
  "runtime": "claude",
  "child_ci": "full",
  "fast_mode": false
 },
 "suites": [
  {
   "suite": "pester",
   "seconds": 1157,
   "measured_tier": "T6",
   "diagnostic_required": true,
   "diagnostic": "fail",
   "diagnostic_reasons": [
    "DIAGNOSTIC_LANE_IN_UNIT_RUN",
    "DIAGNOSTIC_OUTLIER"
   ],
   "caps_applied": [],
   "effective_cadence": "CURRENT",
   "cadence": {
    "phase_gates": "selection",
    "phase0_baseline": "ci-merge-base",
    "final_qa": "local-full"
   },
   "reason": "DIAGNOSTIC_FAILED"
  },
  {
   "suite": "pytest",
   "seconds": 487,
   "measured_tier": "T6",
   "diagnostic_required": true,
   "diagnostic": "fail",
   "diagnostic_reasons": [
    "DIAGNOSTIC_LANE_IN_UNIT_RUN",
    "DIAGNOSTIC_OUTLIER"
   ],
   "caps_applied": [],
   "effective_cadence": "CURRENT",
   "cadence": {
    "phase_gates": "selection",
    "phase0_baseline": "ci-merge-base",
    "final_qa": "local-full"
   },
   "reason": "DIAGNOSTIC_FAILED"
  }
 ]
}
```
