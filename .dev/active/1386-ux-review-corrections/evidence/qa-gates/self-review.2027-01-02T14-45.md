# Self-review of remediation cycle 1 (issue #1386)

Timestamp: 2027-01-02T14-45
Head: 32fc29bd21a14e857334c73527b510d04be50983 (the executable files equal those of the final gates; later commits change the feature folder only)
Scope: branch diff from the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD` (6d4355ccad512488bfb8745d783ce4eb06350b5b) to `HEAD`, with the changes of cycle 1 read in full
Command: `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and a review of the diff
EXIT_CODE: 0
Restart reason: none
Trigger files: none
Output Summary: no FAIL row in the three templates. The six Windows-sensitive points were checked by reading and by the named tests; no test ran on Windows.

## Policy audit (`template`)

| Section | Item | Result | Evidence |
| --- | --- | --- | --- |
| 1.1 | Independence | PASS | Each new test builds its own in-memory state. The suites pass in parallel shards. |
| 1.1 | Isolation | PASS | The name rule, the working-directory rule, the policy switch, the entry decision, and the recorder each have their own tests. |
| 1.1 | Fast Execution | PASS | The phase-gate union of 37 files ran with 0 failures in under three minutes. |
| 1.1 | Determinism | PASS | State, profile, worktree listing, temporary root, head branch, and checkpoints are injected. |
| 1.1 | Readability & Maintainability | PASS | Row names state the form and the state. |
| 1.2 | Baseline Coverage Documented | PASS | `reused-baseline.2027-01-02T14-16.md`, with the path check of each source. |
| 1.2 | No Coverage Regression | PASS | `coverage-and-scope.2027-01-02T14-45.md`: no file and no repository figure drops. |
| 1.2 | Changed Files Meet Thresholds | PASS | Entry files: 96.39 percent (Claude) and 94.74 percent (Codex). The lowest figure of a changed file of the branch is 93.06 percent. |
| 1.2 | New Code Coverage ≥90% | PASS | Cycle 1: 24 of 24 added executable lines are covered. Branch: 53 of 53. |
| 1.2 | Comprehensive Coverage | PASS | Each requirement of the inventory has a passing test or a named record. |
| 1.2 | Positive Flows | PASS | AC-1 valid receipt; AC-2 four commands on both runtimes. |
| 1.2 | Negative Flows | PASS | AC-1 wrong agent, profile, model; AC-3 and AC-4 refusals. |
| 1.2 | Edge Cases | PASS | Empty and blank working directory, empty and short store root, trailing and mixed separators, `.` and `..` segments, a blank in the profile path, a folder of the same name elsewhere. |
| 1.2 | Error Handling | PASS | Unreadable and malformed state, profile, and checkpoint; exception of the gate evaluation. |
| 1.2 | Concurrency | N/A | The hooks handle one call and share no state. |
| 1.2 | State Transitions | PASS | Each gate in each recorded status while the other three are approved. |
| 1.3 | Clear Failure Messages | PASS | The gate rows pass the decision reason with `-Because`. |
| 1.3 | Arrange-Act-Assert Pattern | PASS | The parts are separated by blank lines. |
| 1.3 | Document Intent | PASS | Each new test file has a help block. |
| 1.4 | Avoid External Dependencies | PASS | No process, no network call, and no temporary file. |
| 1.4 | Use Mocks/Stubs | PASS | Mocks stand at the seams of the hooks and of the adapter only. |
| 1.4 | Environment Stability | PASS | The temporary root and the user profile are fixture values. See the Windows section. |
| 1.5 | Pre-submission Review | PASS | This file. The second independent review follows. |
| 2.1 | Clarify the objective | PASS | `spec.md`, `issue.md`. |
| 2.1 | Read existing change plans | PASS | The remediation inputs and the audits of the first review. |
| 2.1 | Document the plan | PASS | `plan.2027-01-02T07-21.md` and `remediation-plan.2027-01-02T14-08.md`. |
| 2.2 | Simplicity first | PASS | The cycle adds one pure function and extends one condition. |
| 2.2 | Reusability | PASS | The store rule reuses the existing path text function and deny path. |
| 2.2 | Extensibility | PASS | The switch has a default that keeps the refusal. |
| 2.2 | Separation of concerns | PASS | The entry files read the state; the policy file decides. |
| 2.3 | Cohesive modules | PASS | The rule stands beside the existing store operand rule. |
| 2.3 | At or below the 800-line hard limit | PASS | The largest file of the cycle is the Codex entry file with 468 lines. |
| 2.3 | Public vs internal | PASS | The names carry the entry prefix of their file. |
| 2.3 | No circular dependencies | PASS | No import was added. |
| 2.4 | Descriptive names | PASS | `EveryGateApproved`, `Test-UxWriteBoundaryEntryStoreNamed`, `Test-UxWriteBoundaryEntryStoreCwd`. |
| 2.4 | Docs/docstrings | PASS | The help blocks state both store rules, the full scope of the cost, and the limits. |
| 2.4 | Comment why, not what | PASS | The comment above the store condition names both reasons and the issue. |
| 2.5 | 1. Formatting | PASS | `final-qc-static-powershell.2027-01-02T14-45.md`. |
| 2.5 | 2. Linting | PASS | 0 findings. |
| 2.5 | 3. Type checking | N/A | PowerShell only. |
| 2.5 | 4. Testing | PASS | Pester 46125, pytest 18129, and Jest 7940 passed; 0 failed. |
| 2.5 | Full toolchain loop | PASS | One clean pass without a restart. |
| 2.5 | Explicit reporting | PASS | Each artifact names its command and exit code. |
| 2.6 | Summarize changes | PASS | Commit messages and this folder. |
| 2.6 | Design choices explained | PASS | The remediation plan, the spec, and the help blocks. |
| 2.6 | Update supporting documents | PASS | User guide, two skills, runbook, adapter help. |
| 2.6 | Provide next steps | PASS | `open-items-1327` holds two open items for the epic parent. |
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
| 3B.4 | Rerun loop if needed | PASS | No step failed or changed a file. |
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
| 5 | Coverage detail | PASS | `coverage-and-scope.2027-01-02T14-45.md`. |
| 6 | Execution metrics | PASS | Pester 433 s, pytest 46 s, Jest 8 s. |
| 7 | Code quality checks | PASS | See sections 2.5 and 3B. |
| CI Cross-check | Claimed CI outcomes | N/A | No CI result is claimed. CI runs on the integration pull request. |
| 8 | Gaps and exceptions | PASS | The gaps are listed in the last section. |
| 8 | Removed or skipped tests | PASS | None removed; the 13, 7, and 1 skipped tests are those of the baselines. |
| Summary | Temporary scripts deleted | PASS | Helper scripts are in `SCRATCH`, outside the repository; none is committed. |
| Summary | Ongoing tooling scripts tested | N/A | No tool was added. |
| Plan contract | Superseded statements | PASS | See the section of this name. |
| Plan contract | Multi-runtime edge values | N/A | The rule is implemented in PowerShell only. Its two runtime copies hold one function text, which a test proves, and both test files hold the same rows (null-equivalent empty text, blank, letter case, and mixed separators). |

