# Self-review (issue #1381)

Timestamp: 2027-01-02T07-54
Command: resolve_policy_audit_template_asset with the selectors `template`, `code-review-template`, and `feature-audit-template` (no copy written); git diff of HEAD against the merge base of origin/epic/ux-gated-workflow-integration
EXIT_CODE: 0
Output Summary: each checklist item of the three templates has one row with PASS or N/A. There is no FAIL row.
Head: e4c363d333b8dd49294a842438e6e47908efcd56

Scope: STRUCT (`ux-write-boundary-command-structure.ps1`) and CMD (`ux-write-boundary-command.ps1`) in four byte-identical copies each, four test files, and the documents of this issue. Evidence paths below are relative to `evidence/`.

## Mandatory rows

| Row | Status | Evidence |
| --- | --- | --- |
| Superseded statements | PASS | The help block of STRUCT said that a span is written as the letter x; it now states the run of `$`. The help block of CMD said that `Word` is given for an unresolvable text only; it now names a substitution record too. The plain-forms paragraph in the spec of #1327 is out of scope, because records of #1327 are not edited. |
| Multi-runtime edge values | PASS | The rule is implemented in PowerShell only and the same files serve both runtimes. The 12 deny rows and the admitted rows run against the Claude hook and the Codex hook with equal results. |

## Findings for review

| Severity | File | Finding | Note |
| --- | --- | --- | --- |
| Info | CMD | The file has 499 lines, the most that the parity suite allows. | A later change needs a split first. |
| Info | CMD | The reader gives a record for a span as the command word after an earlier span that gave none (for example after a prefix word with an unmodelled option). The plan text did not name this order of checks. | It is inside rule M (a command word that holds a span always gives a record) and has its own test row. |
| Info | CMD | Because `Word` is now given with a substitution record, a command that only reads a receipt-store path is denied when the same text holds such a record. | The help block states it. An unresolvable text had this effect before. |
| Info | CMD | A live substitution as the command word, such as `$(echo rm) path`, gives no record. | Existing behavior, stated as a plain form in #1327; the value is not in the text. |
| Info | refusal rate | The 11 newly refused commands all have the cause H2: a redirection to a name with an attached date substitution. The sample holds one commit in the admitted heredoc form. | `other/refusal-rate.2027-01-02T07-28.md`. |

## Policy audit template

### 1. General unit test policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Independence | PASS | The new cases call pure functions or in-memory seams; the full run used 4 worker processes (44040 tests, 44027 passed, 0 failed, 13 skipped (existing skips)). |
| Isolation | PASS | One behavior per `It`; each `-ForEach` row carries one command text or one position. |
| Fast execution | PASS | The full Pester run took 557 s with coverage. |
| Determinism | PASS | No clock, randomness, sleep, file, or environment read in the new cases. |
| Readability and maintainability | PASS | Each row has a name in words; `test-name-uniqueness.Tests.ps1` passes in the phase gate. |
| Baseline coverage documented | PASS | `baseline/pester.2027-01-02T07-22.md`. |
| No coverage regression | PASS | `qa-gates/coverage-comparison.2027-01-02T07-54.md`. |
| Changed files meet thresholds | PASS | STRUCT and CMD are at 100.00% line coverage in both trees (`qa-gates/coverage-comparison.2027-01-02T07-54.md`). |
| New code coverage | PASS | Every added executable line is covered (`qa-gates/coverage-comparison.2027-01-02T07-54.md`). |
| Comprehensive coverage | PASS | Each `TEST:` row of the inventory has a passing case; each rule M position has a row in `decides <Position> as <Expected>`. |
| Positive flows | PASS | `gives a record and no target for <Form>` and the deny rows on both runtimes. |
| Negative flows | PASS | `keeps <Form> without a record`, `keeps the exact target of <Form>`, and `gives no output during a run for <Form>`. |
| Edge cases | PASS | Split command words and store paths, the operators `>&`, `&>`, `&>>`, and `<>`, `--`, bundled and abbreviated options, and null arguments. |
| Error handling | PASS | A counted span makes the whole text unresolvable, so the reader fails closed. |
| Concurrency | N/A | The functions are pure. |
| State transitions | N/A | The functions hold no state. |
| Clear failure messages | PASS | The case name states the form and the failing value is printed by `Should`. |
| Arrange-Act-Assert pattern | PASS | Each new case is one call followed by its assertions. |
| Document intent | PASS | Each new context and Describe has a comment that names the rule. |
| Avoid external dependencies | PASS | No network, process, or file; the leak scan reports 0 failures. |
| Use mocks/stubs | PASS | The hook cases use the in-memory seams that the suites already have. |
| Environment stability | PASS | The cases set no environment, location, or global state. |
| Pre-submission review | PASS | This file; the independent review follows. |

