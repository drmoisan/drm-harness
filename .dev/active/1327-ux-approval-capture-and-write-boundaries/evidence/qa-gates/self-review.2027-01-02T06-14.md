# Self-review of remediation cycle 4 against the policy-audit, code-review, and feature-audit templates (issue #1327, [P3-T8])

Timestamp: 2027-01-02T06-14
Command: `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template` (each resolved; no copy written); `git diff` of `HEAD` against the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD`; the read-only searches named in the rows
EXIT_CODE: 0
Output Summary: every checklist item of the three templates has one row below with PASS or N/A; there is no FAIL row. The two mandatory rows are recorded: `Superseded statements` is PASS and `Multi-runtime edge values` is N/A. Rows cite the evidence of this cycle; the final QA pass of this cycle ran every suite in full on the tree that goes to review. No template path is recorded here; the templates were read through the selectors only. Eight points are listed for the reviewer under `Findings for review`.

Scope of the branch diff: 103 files outside `.dev/` against the scope base 001d7bb03. The cycle changed 30 of them: the parser file `ux-write-boundary-command.ps1` and the new file `ux-write-boundary-command-structure.ps1` (four byte-identical copies each), the entry hook `enforce-ux-write-boundary.ps1` (two trees, each with its bundle copy), the `execution-environment` skill brief (four copies), one added line in each of the two `core.json` manifests, and eleven test files (two of them new). `ux-write-boundary-command-scan.ps1`, `hook-command-scanner.ps1`, `hook-command-heredoc.ps1`, and the policy file are not edited.

## Mandatory rows

| Row | Status | Evidence |
| --- | --- | --- |
| Superseded statements | PASS | The cycle supersedes these statements: a modelled command in a quoted substitution or in an expanded heredoc body is read exactly as a command text of its own; a body without its closer is the only fail-closed text; the twins are three files. Sources named by the plan: the `Text entry` paragraph of the help block of the parser file was rewritten in place and no longer states the body read; the help block of the structure file states the plain forms, the shape, and rules Q and S; the brief names four twin files in its four copies; the DD-8 paragraph `Plain forms of the Bash reader` and the inventory rows were added to `spec.md`; the plan is the source of the new wording. Search of the repository outside `.dev`, `artifacts`, and `node_modules` for "command text of its own", "body is then read", and "read as a command text": no match in a file that the cycle may edit. The parameter name `AfterDirectoryChange` remains only on `Resolve-UxWriteBoundaryCommandOperand`, where it is still used. One statement outside the plan's list is reported under `Findings for review` (the help block of the scan file, which the plan does not edit). |
| Multi-runtime edge values | N/A | The rule is implemented in PowerShell only. The same byte-identical files serve the Claude and the Codex hook; no Python or TypeScript implementation of the rules exists. |

## Findings for review

| Severity | File | Finding | Note |
| --- | --- | --- | --- |
| Minor | `.claude/hooks/ux-write-boundary-command-scan.ps1` (four copies) | The help block of the scan file still says that the caller reads a returned body "as a command text of its own" and reads a body without its closer fail closed. After this cycle the caller treats any returned body as a disagreement and reads the whole text fail closed. | The plan states that the scan file is not edited in this cycle and that its body reading is left for a later change; the sentence is therefore left as it is and reported here. The functions it describes are unchanged and still asserted by the scan suite. |
| Info | refusal-rate measurement | Of the ordinary classes, 79 commands are newly refused while a run is active: read 39 of 4546 (0.86%), test 38 of 1243 (3.06%), git 2 of 2094 (0.10%). The test class is above the 2 percent mark of P2-T6. Its commonest label is `dollar` (22 of 38), which is not one of the two candidate forms, so no plain form was added, as the plan states. | `evidence/other/refusal-rate.2027-01-02T05-39.md`. Each of the 79 holds a modelled write word or an output operator in a blind text. The owner may wish to weigh a further plain form for `$` forms in double-quoted spans; none was added here. |
| Info | refusal-rate measurement | The first after run counted one refused command as read-only. Its record was for a modelled word written in upper case: the reader compares modelled command names without regard to letter case (a lookup in a PowerShell hashtable), before and after this cycle. The count of the measurement was aligned with the reader's comparison and is 0. | The behavior of the reader was not changed. On a file system that ignores case the upper-case name runs the same program. |
| Info | `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` | The Phase 1 gate restarted once: the P1-T1 form of this file held two cases with the name `returns the stated result for <Form>`, which `test-name-uniqueness.Tests.ps1` reports. The three changed stated rows were put back into the one case with the key `Only`. | `phase-gate.P1.2027-01-02T05-24.md`. No expected result changed. |
| Info | `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1` | The fragment `unterminated-double-quote` has no `around` row: a second copy of the fragment closes the span, and the text is then plain. The flag `Once` states this in the function help. | A small difference from "each fragment in the positions before, around, and beside"; the `before` and `beside` rows exist. |
| Info | `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 519 lines, above the 500-line guidance tier and below the 700-line advisory tier. | No gate applies. A later change to the file should split it first. |
| Info | `.claude/hooks/ux-write-boundary-command.ps1` | 498 lines, 2 below the bound that the parity suite asserts. Help text and three loops were compacted to keep the file below 500 lines. | A later change needs a split first; the structure reader (339 lines) already holds the new code. |
| Info | plain forms | A `$( )` substitution that stands as the command word stays a plain form, as item 7 states (`$(` is exempt from the command-word rule); its body is read exactly. The Bash comparison covers one text per plain wrapper on Bash 5.2 only. | `plain-form-bash-parse.2027-01-02T05-33.md` states what the comparison does not cover. |