## Code review (`code-review-template`)

| Item | Result | Evidence |
| --- | --- | --- |
| Findings table | PASS | F1 is corrected in code. F2 and F4 are corrected in the texts. F3 is recorded for the epic parent. F5 and F6 need no change in this item. |
| Python, TypeScript, and C# implementation | N/A | No file of these languages changed. |
| PowerShell: API and safety | PASS | The new switch defaults to the refusal, and both callers pass a value in each call. |
| PowerShell: error handling | PASS | Each unreadable or unknown state keeps the refusal. |
| Test quality: determinism, isolation, speed, diagnostics | PASS | See sections 1.1 and 1.3. |
| No secrets in code | PASS | The leak scan reports 0 failures. No receipt and no credential is read or committed; every receipt and observation in a test is a synthetic fixture. |
| No unsafe subprocess or command construction | PASS | No process start was added. The name of the store folder is escaped before it enters the pattern. |
| Input validation at boundaries | PASS | Empty values and a store root with fewer than two segments give false; a missing or blank `cwd` is replaced with the session root. |
| Error handling remains explicit | PASS | No catch was added. |
| Configuration and path handling is safe | PASS | No configuration, permission, or gate file changed. |

## Feature audit (`feature-audit-template`)

| Criterion | Result | Evidence |
| --- | --- | --- |
| AC-1 | PASS | `record-subagent-routing-attestation.UxState.Tests.ps1`, 9 tests; `codex-routing-hooks.2027-01-02T13-14.md` |
| AC-2 | PASS | `AC-2 does not refuse <Form> with four gates approved`, 8 tests |
| AC-3 | PASS | `AC-3 refuses <Form> when <StateCase>`, 52 tests; the policy rows, 16 tests; `passes EveryGateApproved <Expected> explicitly for <StateCase>`, 18 tests |
| AC-4 | PASS | `AC-4 refuses <Form> as a store write <StateCase>`, 110 tests; `AC-4 refuses <Form> from <Place> as a store write <StateCase>`, 98 tests; written forms 8; missing and blank `cwd` 4; not refused 10; kept results 24; `decides the working directory <Form> as a store folder <Expected>`, 38 tests; near misses 6; plain reads 6; name rule 30 |
| AC-5 | PASS | `AC-5 states <Item> in the help block of <Path>`, 64 tests; `AC-5 states <Item> in the user guide`, 8 tests; `issue.md`; AC-36 of #1327 |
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
| AC-36 in the specification of #1327 | updated before this cycle with the confirmation of the repository owner. It refers to the limits in the spec of #1386 and in the user guide, which stays correct. Its open point is in `open-items-1327`. |
| Help, user guide, and spec: the store rule depends on the names in the command text only | updated; the working-directory rule is stated in every copy |
| Help, user guide, and spec: the accepted cost for a text that only reads the store | kept word for word; the next sentences state the full scope |
| Policy help: the receipt store stays denied in every state | still correct |
| `user-story.md` of #1327: a target that cannot be derived is denied while a run is active | out of scope: not confirmed by the repository owner; recorded in `open-items-1327` |
| Reader files `ux-write-boundary-command*.ps1`: "On a modelled write command such an operand is denied while a run is active" | out of scope: #1385 owns these files. Note to #1385: the sentence is incomplete, because it does not name the four-gate exception. A change of the records or words of the reader must also run both ApprovedGates test files. |

