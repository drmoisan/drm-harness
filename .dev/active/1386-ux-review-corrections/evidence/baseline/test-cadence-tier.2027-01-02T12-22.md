# Runtime tier

Timestamp: 2027-01-02T12-21
Command: Invoke-TestCadence.ps1 resolve -Runtime claude -Suite pester,pytest,jest-extension -FastMode -ChildCi integration_only -Format evidence
EXIT_CODE: 0
Output Summary:
- run id: 53279076955; config state: present; record state: present-fresh; record detail: none
- pester: seconds 306; diagnostic fail (DIAGNOSTIC_OUTLIER); measured tier T4; caps applied: none; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
- pytest: seconds 427; diagnostic fail (DIAGNOSTIC_LANE_IN_UNIT_RUN, DIAGNOSTIC_OUTLIER); measured tier T6; caps applied: none; effective cadence CURRENT; reason DIAGNOSTIC_FAILED
- jest-extension: seconds 81; diagnostic not-run; measured tier T0; caps applied: none; effective cadence CURRENT; reason TIER_T0