## Policy audit template

### 1. General unit test policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Independence | PASS | The new cases call pure functions with in-memory text; the full run used 4 worker processes with 0 failures. |
| Isolation | PASS | One behavior per `It`; each `-ForEach` row carries one command text; the inventory maps each rule to a named case. |
| Fast execution | PASS | The full Pester run (43379 tests) took 675 s wall-clock with coverage; the structure, plain-forms, and probe-table suites run inside one shard each. |
| Determinism | PASS | No clock, randomness, sleep, file, or environment read in the new cases; the generated rows are built from fixed lists. |
| Readability and maintainability | PASS | Case names state the form in words; `test-name-uniqueness.Tests.ps1` passes (5 cases). |
| Baseline coverage documented | PASS | `evidence/remediation-baseline/baseline-citation.2027-01-02T04-43.md`. |
| No coverage regression | PASS | `final-qc-comparison.2027-01-02T06-13.md`: no repo-wide drop in any suite and no per-file drop. |
| Changed files meet thresholds | PASS | Parser, scan, and structure file 100.00%; entry hooks 95.86% and 94.00%; threshold 85% line; no branch measurement for PowerShell. |
| New code coverage | PASS | The structure file is covered on 175 of 175 lines and the parser on 233 of 233 in both trees; every line added to the entry files is covered. |
| Comprehensive coverage | PASS | Each plain form and each excluded form has a structure case (R-001 to R-003), the generated rows cross each form with write and read-only commands on three paths (R-004, R-005), and rules Q and S have cases at the parser and at both hooks (R-006 to R-011, R-016, PF-001 to PF-006). |
| Positive flows | PASS | 2592 plain rows give the exact result; R-004. |
| Negative flows | PASS | 2721 excluded rows; the read-only rows give no record (R-005, R-011). |
| Edge cases | PASS | An ANSI-C string with an escaped apostrophe, a hash after an escaped blank, a subscript with a blank, a control character, a variable as the command word, a message heredoc whose body holds quote characters. |
| Error handling | PASS | A plain text on which the readings disagree is read fail closed (R-007); the entry files load the structure file under the existing dependency guard. |
| Concurrency | N/A | The functions are pure and hold no shared state. |
| State transitions | PASS | The hook cases run each fragment with no run and with a run (R-009, R-010). |
| Clear failure messages | PASS | The table cases print each differing row with its id, text, expected, and observed result; assertions carry `-Because`. |
| Arrange-Act-Assert pattern | PASS | Each new case is one call followed by its assertions. |
| Document intent | PASS | Each new file has a header that states what it holds; case names state the scenario. |
| Avoid external dependencies | PASS | No network, process, or file; the leak scan reports 0 failures. No test calls `bash`. |
| Use mocks/stubs | PASS | Three mocks in the plain-forms suite, each for one disagreement case of R-007 (the scanner, the lexical pass, and the structure reader), with the parameters of the mocked function. |
| Environment stability | PASS | The cases set no environment, location, or global state. |
| Pre-submission review | PASS | This file; the independent review follows. |

