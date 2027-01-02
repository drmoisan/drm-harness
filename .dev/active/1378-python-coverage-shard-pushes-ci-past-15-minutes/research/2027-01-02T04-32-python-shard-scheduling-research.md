# Python shard scheduling (Issue #1378)

- Issue: #1378; branch: `bug/python-coverage-shard-pushes-ci-past-15-minutes-1378`
- Sources: installed pytest-xdist source in `.venv/lib/python3.13/site-packages/xdist/`, the xdist documentation and changelog, `evidence/baseline/python-shard-timing.*.md`, and the job logs and JUnit files of run 53244560893 (slow runner) and JUnit files of run 53242683843 (normal runner).
- Nothing was executed for this research. Times for the new mode are calculations, not measurements.

## Result

The hypothesis holds for the long tail. Add `--dist worksteal` to the pytest command of the shard job. On the slow runner this saves an estimated 95 to 190 s in shard 2, and the run would take about 12.2 to 13.8 minutes instead of 15.4. It does not remove all lost time: shard 2 keeps about twice the test time of shard 1, and its job is at the edge of the 7-minute aim on a normal runner.

## 1. How the modes divide tests

- `load` (`scheduler/load.py`, `schedule` and `check_schedule`): each worker first gets a block of `tests // workers // 4` consecutive tests, 564 for shard 2. Later blocks shrink with the remaining count. A block that was sent is never taken back (`remove_pending_tests_from_node` raises `NotImplementedError`). When no unassigned tests remain, the other workers stop.
- `worksteal` (`scheduler/worksteal.py`): each worker first gets an equal part, about 2,257 tests. When a worker has fewer than 2 tests left, it takes half of the longest queue. The choice uses the number of tests, not their duration. A worker always keeps at least 2 tests.

The measured tail fits `load`. In the slow run, the log of shard 2 prints 97% at 04:01:17 and the end at 04:04:51, which is 214 s. The JUnit file lists tests in completion order. Its last tests of 1 s or more are consecutive tests from `test_blast_radius_historical_runs.py` and the blast-radius files directly after it, and they sum to 222 s. One worker therefore ran them one after another while three workers were idle.

Not all lost time is the tail. Shard 2 used 552 s x 4 workers = 2,208 worker-seconds after the first test, for 1,401 s of tests. Of the 807 s difference, about 640 to 760 s is idle time in the tail. The rest, about 10 to 40 s per worker, is overhead that a scheduler change does not remove.

Limit under `worksteal`: start time + (test time / 4) + overhead + the last two tests of one worker. The formal maximum for the last term in shard 2 is 110 s (60 + 50 s). In file order the largest neighbouring pair is 65 s (5 + 60 s), so 0 to 65 s is the expected range.

| Shard, runner | Pytest today (s) | Estimated pytest (s) | Estimated job (min) |
|---|---|---|---|
| 1, slow | 353 | 225 to 310 | 4.8 to 6.2 |
| 2, slow | 630 | 440 to 535 (maximum 580) | 8.3 to 9.9 (maximum 10.6) |
| 1, normal | 287 | 175 to 240 | 3.8 to 4.9 |
| 2, normal | 450 | 310 to 380 | 5.8 to 7.3 |

The estimates include the measured start of pytest (53 and 80 s slow; divided by 1.4 for normal) and 40 to 60 s for checkout, Poetry, cache, and upload. With the maximum for shard 2, the slow run ends at about 14.6 minutes.

## 2. Each test once, coverage, JUnit

- The worker removes either all requested tests or none from its own queue, under a lock, and only then reports them (`WorkerInteractor.steal` in `remote.py`). The controller reassigns only reported tests. A running test and the next test cannot be taken. The changelog lists a worksteal hang fixed in 3.2.1 and the all-or-none rule since 3.7.0; 3.8.0 contains both.
- Coverage does not depend on the mode: pytest-cov combines the data of all workers in both modes. Issue #1048 compared serial and parallel coverage: line coverage was equal and one branch of 12,480 differed.
- Existing checks in the combine job: every test file is in exactly one shard; the JUnit counts sum to the `pytest --collect-only` count; the thresholds 85 and 75 apply to the combined report. Workers with different collections fail the run in both modes.
- Limit of these checks: a count cannot see one lost test together with one duplicate. This is the same today. For this change, compare the sorted test ids of the JUnit files before and after once, as evidence. No permanent check is needed.

## 3. Real test risks