### 2. General code change policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Clarify the objective | PASS | `issue.md` and the research file state the hidden operand and its cause. |
| Read existing change plans | PASS | The plan cites the plain-forms design of #1327. |
| Document the plan | PASS | `plan.2027-01-02T01-49.md`; each task has evidence and a commit. |
| Simplicity first | PASS | One function decides the counted positions; the existing blind read gives the records. |
| Reusability | PASS | Rules Q and S are reused; the option tables of CMD are passed to the new function. |
| Extensibility | PASS | A position is added in one function with one test row. |
| Separation of concerns | PASS | Both changed files stay pure; the entry hooks are not changed. |
| Cohesive modules | PASS | STRUCT holds the structure rules, including rule M; CMD derives targets. |
| At or below the 800-line hard limit | PASS | CMD 499 and STRUCT 432 lines; the largest changed test file has 449 lines. |
| Public vs internal | PASS | No exported name was removed; `-SpanWord` is an internal switch of the blind reader. |
| No circular dependencies | PASS | CMD calls STRUCT; STRUCT does not reference CMD. |
| Descriptive names | PASS | `Test-UxWriteBoundaryCommandSpanOperand`. |
| Docs/docstrings | PASS | The help block states rule M and its limits; `states <Item> in the help block` checks it. |
| Comment why, not what | PASS | Comments name the rule or the reason of a branch. |
| 1. Formatting | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T07-44.md`: 0 files changed. |
| 2. Linting | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T07-44.md`: 0 findings. |
| 3. Type checking | PASS | Not applicable for PowerShell; `pyright` and `tsc` exit 0 in the phase gate. |
| 4. Testing | PASS | `qa-gates/pester.2027-01-02T07-54.md`: 44040 tests, 44027 passed, 0 failed, 13 skipped (existing skips). Integration tests run in CI. |
| Full toolchain loop | PASS | One clean pass of the final loop, with no restart. |
| Explicit reporting | PASS | Each evidence file states the command, the exit code, and the counts. |
| Summarize changes | PASS | One commit per task with a conventional subject. |
| Design choices explained | PASS | The plan (Scope choice) and the rule M paragraph of the help block. |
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
| Formatting with Invoke-Formatter | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T07-44.md`. |
| Linting with PSScriptAnalyzer | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T07-44.md`; the phase gate covers 2296 files. |
| Fix all findings | PASS | 0 findings and no suppression. |
| PowerShell 5.1 and 7.6+ compatible | N/A | The repository requires PowerShell 7+ only. |
| Advanced functions | PASS | The new function has `[CmdletBinding()]` and `[OutputType()]`. |
| Parameter validation | PASS | Typed parameters with explicit null and empty handling. |
| Avoid global state | PASS | No mutable state was added. |
| Error handling | PASS | A counted span makes the whole text unresolvable, so the reader fails closed. |
| Cohesive and at or below the 800-line hard limit | PASS | 499 and 432 lines. |
| Approved verbs | PASS | `Test`; the analyzer reports no verb finding. |
| Comment why | PASS | See `Comment why, not what`. |
| Step 1: Format | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T07-44.md`. |
| Step 2: Analyze | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T07-44.md`. |
| Step 3: Type check | N/A | No type checker for PowerShell. |
| Step 4: Test | PASS | `qa-gates/phase-gate.P1.2027-01-02T07-43.md` and `qa-gates/pester.2027-01-02T07-54.md`. |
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
| Describe/Context/It structure | PASS | One context in the plain-forms suite and one Describe in each hook suite. |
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
| PowerShell post-change coverage artifact | PASS | `qa-gates/pester.2027-01-02T07-54.md`. |
| Per-language comparison summary | PASS | `qa-gates/coverage-comparison.2027-01-02T07-54.md`. |
| 5. Test coverage detail | PASS | `other/scope-and-ac.2027-01-02T07-54.md` names the test or evidence of each criterion. |
| 6. Test execution metrics | PASS | `qa-gates/pester.2027-01-02T07-54.md`. |
| 7. Code quality checks | PASS | `qa-gates/final-qc-static-powershell.2027-01-02T07-44.md`. |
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
| PowerShell implementation audit: what changed well | PASS | The choice of positions is in one pure function with one row per position. |
| PowerShell implementation audit: API and safety notes | PASS | The output shape and the reason codes are unchanged; `Word` is now also given with a substitution record. |
| PowerShell implementation audit: error handling and logging | PASS | No exception path was added. |
| C# implementation audit | N/A | No C# file changed. |
| Test quality audit: determinism | PASS | See `Determinism`. |
| Test quality audit: isolation | PASS | See `Isolation`. |
| Test quality audit: speed | PASS | See `Fast execution`. |
| Test quality audit: diagnostics | PASS | See `Clear failure messages`. |
| No secrets in code | PASS | No credential or receipt; every name in the cases is a fixture; the measurement files hold counts and shapes only. |
| No unsafe subprocess or command construction | PASS | Command text is parsed, never run. |
| Input validation at boundaries | PASS | Null and empty arguments are handled and covered. |
| Error handling remains explicit | PASS | See `Error handling`. |
| Configuration / path handling is safe | PASS | Path resolution is unchanged; rule S denies a store path with and without a run. |
| Research log | N/A | No external source was used. |
| Verdict | PASS | No blocking finding in the executor's reading. |

## Feature audit template

| Item | Status | Evidence |
| --- | --- | --- |
| Scope and baseline | PASS | Scope base 128a6b992; baseline files under `baseline/`. |
| Acceptance criteria inventory | PASS | AC-1 to AC-7 in `issue.md` (minor-audit). |
| Acceptance criteria evaluation | PASS | `other/scope-and-ac.2027-01-02T07-54.md`. |
| Summary | PASS | 7 PASS, 0 PARTIAL, 0 FAIL, 0 UNVERIFIED. |
| Acceptance criteria check-off | PASS | Done in P2-T4. |
| AC Status Summary | PASS | `issue.md`: 7 total, 7 checked, 0 unchecked. |
