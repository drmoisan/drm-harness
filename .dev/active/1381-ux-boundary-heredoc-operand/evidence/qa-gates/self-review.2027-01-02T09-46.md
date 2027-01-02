# Self-review, remediation cycle 2 (issue #1381)

Timestamp: 2027-01-02T09-46
Command: resolve_policy_audit_template_asset with the selectors `template`, `code-review-template`, and `feature-audit-template` (no copy written); git diff of HEAD against the merge base of origin/epic/ux-gated-workflow-integration
EXIT_CODE: 0
Output Summary: each checklist item of the three templates has one row with PASS or N/A. There is no FAIL row. One lost-path class outside the property of the plan is listed first in the findings for review.
Head: 50aefeb709d1b710bdb69e4acb1530fbdded83e5

Scope: the branch diff from the scope base 4e067b323f3284ad7cd7f720ebba74cb9d900e29. This cycle changed CMD (`ux-write-boundary-command.ps1`) in four byte-identical copies, three test files, and the documents of this issue. STRUCT (`ux-write-boundary-command-structure.ps1`) is as the earlier reviews read it. Evidence paths below are relative to `evidence/`.

## Mandatory rows

| Row | Status | Evidence |
| --- | --- | --- |
| Superseded statements | PASS | The `Text entry` paragraph, `.OUTPUTS`, and the synopsis in CMD state the new content of `Word`. Three comments outside the Write Set (rule S in STRUCT, and two help texts and one comment of `enforce-ux-write-boundary.ps1`) say `each word of the blind texts`; that is still true and is now incomplete, see the findings. The boundary texts of the execution-environment brief and the `ux-orchestrate` skill do not describe how the command text is read. |
| Multi-runtime edge values | PASS | The rule is implemented in PowerShell only, and the same files serve both runtimes. The 10 new deny cases run against the Claude hook and the Codex hook with equal results. |

## Findings for review

| Severity | File | Finding | Note |
| --- | --- | --- | --- |
| Limit for a decision | STRUCT, rule M | A span inside an option name of `cp`, `mv`, or `sed`, with no counted span in the text, is not counted. 245 of 258 generated texts of this form lose the store path that the merge base found, and the same form also admits a governed path during a run. | `other/reader-comparison.R2.2027-01-02T09-29.md`. The plan states the form outside its property, and the counted positions may not change in this cycle. The uncorrected and the corrected reader are equal here. |
| Info | STRUCT, enforce-ux-write-boundary.ps1 | The comments of rule S name only the words of the blind texts, and `Word` now also holds option values and exact operands. | The files are outside the Write Set. A later change of these files can complete the text. |
| Info | CMD | The file has 499 lines, the most that the parity suite allows, and some lines are long; six pairs of short statements were joined. | A later change needs a split first. |
| Info | CMD | A text that has a record and only reads a store path in an option or an operand is refused. | Fail-closed side effect, stated by the plan and the help text. |
| Info | refusal rate | The AC-6 measurement was not repeated. | See `other/scope-and-ac.R2.2027-01-02T09-46.md` for the reason. |

## Policy audit template

