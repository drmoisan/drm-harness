# CI merge-base baseline, pester (P0-T2)

Timestamp: 2027-01-02T03-56
Command: Invoke-TestCadence.ps1 baseline -Suite pester -Format evidence
EXIT_CODE: 3
Output Summary:
- merge base: 8ae47115e8fe1efee44c4d5d14f26d2abc15383d
- pester: source local-fallback; reason CI_BASELINE_UNAVAILABLE; detail BASELINE_NO_GREEN_RUN; run id ; passed ; failed ; repository line ; repository branch 
Result JSON: {"schema_version":1,"command":"baseline","exit_code":3,"errors":[],"merge_base":"8ae47115e8fe1efee44c4d5d14f26d2abc15383d","suites":[{"suite":"pester","source":"local-fallback","reason":"CI_BASELINE_UNAVAILABLE","detail":"BASELINE_NO_GREEN_RUN","run_id":null,"tests_passed":null,"tests_failed":null,"repo_line_coverage":null,"repo_branch_coverage":null,"files":[]}]}

Integration lane: main added the job `poshqc / PowerShell QC integration lane` (issue #1307), and merge-base run 53244560893 contains it. That run was still in progress when this command ran, so no CI baseline exists and this evidence includes no figures from any job, the integration lane included. The baseline is the local run recorded in pester-local.*.md, which excludes the integration and golden lanes.