### 2. General code change policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Clarify the objective | PASS | Findings F16 to F20 of the fourth review and the design direction: read only listed plain forms exactly and every other text fail closed. |
| Read existing change plans | PASS | The remediation plan, `remediation-inputs.2027-01-02T00-30.md`, and the preflight records. |
| Document the plan | PASS | `remediation-plan.2027-01-02T03-04.md`, 22 tasks, each checked off with evidence and one commit. |
| Simplicity first | PASS | One structure reader decides plain or not; the body read of the parser was removed; the fail-closed read reuses the existing unit read with one switch. |
| Reusability | PASS | The shared scanner, the lexical pass, and the operand reader are reused unedited; the excluded-form list of the test helper feeds the parser and both hook suites. |
| Extensibility | PASS | A plain form is one item of the structure reader with one wrapper and one row; `-CommandText` and `-Segment` keep their signatures. |
| Separation of concerns | PASS | Structure in the structure file, target derivation in the parser file, both pure; the entry hooks keep the I/O and rule S. |
| Cohesive modules | PASS | The structure file holds the structure reader and the blind texts only. |
| At or below the 800-line hard limit | PASS | Largest changed file 519 lines (`coverage-delta.2027-01-02T05-54.md`). |
| Public vs internal | PASS | No exported name was removed; the private parameter `-AfterDirectoryChange` of the text entry was removed with the body read, and `-FailClosed` is stated as private in the help block. |
| No circular dependencies | PASS | The parser calls the structure file, the scan file, and the scanner; none references the parser. |
| Descriptive names | PASS | `Read-UxWriteBoundaryCommandStructure`, `ConvertTo-UxWriteBoundaryCommandBlindText`, `Get-UxWriteBoundaryCommandBlindTarget`, `Resolve-UxWriteBoundaryEntryStoreOperand`. |
| Docs/docstrings | PASS | The help blocks state the plain forms by label, the rules, the limits, and the uncovered classes (R-008 and the skill contract rows pass). |
| Comment why, not what | PASS | Comments name the rule that a branch implements (rule Q (a) to (c), rule S). |
| 1. Formatting | PASS | `final-qc-static-*.2027-01-02T05-57.md`: exit 0, nothing to format, in the three languages. |
| 2. Linting | PASS | 0 findings in 1285 PowerShell files and in the 19 changed files by path; `ruff` and `eslint` exit 0. |
| 3. Type checking | PASS | `pyright` 0 errors; `tsc` exit 0; not applicable for PowerShell. |
| 4. Testing | PASS | Full runs: Pester 43379 tests with 0 failures, pytest 17962 passed, Jest 7920 passed. No architecture command exists; the contract and generation checks exit 0; integration runs in CI. |
| Full toolchain loop | PASS | One clean pass of stages 1 to 6 on the tree of commit 1fa1f5665. |
| Explicit reporting | PASS | The gate, coverage, status, and final-QC records of this cycle. |
| Summarize changes | PASS | Commit subjects name the change and each message names its plan task. |
| Design choices explained | PASS | `### Plain forms`, `### Rule Q`, and `## Open Questions / Notes` of the plan, with the refusal cost measured in `refusal-rate.2027-01-02T05-39.md`. |
| Update supporting documents | PASS | Help blocks, the brief in four copies, the DD-8 paragraph, and the `spec.md` inventory (mandatory row). |
| Provide next steps | PASS | AC-59 to AC-62 and the last user-story criterion wait for integration CI; the reading of AC-35 and the findings above are for the reviewer and the owner. |

### 3A. Python code change policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Formatting with Black | PASS | 1096 files unchanged. The cycle changes no Python file. |
| Linting with Ruff | PASS | Exit 0. |
| Type checking with Pyright | PASS | 0 errors, 0 warnings. |
| Testing with Pytest | PASS | Full run: 17962 passed. |
| Strong typing | N/A | No Python file changed in the cycle. |
| Dataclasses for value objects | N/A | No Python file changed in the cycle. |
| Protocols/ABCs for interfaces | N/A | No Python file changed in the cycle. |
| Avoid utility classes | N/A | No Python file changed in the cycle. |
| Specific exceptions | N/A | No Python file changed in the cycle. |
| Logging over print | N/A | No Python file changed in the cycle. |
| Invariants at construction | N/A | No Python file changed in the cycle. |

