Timestamp: 2027-01-02T08-33
Command: resolve_policy_audit_template_asset (template, code-review-template, feature-audit-template); git diff 633d0cbb4 HEAD
EXIT_CODE: 0
Output Summary:
Selectors walked: `template`, `code-review-template`, `feature-audit-template`, each resolved through `resolve_policy_audit_template_asset`. Range: 633d0cbb4 to 305c6702a; the code is that of 5cdb52308. Result: every row is PASS or N/A; no row is FAIL. This file replaces `self-review.2027-01-02T00-55.md`.

Artifact names without a timestamp are those of this cycle: `powershell-static.2027-01-02T08-21.md`, `pester-full.2027-01-02T08-31.md`, `coverage-delta.2027-01-02T08-31.md`, `pytest-contracts.2027-01-02T08-32.md`, `change-scope.2027-01-02T08-32.md`, `phase-gate.R4-P1.2027-01-02T08-18.md`, `decision-comparison.2027-01-02T08-09.md`, `fail-before-fallback-b.2027-01-02T07-43.md`, and the task checks of P1-T1, P1-T2, P1-T4, and P1-T6.

## Selector `template` (policy audit)

| Section and item | Status | Evidence |
|---|---|---|
| Coverage evidence checklist | PASS | `pester-full`, `coverage-delta`, and `evidence/baseline/ci-baseline.pester.2027-01-02T06-46.md` |
| 1.1 Independence, isolation | PASS | Each row builds its own text and decides one text; the isolation guard suites pass |
| 1.1 Fast execution | PASS | 39627 tests in 373 s with four workers |
| 1.1 Determinism | PASS | In-memory readers and worktree listing; no clock, random value, process, or file |
| 1.1 Readability | PASS | Row ids MM, DM, DP, PA match the test inventory |
| 1.2 Baseline coverage documented | PASS | CI run 53255454025, in `evidence/baseline/ci-baseline.pester.2027-01-02T06-46.md` |
| 1.2 No coverage regression | PASS | No measured copy is below its baseline locally; the CI to CI comparison is pending and AC-18 stays unchecked |
| 1.2 Changed files meet thresholds | PASS | 93.15 to 100 percent line coverage |
| 1.2 New code coverage | PASS | Every changed executable line is covered |
| 1.2 Comprehensive coverage | PASS | The test of every `TEST:` row of the inventory exists and passes; A-D1-1 is in the unchanged direct leg suites |
| 1.2 Positive, negative, edge, and error flows | PASS | Admitted rows MM-08, DM-02, DP-02, PA-02; denied rows MM-01 to MM-07, MM-10, DM-01, DP-01, DP-04, PA-01, PA-03, PA-04; runs before LF and CRLF, unreadable targets, open quotes |
| 1.2 Concurrency, state transitions | N/A | Single calls of functions that keep no state |
| 1.2.1 Per-language comparison | PASS | PowerShell in `coverage-delta`; no other language changed |
| 1.3 Failure messages, structure, intent | PASS | Assertions compare the decision and the reason prefix; each file states its rows in its header |
| 1.4 External dependencies, mocks, environment | PASS | Only read seams and wrappers are replaced; leak scan: 0 failures |
| 1.5 Pre-submission review | PASS | This file |
| 2.1 Objective, existing plans, documented plan | PASS | `spec.md` 1.0, the inputs, and the plan of this cycle; earlier plans are unchanged |
| 2.2 Simplicity, reusability, extensibility, separation | PASS | Each rule is one text function called at one place; G3 reuses the stage function of the leg |
| 2.3 Cohesive modules, public and internal, no cycles | PASS | New functions stand beside the functions they use; no new file is loaded |
| 2.3 File size | PASS | Largest production file 692 lines, largest new test file 230 lines, largest changed test file 433; nothing is at or above 700 |
| 2.4 Names, help, comments | PASS | New functions have help; no comment in a gate file claims that the reader is corrected |
| 2.5 Format, lint, test, full loop, reporting | PASS | One clean pass of Phase 2 without a restart |
| 2.5 Type check | N/A | PowerShell has no type checker; no Python or TypeScript file changed |
| 2.6 Summary, design choices, documents, next steps | PASS | `spec.md`, `issue.md`, and `follow-up-issue-text.2027-01-02T07-15.md` |
| 3A Python, 3C Bash, 3D JSON | N/A | No such file changed |
| 3B Format, analysis, findings | PASS | 0 files would change, 0 findings, no suppression added |
| 3B PowerShell 5.1 compatibility | N/A | The hooks and their tests require `pwsh` 7 |
| 3B Advanced functions, validation, global state, error handling | PASS | `CmdletBinding` and mandatory typed parameters; an error in the leg still denies |
| 3B Cohesion, approved verbs, comments, toolchain steps | PASS | `Get-` only; steps recorded in `powershell-static` and `pester-full` |
| 4A Python tests | N/A | No Python test changed |
| 4B Framework, configuration, focus, mocks, location, names, structure, runner | PASS | Pester through the launcher; tests mirror the hook folders; behavior is tested through the decision functions |
| 5 Coverage detail, 6 metrics, 7 quality checks | PASS | The artifacts named above |
| CI cross-check | N/A | No CI result of this head exists yet; AC-18 and AC-20 are pending |
| 8 Gaps, exceptions, removed tests | PASS | Removed: the two test files of the corrected reader and nine rows that main admits; named with their decision on main in the disposition table of `spec.md` or the plan and in the task check of P1-T2. No exception |
| 9 and 10 Summary and verdict | PASS | Compliant, subject to the CI results |
| Appendices A and B | PASS | Test inventory of the plan; commands in each artifact |

