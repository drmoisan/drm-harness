# Self-review of the branch diff after remediation cycle 2

Timestamp: 2027-01-01T17-42
Command: `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`; each checklist applied to `git diff 49e2fdcf90266083dd0d7efd4d952909058ae284 cf2e2fee5f30e2d810e303b7ac32b097c75256fa`
EXIT_CODE: 0
Output Summary: 88 rows: 81 PASS, 0 FAIL, 7 N/A. Two criteria wait for the pull request.

Artifact names without a stamp mean the latest file of that name. This review replaces `self-review.2027-01-01T16-34.md`.

## Selector `template` (policy audit)

| # | Item | Result | Evidence |
|---|---|---|---|
| 1 | Coverage evidence checklist: baseline, final, and comparison artifacts per language | PASS | `evidence/baseline/ci-baseline`, `evidence/baseline/jest-baseline`, `final-tests`, `coverage-delta`, `remediation-gate.2027-01-01T16-33.md`, and `remediation-gate` |
| 2 | Temporary scripts deleted or kept with tests | PASS | Helper scripts are in `SCRATCH` only; the branch diff adds no one-time script |
| 3 | 1.1 Independence | PASS | The suites ran in parallel shards and workers; each test builds its own input and mocks |
| 4 | 1.1 Isolation | PASS | Plan reader, rules, record, command, and gate leg each have their own suite |
| 5 | 1.1 Fast execution | PASS | The six command suites and the gate suite use in-memory text and mocks; duration is in `final-tests` |
| 6 | 1.1 Determinism | PASS | No clock, random value, network, or Git process is used; the command has injected readers, writers, and process runners |
| 7 | 1.1 Readability and maintainability | PASS | Test names are those of the inventory; the largest new test file has 391 lines |
| 8 | 1.2 Baseline coverage documented | PASS | `coverage-delta` |
| 9 | 1.2 No coverage regression | PASS | `remediation-gate`: the changed hook stays at 100%. `remediation-gate.2027-01-01T16-33.md` and `coverage-delta` cover the other files; the CI comparison of Pester and pytest is done in S9 |
| 10 | 1.2 Changed files meet the thresholds | PASS | `remediation-gate` for the hook (83 of 83 lines); `remediation-gate.2027-01-01T16-33.md` for `TaskTrialPlan.psm1`; `coverage-delta` for the other files |
| 11 | 1.2 New code coverage of at least 90 percent | PASS | `remediation-gate`, `remediation-gate.2027-01-01T16-33.md`, and `coverage-delta`: every line of the five new production files is covered |
| 12 | 1.2 Comprehensive coverage, positive and negative flows | PASS | The inventories have a row for each refusal, fallback, exit, and gate code. R-201 to R-208 and PF-201 test the two rules of the gate leg with accepted and declined text |
| 13 | 1.2 Edge cases | PASS | Every ASCII character, quoted and not quoted; U+200B after an option; a space at an end of a quoted path; a drive path; a path in the middle of an operand; an abbreviated npm option. The earlier limits for files, paths, and figures are unchanged |
| 14 | 1.2 Error handling | PASS | R-044, R-045, R-047, R-053, PF-006 |
| 15 | 1.2 Concurrency | PASS | Parallel use is in the instructions, not in the code; R-030, R-033, and R-080 cover the settlement after parallel executors |
| 16 | 1.2 State transitions | PASS | R-079 to R-082: open group, merged, fallback, and resumed |
| 17 | 1.3 Failure messages, Arrange-Act-Assert, intent | PASS | Assertions carry the case name or compare exact codes and text |
| 18 | 1.4 External dependencies, mocks, environment stability | PASS | No temporary file, worktree, or commit is created; gate tests mock each worktree and checkpoint read |
| 19 | 1.5 Policy audit requirement | PASS | This artifact; the independent re-review still has to run |
| 20 | 2.1 Objective, existing plans, documented plan | PASS | `issue.md`, `spec.md`, `user-story.md`, the research file, the plan, and the inputs and plan of both remediation cycles |
| 21 | 2.2 Simplicity | PASS | One expression on the raw text and one expression for path starts replace two readers, the masked-text check, and the operand splitting |
| 22 | 2.2 Reusability | PASS | The blast-radius, routing, parity, stage-timing, and review-finding modules and `ConvertTo-CommandLineToken` are reused. No second word reader was added |
| 23 | 2.2 Extensibility | PASS | Each rule is a function with named parameters that returns a decision object |
| 24 | 2.2 Separation of concerns | PASS | Input and output are in `Invoke-TaskTrial.ps1` only |
| 25 | 2.3 Cohesive modules and the 800-line limit | PASS | Largest changed file: the gate with 507 lines; largest new file: `TaskTrial.psm1` with 423 lines |
| 26 | 2.3 Public and internal parts, no circular dependency | PASS | Explicit `Export-ModuleMember`; the plan module is imported by the rule module and not the reverse |
| 27 | 2.4 Names, docstrings, comments | PASS | Each function has help; comments state reasons |
| 28 | 2.5 Toolchain in one clean pass | PASS | `remediation-gate`: one clean pass at the corrected commit. No step rewrote a file; queue timeouts ran no test |
| 29 | 2.6 Changes summarized, design explained, documents updated, next steps | PASS | Commit messages, the script help, the hook header, the spec section, the skill section, and the brief bullet. Next: the re-review and the pull request |
| 30 | 3A Python tooling, typing, error handling | PASS | 0 findings; the only Python change is a typed test |
| 31 | 3B PowerShell tooling | PASS | 0 findings in the folder scan and in the direct checks of 19 files |
| 32 | 3B PowerShell version | PASS | The repository rule requires PowerShell 7 or later; `-NoEnumerate` and `-DateKind` need that version |
| 33 | 3B Advanced functions, validation, global state, error handling | PASS | Typed parameters and `ValidateSet`; no global variable; the leg catches its errors and declines. Its two patterns are constants in script scope |
| 34 | 3B Approved verbs | PASS | Assert, ConvertFrom, ConvertTo, Format, Get, Invoke, Read, and Test |
| 35 | 3C Bash | N/A | No shell script changed |
| 36 | 3D JSON | PASS | `core.json` has one new entry; the manifest tests pass and the key order is unchanged |
| 37 | TypeScript tooling and types | PASS | 0 findings; the only TypeScript change is a test without `any` or a suppression |
| 38 | 4A Python unit tests | PASS | Parametrized pytest in `tests/scripts/dev_tools/` |
| 39 | 4B Pester framework, structure, naming, mocks | PASS | Pester through the launcher; test files mirror the script folders |
| 40 | 4B PoshQC command, no other runner | PASS | Every Pester run used `run-test-suite.sh pester` |
| 41 | 5 and 6 Coverage detail and execution metrics | PASS | `remediation-gate`, `remediation-gate.2027-01-01T16-33.md`, `coverage-delta`, and `final-tests` |
| 42 | 7 Code quality checks | PASS | `remediation-gate` and the three `final-static` artifacts |
| 43 | CI cross-check | N/A | No CI run exists for this head yet |
| 44 | 8 Gaps, exceptions, removed or skipped tests | PASS | No exception, and no test was removed or skipped. The deviations are listed below |
| 45 | 9 and 10 Summary and verdict | PASS | F1, F2, and F3 are corrected, and the finding of this self-review too. No open executor item except the two criteria that wait for the pull request |

