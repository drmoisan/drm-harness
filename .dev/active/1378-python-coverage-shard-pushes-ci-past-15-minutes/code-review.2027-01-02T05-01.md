# Code Review: Python coverage shard pushes CI past 15 minutes (#1378)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes`
**Base Branch:** `origin/main` (merge base `8ae47115e8fe1efee44c4d5d14f26d2abc15383d`)
**Head Branch:** `bug/python-coverage-shard-pushes-ci-past-15-minutes-1378` (`a9b76cfec08e9a0cf874e2572034420036a4aba6`)
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The branch changes four files outside the feature folder. The coverage shards run pytest with `--dist worksteal`. The combine job now rejects a test id that occurs more than once.

The change is small, addresses the measured cause, and has no defect that this review could find. F1, the missing CI run for the head, is the only blocking finding. M1 and M2 are minor.

**Top 3 risks:**
1. The time saving is an estimate. Shard 2 keeps about twice the test time of shard 1, and on a slow runner its estimated maximum (10.6 minutes) is slightly above the 10.5-minute target.
2. Tests get new neighbours on a worker. The full local run passed with 8 workers; CI uses 4, so the order differs.
3. The steal decision uses the number of tests and not their duration, so a short tail of up to two slow tests remains.

**PR readiness recommendation:** **Go for opening the pull request.** It supplies the run that F1 needs. Merge only after CI passes.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.github/workflows/_quality-checks.yml` | Shard step | F1. No successful run exists for the reviewed head. | Open the pull request and wait for `ci.yml`. | Rule `modified-workflow-needs-green-run`. | `gh run list` for the branch: no run; the branch is not on the remote |
| Minor | `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py` | `test_shard_pytest_step_distributes_with_worksteal` | M1. The test counts only the exact token `--dist`. A later `--dist=load` in the same command overrides the mode, and the test still passes. | Collect every token that starts with `--dist`, as the test already does for the compatibility step, and expect exactly one. | The docstring states that the flag occurs exactly once. The gap needs an unusual edit, so it does not block. | In-memory mutation: a missing flag, `--dist load`, and `--dist=worksteal` fail; an added `--dist=load` passes |
| Minor | `.github/workflows/README.md` | Paragraph on the issue #1190 restructure | M2. The text says that the combine job verifies shard completeness and the JUnit test count. It does not name the new check for repeated ids. | Add the check to the sentence with the next change of this file. | The sentence describes the steps of the job in order, so a reader can take it as complete. It is not false. | README line 170 |
| Info | `scripts/ci/Select-PythonTestShard.ps1` | Help of the script | The help says that the count and id checks together show that each test ran exactly once. This assumes that each reported id belongs to the collected set. The names are not compared with the collection. | No action. | File completeness and the identical collection that pytest-xdist requires support the assumption. | Diff read; xdist source |

No covered file reaches the 700-line tier.

---

## Implementation Audit

### Workflow

- The diff has one changed command and two comment lines. Matrix, names, limits, artifacts, and the compatibility job are unchanged.
- `poetry.lock` has pytest-xdist 3.8.0, which supports the mode.
- The comment is outside the `run` text and gives the reason.

### `Test-PythonTestShardResult`

- The reports are parsed once. The ids are kept in one ordinal set over all reports.
- The order is file completeness, repeated ids, and then the count, so a repeated id gets the most specific message.
- A list with one report and a report without `testcase` elements both work.
- A test that fails in its call and again in teardown has two elements. This cannot cause a false rejection, because the combine job stops in its first step when a shard failed.
- No test uses pytest subtests or reruns, which could write several elements for one test.

### Cause analysis

- The source of `LoadScheduling` and the measured worker tail agree with the stated cause. The stored simulation implements the same rules as the xdist source in the parts that this review compared.

---

## Test Quality Audit

- The four negative Pester cases fail with the base version of the function. This review confirmed it with its own inputs.
- SH13-UNIQUE-IDS-PASS shows that the class name is part of the id.
- The contract test also protects the compatibility step from the flag.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read; recorded leak scan with 0 failures |
| No unsafe process or command construction | PASS | Fixed flag; quoted file list unchanged |
| Input validation at boundaries | PASS | A malformed report throws |
| Workflow permissions unchanged | PASS | Diff read |
| No test or check removed | PASS | Diff read |

---

## Research Log

No external research was required. The installed xdist and pytest sources were read.

---

## Verdict

No correction is required before the pull request. F1 waits for CI.
