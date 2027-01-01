# Self-review (issue #1364)

Timestamp: 2027-01-01T18-16
Command: `resolve_policy_audit_template_asset` for `template`, `code-review-template`, and `feature-audit-template`; review of `git diff origin/main...HEAD` (merge base 49e2fdcf9); a script that looks up the 77 test names of the inventory in the final JUnit report
EXIT_CODE: 0
Output Summary: no FAIL row. 27 of 28 acceptance criteria are satisfied; AC-27 waits for CI. All 77 tests that the inventory names exist and pass.

## Policy audit

| Item | Status | Evidence |
|---|---|---|
| Policy documents read | PASS | `general-code-change`, `general-unit-test`, `powershell`, `python`, `tonality` |
| Baseline and post-change coverage for PowerShell | PASS | 97.16 percent before, 97.17 percent after; `coverage-comparison` |
| Coverage for Python, TypeScript, Bash, JSON, C# | N/A | no production file of these languages changes |
| Temporary scripts removed or tested | PASS | measuring scripts stay in SCRATCH; none is committed |
| Independence, isolation | PASS | each new case builds its own seams and state |
| Fast execution | PASS | the seven new test files take 0.06 s to 0.42 s each |
| Determinism | PASS | clock, memory, process, and wait are seams; no test sleeps or starts a process |
| Readability, documented intent, clear messages | PASS | each title starts with its inventory ID and states the result |
| Baseline documented | PASS | `evidence/baseline/pester` and `pytest` |
| No coverage regression | PASS | no covered line lost, no file lower |
| Changed files meet the threshold | PASS | 88.52 to 100 percent |
| New code coverage | PASS | new modules 99.08 and 100 percent; one new line of `PoshQC.Parallel.psm1` is uncovered by tests, and the live check ran it |
| Positive, negative, edge, and error cases | PASS | inventory R-001 to R-027 and PF-001 to PF-005 |
| Concurrency | PASS | SS01 to SS05, SL03, SL04, SR01 to SR05, and the live runs |
| State transitions | PASS | batch states waiting, running, finished, and stopped: SS and SL cases |
| Arrange, act, assert | PASS | all new cases |
| No external dependency, mocks at boundaries, no temporary file | PASS | files and processes are seams or mocks |
| Objective, existing plans, documented plan | PASS | `issue.md`, `spec.md`, the plan |
| Simplicity, reusability, separation | PASS | schedule and coverage are separate modules; points reuse `Invoke-PoshQCTest` and Pester's own functions |
| Extensibility | PASS | new parameters have defaults; existing calls keep working |
| Cohesive files, 800-line limit | PASS | largest production file 632 lines, largest changed test file 336 |
| Public and internal parts | PASS | the two modules are imported into `PoshQC.psm1` and not exported from the manifest |
| No circular dependency | PASS | neither new module imports another module |
| Names, docs, comments state why | PASS | inspection |
| Formatting, linting | PASS | `static-powershell`, `static-python`; no finding, no rewrite |
| Type checking | PASS | Pyright clean; not applicable to PowerShell |
| Testing, one clean pass | PASS | `pester` and `pytest`; no restart |
| Results reported, changes summarized, choices explained | PASS | evidence folder, `spec.md`, CHANGELOG |
| Supporting documents updated | PASS | PoshQC `README.md`, three skills, CHANGELOG, patch 0014 |
| Next steps | PASS | pull request, CI, review |
| Python: Black, Ruff, Pyright, Pytest | PASS | `static-python`, `pytest` |
| Python: typing, dataclasses, protocols, exceptions, logging, invariants | N/A | two strings are added to a list in a test |
| Advanced functions, parameter validation, no global state | PASS | inspection; limits reject values of 0 or less (PL09) |
| PowerShell error handling | PASS | failures return exit code 1 with a message; one read failure of the memory value is logged and ignored, as D7 states |
| Approved verbs | PASS | Get, Stop, Invoke, Initialize, New |
| PowerShell 7 compatibility | PASS | all runs |
| PowerShell 5.1 compatibility | N/A | the rule requires 7 and later; the fallbacks for older .NET are tested with fakes only |
| Bash and JSON sections | N/A | no such file changes |
| Pester 6 through PoshQC, no other runner | PASS | launcher runs only |
| Test location mirrors the source | PASS | `tests/scripts/powershell/PoshQC/`; the wording test is in `tests/scripts/claude-runtime/` beside its siblings |
| No coverage exclusion added | PASS | `config/` and the settings file have no difference |
| Suppressions | PASS | one, `PSUseShouldProcessForStateChangingFunctions` on `New-PoshQCParallelCoverageReport`, a function that changes nothing outside memory; the repository uses the same justification elsewhere |

## Code review