## Selector `code-review-template`

| # | Item | Result | Evidence |
|---|---|---|---|
| 46 | Finding, info: an enforcement hook changed | PASS | The gate has one more allow leg. AC-14 stays open until the pull request body states it |
| 47 | Finding, info: a test suite outside the plan changed | PASS | `enforce-orchestration-preimplementation-gate.ReleaseAllowance.Tests.ps1` counts reads of the HEAD branch. It now mocks the new leg as not applicable; no assertion changed |
| 48 | Finding, info: file size | PASS | The gate is at 507 lines, above the 500-line guidance and below the 700-line advisory tier; it was at 504 lines before |
| 49 | Finding, info: paths with non-ASCII names | PASS | Git quotes such names in `diff --name-only`, so a declared file with such a name is reported as undeclared. The result is a fallback, which is the safe side |
| 50 | Python implementation audit | N/A | No Python production file changed |
| 51 | TypeScript implementation audit | N/A | No TypeScript production file changed |
| 52 | PowerShell implementation audit: what changed well | PASS | Refusal is the default: each unreadable input, unknown signal, and undeclared path gives a refusal or a fallback, and the gate leg reads only text of an allowlist |
| 53 | PowerShell implementation audit: interface and safety | PASS | `Settle` and `Report` have no writer; Git calls are read commands only (R-043) |
| 54 | PowerShell implementation audit: error handling | PASS | Process failures exit 1, invalid arguments exit 2, and refusals exit 3 with a code |
| 55 | C# implementation audit | N/A | No C# file changed |
| 56 | Test quality audit: artifacts, determinism, isolation, speed, diagnostics | PASS | `task-check` artifacts of each task, four fail-before proofs, three phase gates, three remediation gates, and `final-tests` |
| 57 | No secrets in code | PASS | The branch diff was read |
| 58 | No unsafe process or command construction | PASS | Git receives an argument array. Branch names from the checkpoint and the record are checked against a pattern that rejects a leading hyphen |
| 59 | Input validation at boundaries | PASS | R-002, R-022, R-034, R-046, R-047, and, for commands, R-101 to R-105, R-201 to R-208, and PF-201 |
| 60 | Explicit error handling | PASS | The only silent decline is the gate leg, which then keeps the earlier deny text (R-053) |
| 61 | Configuration and path handling | PASS | Paths are absolute. Command words are compared by their exact characters. A parent segment or an outside path is refused at each place of an operand where a path can start (R-202, R-205) |
| 62 | Research log | PASS | The research file below `research/`; no external source was needed during execution |
| 63 | Verdict | PASS | Ready for the independent re-review |