## Windows-Sensitive Points

These points were checked by text rows and by reading, and not on a Windows host.

| Point | Checked | Result |
| --- | --- | --- |
| Path separators | The working directory and the store root pass through `Resolve-UxWriteBoundaryPathText`, which reads each backslash as a separator. Tests: a trailing backslash, mixed separators, the store written with backslashes. No path helper of the operating system is used. | PASS |
| Line endings | No changed file holds CRLF, and `.gitattributes` sets `eol=lf`. The new function reads no file text. | PASS |
| File modes | Every changed and new file has the mode 100644. No test reads a mode. | PASS |
| Letter case | The comparison is ordinal, as each path comparison of the boundary is. On a file system that ignores case, a working directory in another letter case is not recognized. The help, the user guide, and the spec state this. Test: `in another letter case`. | PASS |
| Drive letters | A path with a drive letter and backslashes is recognized. A drive letter in another letter case is not, which the texts state. Tests: `with a drive letter and backslashes`, `with the drive letter in another letter case`. | PASS |
| Quoting | The working directory comes from the envelope and not from the command text, so no quoting applies. A blank in the profile path has a test. Quoted operands such as `"$PWD"` and `"G4.$ID.json"` have rows. | PASS |

## Gaps and Observations

- No live Codex agent start, no live Penpot check, and no `.gitattributes` effect was tested. The texts say so for the last two.
- CI has not run, the Windows jobs included.
- A symbolic link to the store folder as the working directory is not resolved, because the comparison is textual. The texts state that the working directory is compared as text.
- When the store root cannot be derived, both store rules give false (finding F5). This did not change.
- Observation of the second self-review, unchanged: a text such as `"$H"x.drm-harness/y` is refused, although it names another folder. The rule errs toward the refusal.