### 1. General unit test policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Independence | PASS | The new cases call pure functions or in-memory seams; the full run used 4 worker processes (44671 tests, 44658 passed, 0 failed, 13 skipped (existing skips)). |
| Isolation | PASS | One behavior per `It`; each `-ForEach` row carries one command text or one position. |
| Fast execution | PASS | The full Pester run took 422 s with coverage. |
| Determinism | PASS | No clock, randomness, sleep, file, or environment read in the new cases. |
| Readability and maintainability | PASS | Each row has a name in words; `test-name-uniqueness.Tests.ps1` passes in the remediation gate. |
| Baseline coverage documented | PASS | `baseline/pester.2027-01-02T07-22.md`. |
| No coverage regression | PASS | `qa-gates/pester.2027-01-02T09-46.md`. |
| Changed files meet thresholds | PASS | CMD and STRUCT are at 100.00% line coverage in both trees (`qa-gates/pester.2027-01-02T09-46.md`). |
| New code coverage | PASS | Each executable line that this cycle added or changed is covered (`qa-gates/pester.2027-01-02T09-46.md`). |
| Comprehensive coverage | PASS | Each `TEST:` row of the inventory of the remediation plan has a passing case, and `other/reader-comparison.R2.2027-01-02T09-29.md` measures the property over 15000 generated texts with a control. |
| Positive flows | PASS | `returns the store path as a word for <Form>`, `returns the exact operand as a word for <Form>`, and the deny rows on both runtimes. |
| Negative flows | PASS | The `--file=` row of `keeps <Form> without a record`, and the kept exact-target and no-output rows. |
| Edge cases | PASS | An attached, clustered, abbreviated, and quoted option; a path with a blank, a separator, parentheses, or backslashes; dot segments; an option letter in a span; a store folder before a span or a substitution; a later command; a prefix word with a directory option. |
| Error handling | PASS | A counted span makes the whole text unresolvable, so the reader fails closed. |
| Concurrency | N/A | The functions are pure. |
| State transitions | N/A | The functions hold no state. |
| Clear failure messages | PASS | The case name states the form and the failing value is printed by `Should`. |
| Arrange-Act-Assert pattern | PASS | Each new case is one call followed by its assertions. |
| Document intent | PASS | The new rows have a comment that names the finding and the property. |
| Avoid external dependencies | PASS | No network, process, or file; the leak scan reports 0 failures. |
| Use mocks/stubs | PASS | The hook cases use the in-memory seams that the suites already have. |
| Environment stability | PASS | The cases set no environment, location, or global state. |
| Pre-submission review | PASS | This file; the independent review follows. |
| Temporary and one-time scripts | PASS | The helper scripts are in SCRATCH only; none is in the repository. |

### 2. General code change policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Clarify the objective | PASS | Finding F6 of the second feature review. |
| Read existing change plans | PASS | The remediation plan uses the terms and the scope choice of the original plan and of cycle 1. |
| Document the plan | PASS | `remediation-plan.2027-01-02T09-05.md`; each task has evidence and a commit. |
| Simplicity first | PASS | Three lines and one parameter; the exact reader reads the operands again instead of a list of spellings. |
| Reusability | PASS | The existing segment reader and Get-UxWriteBoundaryCommandTarget give the exact operands. |
| Extensibility | PASS | A command or an option that the exact reader learns later is covered without a change of the blind read. |
| Separation of concerns | PASS | Both changed files stay pure; the entry hooks are not changed. |
| Cohesive modules | PASS | STRUCT holds the structure rules, including rule M; CMD derives targets. |
| At or below the 800-line hard limit | PASS | CMD 499 and STRUCT 432 lines; the largest changed test file has 457 lines. |
| Public vs internal | PASS | No exported name was removed; `-SpanWord` is an internal switch of the blind reader. |
| No circular dependencies | PASS | CMD calls STRUCT; STRUCT does not reference CMD. |
| Descriptive names | PASS | `ExactText`, `further`, and `read` name what they hold. |
| Docs/docstrings | PASS | The `Text entry` paragraph, `.OUTPUTS`, and the synopsis of the blind read state the further words and the side effect (read in the diff; the R-016 evidence). |
| Comment why, not what | PASS | Comments name the rule or the reason of a branch. |
| 1. Formatting | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T09-38.md`: 0 files changed. |
| 2. Linting | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T09-38.md`: 0 findings. |
| 3. Type checking | PASS | Not applicable for PowerShell; `pyright` and `tsc` exit 0 (`qa-gates/remediation-gate.R2.2027-01-02T09-38.md`). |
| 4. Testing | PASS | `qa-gates/pester.2027-01-02T09-46.md`: 44671 tests, 44658 passed, 0 failed, 13 skipped (existing skips). Integration tests run in CI. |
| Full toolchain loop | PASS | One clean pass of the final loop, with no restart. |
| Explicit reporting | PASS | Each evidence file states the command, the exit code, and the counts. |
| Summarize changes | PASS | One commit per task with a conventional subject. |
| Design choices explained | PASS | The correction and its side effect are stated in the remediation plan. |
| Update supporting documents | PASS | The help block. No fact of the execution-environment brief changes. |
| Provide next steps | PASS | Listed in `Findings for review`. |

