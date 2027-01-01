# Feature Audit: Pester runs exhaust memory and time (Issue #1364)

---

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1364-pester-runs-exhaust-memory-and-time`
**Base Branch:** `main`
**Head Branch:** `bug/pester-runs-exhaust-memory-and-time-1364`
**Work Mode:** `full-bug`
**Audit Type:** Second review

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main`, commit `c4c80d2b8e337e16bdbbbc32f8f00dbd1ff3c1d1`)
- **Head branch/commit:** `bug/pester-runs-exhaust-memory-and-time-1364` (commit `cb052939b57351049cd961c35e93771de5a5dac8`)
- **Merge base:** `c4c80d2b8e337e16bdbbbc32f8f00dbd1ff3c1d1`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated for this head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/`
- **Feature folder used:** `.dev/active/1364-pester-runs-exhaust-memory-and-time`
- **Requirements source:** `spec.md`, `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`.
- **Scope note:** Full branch diff. The merge base equals `origin/main`.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1364-pester-runs-exhaust-memory-and-time/spec.md` — 28 criteria

### Acceptance criteria

1. AC-01: A scoped run without `-Coverage` starts no coverage work in the runner or any worker, succeeds when its tests pass, and writes the merged JUnit report.
2. AC-02: After a scoped run without `-Coverage`, no merged coverage file exists, including when one existed before. For a changed PowerShell file in an item worktree, the unchanged review hook blocks with its "absent" reason.
3. AC-03: A scoped run with `-Coverage` writes the merged coverage report and its Koverage copy, and they contain the hits of its selection. If the run fails, neither file exists.
4. AC-04: A full run without the switch collects coverage, and adding the switch changes nothing.
5. AC-05: `Invoke-PoshQCTest` collects coverage by default and collects none with `-DisableCoverage`. `settings/pester.runsettings.psd1` is unchanged.
6. AC-06: In a run with coverage, the points are prepared once in the runner, and no worker parses the coverage population or writes a coverage report.
7. AC-07: The tracer is stopped when `Invoke-Pester` throws or exits.
8. AC-08: If a required internal Pester function is missing, the run returns a non-zero exit code, starts no worker, and names the function.
9. AC-09: The report shape is unchanged for its readers: the review hooks, `Get-PoshQCCoverageLineSummary`, and `Invoke-TestCadence.ps1` read the new report without a change to them.
10. AC-10: For unchanged files, a full run measures the same set of lines as the base run. No line covered in the base run is lost, except lines whose coverage is shown to vary between runs of the same code. Each exception is listed with that evidence.
11. AC-11: The merged test count of a full run equals the base count plus the tests added by this item. No existing test is removed, skipped, or weakened; each changed assertion is listed in the pull request with its reason.
12. AC-12: The batch count follows D4, including the worker-count minimum, the file-count maximum, and rounding to a multiple of the worker count.
13. AC-13: Batches start in index order, each in its own process, as soon as a worker is free, and never more at once than the worker count. `WorkerCount` in the result reports concurrent workers.
14. AC-14: A missing or repeated test file fails the completeness check, and no merged file is written.
15. AC-15: When the duration limit is reached, the runner behaves as stated under "Error handling and logging updates" and returns exit code 1.
16. AC-16: When the progress limit is reached, the runner behaves in the same way. Growth of any worker log or a finished batch restarts that limit.
17. AC-17: After a limit stop, no worker or child process of a worker remains, and the next queued run can start.
18. AC-18: With less than 2 GB available, no further batch starts while another batch runs. With no batch running, one starts and a warning is logged.
19. AC-19: An unreadable memory value neither delays nor fails the run.
20. AC-20: A scoped run of more than 200 files logs the message of D8 before the first worker starts. A run of 200 files does not.
21. AC-21: The texts for the remediation gate, the T6 selection run, and the reviewer's re-run each lead to `-Coverage` for a scoped Pester run, and no other scoped step asks for it. The wording and process-reduction ledger tests pass.
22. AC-22: PoshQC bundle copies, skill copies, and generated files are in sync. The new modules are in the parity list. The pull request reports the net change of instruction text.
23. AC-23: A one-file scoped run without coverage ends within 15 s more than its tests (before: 96.5 s more).
24. AC-24: Peak memory of a full run is within 8 GB, as the sum of worker RSS plus the runner (before: 11.35 GB for the workers).
25. AC-25: A full run is no slower than 604 s, and faster if possible (before: 625 s under load). Machine load is recorded with the result.
26. AC-26: Wall time and peak memory of the same typical five-file selection are reported before and after the change.
27. AC-27: CI is green on the pull request head.
28. AC-28: The branch does not change `.claude/settings.json`.

---

## Acceptance Criteria Evaluation

