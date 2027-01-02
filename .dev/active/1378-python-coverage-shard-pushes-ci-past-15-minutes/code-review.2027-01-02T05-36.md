# Code Review: Python coverage shard pushes CI past 15 minutes (#1378)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes`
**Base Branch:** `origin/main` (merge base `8ae47115e8fe1efee44c4d5d14f26d2abc15383d`)
**Head Branch:** `bug/python-coverage-shard-pushes-ci-past-15-minutes-1378` (`12bc863fa2979eee707cb7a590673747187c71a0`)
**Review Type:** Final review, full branch diff

---

## Executive Summary

The branch changes five files outside the feature folder. The coverage shards run pytest with `--dist worksteal`, and the combine job rejects a test id that occurs more than once.

No blocking, major, or minor finding is open. F1, M1, and M2 of the first review are resolved. Two informational notes need no action.

**Top 3 risks:**
1. The reserve depends on runner speed and runner wait. Run 2 ended at 13.4 minutes, 1.6 minutes below the limit.
2. The shards are divided by file size, so their test times can differ much: 1,476 s and 524 s in run 2.
3. Tests get new neighbours on a worker. Both CI runs and one local full run passed.

**PR readiness recommendation:** **Go.** Merge after the CI gate passes on the final pushed head.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py` | `test_shard_pytest_step_distributes_with_worksteal` | I1. pytest-xdist has the short option `-d`, which sets the mode `load`. The test does not reject it. | No action is required. The list could also reject the token `-d` if the test is edited again. | The criterion names a missing flag or value, and both are detected. `-d` needs an unusual edit. | In-memory mutation: an added `-d` passes, and six other wrong forms fail; `xdist/plugin.py`, `pytest_cmdline_main` |
| Info | `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/qa-gates/ci-run-measurement.2027-01-02T05-32.md` | Result tables | I2. Some figures differ by rounding. The longest job of run 2 is `PowerShell QC static` (8.73 minutes), slightly above coverage shard 1 (8.67). The lowest worker use is 0.836, not 0.83. Baseline shard 2 is 0.635; the spec has 0.64. | No action. | No figure changes the result of a criterion. | Calculation of this review from new downloads |

No covered file reaches the 700-line tier.

### Findings of the first review

| Finding | State | Verification |
|---|---|---|
| F1, no CI run | Resolved | Runs 53251911295 and 53253179078 succeeded, each in the first attempt |
| M1, overriding flag | Resolved | An added `--dist=load` and an added `--dist load` now fail the test |
| M2, README | Resolved | The text names the mode and the new check; both statements agree with the workflow and the script |

---

## Implementation Audit

### Workflow

- The diff has one changed command and two comment lines. Matrix, names, limits, artifacts, and the compatibility job are unchanged.
- The CI log of each shard shows the command with `--dist worksteal` and 4 of 4 workers.

### `Test-PythonTestShardResult`

- The reports are parsed once. The ids are kept in one ordinal set over all reports.
- The order is file completeness, repeated ids, and then the count, so a repeated id gets the most specific message.
- Verify mode accepted the real reports of both CI runs.

### Commit `b8c9fd7b5`

- The test collects every token that starts with `--dist` and expects exactly one. This is stricter than before; no earlier assertion was weakened.
- The docstring describes the new assertion correctly.
- The README change is one paragraph and keeps the order of the job steps.

---

## Test Quality Audit

- The contract test fails for a missing flag, a wrong mode, the form with `=`, an added `--dist` in both forms, and a flag in the compatibility step.
- The Pester cases cover both positions of a repeated id, the case difference, the order of the checks, and the exit code.
- The Python test is typed and has no suppression.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read; recorded leak scan with 0 failures |
| No unsafe process or command construction | PASS | Fixed flag; quoted file list unchanged |
| Input validation at boundaries | PASS | A malformed report throws |
| Workflow permissions unchanged | PASS | Diff read |
| No test or check removed | PASS | Diff read; the CI test ids differ only by the added test |

---

## Research Log

No external research was required. The installed pytest-xdist source was read.

---

## Verdict

No correction is required.
