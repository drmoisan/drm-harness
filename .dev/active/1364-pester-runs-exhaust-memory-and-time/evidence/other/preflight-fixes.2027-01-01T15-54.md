# Preflight fixes (issue #1364)

Timestamp: 2027-01-01T15-54
Plan: .dev/active/1364-pester-runs-exhaust-memory-and-time/plan.2027-01-01T10-05.md

- P0-T2 | unsatisfiable source branch | The baseline command currently reports `local-fallback` (`BASELINE_NO_GREEN_RUN`) for both suites, and the task text said to stop. The task now states the fallback that the contract requires: one local run of each affected suite on the unchanged tree, with the reason code. Title and acceptance text follow. What is asserted (counts and coverage) is unchanged.
- P0-T3 | evidence source, requested by the caller | Uses the recorded 160-file run and the two reference files in SCRATCH. Starts no run.
- P3-T3 | evidence source, requested by the caller | Compares SEL-160 with the reference report, and records wall time and memory with and without `-Coverage` against the before figures.
- P3-T6, R-014 | reference to the baseline source | Refers to the baseline of P0-T2. The platform is a valid cause only with a CI baseline.
- P1-T1, P2-T3 | missing test and unstated behavior | The waits after a stop and after an exit have a time limit, and a worker that exits before the first poll is handled. Inventory rows PF-001 and PF-002.
- P2-T3 | missing test | Inventory row PF-003 for the worker cap in full runs.
- P1-T2 | missing tests and unstated inputs | Names the five Pester functions, the scan folders and exclusions of the preparation, the creation of the points directory, and the held Pester module object. Inventory row PF-004.
- P2-T2 | inventory row | PF-005 names the existing test for the launcher switch.
- Conventions, P1-T1, P1-T2, P1-T4 | incomplete test selection | SEL-PQ includes `Invoke-PesterSuite.Tests.ps1`. The tasks that change `PoshQC.psm1` or `PoshQC.Testing.psm1` select SEL-PQ, and P1-T1 and P1-T2 also select `test_quality_tiers_contract.py`, which names `PoshQC.psm1`.
- P2-T4 | incomplete test selection and ledger list | Adds the wording, ledger, and pytest files that read the edited skills, and entry 0016 to the ledger check.
- Size Justification | size guideline | Section added because the new rows take the plan above 250 lines.

## Evidence for the fixes

- Baseline: `Invoke-TestCadence.ps1 baseline -Suite pester,pytest` exited 3. The `CI` push run 53131826180 on the merge base failed in the jobs of `harness-self-test` (module installation); the pester and pytest shard jobs of that run succeeded.
- Wait: with a child process that exited at once while its own child held the output pipe for 8 s, `HasExited` was true after 0.1 s, `WaitForExit(1000)` returned at once, and `WaitForExit()` returned after 8.1 s. Exit code 3 was available after the bounded wait.
