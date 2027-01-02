# Self-review, second pass (issue #1386)

Timestamp: 2027-01-02T14-01
Head: 4ca7826fba6033f44a093c138871af282a39e29b (the executable files equal those of the final gates; later commits change the feature folder only)
Scope: diff from the scope base 6d4355ccad512488bfb8745d783ce4eb06350b5b to `HEAD`
Command: `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and a review of the diff
EXIT_CODE: 0
Restart reason: correction of [P1-T4] and of the texts of [P1-T5] and [P1-T7] after the check before the review
Trigger files: both `enforce-ux-write-boundary.ps1` files and their bundle copies, both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1` files, `ux-review-corrections-text-contract.Tests.ps1`, `docs/ux-gated-workflow.md`
Output Summary: no FAIL row in the three templates. The six Windows-sensitive points were checked by reading and by the named tests; no test ran on Windows.

## Policy audit (`template`)

| Section | Item | Result | Evidence |
| --- | --- | --- | --- |
| 1.1 | Independence | PASS | Each new test builds its own in-memory state. The suites pass in parallel shards. |
| 1.1 | Isolation | PASS | The name rule, the policy switch, the entry decision, and the recorder each have their own tests. |
| 1.1 | Fast Execution | PASS | The phase-gate union of 70 files ran in 118 seconds. |
| 1.1 | Determinism | PASS | State, profile, worktree listing, temporary root, head branch, and checkpoints are injected. |
| 1.1 | Readability & Maintainability | PASS | Row names state the form and the state. |
| 1.2 | Baseline Coverage Documented | PASS | `pester.2027-01-02T13-11.md`; the #1330 references for pytest and Jest. |
| 1.2 | No Coverage Regression | PASS | `coverage-and-ac.2027-01-02T14-01.md`: no file and no repository figure drops. |
| 1.2 | Changed Files Meet Thresholds | PASS | The lowest figure of a changed file is 93.06 percent. |
| 1.2 | New Code Coverage ≥90% | PASS | 33 of 33 added executable lines are covered. |
| 1.2 | Comprehensive Coverage | PASS | Each requirement of the inventory has a passing test or a named record. |
| 1.2 | Positive Flows | PASS | AC-1 valid receipt; AC-2 four commands on both runtimes. |
| 1.2 | Negative Flows | PASS | AC-1 wrong agent, profile, model; AC-3 and AC-4 refusals. |
| 1.2 | Edge Cases | PASS | Empty gate table, empty store root, split names, escaped characters, a name directly after a variable, near misses. |
| 1.2 | Error Handling | PASS | Unreadable and malformed state, profile, and checkpoint; exception of the gate evaluation. |
| 1.2 | Concurrency | N/A | The hooks handle one call and share no state. |
| 1.2 | State Transitions | PASS | Each gate in each recorded status while the other three are approved. |
| 1.3 | Clear Failure Messages | PASS | The gate rows pass the decision reason with `-Because`. |
| 1.3 | Arrange-Act-Assert Pattern | PASS | The parts are separated by blank lines. |
| 1.3 | Document Intent | PASS | Each new test file has a help block. |
| 1.4 | Avoid External Dependencies | PASS | No process, no network call, and no temporary file. |
| 1.4 | Use Mocks/Stubs | PASS | Mocks stand at the seams of the hooks and of the adapter only. |
| 1.4 | Environment Stability | PASS | The temporary root and the user profile are fixture values. See the Windows section. |
| 1.5 | Pre-submission Review | PASS | This file. An independent review follows. |
| 2.1 | Clarify the objective | PASS | `spec.md`, `issue.md`. |
| 2.1 | Read existing change plans | PASS | The research file of this item and the specification of #1327. |
| 2.1 | Document the plan | PASS | `plan.2027-01-02T07-21.md`. |
| 2.2 | Simplicity first | PASS | One list entry, one switch, one pure function, and one added target. |
| 2.2 | Reusability | PASS | The store rule reuses the existing path text function and deny path. |
| 2.2 | Extensibility | PASS | The switch has a default that keeps the refusal. |
| 2.2 | Separation of concerns | PASS | The entry files read the state; the policy file decides. |
| 2.3 | Cohesive modules | PASS | The rule stands beside the existing store operand rule. |
| 2.3 | At or below the 800-line hard limit | PASS | The largest changed script file has 519 lines and no added line; the largest changed production file has 482. |
| 2.3 | Public vs internal | PASS | The names carry the entry prefix of their file. |
| 2.3 | No circular dependencies | PASS | No import was added. |
| 2.4 | Descriptive names | PASS | `EveryGateApproved`, `Test-UxWriteBoundaryEntryStoreNamed`. |
| 2.4 | Docs/docstrings | PASS | The help blocks state the rule, the cost, and the limits. |
| 2.4 | Comment why, not what | PASS | The two added comments state the reason and the issue. |
| 2.5 | 1. Formatting | PASS | `final-qc-static-powershell.2027-01-02T13-49.md`. |
| 2.5 | 2. Linting | PASS | 0 findings. |
| 2.5 | 3. Type checking | N/A | PowerShell only. |
| 2.5 | 4. Testing | PASS | Pester 45920, pytest 18129, and Jest 7940 passed; 0 failed. |
| 2.5 | Full toolchain loop | PASS | The loop was run again from [P2-T1] after the correction of [P1-T4]; the second pass is clean in all steps. Its commits change the feature folder only. |
| 2.5 | Explicit reporting | PASS | Each artifact names its command and exit code. |
| 2.6 | Summarize changes | PASS | Commit messages and this folder. |
| 2.6 | Design choices explained | PASS | `plan.2027-01-02T07-21.md` and the help blocks. |
| 2.6 | Update supporting documents | PASS | User guide, two skills, runbook, adapter help. |
| 2.6 | Provide next steps | PASS | The plan holds the note for #1385. |
| 3A | Python code rows (3A.1 to 3A.3) | N/A | No Python file changed. |
| 3B.1 | Formatting with Invoke-Formatter | PASS | 0 files differ. |
| 3B.1 | Linting with PSScriptAnalyzer | PASS | 0 findings. |
| 3B.1 | Fix all findings | PASS | None is open. One suppression in a new test fixture states its justification. |
| 3B.1 | PowerShell 5.1 & 7.6+ compatible | N/A | The repository requires PowerShell 7 or later. |
| 3B.2 | Advanced functions | PASS | The new function declares `CmdletBinding` and `OutputType`. |
| 3B.2 | Parameter validation | PASS | Null and empty text are allowed on purpose and give false. |
| 3B.2 | Avoid global state | PASS | No production global. One test resets `LASTEXITCODE` after each case. |
| 3B.2 | Error handling | PASS | An exception leads to the refusal, with the switch given as false. |
| 3B.3 | Cohesive and at or below the 800-line hard limit | PASS | See section 2.3. |
| 3B.3 | Approved verbs | PASS | `Test-`; no analyzer finding. |
| 3B.3 | Comment why | PASS | See section 2.4. |
| 3B.4 | Step 1: Format | PASS | Exit 0, no file rewritten. |
| 3B.4 | Step 2: Analyze | PASS | Exit 0. |
| 3B.4 | Step 3: Type check | N/A | Not applicable for PowerShell. |
| 3B.4 | Step 4: Test | PASS | Exit 0. |
| 3B.4 | Rerun loop if needed | PASS | The correction of [P1-T4] restarted the loop from the format step. No step of the second pass failed or changed a file. |
| 3C | Bash rows (3C.1 and 3C.2) | N/A | No Bash file changed. |
| 3D | JSON rows (3D.1 and 3D.2) | N/A | No JSON file changed. |
| 4A | Python test rows (4A.1 to 4A.4) | N/A | No Python file changed. |
| 4B.1 | Use Pester v6.x | PASS | Data rows, `BeforeDiscovery`, and module mocks. |
| 4B.1 | Use PoshQC Configuration | PASS | `Invoke-PoshQCParallelTest` through the launcher. |
| 4B.1 | PowerShell 5.1 & 7.6+ Compatible | N/A | PowerShell 7 or later only. |
| 4B.2 | Focused Unit Tests | PASS | See section 1.1. |
| 4B.2 | Test Behavior Over Implementation | PASS | Tests assert decisions and codes. One test asserts the passed switch, as R-022 requires. The text contract tests assert required statements. |
| 4B.2 | Mocking Used Sparingly | PASS | The gate test needs its inputs from memory; the decision code is real. |
| 4B.2 | Organization | PASS | The new files mirror the source tree. |
| 4B.3 | File Naming | PASS | `*.Tests.ps1`. |
| 4B.3 | Describe/Context/It Structure | PASS | Used in each file. |
| 4B.3 | Logical Grouping | PASS | New cases stand in new files, except one policy context. |
| 4B.3 | Docstrings/Comments | PASS | Present. |
| 4B.4 | Use PoshQCTest Command | PASS | Through the launcher. |
| 4B.4 | No Alternative Test Runners | PASS | Every suite ran through the launcher. |
| 5 | Coverage detail | PASS | `coverage-and-ac.2027-01-02T14-01.md`. |
| 6 | Execution metrics | PASS | Pester 432 s, pytest 134 s, Jest 32 s. |
| 7 | Code quality checks | PASS | See sections 2.5 and 3B. |
| CI Cross-check | Claimed CI outcomes | N/A | No CI result is claimed. CI runs on the integration pull request. |
| 8 | Gaps and exceptions | PASS | The gaps are listed in the last section. |
| 8 | Removed or skipped tests | PASS | None removed; the 13, 7, and 1 skipped tests are those of the baselines. |
| Summary | Temporary scripts deleted | PASS | Helper scripts are in `SCRATCH`, outside the repository; none is committed. |
| Summary | Ongoing tooling scripts tested | N/A | No tool was added. |
| Plan contract | Superseded statements | PASS | See the section of this name. |
| Plan contract | Multi-runtime edge values | N/A | The rule is implemented in PowerShell only. Its two runtime copies hold one function text, which a test proves. |