### 3A. Python code change policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Formatting with Black | N/A | No Python file changed. |
| Linting with Ruff | N/A | No Python file changed. |
| Type checking with Pyright | N/A | No Python file changed. |
| Testing with Pytest | N/A | No Python file changed. |
| Strong typing | N/A | No Python file changed. |
| Dataclasses for value objects | N/A | No Python file changed. |
| Protocols/ABCs for interfaces | N/A | No Python file changed. |
| Avoid utility classes | N/A | No Python file changed. |
| Specific exceptions | N/A | No Python file changed. |
| Logging over print | N/A | No Python file changed. |
| Invariants at construction | N/A | No Python file changed. |

### 3B. PowerShell code change policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Formatting with Invoke-Formatter | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T09-38.md`. |
| Linting with PSScriptAnalyzer | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T09-38.md`; all 2300 tracked files have 0 findings (`qa-gates/remediation-gate.R2.2027-01-02T09-38.md`). |
| Fix all findings | PASS | 0 findings and no suppression. |
| PowerShell 5.1 and 7.6+ compatible | N/A | The repository requires PowerShell 7+ only. |
| Advanced functions | PASS | No function was added; the changed functions keep `[CmdletBinding()]` and `[OutputType()]`. |
| Parameter validation | PASS | `ExactText` has the type and the null and empty attributes of the other text parameters; an empty value leaves the exact read out. |
| Avoid global state | PASS | No mutable state was added. |
| Error handling | PASS | A counted span makes the whole text unresolvable, so the reader fails closed. |
| Cohesive and at or below the 800-line hard limit | PASS | 499 and 432 lines. |
| Approved verbs | PASS | No function was added. |
| Comment why | PASS | See `Comment why, not what`. |
| Step 1: Format | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T09-38.md`. |
| Step 2: Analyze | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T09-38.md`. |
| Step 3: Type check | N/A | No type checker for PowerShell. |
| Step 4: Test | PASS | `qa-gates/pester.2027-01-02T09-46.md`; `qa-gates/remediation-gate.R2.2027-01-02T09-38.md`. |
| Rerun loop if needed | PASS | Not needed in the final loop. |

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
| Formatting with jq | N/A | No JSON file changed. |
| Schema validation | N/A | No JSON file changed. |
| Required $schema | N/A | No JSON file changed. |
| Strict JSON only | N/A | No JSON file changed. |
| Deterministic key order | N/A | No JSON file changed. |

### 4A. Python unit test policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Use Pytest | N/A | No Python test changed. |
| Coverage expectation | N/A | No Python test changed. |
| Focused unit tests | N/A | No Python test changed. |
| Mocking sparingly | N/A | No Python test changed. |
| Organization | N/A | No Python test changed. |
| Naming conventions | N/A | No Python test changed. |
| Docstrings/comments | N/A | No Python test changed. |
| Use Pytest (toolchain) | N/A | No Python test changed. |
| No alternative test runners | N/A | No Python test changed. |

### 4B. PowerShell unit test policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Use Pester v6.x | PASS | Pester 6; `It -ForEach` tables. |
| Use PoshQC configuration | PASS | The launcher `pester` suite, which calls `Invoke-PoshQCParallelTest`. |
| PowerShell 5.1 and 7.6+ compatible | N/A | The repository requires PowerShell 7+ only. |
| Focused unit tests | PASS | See `Isolation`. |
| Test behavior over implementation | PASS | The cases assert targets, records, and hook decisions; the help rows read the source text by design. |
| Mocking used sparingly | PASS | No mock was added. |
| Organization | PASS | The cases are in the existing mirrored files. |
| File naming | PASS | No test file was added. |
| Describe/Context/It structure | PASS | The cases are in the existing context of the plain-forms suite and the existing Describe of each hook suite. |
| Logical grouping | PASS | Cases are grouped by rule. |
| Docstrings/comments | PASS | See `Document intent`. |
| Use PoshQCTest command | PASS | Launcher only. |
| No alternative test runners | PASS | Launcher only. |

### Coverage evidence checklist and template sections 5 to 10

| Item | Status | Evidence |
| --- | --- | --- |
| TypeScript baseline coverage artifact | N/A | No TypeScript file changed. |
| TypeScript post-change coverage artifact | N/A | No TypeScript file changed. |
| PowerShell baseline coverage artifact | PASS | `baseline/pester.2027-01-02T07-22.md`. |
| PowerShell post-change coverage artifact | PASS | `qa-gates/pester.2027-01-02T09-46.md`. |
| Per-language comparison summary | PASS | `qa-gates/pester.2027-01-02T09-46.md`, section `Comparison with the Phase 0 baseline`. |
| 5. Test coverage detail | PASS | `other/scope-and-ac.R2.2027-01-02T09-46.md` names the tests of AC-1, AC-3, AC-6, and AC-7; `other/scope-and-ac.2027-01-02T07-54.md` names those of the other criteria. |
| 6. Test execution metrics | PASS | `qa-gates/pester.2027-01-02T09-46.md`. |
| 7. Code quality checks | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T09-38.md`. |
| CI cross-check | N/A | CI runs on the integration pull request. |
| 8. Gaps and exceptions | PASS | `Findings for review`; no test was removed or skipped. |
| 9. Summary of changes | PASS | The scope paragraph above. |
| 10. Compliance verdict | PASS | No FAIL row. The verdict of record is that of the independent review. |