- Order: the full suite passed in three random orders in issue #1048 (15,875 tests). About 1,800 tests are newer and have no such proof. They already run under `load`, which also splits files.
- Import state: `test_validate_orchestration_artifacts_invocation.py` removes and restores `scripts.*` modules. A new neighbour test could expose a leak. #1048 reviewed this file; no open defect is known.
- Cost of module-scoped fixtures: nearly all are in `tests/discovery_runtime/` and load the schema catalog or a workspace. The expensive registry is cached once per process (`_REGISTRY_CACHE` in `catalog.py`), so each worker pays about 4 to 5 s once, as today. Splitting a file repeats only the cheaper part.
- `test_blast_radius_historical_runs.py` has no shared fixture. Each test reads its own data, so splitting costs nothing.
- No `xdist_group` marker or session-scoped fixture was found in `tests/`.

## 4. Comparison (slow runner, longest shard)

| Option | Estimated job (min) | Added jobs | Files to maintain |
|---|---|---|---|
| `worksteal`, 2 shards | 8.3 to 9.9 | 0 | none |
| 3 shards, `load` | 6.2 to 9.8 | 1 | none, but about 10 files state the shard count |
| Time weights, 2 shards, `load` | 6.5 to 10.3 | 0 | one weight file, regenerated by hand |
| `worksteal` and time weights | 6.4 to 8.3 | 0 | one weight file |
| `worksteal` and 3 shards | 5.6 to 7.5 | 1 | as for 3 shards |

With `load`, more shards or weights lower the average, but the 253 s file can still stay on one worker. The upper values are therefore uncertain.

**Recommendation: `worksteal` with 2 shards.** It removes the measured cause with one changed command. Rejected for now: 3 shards (a job, a required-list change in the brief, and the cadence configuration) and weights (a file that becomes outdated).

**When a second measure is needed.** Read the first 10 successful full runs after the merge. Act if one of these is true:

1. a Python shard job takes more than 10.5 minutes in any run; or
2. the median of either shard job is above 7.0 minutes.

Then add time weights first, if the test time of the two shards differs by more than 25% of their sum (today: 751 of 2,051 s, 37%). Otherwise add a third shard. The 10.5 limit comes from 1.3 minutes before the job, 10.5 for the job, and 2.6 after it, which is 14.4 minutes.

## 5. Other jobs

- Python 3.11 and 3.12: do not change. Their maximum in 30 runs is 8.0 minutes and only the gate follows. They probably have the same tail, but they do not limit the run.
- Shell Coverage: no work in this issue. Its maximum is 10.5 minutes plus 0.5 for the gate. Its median of 8.6 does not meet the 7-minute aim, and 1.5 times the median is 12.9 minutes, so about 14.7 for the run. It becomes the next limit. Open a separate issue if one run exceeds 12.5 minutes.
- The PowerShell jobs are not in the evidence. Their times must be checked before the claim "every job at or below 7 minutes" is made.

## 6. Files

| File | Change |
|---|---|
| `.github/workflows/_quality-checks.yml` | Yes: add `--dist worksteal` in step `Run tests with Pytest and coverage`, with a short comment that gives the reason |
| `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py` | Yes: one test that the shard step has `--dist` followed by `worksteal`. No existing assertion breaks |
| `.github/workflows/README.md` | No: it does not state the command or the mode |
| Execution-environment brief, 4 copies, and its contract test | No: `pytest -n auto` and the assignment by file size stay true |
| Process-reduction ledger `.dev/engineering/process-reductions/` | No: no check is removed. Its only block for this workflow is the upload step, which must stay unchanged |
| `config/test-cadence.json` and the test-cadence scripts | No: artifact names, job names, and JUnit format stay the same |
| `Select-PythonTestShard.ps1` and its tests | No |
| `pyproject.toml`, VS Code tasks, test launcher | No: a contract test forbids `--dist` in `addopts`, and local runs are not part of this issue |

No file of #1368 or #1367 is in this list.

## Pre-Mortem

- Review checklists: a reviewer may ask for a measurement, because this file has estimates only. The plan must record the shard times of the pull request's CI run against the two baseline runs.
- Coverage: no production code changes. Compare the combined line and branch totals with the baseline run; a small branch difference has occurred before.
- Mirror parity: not applicable, because neither changed file has a bundle copy and the brief stays true.
- File size: the contract test file has 533 lines; one short test keeps it below 700.
- Test isolation: new neighbours can expose a hidden leak. Treat such a failure as a test defect and fix it; do not repeat the run until it passes.
- CI-only behavior: the changed command runs only in CI with 4 workers, so a local pass is not proof. One fast CI run is also not proof, because the runner speed differs by 1.4; compare pytest time with the sum of test time.
- Evidence: store the before and after table and the comparison of test ids under `evidence/qa-gates/` of this feature folder.

## For the orchestrator to confirm

- Times of the PowerShell jobs, and how long after the run start each long job begins (needs `gh`).
- The start time of pytest on the normal runner; here it is scaled from the slow run.
- The result of the existing simulation script. It omits the overhead and the 0.1 s rule of `load`, so it will be somewhat too low.