## Code review (`code-review-template`)

| Item | Result | Evidence |
| --- | --- | --- |
| Findings table | PASS | No open finding. The two observations of the first self-review are resolved; one new observation is in the last section. |
| Python, TypeScript, and C# implementation | N/A | No file of these languages changed. |
| PowerShell: API and safety | PASS | The new switch defaults to the refusal, and both callers pass a value in each call. |
| PowerShell: error handling | PASS | Each unreadable or unknown state keeps the refusal. |
| Test quality: determinism, isolation, speed, diagnostics | PASS | See sections 1.1 and 1.3. |
| No secrets in code | PASS | The leak scan reports 0 failures. No receipt and no credential is read or committed; every receipt and observation in a test is a synthetic fixture. |
| No unsafe subprocess or command construction | PASS | No process start was added. The name of the store folder is escaped before it enters the pattern. |
| Input validation at boundaries | PASS | The command text may be null or empty; a store root with fewer than two segments gives false. |
| Error handling remains explicit | PASS | No catch was added. |
| Configuration and path handling is safe | PASS | No configuration, permission, or gate file changed. |

## Feature audit (`feature-audit-template`)

| Criterion | Result | Evidence |
| --- | --- | --- |
| AC-1 | PASS | `record-subagent-routing-attestation.UxState.Tests.ps1`, 9 tests; `codex-routing-hooks.2027-01-02T13-14.md` |
| AC-2 | PASS | `AC-2 does not refuse <Form> with four gates approved`, 8 tests |
| AC-3 | PASS | `AC-3 refuses <Form> when <StateCase>`, 52 tests; the policy rows, 16 tests; `passes EveryGateApproved <Expected> explicitly for <StateCase>`, 18 tests |
| AC-4 | PASS | `AC-4 refuses <Form> as a store write <StateCase>`, 110 tests; near misses 6; plain reads 6; name rule 30 |
| AC-5 | PASS | `AC-5 states <Item> in the help block of <Path>`, 48 tests; `AC-5 states <Item> in the user guide`, 4 tests; `issue.md` |
| AC-6 | PASS | 8 admitted and 9 refused rows; `AC-6 states <Item> of the input-file form in <Path>`, 80 tests |
| AC-7 | PASS | `AC-7 states the Codex profile rule in <Path>`, 4 tests |
| AC-8 | PASS | `AC-8 states <Item> in the user guide`, 4 tests |