## Code review template

| Item | Status | Evidence |
| --- | --- | --- |
| Executive summary and findings table | PASS | `Findings for review`. |
| Python implementation audit | N/A | No Python file changed. |
| TypeScript implementation audit | N/A | No TypeScript file changed. |
| PowerShell implementation audit: what changed well | PASS | The correction states a property of the exact read and is measured against the merge base, so it does not depend on the reported spellings. |
| PowerShell implementation audit: API and safety notes | PASS | Targets, records, uncovered forms, and reason codes are unchanged; only `Word` gains entries, after the former ones. |
| PowerShell implementation audit: error handling and logging | PASS | No exception path was added. |
| C# implementation audit | N/A | No C# file changed. |
| Test quality audit: determinism | PASS | See `Determinism`. |
| Test quality audit: isolation | PASS | See `Isolation`. |
| Test quality audit: speed | PASS | See `Fast execution`. |
| Test quality audit: diagnostics | PASS | See `Clear failure messages`. |
| No secrets in code | PASS | No credential or receipt; every name in the cases is a fixture; the measurement files hold counts and shapes only. |
| No unsafe subprocess or command construction | PASS | Command text is parsed, never run. |
| Input validation at boundaries | PASS | No boundary changed. |
| Error handling remains explicit | PASS | See `Error handling`. |
| Configuration / path handling is safe | PASS | Path resolution is unchanged; rule S denies a store path with and without a run. |
| Research log | N/A | No external source was used. |
| Verdict | PASS | No blocking finding in the executor's reading. |

## Feature audit template

| Item | Status | Evidence |
| --- | --- | --- |
| Scope and baseline | PASS | Scope base 4e067b323, the merge base; baseline files under `baseline/`. |
| Acceptance criteria inventory | PASS | AC-1 to AC-7 in `issue.md` (minor-audit). |
| Acceptance criteria evaluation | PASS | `other/scope-and-ac.R2.2027-01-02T09-46.md` and `other/scope-and-ac.2027-01-02T07-54.md`. |
| Summary | PASS | 7 PASS, 0 PARTIAL, 0 FAIL, 0 UNVERIFIED. |
| Acceptance criteria check-off | PASS | Done in P2-T4. |
| AC Status Summary | PASS | `issue.md`: 7 total, 7 checked, 0 unchecked. |