Identifiers are those of the named Pester cases. The first review at `ec9c8fd11` found each of them, without a failure, in the JUnit report of the final full run. At this head, the seven new suites are present without a failure in the JUnit report of the sync check. Evidence marked "first review" is carried over; the code it concerns has not changed.

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-01 | PASS | CS01, PR01; one-file run 3.0 s with 80 passed | `pester-junit.xml`; source read |  |
| 2 | AC-02 | PASS | CS02, CS03; the unchanged freshness case of the review hook passed | `pester-junit.xml`; source read |  |
| 3 | AC-03 | PASS | CS04, CS05; 160-file run wrote both files | `pester-junit.xml`; source read |  |
| 4 | AC-04 | PASS | CS06, CS10; final full run | `pester-junit.xml`; source read |  |
| 5 | AC-05 | PASS | TD01 to TD04; the settings file has no difference | `pester-junit.xml`; source read |  |
| 6 | AC-06 | PASS | CP01, CP02, CS07; 20 batches read one points file | `pester-junit.xml`; source read |  |
| 7 | AC-07 | PASS | CT01 to CT03, including a process exit in a runspace | `pester-junit.xml`; source read |  |
| 8 | AC-08 | PASS | CP03 for each of five functions, CS08 | `pester-junit.xml`; source read |  |
| 9 | AC-09 | PASS | CR01, CR02, CR09 for four readers; no reader changed | `pester-junit.xml`; source read |  |
| 10 | AC-10 | PASS | First review, comparison of the full reports: 54679 lines, the same set, 0 lost. No exception is needed | `pester-junit.xml`; source read |  |
| 11 | AC-11 | PASS | First review: 36880 plus 132 is 37012. Five cases were added later. No existing case was removed; the pull request lists PR01, PR02, and PR06 | `pester-junit.xml`; source read |  |
| 12 | AC-12 | PASS | SB01, ten rows; 985 files gave 20 batches | `pester-junit.xml`; source read |  |
| 13 | AC-13 | PASS | SS01 to SS03, PL01, PL02; at most 4 workers sampled | `pester-junit.xml`; source read |  |
| 14 | AC-14 | PASS | PL03 for a missing and a repeated file, PR05 | `pester-junit.xml`; source read |  |
| 15 | AC-15 | PASS | SL01, SL05, PL04, PL05, PL08 to PL11; first review: live stop with exit code 1 | `pester-junit.xml`; source read |  |
| 16 | AC-16 | PASS | SL02 to SL05, PL04 | `pester-junit.xml`; source read |  |
| 17 | AC-17 | PASS | SK01 to SK04, SS04; first review: a probe ended a real tree; the next run was admitted | `pester-junit.xml`; source read |  |
| 18 | AC-18 | PASS | SR01 to SR04, SR06 to SR08; reviewer simulation | `pester-junit.xml`; source read |  |
| 19 | AC-19 | PASS | SM03, SR05 | `pester-junit.xml`; source read |  |
| 20 | AC-20 | PASS | PL06, PL07 | `pester-junit.xml`; source read |  |
| 21 | AC-21 | PASS | SW01 to SW04 in four roots; `PRC-LEDGER-CHAIN-HOLDS` | `pester-junit.xml`; source read |  |
| 22 | AC-22 | PASS | Reviewer byte comparison; generator `-Check` no drift; parity list; the pull request reports 78 words, 312 over all copies | `pester-junit.xml`; source read |  |
| 23 | AC-23 | PASS | 3.0 s with 0.6 s of tests; target 15 s | measurement artifacts; raw sampler summaries |  |
| 24 | AC-24 | PASS | 4,228 MB; target 8 GB | measurement artifacts; raw sampler summaries | Measured before the merge and the new memory rule; see the note below |
| 25 | AC-25 | PASS | 530.3 s at mean load 6.2; target 604 s | measurement artifacts; raw sampler summaries | Measured before the merge and the new memory rule; see the note below |
| 26 | AC-26 | PASS | 95.2 s and 5,591 MB before; 4.0 s and 919 MB after | measurement artifacts; raw sampler summaries |  |
| 27 | AC-27 | UNVERIFIED | CI run 53182870088 on this head was in progress; verified at S9. The run at the head of the first review was green | `gh pr checks 1366` |  |
| 28 | AC-28 | PASS | `git diff` shows no change of the file | `git diff` |  |

**Note on AC-24 and AC-25.** The full run was not repeated after the first review. The new rule can only postpone a start, so it starts no batch earlier than before. With about 13 GB available, as measured, four starts need 5 GB, so it postpones none and the duration is unaffected. The merge adds nine small test files. The sync check agrees: 190 files with coverage in 162.1 s with a peak of 2,800 MB.

### Figures checked against raw data

| Figure | Reviewer result |
|---|---|
| Sync check: 9841 tests, 190 suites, 0 failed, 7 skipped | read from the JUnit report at this head: confirmed |
| Sync check: coverage of the five changed modules | read from the coverage report at this head: confirmed |
| Sync check: tests in the nine files from main | read from the JUnit report at this head: confirmed |
| First review: lines before and after | 53578 of 55145 and 53798 of 55365: confirmed |
| First review: gained lines | 2, both in `enforce-parallel-drift-gate-helpers.ps1`: confirmed |
| First review: lines with a higher command count | 12, of which 2 are the gained lines: confirmed |
| First review: wall time and memory of the runs in the tables | equal to the sampler summaries: confirmed |
| First review: sum of the test times | about 1,815 s over 20 batches: confirmed |

---

## Summary

**Overall Feature Readiness:** PASS, subject to CI

**Criteria summary:**
- **PASS:** 27 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 1 criterion (AC-27, CI pending)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. AC-27 waits for CI on the pull request head.

**Recommended follow-up verification steps:**

1. At S9, confirm CI on the pull request head and check off AC-27.
2. Consider a follow-up for the remaining Minor finding of the code review.

---

## Acceptance Criteria Check-off

No source-file checkbox was changed by this review. All 27 criteria evaluated as PASS were already checked. AC-27 stays unchecked until CI is green.

### Acceptance Criteria Status

- Source: `.dev/active/1364-pester-runs-exhaust-memory-and-time/spec.md`
- Total AC items: 28
- Checked off (delivered): 27
- Remaining (unchecked): 1
- Items remaining: AC-27: CI is green on the pull request head.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 28 | 27 | 1 | AC-27 is CI-dependent and is checked off at S9 |
