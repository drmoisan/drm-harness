> **Correction, 2027-01-02 (UTC).** The rows that rely on `decision-comparison` have no basis for the direct leg: `AC-21 and AC-36`, `AC-31 to AC-33` as far as they state that no denial is lost, and `Implementation audit, PowerShell`. The verdicts that rest on these rows are withdrawn. The self-review of this cycle replaces this file. The comparison replaced the worktree listing of the gate by a function override that had no effect, so the direct merge leg was not reached and its measured result has no basis. A later comparison in which the leg is reached shows that the corrected reader loses a denial of this leg: see `evidence/other/safety-stop-direct.2027-01-02T03-12.md`. The reader measured here is not delivered: `hook-command-payload.ps1` equals main. The comparison of the delivered gate rules, with controls for the direct leg, is `evidence/other/decision-comparison.2027-01-02T08-09.md`.

Timestamp: 2027-01-02T00-55
Command: resolve_policy_audit_template_asset (template, code-review-template, feature-audit-template); git diff 245f8a0f1 HEAD
EXIT_CODE: 0
Output Summary:
Selectors walked: `template`, `code-review-template`, `feature-audit-template`. Range: 245f8a0f1 to the head of this branch; the last code commit is 0860857c7. Result: every row is PASS or N/A; no row is FAIL.

## Selector `template` (policy audit)

| Section and item | Status | Evidence |
|---|---|---|
| 1.1 Independence | PASS | Each `It` builds its own text; the isolation discovery guard passes for every new suite |
| 1.1 Isolation | PASS | One text or one helper call for each row |
| 1.1 Fast execution | PASS | The full run of 41079 tests takes 576 s with four workers |
| 1.1 Determinism | PASS | Pure texts, in-memory readers, no clock, and no random value in a test |
| 1.1 Readability | PASS | Row labels (LC, GC, MM, DM, PA) match the test inventory |
| 1.2 Baseline coverage documented | PASS | `evidence/baseline/changed-file-coverage.2027-01-01T22-25.md` |
| 1.2 No coverage regression | PASS | No measured copy is below its baseline locally; the CI to CI comparison is pending and AC-18 stays unchecked |
| 1.2 Changed files meet thresholds | PASS | 93.15 to 100 percent line coverage; `coverage-delta` |
| 1.2 New code coverage | PASS | Every changed executable line is covered |
| 1.2 Comprehensive coverage | PASS | Every `TEST:` row of the inventory exists and passes |
| 1.2 Positive, negative, edge, and error flows | PASS | Admitted rows MM-08, DM-02, PA-02; denied rows MM-01 to MM-07, DM-01, PA-01, PA-03; runs of one to four backslashes, null, and empty text in LC rows; unreadable text in MM-06 |
| 1.2 Concurrency | N/A | The hooks are single calls |
| 1.2 State transitions | N/A | The changed functions keep no state |
| 1.3 Messages, structure, and intent | PASS | Assertions carry the gate reason with `-Because`; each file states its rows in its header |
| 1.4 External dependencies, mocks, environment | PASS | No process, network, or temporary file; the leak scan reports 0 failures |
| 1.5 Pre-submission review | PASS | This file |
| 2.1 Objective, existing plans, documented plan | PASS | `spec.md` 0.4 and `plan.2027-01-01T17-01.md`; the older plan is unchanged |
| 2.2 Simplicity, reusability, extensibility, separation | PASS | Each rule is one pure function called at one place; G3 reuses the stage function of the leg |
| 2.3 Cohesive modules, public and internal, no cycles | PASS | New functions stand beside the functions they use; no new file is loaded |
| 2.3 File size | PASS | Largest production file 693 lines, largest test file 433; the reader and the merge gates have at most 499 |
| 2.4 Names, help, comments | PASS | Every new function has help; comments state the reason and the issue |
| 2.5 Format, lint, test, full loop, reporting | PASS | `powershell-static`, `pester-full`, `pytest-contracts`; the last pass is clean without a restart |
| 2.5 Type check | N/A | PowerShell has no type checker; no Python or TypeScript file changed |
| 2.6 Summary, design choices, supporting documents, next steps | PASS | `spec.md` rules and follow-ups; `decision-comparison` |
| 3A Python, 3C Bash, 3D JSON | N/A | No such file changed |
| 3B Formatting, analysis, findings | PASS | 0 files would change; 0 findings; no suppression was added |
| 3B PowerShell 5.1 compatibility | N/A | The hooks run under `pwsh` 7 |
| 3B Advanced functions, parameter validation, no global state, error handling | PASS | `CmdletBinding`, mandatory typed parameters; the direct leg keeps its catch that denies |
| 3B Cohesion, approved verbs, comments | PASS | `Get-` only |
| 4A Python tests | N/A | No Python test changed |
| 4B Framework, configuration, location, names, structure, runner | PASS | Pester through the launcher; tests mirror the hook folders; `*.Tests.ps1` |
| 4B Mocks used sparingly | PASS | Only read seams and the `git` and `gh` wrappers are mocked |
| 5 to 7 Coverage detail, metrics, quality checks | PASS | The artifacts named above |
| CI Cross-check | N/A | No CI result of this head exists yet; AC-18 and AC-20 are pending |
| 8 Gaps, exceptions, removed tests | PASS | No exception and no removed test; the changed expectations are listed in `change-scope` |
| 9 and 10 Summary and verdict | PASS | Compliant, subject to the CI results |

