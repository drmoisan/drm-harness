# Code Review: CPU-based local test admission (#1339)

---

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1339-cpu-based-local-test-admission/`
**Feature Folder Selection Rule:** the suffix matches the issue number in the branch name
**Base Branch:** `main` (merge base `3a23b49db470da73919106c246965920389eef66`)
**Head Branch:** `feature/cpu-based-local-test-admission-1339` (`f31f36d193e07ce1ccaecd92cac3252a5cebb407`)
**Review Type:** Repeat review of the current pull-request head (#1351)

---

## Executive Summary

The change replaces the exclusive machine test-suite lock of the launcher with admission by declared CPU cost. The full branch diff was reviewed: 80 files, of which 33 are PowerShell files (nine measured production files, their bundle and `.agents` copies, and 13 test files), one JSON configuration file, two skill texts with their copies, one ledger patch, and the feature documents.

**What changed:**
`test-execution-lock-decision.ps1` gains the cost, ticket, and admission rules as pure functions. `test-execution-lock.ps1` gains one admission attempt under a gate, run records, tickets, and the release. `Invoke-TestSuite.ps1` uses them and writes the run-scope record before the release. The configuration declares measured costs and a budget of 80.

The concurrency code was examined directly for crash windows, ordering, starvation, error classification, and handle release, and was exercised with real processes (`evidence/other/review-concurrency-stress.2026-12-31T23-31.md`). No violation was found.

**Since the review of `161b8d7ba`:** review records and a merge of `main` (#1348) were added. The diff outside the feature folder has the same `git patch-id` at both heads, and #1348 changes `DocsFinding.psm1`, its bundle copy, and two of its test files only, none of which this branch touches or loads. The production code was read again at this head; findings CR-1 to CR-5 still apply and no new finding was added.

**Top 3 risks:**
1. The re-run sentence for exit 75 tells an agent to wait for the holder to finish, which can be longer than the 60-second reservation (CR-1).
2. Windows file-sharing behavior is implemented from documentation and was not probed. The specification records this limitation.
3. A one-file Pester selection beside a full Pester run costs exactly the budget (65 + 15 = 80), and the measured load of 22.27 percent is close to the 22.5 percent boundary that would give a budget of 75.

**PR readiness recommendation:** **Go**, subject to the CI result on this head — no Blocker or Major finding; the recorded gates pass and the admission invariants held under concurrent load.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.agents/skills/test-execution-policy/SKILL.md` | lines 61 and 97 (CR-1) | Line 61 says that after exit 75 the gate "is re-run after the holder finishes". Line 97 says to re-run the same command within 60 seconds of an exit 75 to keep its place. A full Pester run lasts more than 10 minutes, so an agent that follows line 61 lets its reservation lapse. The same sentence is in `execution-environment/SKILL.md` lines 262 and 271 and in `atomic-plan-contract/SKILL.md` line 210. | State one rule: re-run the same command within 60 seconds of an exit 75, and record it as a queue timeout. Apply it in the source skills and regenerate the copies. | The code is correct, but the ordering guarantee only helps a waiter that returns in time. `spec.md` states that exit-75 text needs no edit, so this is not a deviation from the specification. | Text inspection; `Get-TestExecutionTicketState` in `.claude/hooks/test-execution-lock-decision.ps1` |
| Minor | `.claude/hooks/test-execution-lock.ps1` | lines 202-205 (CR-2) | The holder text comes from the first parseable `run.*.json`, without a check that its owner is alive. After a launcher is killed while another suite runs, the hook can report "an unidentified process (stale record for pid N)" although a live suite could be named. The state lasts until the next admission attempt deletes the dead record. With several live suites, the named suite can also differ from the one that causes the wait. | When a later change touches this function, skip a record whose recorded process does not match, or that opens exclusively. | Only the wording of a denial or timeout is affected; the decision is correct. `spec.md` prescribes "the first readable" record. | Reproduced with the in-memory table; `evidence/other/review-concurrency-stress.2026-12-31T23-31.md` |
| Info | `.claude/hooks/test-execution-lock.ps1` | lines 425-432 (CR-3) | An `IOException` while the ticket or the run record is written, for example on a full disk, leaves the launcher as an unhandled error with exit 1 instead of a line with a policy prefix. | No change required now. | All handles are released in `finally`, and the partial file is removed by the next attempt. The earlier launcher behaved the same when it wrote its holder record. | Code inspection |
| Info | `config/test-execution-policy.json` | lines 19-38 (CR-4) | No `selection` cost is declared for `pytest`, `jest`, and `jest-extension`, so a small selection of these costs 75, 80, or 90 and waits beside a full Pester run. The evidence omits runs with a single 5-second sample; `spec.md` does not state that two-sample minimum. | Measure these scopes with a shorter sampling interval in a follow-up. | The outcome is the conservative one that AC-8 requires. It limits the benefit of the feature to Pester selections. | `evidence/other/cost-measurements.2026-12-31T22-34.md` |
| Warning | `tests/scripts/claude-hooks/test-execution-admission.Tests.ps1` | whole file (CR-5) | The file has 736 logical lines, at or above the 700-line advisory tier. | Consider moving the compatibility and holder-text contexts to a second file. | Non-blocking file-size advisory. | Line count at the reviewed head |