### 3B. PowerShell code change policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Formatting with Invoke-Formatter | PASS | 0 files need format; the 19 cycle files were checked by path. |
| Linting with PSScriptAnalyzer | PASS | 0 findings in 1285 files and in the 19 files by path. |
| Fix all findings | PASS | No finding is open and no suppression attribute was added. One finding during development (`PSUseShouldProcessForStateChangingFunctions` on a test helper named with `New`) was resolved by the name `ConvertTo-UxBoundaryProbeRow`. |
| PowerShell 5.1 and 7.6+ compatible | N/A | The repository rule requires PowerShell 7+ only. Windows runs are part of the pending integration CI. |
| Advanced functions | PASS | Both functions of the structure file and the new functions of the parser and the entry files have `[CmdletBinding()]`. |
| Parameter validation | PASS | Parameters are typed and named; an empty text is allowed where the entry hook can pass it, and is handled. |
| Avoid global state | PASS | The structure file adds read-only script-scope tables (word lists and patterns), set once at load, in the form the parser file already uses; no mutable state was added. |
| Error handling | PASS | The one added `catch` is the guarded dot-source line of the structure file in the entry hooks, in the form of the line beside it, and records a dependency failure; text that cannot be read fails closed as unresolvable records. |
| Cohesive and at or below the 800-line hard limit | PASS | 498, 339, 366, and 386 lines. |
| Approved verbs | PASS | `Read`, `ConvertTo`, `Get`, `Resolve`; the analyzer reports no verb finding. |
| Comment why | PASS | See row `Comment why, not what`. |
| Step 1: Format | PASS | Exit 0. |
| Step 2: Analyze | PASS | Exit 0, 0 findings. |
| Step 3: Type check | N/A | Not applicable for PowerShell. |
| Step 4: Test | PASS | `phase-gate.P2.2027-01-02T05-53.md` and `pester-final.2027-01-02T06-09.md`. |
| Rerun loop if needed | PASS | The Phase 1 gate restarted once (see `Findings for review`); no step of the remediation gate or of the final QA pass failed or rewrote a file. |

### 3C. Bash script policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Formatting with shfmt | N/A | No Bash file changed. |
| Linting with shellcheck | N/A | No Bash file changed. |
| Testing with bats | N/A | No Bash file changed. |
| Portable shebang | N/A | No Bash file changed. |
| Error handling | N/A | No Bash file changed. |
| At or below the 800-line hard limit | N/A | No Bash file changed. |

### 3D. JSON configuration policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Formatting with jq | PASS | Each `core.json` gained one list line in the existing form; `prettier --check` of the extension exits 0. |
| Schema validation | PASS | The manifest closure and completeness tests of pytest and Jest pass. |
| Required $schema | N/A | The manifests carried none before the cycle and the cycle adds one list entry only. |
| Strict JSON only | PASS | The manifests are parsed by the passing tests. |
| Deterministic key order | PASS | No key was added; the entry stands beside the other twin files. |

### 4A. Python unit test policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Use Pytest | N/A | No Python test changed in the cycle. |
| Coverage expectation | N/A | No Python file changed in the cycle. |
| Focused unit tests | N/A | No Python test changed in the cycle. |
| Mocking sparingly | N/A | No Python test changed in the cycle. |
| Organization | N/A | No Python test changed in the cycle. |
| Naming conventions | N/A | No Python test changed in the cycle. |
| Docstrings/comments | N/A | No Python test changed in the cycle. |
| Use Pytest (toolchain) | PASS | Launcher `pytest` suite. |
| No alternative test runners | PASS | Only the launcher was used. |

### 4B. PowerShell unit test policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Use Pester v6.x | PASS | Pester 6 on the host; `It -ForEach` tables. |
| Use PoshQC configuration | PASS | `Invoke-PoshQCParallelTest` through the launcher `pester` suite for every task check, both gates, and the full run. |
| PowerShell 5.1 and 7.6+ compatible | N/A | PowerShell 7+ only, by repository rule. |
| Focused unit tests | PASS | See row `Isolation`. |
| Test behavior over implementation | PASS | The cases assert the structure fields, targets, records, and hook decisions; the help block cases read the source text by design (R-008). |
| Mocking used sparingly | PASS | Three mocks, for the disagreement cases of R-007 only. |
| Organization | PASS | The new test files are in `tests/scripts/claude-hooks`, which mirrors the hook folder. |
| File naming | PASS | `*.Tests.ps1`; the part file `ux-write-boundary-command.PlainForms.Tests.ps1` is named in the `spec.md` inventory under AC-57. |
| Describe/Context/It structure | PASS | One `Describe` per suite, run for each hook copy, with contexts per rule. |
| Logical grouping | PASS | Hook rows were added to the existing `AC-36` and `AC-38` tables and one new `Describe` for the texts outside the plain forms. |
| Docstrings/comments | PASS | Each new file has a header. |
| Use PoshQCTest command | PASS | Launcher `pester` suite only. |
| No alternative test runners | PASS | No other runner started a suite. The Bash comparison and the measurement start no suite. |

### Coverage evidence checklist and template sections 5 to 10

