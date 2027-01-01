# Final QA loop: P3-T2 not satisfied

Timestamp: 2027-01-01T06-33
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (full suite, two runs)
EXIT_CODE: 1
Output Summary: 2 tests fail, so no merged JUnit or coverage artifact was written, and P3-T2 is not checked off. P3-T1 to P3-T6 stay unchecked, because the loop restarts at P3-T1 after a repair.

| Run | Head | Result |
|---|---|---|
| 2027-01-01T05-45 to 05-55 UTC | `80da3101e` | 4 failed: 2 in this feature's files, 2 in `Get-ReviewFindingReport.Tests.ps1` |
| 2027-01-01T06-22 to 06-32 UTC | `130fdb18e` | 36540 passed, 2 failed, 19 skipped; the 2 failures are in `Get-ReviewFindingReport.Tests.ps1` |

## Repaired in `130fdb18e`

- `enforcement-hooks-no-python-invocation.Tests.ps1`: seven dynamic invocations in `UxApprovalRecord.psm1`, `UxGateState.psm1`, and `UxProfile.psm1`. Replaced by private functions and a `[scriptblock]` parameter.
- `test-name-uniqueness.Tests.ps1`: sibling `It '<Id>'` blocks in `UxApprovalRecord.Binding.Tests.ps1` and `UxGateState.Readiness.Tests.ps1`. The name keys are now distinct; rendered names are unchanged.
- Check of the repair: 520 passed, 0 failed (the `ux-workflow` suites, the module convention suite, and both scans).

## Remaining failures

`tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1`, `RE-SAMPLE prints a sample for seed 0|5 and reads no label file`, line 79: `Expected Read-ReviewFindingSource in module PoshQC to be called 0 times exactly, but was called 1 time`.

- Isolated run of the file: 19 passed.
- Run in the same shard process as `tests/scripts/claude-hooks/hook-command-invocation.Issue824.Tests.ps1`, with no file of this feature selected: the same 2 tests failed.
- Run in the same selection but another shard process: 19 passed.
- Likely mechanism (inferred, not traced in Pester): `hook-command-invocation.Issue824.Tests.ps1` sets `$script:Path` in `BeforeDiscovery`, and the filter `{ $Path }` reads that value when the mocked call binds no `Path`.
- The full baseline passed because shard assignment placed the two files apart. The new test files of this feature changed the assignment, and both files are now in shard 2.
- Both files predate this feature and are outside its scope. No edit was made to them, to `config/poshqc-shard-weights.json`, or to the shard assignment.

## Other suites on `130fdb18e` (information only; P3-T3 and P3-T4 are not checked off)

- Static stages of the three languages: exit 0, finding count 0, working tree clean.
- pytest: 17809 passed, 7 skipped, 0 failed; package line 96.74%, branch 92.88%.
- Jest: 461 suites, 7774 passed, 1 skipped, 0 failed; line 97.77%, branch 95.38%.
- Queue timeouts (exit 75, suite not started, command re-run): 5 before the first Pester run, 1 before pytest.
