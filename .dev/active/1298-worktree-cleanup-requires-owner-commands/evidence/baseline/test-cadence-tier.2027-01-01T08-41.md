Timestamp: 2027-01-01T08-41
Command: Invoke-TestCadence.ps1 resolve -Format evidence -Suite pester,pytest,bats -Runtime claude
EXIT_CODE: 3
ExpectedExitCode: 3
Output Summary:
- refresh: exit 0, REFRESH_OK, run id 53107575740, record written.
- config state: present; record state: present-fresh
- pester: seconds 861; diagnostic fail (DIAGNOSTIC_LANE_IN_UNIT_RUN, DIAGNOSTIC_OUTLIER); measured tier T6; effective cadence CURRENT; reason DIAGNOSTIC_FAILED; phase0_baseline ci-merge-base; final_qa local-full
- pytest: seconds 366; diagnostic fail (DIAGNOSTIC_LANE_IN_UNIT_RUN, DIAGNOSTIC_OUTLIER); measured tier T6; effective cadence CURRENT; reason DIAGNOSTIC_FAILED; phase0_baseline ci-merge-base; final_qa local-full
- bats: not mapped in config/test-cadence.json; effective cadence CURRENT; reason SUITE_NOT_MAPPED (the cause of exit 3). The bats baseline keeps its local run.
- Planner line: Runtime tiers: pester=CURRENT, pytest=CURRENT, bats=CURRENT
- Resolved on the merge of origin/main 7f04459d6; supersedes test-cadence-tier.2026-12-31T01-24.md.
