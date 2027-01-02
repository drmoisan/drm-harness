Timestamp: 2027-01-01T21-09
Command: the launcher pester run over the two edited suites, and the static stages
EXIT_CODE: 0
Output Summary: Static stages clean. The selection exits 1 with exactly the 15 expected failures listed in fail-before-lanes; the EXIT_CODE field is that of the static stages.

## Static stages

```text
FORMAT tree unchanged: True
PSScriptAnalyzer passed: no findings under .
ANALYZE exit 0
Leak scan: 1046 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures.
LEAKSCAN exit 0
== exit 0: pwsh -NoProfile -File SCRATCH/x-static.ps1
All done!
1086 files would be left unchanged.
== exit 0: env -u VIRTUAL_ENV poetry run black --check .
All checks passed!
== exit 0: env -u VIRTUAL_ENV poetry run ruff check .
== exit 0: env -u VIRTUAL_ENV poetry run pyright
harness-generation: no drift
== exit 0: pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
== exit 0: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
2027-01-01T21-09
```

## Selection (testsuite: cases, failures, seconds)

```text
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
```