No Blocker or Major findings.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The gate makes the read, the decision, and the write one step. No reader or creator of a run record acts outside it except the release and the hook's read, and both are safe: a release only frees budget, and the hook's read can delay an attempt by one poll at most.
- A run record is proof of life through its open handle, not through a pid, so a reused pid cannot keep a dead run counted.
- The old exclusive open conflicts with the new shared open, so older launchers and the MCP templates stay excluded without a change to them.

#### API and safety notes

- **Crash windows:** a kill inside the gate, after the record is created, after the ticket is deleted, or during the suite leaves at most an unowned record, which the next attempt deletes. A kill between record creation and suite start costs only the place in the queue.
- **Ordering:** tickets have a total order (`FirstSeenUtc`, then hash). The earliest overdue waiter is never blocked by a reservation, so reservations cannot deadlock.
- **Starvation:** an abandoned ticket blocks others for at most 60 seconds. A waiter above the budget is admitted once the earlier suites end.
- **Compatibility:** the functions that the templates call keep their parameters and exclusive defaults. The templates run under strict mode, and no added code reads an undefined variable or property.
- **Cost function:** a comma-joined `-TestPath` word would count as one file, but `Resolve-PoshQCParallelTestFile` does not split it either, so no larger run can follow.

#### Error handling and logging

- Only `IOException`, direct or wrapped, means busy at the gate and the shared lock. `UnauthorizedAccessException` counts as alive only for a record probe. Other errors are rethrown.
- The launcher stores the lease before the wait driver returns, so an exception after admission still releases it.

---

## Test Quality Audit

The tests cover each rule of the specification with a named case. The in-memory table enforces share modes and the stricter Windows delete rule. A second simulated launcher runs from inside a seam of the first, which gives fixed interleavings.

### Reviewed test and QA artifacts

- `tests/scripts/claude-hooks/test-execution-admission.Tests.ps1` — attempt, failure, release, and compatibility cases for both helper copies
- `tests/scripts/claude-hooks/test-execution-admission-decision.Tests.ps1` — decision, ticket time, and reservation rules
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Admission.Tests.ps1` — launcher order, queue place, and configuration errors
- `evidence/qa-gates/pester.2026-12-31T23-07.md` — 34995 passed, 0 failed, all changed measured lines covered
- `evidence/qa-gates/review-selection.2026-12-31T23-48.md` — reviewer run at the reviewed head: 1861 tests, 0 failed
- `evidence/other/linux-lock-probe.2026-12-31T22-50.md` — real-file lock behavior on Linux
- `evidence/other/review-concurrency-stress.2026-12-31T23-31.md` — reviewer run with concurrent real processes

### Quality assessment prompts

- **Determinism:** clock, sleep, processor count, and file operations are injected.
- **Isolation:** cost, decision, attempt, launcher, and wording cases are in separate files.
- **Speed:** no case waits in real time.
- **Diagnostics:** each case name starts with a rule identifier.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Diff inspection; leak scan with 0 failures (`evidence/qa-gates/static-powershell.2026-12-31T22-55.md`) |
| No unsafe subprocess or command construction | ✅ PASS | The suite command is built as before; the helpers start no process |
| Input validation at boundaries | ✅ PASS | Configuration ranges give exit 2; invalid records make a run wait |
| Error handling remains explicit | ✅ PASS | See the error-handling notes and CR-3 |
| Configuration / path handling is safe | ✅ PASS | Fixed per-user directory; file names contain only a GUID or a SHA-256 value |

---

## Research Log

No external research was required.

---

## Verdict

The implementation follows the specification, and its admission invariants held in the tests and in a run with concurrent and killed processes. The findings concern wording and follow-up measurement. The change is ready for the normal pull request flow.
