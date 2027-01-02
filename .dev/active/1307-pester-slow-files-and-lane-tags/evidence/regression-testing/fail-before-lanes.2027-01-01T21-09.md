Timestamp: 2027-01-01T21-09
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1 tests/scripts/workflows/PoshQcWorkflow.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 64 cases, 15 failed, all expected: 7 of 42 classifier cases and 8 of 22 workflow rows. The other 49 cases pass.

The failures are the cases the plan names: the not-a-tag cases for data, test name, string, and comment; the line-continued array case; both TCD-LANES-REPO-FILE rows; WF07 to WF12; and the two updated workflow rows.

- TestCadenceDiagnostic lanes check (DG-3).TCD-LANES-PESTER-PARSED-TAG reads the tag of the continued array form
- TestCadenceDiagnostic lanes check (DG-3).TCD-LANES-PESTER-NOT-A-TAG gives no lane for tag-like text in the data case
- TestCadenceDiagnostic lanes check (DG-3).TCD-LANES-PESTER-NOT-A-TAG gives no lane for tag-like text in the test name case
- TestCadenceDiagnostic lanes check (DG-3).TCD-LANES-PESTER-NOT-A-TAG gives no lane for tag-like text in the string case
- TestCadenceDiagnostic lanes check (DG-3).TCD-LANES-PESTER-NOT-A-TAG gives no lane for tag-like text in the comment case
- TestCadenceDiagnostic lanes check (DG-3).TCD-LANES-REPO-FILE gives no lane for tests/scripts/claude-hooks/test-execution-policy.Tests.ps1
- TestCadenceDiagnostic lanes check (DG-3).TCD-LANES-REPO-FILE gives no lane for tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1
- _poshqc.yml workflow invariants.declares exactly the poshqc, poshqc-integration-lane, poshqc-linux-hooks, poshqc-shard, and poshqc-static jobs
- _poshqc.yml workflow invariants.keeps the poshqc job as the PowerShell QC merge job on windows-latest after the static, shard, and integration lane jobs
- _poshqc.yml workflow invariants.WF07-SHARD-EXCLUDES-LANE-FROM-POLICY excludes the suffixes of every excluded lane, read from the policy, and no tag (issue #1307)
- _poshqc.yml workflow invariants.WF08-LANE-JOB-SHAPE runs the lane job with coverage on windows-latest and uploads its own artifact (issue #1307)
- _poshqc.yml workflow invariants.WF09-LANE-SELECTS-FROM-POLICY runs only the files with a suffix of an excluded lane, read from the same policy (issue #1307)
- _poshqc.yml workflow invariants.WF10-AGGREGATOR-REQUIRES-LANE fails the poshqc check in its result gate step unless the lane job succeeded (issue #1307)
- _poshqc.yml workflow invariants.WF11-AGGREGATOR-MERGES-LANE downloads the lane artifact and adds its coverage report to the merge (issue #1307)
- _poshqc.yml workflow invariants.WF12-AGGREGATOR-VERIFIES-LANE-COMPLETENESS checks every discovered file and the test count across the shards and the lane (issue #1307)