## Selector `feature-audit-template`

| # | Item | Result | Evidence |
|---|---|---|---|
| 64 | Scope, baseline, work mode, and requirement sources | PASS | Merge base `49e2fdcf9`, derived again from `origin/main` and `HEAD`; full-feature; `spec.md` and `user-story.md` |
| 65 | `AC-1`: Both trials are off by default. | PASS | `ac-reconciliation` |
| 66 | `AC-2`: A disabled run behaves as today. | PASS | `ac-reconciliation` |
| 67 | `AC-3`: Trial A refuses tasks that share a file, a generated output, or a dependency. | PASS | `ac-reconciliation` |
| 68 | `AC-4`: Trial A refuses a task that exceeds the production-file limit, counting bundle copies. | PASS | `ac-reconciliation` |
| 69 | `AC-5`: When one executor fails and the other succeeds, `Settle` lists the successful branch for merging and the failed task as a fallback. | PASS | `ac-reconciliation` |
| 70 | `AC-6`: A failed merge or an interruption falls back to sequential execution without losing committed work. | PASS | `ac-reconciliation`, rows R-107 to R-111: a task in both trials is checked off only after its merge |
| 71 | `AC-7`: Trial B is never used when a complexity floor signal applies. | PASS | `ac-reconciliation` |
| 72 | `AC-8`: Trial B accepts a routine task only when its resolved model is faster than the normal one. | PASS | `ac-reconciliation` |
| 73 | `AC-9`: The gate leg allows a Write, a `git -C` commit, and a launcher command in a listed trial worktree when every condition holds. | PASS | `ac-reconciliation` |
| 74 | `AC-10`: The gate leg keeps the deny when any condition fails. | PASS | `ac-reconciliation`, rows R-201 to R-206, PF-201, and R-210. An earlier pass of this cycle failed this row, because npm also reads `--prefi` and `-prefix` as `--prefix`. It was corrected and the phase restarted (`fail-before.self-review`) |
| 75 | `AC-11`: Each trial produces a comparison report with time, queue time, usage, conflicts, fallbacks, and rework. | PASS | `ac-reconciliation` |
| 76 | `AC-12`: The checkpoint validators accept a checkpoint with `task_trials`. | PASS | `ac-reconciliation` |
| 77 | `AC-13`: Mirrored files match their sources, and the new hook is in the pack manifest. | PASS | `ac-reconciliation` |
| 78 | `AC-14`: The pull request description states the preimplementation gate change. | N/A | Pending the pull request; unchecked |
| 79 | `AC-15`: Normal tasks before and between trials run from their own slice, and a trial starts only after every earlier task and phase gate is closed. | PASS | `ac-reconciliation` |
| 80 | User story 1: Without a kickoff line, neither trial runs and the run behaves as it does today. | PASS | `ac-reconciliation` |
| 81 | User story 2: Tasks that share a file, a generated output, or a dependency are not run in parallel. | PASS | `ac-reconciliation` |
| 82 | User story 3: After a merge conflict or a failed task, the work is completed in sequence and no committed work is lost. | PASS | `ac-reconciliation`, rows R-107 and R-111 |
| 83 | User story 4: A task with a complexity floor signal never runs on the faster model. | PASS | `ac-reconciliation` |
| 84 | User story 5: Each trial's report shows time, queue time, usage, conflicts, fallbacks, and rework, and marks missing figures as `not recorded`. | PASS | `ac-reconciliation` |
| 85 | User story 6: The pull request tells the owner that an enforcement hook changed, and why. | N/A | Pending the pull request; unchecked |
| 86 | Acceptance criteria check-off and status summary | PASS | `spec.md`: 14 of 15 checked; `user-story.md`: 5 of 6 checked |