| Item | Status | Evidence |
| --- | --- | --- |
| TypeScript baseline coverage artifact | PASS | `evidence/baseline/jest-extension-baseline.2027-01-01T10-21.md`. |
| TypeScript post-change coverage artifact | PASS | `evidence/qa-gates/jest-extension-final.2027-01-02T06-12.md`. |
| PowerShell baseline coverage artifact | PASS | `evidence/baseline/pester-baseline.2027-01-01T10-21.md`, cited by the baseline citation of this cycle. |
| PowerShell post-change coverage artifact | PASS | `coverage-delta.2027-01-02T05-54.md` and `pester-final.2027-01-02T06-09.md`. |
| Per-language comparison summary | PASS | `final-qc-comparison.2027-01-02T06-13.md`. |
| 5. Test coverage detail | PASS | `ac-status.2027-01-02T05-54.md` maps the two check-offs to inventory rows and cases. |
| 6. Test execution metrics | PASS | Durations and totals in the gate and final records. |
| 7. Code quality checks | PASS | The three `final-qc-static-*.2027-01-02T05-57.md` files. |
| CI cross-check | N/A | This child has no CI run on its head; AC-59 to AC-62 are pending integration CI. |
| 8. Gaps and exceptions | PASS | Listed in `Findings for review`; no test was removed or skipped; the rows whose expected result changed are the rows the plan lists; no expect-fail case remains failing. |
| 9. Summary of changes | PASS | Scope paragraph above. |
| 10. Compliance verdict | PASS | The executor's reading is that the cycle closes F16 to F19 by design and keeps the result of F20; the verdict of record is that of the independent review. |

## Code review template

| Item | Status | Evidence |
| --- | --- | --- |
| Executive summary and findings table | PASS | `Findings for review` above. |
| Python implementation audit | N/A | No Python file changed in the cycle. |
| TypeScript implementation audit | N/A | No TypeScript file changed in the cycle. |
| PowerShell implementation audit: what changed well | PASS | The decision to read a text exactly is made by one function over a closed list, and does not depend on the quote state of the shared scanner; a text outside the list never returns a target. |
| PowerShell implementation audit: API and safety notes | PASS | Output shape and reason codes are unchanged; the result of an unresolvable text adds `Word`, which only the entry files read for rule S. |
| PowerShell implementation audit: error handling and logging | PASS | No exception path was added to the pure files; the entry hooks load the structure file under the existing dependency guard, which the dependency suites cover. |
| C# implementation audit | N/A | No C# file changed. |
| Test quality audit: determinism | PASS | See row `Determinism`. |
| Test quality audit: isolation | PASS | See rows `Independence` and `Isolation`. |
| Test quality audit: speed | PASS | See row `Fast execution`. |
| Test quality audit: diagnostics | PASS | See row `Clear failure messages`. |
| No secrets in code | PASS | The cycle adds no credential, key, or receipt; every name in the new cases is a labeled fixture; the measurement committed counts only. |
| No unsafe subprocess or command construction | PASS | Command text is parsed, never run; no `Invoke-Expression` or process start was added. The Bash comparison used `bash -n` and a function that is never called, under `SCRATCH`. |
| Input validation at boundaries | PASS | Empty text, control characters, and unterminated spans are handled and have cases. |
| Error handling remains explicit | PASS | See row `Error handling`. |
| Configuration / path handling is safe | PASS | Operand resolution is unchanged; rule S resolves store operands against the envelope cwd and the profile path, and a store path is denied with and without a run. |
| Research log | N/A | No external source was consulted; the rules come from the plan and the host Bash. |
| Verdict | PASS | No blocking finding in the executor's reading; the points above are for the reviewer. |

## Feature audit template

| Item | Status | Evidence |
| --- | --- | --- |
| Scope and baseline | PASS | Scope base: the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD` (001d7bb03); baseline artifacts under `evidence/baseline/` and `evidence/remediation-baseline/`. |
| Acceptance criteria inventory | PASS | 86 criteria in `spec.md`, 23 in `user-story.md`; both files are checkbox-backed. |
| Acceptance criteria evaluation | PASS | `ac-status.2027-01-02T05-54.md`: AC-35 and the covered-tools criterion are supported by the passing cases of R-004 to R-011 and by `PLAIN_FORM_DIFFERENCES: 0`, under the reading of AC-35 that the plan names for confirmation; AC-59 to AC-62 and the last user-story criterion are pending integration CI and are not counted as pass. |
| Summary | PASS | `ac-status` output summary. |
| Acceptance criteria check-off | PASS | Done in P3-T2; the task commit changes only the two checkbox states in the two files. |
| AC Status Summary | PASS | `spec.md`: 86 total, 82 checked, 4 unchecked. `user-story.md`: 23 total, 22 checked, 1 unchecked. |
