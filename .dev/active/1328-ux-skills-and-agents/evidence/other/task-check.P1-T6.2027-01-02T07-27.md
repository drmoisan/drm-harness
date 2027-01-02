# Task check P1-T6

Timestamp: 2027-01-02T07-27
Command: Pester suite launcher over tests/scripts/harness
EXIT_CODE: 1
Output Summary: 201 passed, 1 failed. The failure is `committed matrix has no violation against the live inventory` in `HarnessParityMatrix.RepoGate.Tests.ps1`: every listed violation is an orphan entry of a target that [P1-T7] or [P1-T8] renders (intermediate, named in the plan). 29 entries were added (672 to 701), and the list stays in ordinal order.