## Required rows

| # | Item | Result | Evidence |
|---|---|---|---|
| 87 | Superseded statements | PASS | The repository text was searched for the name of the earlier reader, for the rule about angle brackets, and for the npm form. Updated: the attribution text, the operand sentence, and the npm row of the spec, and condition 4 and the dependency list of the hook header. Still correct: the brief bullet and the orchestrate skill, which state one simple command in one of four forms and one command for each call. Out of scope: the other hooks that call the earlier reader, and the records of earlier cycles |
| 88 | Multi-runtime edge values | PASS | The checkpoint key has the same value set in the Python, PowerShell, and TypeScript tolerance tests: a valid object, `null`, a string, and an object with non-boolean flags, in plain mode and under completion, each with a control. The gate and the command read the flags with the same rule: only JSON `true`, with a case-sensitive key |

## Deviations

From the second remediation plan:

- `Test-OrchestrationTaskTrialPath` has one check more than the plan names: white space at an end of a path. The shared path function trims it, and the shell does not.
- The plan keeps the npm rule for a later `--prefix` or `-C`. The self-review showed that it was incomplete, so npm now gets no option between the script name and `--`. Words after `--` belong to the script and are checked as operands only. Before, `--prefix` and `-C` were declined there too.
- The command function and its path function are shorter together, 71 lines instead of 72. The complete hook is not: it has 259 lines instead of 254, because the header states both rules. The Pre-Mortem expected a shorter file.
- The gate ran once more than planned because of the restart. `remediation-gate.2027-01-01T17-20.md` and `ac-reconciliation.2027-01-01T17-21.md` are records of the earlier pass.
- The Pester union has one suite more than the task checks: the discovery suite, which reads the changed test file.

From the earlier plans, unchanged:

- The ReleaseAllowance gate suite changed, as described in the code review rows. That plan does not list it.
- `TaskTrialPlan.psm1` imports the three blast-radius modules for `TaskTrial.psm1` as well, because separate imports would remove the earlier import of the extraction module. PF-002 tests the load.

## Observation without a change

The leg does not know which other options of `git commit` take a separate value. In `git commit --author -m <path outside W>`, it reads `-m` as the message option and does not check the path. A dry run of Git stopped with an error for this text. No form was found in which such a text writes outside W.