## Superseded statements

| Statement | Result |
| --- | --- |
| Help of the two entry files and of the policy file: a hidden target is denied while a run is active | updated in every copy |
| User guide: the boundary acts only while a run is active | updated; the store rule is named as the exception |
| `ux-orchestrate`, Bash form: the boundary denies an unresolvable text with an output operator | updated in every copy |
| `ux-orchestrate`, Codex profile rule | updated in both Codex copies and in the generated Claude copies |
| `ux-orchestrate`, enforcement summary: preview before G3, production before G4 | still correct |
| `execution-environment`, UX write boundary (#1327): inert without a run, and a store write is denied at all times | still correct |
| Recorder help: three state files | updated; the order and the precedence are stated |
| `ux-design`, adapter help, and runbook: input-file form | updated in every copy |
| Help of both entry files and the spec: the name matches as a whole path segment | updated; the match directly after a variable is stated |
| Help of both entry files, user guide, and spec: limits of the name rule | updated; the letter-case limit is stated |
| Plan, [P1-T4]: no letter or digit directly before the name | out of scope: the plan text of a completed task is not edited. The spec and the task check of the correction state the added form. |
| AC-36 in the specification of #1327 | out of scope: the text is not edited, by the decision of the parent. The exception (MS-12) is stated in the help blocks, the user guide, and `issue.md`. |
| Reader files `ux-write-boundary-command*.ps1`: "On a modelled write command such an operand is denied while a run is active" | out of scope: #1385 owns these files. Note to #1385: the sentence is incomplete, because it does not name the four-gate exception. A change of the records or words of the reader must also run both ApprovedGates test files. |

## Windows-Sensitive Points

| Point | Checked | Result |
| --- | --- | --- |
| Path separators | The name rule reads each backslash as a separator and as an escape. Test: `decides a path with backslashes as store named True`. The state paths of the recorder are joined with `Join-Path`. | PASS |
| Line endings | A line continuation is removed with an optional carriage return before the line feed. No changed file holds CRLF, and `.gitattributes` sets `eol=lf`. The destination rule `.dev/ux/** -text` is documented as not tested. | PASS |
| File modes | Every changed and new file has the mode 100644. No test reads a mode. | PASS |
| Letter case | The name rule compares with case, as each existing path comparison of the boundary does. On a file system that ignores case, a name in other letter case is not recognized. This is the existing behavior of the store path rule. The help of both entry files, the user guide, and the spec state this limit. Text contract rows check the help and the user guide. | PASS |
| Drive letters | The name rule uses the last two segments of the store root only, so a drive letter has no effect. The AC-6 fixture has a temporary root without a drive letter; the gate compares it as text, and the adapter part normalizes both sides with `GetFullPath`. | PASS |
| Quoting | Single and double quotes are removed before the comparison. Tests: `a quoted name`, `a name split by quotes`, `a name directly after a quoted variable`. The Bash form of `ux-orchestrate` is unchanged. | PASS |

## Gaps and Observations

- No live Codex agent start, no live Penpot check, and no `.gitattributes` effect was tested. The texts say so for the last two.
- CI has not run, the Windows jobs included.
- Resolved: the letter-case limit, observation 1 of the first self-review, is now stated in the help, the user guide, and the spec.
- Resolved: a store folder name directly after a variable, observation 2 of the first self-review, is now recognized.
- Observation: the quotes are removed before the comparison, so a text such as `"$H"x.drm-harness/y` reads as a variable reference followed by the name and is refused, although it names another folder. The rule errs toward the refusal, and only for a text that also holds a hidden target.
