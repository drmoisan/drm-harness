# Fail-before proof of CS01 (issue #1364)

Timestamp: 2027-01-01T16-52
Command: launcher `pester -TestPath tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverageSwitch.Tests.ps1` on the unchanged runner
EXIT_CODE: 1
Output Summary: 1 test, 1 failed, as expected: the worker command has no `-DisableCoverage`.

Failure text (paths shortened):

```text
[-] Invoke-PoshQCParallelTest coverage on request (issue #1364).CS01-SCOPED-NO-COVERAGE runs a selection without coverage work and writes only the merged JUnit report
 Expected regular expression ' -DisableCoverage( |$)' to match '... Invoke-PoshQCTest -Root ... -ShardIndex 1 -ShardCount 2 ... -CoverageOutputPath ...'
```

One queue timeout (exit 75) came first. This run of one case took 83.2 s, because the unchanged runner measures coverage.