| Item | Status | Evidence |
|---|---|---|
| No secrets, no host paths in committed files | PASS | search of the branch diff; leak scan 0 failures |
| Process and command construction | PASS | the new arguments use the existing quoting function |
| Input validation at boundaries | PASS | limits, points paths, hits rows |
| Explicit error handling | PASS | missing Pester function, empty population, missing or malformed hits, limits |
| Configuration and path handling | PASS | CR07, CR08, CP04 |
| A run without coverage cannot be read as a coverage pass | PASS | old reports are deleted, none is written, and the unchanged review hook blocks (R-003) |
| No worker remains after the run | PASS | SK and SS04 cases, live check |
| Blocking or major findings | PASS | none |

Notes that need no change:

- Coverage uses five internal functions of Pester 6. A missing one stops the run by name (AC-08).
- Folders of batches with a higher number than the current run keep the logs of an older run. The result lists only the batches of its own run.

## Feature audit

| Criterion | Status | Evidence |
|---|---|---|
| AC-01 | PASS | CS01, PR01; live one-file run |
| AC-02 | PASS | CS02, CS03, review hook test; live one-file run |
| AC-03 | PASS | CS04, CS05; live 160-file run |
| AC-04 | PASS | CS06, CS10; final full run |
| AC-05 | PASS | TD01 to TD04; the settings file has no difference |
| AC-06 | PASS | CP01, CP02, CS07, PR01 |
| AC-07 | PASS | CT01 to CT03 |
| AC-08 | PASS | CP03, CS08 |
| AC-09 | PASS | CR01, CR02, CR09; no reader changes |
| AC-10 | PASS | `coverage-comparison`, `scoped-measurements`: no lost line, no exception |
| AC-11 | PASS | `coverage-comparison`: 36,880 plus 132 is 37,012 |
| AC-12 | PASS | SB01; 20 batches in the full run |
| AC-13 | PASS | SS01 to SS03, PL01, PL02; at most 4 workers in all samples |
| AC-14 | PASS | PL03, PR05 |
| AC-15 | PASS | SL01, SL05, PL04, PL05, PL08 to PL11; live stop |
| AC-16 | PASS | SL02 to SL05 |
| AC-17 | PASS | SK01 to SK04, SS04; live stop, process-tree check, and next run |
| AC-18 | PASS | SR01 to SR04 |
| AC-19 | PASS | SM01 to SM03, SR05 |
| AC-20 | PASS | PL06, PL07 |
| AC-21 | PASS | SW01 to SW04, `PRC-LEDGER-CHAIN-HOLDS` |
| AC-22 | PASS | parity tests, SW05, `Invoke-HarnessGeneration.ps1 -Check`; the net change of text is below |
| AC-23 | PASS | 2.4 s more than the tests; target 15 s |
| AC-24 | PASS | 4,228 MB; target 8 GB |
| AC-25 | PASS | 530 s; target 604 s |
| AC-26 | PASS | `scoped-measurements` |
| AC-27 | N/A | open until CI on the pull request head is green |
| AC-28 | PASS | no difference from the merge base |

## Superseded statements

PASS. The repository was searched for the runner's name, "scoped run", "per shard", "coverage mode", and the coverage file names.

| Statement | Result |
|---|---|
| PoshQC `README.md`, skills `test-execution-policy`, `powershell-qa-gate`, `feature-review-workflow` | updated |
| `execution-environment`: each shard runs `Invoke-PoshQCTest`, which derives the population; a failed run can leave older merged files | still correct: full runs keep them, scoped runs delete them first |
| `execution-environment` and `test-execution-policy`: the merged files of a scoped run cover the selection only; at most one shard per file | still correct |
| `atomic-plan-contract`, `remediation-handoff-atomic-planner`, `atomic-executor`: "coverage mode" | still correct; `test-execution-policy` defines the mode for Pester |
| `feature-review` agent: re-run as step 5 of the workflow skill states | still correct; the step is updated |
| `test-execution-lock-decision.ps1`: a selection of fewer files than workers starts one shard per file | still correct |
| `_poshqc.yml`: CI shards and their merge | not affected; CI calls `Invoke-PoshQCTest` directly |

## Multi-runtime edge values

N/A. The changed rules exist in PowerShell only.

## For the pull request

Changed assertions in existing tests:

| Case | Change | Reason |
|---|---|---|
| PR01 | the exact end of the worker command is now `-DisableCoverage`, the points path, and the hits path, in place of the coverage output path | a worker writes hits, and the runner writes the report |
| PR02 | only the reason text of one assertion; same value | the report holds the union of the hits |
| PR06 | the malformed input is a hits file in place of coverage XML; one word of the title | the workers write no XML; same message, exit code 1, nothing written |

The other cases of both files got new seams only. CS11 is added beyond the inventory.

Net change of instruction text: plus 78 words counted once (`test-execution-policy` 66, `powershell-qa-gate` 6, `feature-review-workflow` 6), plus 312 over all four copies.

Missed targets: none.