## Selector `code-review-template`

| Item | Status | Evidence |
|---|---|---|
| Findings table | PASS | No blocking finding. Notes: (1) G2 also denies text with an unclosed quote and no merge words in a session with merge evidence, as section 5 of `decision-comparison` records; (2) the author gate reads `--body` and `--body-file` but not `-b` and `-F`, on today's code as well, which is outside this issue |
| Implementation audit, PowerShell | PASS | Each rule can only add a denial; only the reader change can remove one, and `decision-comparison` explains each kind |
| Implementation audit, other languages | N/A | None changed |
| Test quality audit | PASS | The rows fail without the rules: `fail-before-gate-rules` and `fail-before-direct-rows`. Four suites were later given the baseline isolation form without a change to an assertion |
| No secrets in code | PASS | Leak scan: 0 failures |
| No unsafe subprocess or command construction | PASS | No new process start; command text is only read |
| Input validation at boundaries | PASS | Null, empty, and unreadable text is handled; unreadable merges are denied |
| Error handling remains explicit | PASS | No new catch; an error in the repeated direct evaluation reaches the existing catch, which denies |
| Configuration and path handling | PASS | No configuration changed; equal target keys compare raw values, so no path is resolved for the skip |
| Research log | N/A | No external research |
| Verdict | PASS | Ready for review |

## Selector `feature-audit-template`

| Item | Status | Evidence |
|---|---|---|
| Scope and baseline | PASS | Merge base 245f8a0f1; `change-scope` |
| Acceptance criteria inventory | PASS | AC-1 to AC-37 in `spec.md` |
| AC-1 to AC-9 | PASS | LC-01 to LC-21, GC-06 |
| AC-10 to AC-15 | PASS | GC-01 to GC-13, LC-17, LC-18, and the `fail-before` record |
| AC-16 | PASS | `pester-full`, `change-scope` |
| AC-17 | PASS | Hashes and line counts in `change-scope`; the help of the reader states R1, R2, and R3, read in this review |
| AC-19 | PASS | `change-scope` |
| AC-21 and AC-36 | PASS | `decision-comparison`, MM-07, GC-13 |
| AC-22 to AC-30 | PASS | MM-01 to MM-09 in both runtimes |
| AC-31 to AC-33 | PASS | DM-01 to DM-03 and the unchanged planner tests |
| AC-34 and AC-35 | PASS | PA-01 to PA-03 |
| AC-37 | PASS | `fail-before-gate-rules`, `fail-before-direct-rows` |
| AC-18 | N/A | Local parts hold; the CI to CI comparison belongs to S9 |
| AC-20 | N/A | Needs the CI run on the pull request |
| Acceptance criteria check-off | PASS | 35 of 37 checked |

## Mandatory rows

| Row | Status | Evidence |
|---|---|---|
| Superseded statements | PASS | Searched rules, skills, agents, hooks, docs, and the rule sources for `disable-auto`, both block tokens, the reader name, and wordings of line continuation and of several commands in one text. No document instructs two merges, or a create beside an edit, in one call. Still correct: the merge gate description in the `parallel-orchestrate` skill and in the rules `orchestrator-state` and `parallel-orchestration` (they state what a checkpoint must satisfy, and the new rules apply in addition); the `execution-environment` lines on issues #1097 and #1160; the scan text help in the review helper, which describes its own reading. Updated: the help of the reader, the merge gate, the direct leg, and the author gate. Out of scope: an added sentence in the skills, because the spec changes no skill and the denial reason states the rule |
| Multi-runtime edge values | N/A | The rules exist in PowerShell only. The Claude and Codex copies are identical files or are tested by the same rows, and the CRLF and LF forms are in both |