## Selector `code-review-template`

| Item | Status | Evidence |
|---|---|---|
| Executive summary, top risks | PASS | Three risks: the reader defect stays open; G2 denies text with an open quote also without merge words in a session with merge evidence; commands joined by the reader get no separate check from G3 and G4 |
| Findings table | PASS | No blocking finding. Note outside this issue: the author gate reads `--body` and `--body-file`, not `-b` and `-F`, on main as well |
| Implementation audit, PowerShell | PASS | Each rule can only add a denial: G1, G2, and G4 run after an admission or before every allow, and G3 runs only when the first evaluation does not apply. `decision-comparison` shows 0 denied-to-allowed texts |
| Implementation audit, other languages | N/A | None changed |
| Test quality audit | PASS | The denial rows fail on the gate files of main with the unchanged reader: 230 expected failures in `fail-before-fallback-b` |
| No secrets in code | PASS | Diff read; leak scan: 0 failures |
| No unsafe subprocess or command construction | PASS | No process start added; command text is only read |
| Input validation at boundaries | PASS | Empty, null, and unreadable text is handled; an unreadable merge is denied |
| Error handling remains explicit | PASS | No new catch |
| Configuration and path handling | PASS | No configuration changed; target keys compare raw values |
| Research log | N/A | No external research |
| Verdict | PASS | Ready for review |

## Selector `feature-audit-template`

| Item | Status | Evidence |
|---|---|---|
| Scope, baseline, work mode | PASS | Merge base 633d0cbb4; full-bug, so `spec.md` is the only source |
| Acceptance criteria inventory | PASS | 25 criteria: AC-16 to AC-38, AC-40, AC-41 |
| AC-16 | PASS | `pester-full`, `change-scope` |
| AC-17, AC-19, AC-40 | PASS | `change-scope` |
| AC-18 | N/A | The local parts hold; the CI to CI comparison belongs to S9. Unchecked |
| AC-20 | N/A | Needs CI on the pull request head. Unchecked |
| AC-21 | PASS | `decision-comparison`: 0 denied-to-allowed texts; controls effective on both sides; kinds listed with their rule |
| AC-22 to AC-26 | PASS | MM-01 to MM-05, both runtimes |
| AC-27 | PASS | MM-09 |
| AC-28, AC-41 | PASS | MM-08 and MM-10 |
| AC-29, AC-30 | PASS | MM-02, MM-04, MM-05; MM-06 |
| AC-31, AC-32, AC-38 | PASS | DM-01, DM-02, DP-01 to DP-04, A-D1-1 |
| AC-33 | PASS | Both direct planner suites are unchanged and pass |
| AC-34, AC-35 | PASS | PA-01, PA-03; PA-02 |
| AC-36 | PASS | MM-07 |
| AC-37 | PASS | `fail-before-fallback-b` |
| Summary and check-off | PASS | 23 of 25 checked |

## Mandatory rows

| Row | Status | Evidence |
|---|---|---|
| Superseded statements | PASS | Searched all tracked Markdown, JSON, and script files outside the feature folder for both block tokens, `disable-auto`, the two deleted test files, and words for a corrected reader. No document names a deleted file or a corrected reader. The merge gate text in the `parallel-orchestrate` skill and in the rule `orchestrator-state` states what a checkpoint must satisfy; it stays correct, and the new rules apply in addition. In the feature folder, `task-check.P1-T6` lists the four records with a correction note |
| Multi-runtime edge values | PASS | Claude and Codex give the same decision for every text of the comparison, with runs of one to four backslashes before LF and CRLF. The merge rows have the same texts in both test files, and the two shared helpers are one file in four copies |

## Required results of the inputs file

| No. | Result | How it is met |
|---|---|---|
| F3-1 | Reader and the four other helpers equal main | 20 equal hashes in `change-scope` |
| F3-2 | The production change is exactly the 14 copies | `change-scope`; no comment in them describes a corrected reader |
| F3-3 | The tests of the new reading are removed | Two files deleted in 5cdb52308 |
| F3-4 | Dependent rows removed or kept with a reason | `task-check.P1-T2`: nine rows removed with their text and their admission on main; four rows keep a denial with the reason of main |
| F3-5 | No denial of main is lost | `decision-comparison`: 0 in every set |
| F3-6 | One plain merge alone stays admitted | MM-08 `plain`; control of the comparison |
| F3-7 | The documents say that the defect stays open | `spec.md` and `issue.md` do; the pull request body is written later, see below |
| F3-8 | The `if` block text stays denied | Denied with stage X on both sides; stated in `spec.md` |
| F2 | New comparison with effective controls, corrected statements | `decision-comparison`; correction notes of P1-T6 |

## What the pull request body must say

1. The reader defect of the issue title stays open. A governed command after an escaped backslash and a line break is still read as part of the command before it.
2. The pull request does not close issue #1367. Write `Refs: #1367`, without a closing keyword.
3. The change delivers only the stricter gate rules G1 to G4. They add denials and remove none.
4. The result of the comparison of 2027-01-01T23-55 that the direct merge leg lost no denial has no basis, because its harness did not reach that leg. `decision-comparison.2027-01-02T08-09.md` replaces it.
5. The `if` block text of `spec.md` stays denied, as on main. An earlier version of this change would have admitted it.
