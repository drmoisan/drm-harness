# Self-review against the policy-audit, code-review, and feature-audit templates (issue #1327, [P7-T12])

Timestamp: 2027-01-01T18-08
Command: `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template` (each resolved; no copy written); `git diff ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9 HEAD`; the read-only searches named in the rows
EXIT_CODE: 0
Output Summary: Every checklist item of the three templates has one row below with PASS or N/A; there is no FAIL row. The two mandatory rows, `Superseded statements` and `Multi-runtime edge values`, are PASS. Three FAIL conditions were found during this final QA loop before this file was written, were fixed, and the loop was re-run: failing isolation-form and ledger tests, four suites above 500 lines, and a repo-wide coverage figure 0.0052 percentage points below the baseline (`evidence/other/final-qa-restart.*.md`, `evidence/other/final-qa-restart-2.*.md`). Four points are listed for the reviewer under `Findings for review`; none is a FAIL of a checklist item. This is the executor's own review and does not replace the independent review stages.

Scope of the diff: 90 files outside the feature folder (`evidence/qa-gates/generation-and-scope.*.md`): 13 new PowerShell production files, 22 new suite files, 2 edited gate files, registration and manifest files, 1 Python line pair, 1 TypeScript line, and their bundle copies. Test results and coverage are those of the third pass of the final QA loop on commit 85b6a6360.

## Mandatory rows

| Row | Status | Evidence |
| --- | --- | --- |
| Superseded statements | PASS | Searched the changed files, the `ux-approve` skill and standard, the four brief copies, and the help blocks. (1) Function counts: the only counts stated are `one function` in the ux-records helper (it defines 1), `the one function` twice in the library help (each names a single helper), the test `exports exactly the six functions of the receipt module`, and the plan note that `Get-UxApprovalReceiptPolicy` is the ninth exported function; the export lists hold 6 names in `UxApprovalReceipt.psm1` and 3 in `UxApprovalReceiptLookup.psm1`, 9 in total, so each count is true. (2) Upstream names: the string `Upstream names` is absent from the spec, the skill, the brief, and every changed file; the five `ux-workflow` function names that the new files and documents reference (`Get-UxApplicationProfile`, `Get-UxGateState`, `Get-UxResumptionReport`, `Read-UxStateDocument`, `Test-UxApprovalRecord`) are each defined in `.claude/lib/ux-workflow/`, and no `*-Ux*` name is referenced that is defined nowhere. (3) `.dev/ux/` JSON and the ready checkpoint: a search of `.claude`, `.codex`, `.agents`, and the harness sources for `.dev/ux/` beside `checkpoint` or `implementation` finds only the new helper and the new brief item, which state the exemption; the one test that pinned the old behavior was renamed and re-pointed in P6-T11. (4) The brief item for the gate states that `git add` and `git commit` are not exempted, which matches AC-80. No statement made false by this change was found. |
| Multi-runtime edge values | PASS | Backslash paths: `classifies a backslash path as its forward-slash form` in the Claude and the Codex boundary suites, and the backslash-normalized rows of `enforce-orchestration-preimplementation-gate.Parity.Cases.ps1`, which run against both gates. Absent path field: `AC-32 denies <Tool> with <FieldCase>` (Claude) and `gives no output for a file tool that names no file` with the missing `tool_input` rows of `transport: <Case>` (Codex); the two runtimes differ by design (DD-8 and the second planner reading in the plan notes). Absent `hook_event_name`: rows in `record-ux-approval.Tests.ps1` of both runtimes (Claude rejects; Codex treats the envelope as the registered event, third planner reading). Empty or invalid envelope: the capture suites of both runtimes, the Claude boundary and typed-invocation suites, and `transport: <Case>` and `exit conventions: <Case>` on Codex. `..` segment: `classifies src/../src/main/fixture.ts as src/main/fixture.ts` in both boundary suites, the traversal rows of the ux-records suites on both gates, and the uncollapsed dot-segment rows of `ux-write-boundary-path-match.Tests.ps1`, which runs against both twin copies. `-StateExists`: the AC-84 rows of both capture suites and the AC-85 rows and `treats a directory at the state path as no run` of both boundary suites. All passed in the final Pester run. |

## Findings for review

| Severity | File | Finding | Note |
| --- | --- | --- | --- |
| Warning | `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`, `tests/scripts/claude-hooks/record-ux-approval.StateAndWorktree.Tests.ps1`, and the two Codex files of the same names | Four suite files exist that `## Proposed File Inventory` does not name by path. | They are split parts made for AC-57. The inventory needs a decision: accept the parts, or amend the inventory. |
| Minor | the same four files and their parent suites | The `BeforeAll` fixture functions (about 115 to 125 lines) are repeated in each part. | A shared fixture file would remove the repetition and would be one more file outside the inventory. |
| Minor | `.claude/lib/ux-approval/UxApprovalReceipt.psm1` | `Write-UxApprovalReceipt` writes one file through injected seams and does not declare `SupportsShouldProcess`. | The hook runs without a user at the prompt; the spec (DD-5) fixes the writer's parameters. The analyzer reports no finding. No change made. |
| Info | `.claude/hooks/enforce-ux-write-boundary.ps1`, `.codex/hooks/enforce-ux-write-boundary.ps1`, and the two `record-ux-approval.ps1` files | The default file, directory, and profile seams, the Codex import lines, and each process tail have no unit test (6 to 11 lines a file). | Each file is at or above 85% (86.08% is the lowest). The lines stay in the denominator. The CI-only integration lane and the owner's live check exercise the process tails. |

## Policy audit template

### 1. General unit test policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Independence | PASS | The suites share no state between tests: each test builds its own fixture harness from functions of `BeforeAll`; the full run executes in 4 shard processes with 0 failures. |
| Isolation | PASS | One behavior per `It`; table rows (`-ForEach`) carry one case each; the inventory maps each requirement to a named case. |
| Fast execution | PASS | Task check of three boundary suites: 223 tests in 91 s wall-clock including admission; the full Pester gate takes 610 s for 38226 tests. |
| Determinism | PASS | The clock, the profile path, file content, directory listings, and file writes pass through seams; no test reads the wall clock, sleeps, or uses randomness (search in `isolation-and-size`). |
| Readability and maintainability | PASS | Test names carry the criterion id (`AC-nn`) and the behavior; suites are grouped by `Describe` per concern; the four largest suites were split below 500 lines. |
| Baseline coverage documented | PASS | `evidence/baseline/pester-baseline`, `pytest-baseline`, and `jest-extension-baseline` of Phase 0. |
| No coverage regression | PASS | `coverage-delta`: PowerShell 97.1824% to 97.1842%; Python line 96.7412% to 96.7414%, branch unchanged; TypeScript line and branch unchanged at 97.77% and 95.38%; no file below its baseline figure. |
| Changed files meet thresholds | PASS | `coverage-delta`: each new PowerShell file at or above 85%; the Python file 98.23% line and 88.89% branch; the TypeScript file 98.57% line and 95.94% branch. |
| New code coverage | PASS | Nine of the thirteen new PowerShell files are at or above 90%; `.codex/hooks/record-ux-approval.ps1` is at 86.08%. The repository thresholds are 85% line (and 75% branch where measured), which every new file meets; the template's 90% figure is not a repository threshold. |
| Comprehensive coverage | PASS | Every function of the new files has tests; the uncovered lines are default seams, import lines, and process tails (see `Findings for review`). |
| Positive flows | PASS | For example `AC-01 writes one receipt for the Claude envelope fixture`, `AC-16` (`Found`), the exempt rows of the ux-records suites. |
| Negative flows | PASS | For example the AC-03 and AC-04 rejection rows, `AC-36 denies <Kind>`, the AC-78 negative rows, AC-64. |
| Edge cases | PASS | Option length 1, 64, and 65; expiry at the boundary instant and one tick earlier (AC-18); the DD-16 boundary-case table (AC-86); a target equal to the worktree root. |
| Error handling | PASS | AC-31 (injected internal error), AC-30 (unreadable state), dependency-load failure rows, create-new refusal (AC-09). |
| Concurrency | N/A | The hooks are single calls with no shared mutable state; the create-new open of the writer is the only concurrency rule and AC-09 tests its refusal path. |
| State transitions | PASS | Gate-state rows by path class for each of the states none, G3 approved, and G4 approved (AC-25, AC-26). |
| Clear failure messages | PASS | Assertions use `-Because` where the expected value alone would not identify the case. |
| Arrange-Act-Assert pattern | PASS | Tests are laid out as setup, one call, and assertions, separated by blank lines. |
| Document intent | PASS | Each suite has a header comment stating its scope and fixture rule; names state the scenario. |
| Avoid external dependencies | PASS | No network, no child process, and no file creation in the new suites (`isolation-and-size`); 0 leak findings. |
| Use mocks/stubs | PASS | Scriptblock seams serve in-memory fixtures; `Mock` is used for the upstream library functions and the isolation baseline seams only. |
| Environment stability | PASS | No environment variable is read for the store location (`ENV` cases of R-042); the profile path is a seam. |
| Pre-submission review | PASS | This file. The independent policy audit, code review, and feature audit follow in the review stages. |

### 2. General code change policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Clarify the objective | PASS | Issue #1327; `spec.md` Version 0.9 and `user-story.md`. |
| Read existing change plans | PASS | The plan of record and its preflight clearances in `evidence/other/`. |
| Document the plan | PASS | `plan.2026-12-30T20-18.md`, 67 tasks, each checked off with its evidence and commit. |
| Simplicity first | PASS | Pure policy and command twins with thin entry hooks; the ux-records helper is one function and one pattern constant. |
| Reusability | PASS | Both runtimes share byte-identical twins and one library; the capture hooks call the library and hold no parsing. Repeated test fixtures in the split parts are listed under `Findings for review`. |
| Extensibility | PASS | Named parameters with defaults and scriptblock seams; reason codes and the accepted event per runtime are constants. |
| Separation of concerns | PASS | Pure logic in the library and twins; file, directory, clock, and profile access behind seams in the entry points. |
| Cohesive modules | PASS | Receipt building and writing, lookup, boundary policy, command target extraction, and the entries are separate files. |
| At or below the 800-line hard limit | PASS | Largest new file 494 logical lines; the gates 506 and 500 (`isolation-and-size`). |
| Public vs internal | PASS | The modules export 9 functions through `Export-ModuleMember`; helpers are not exported. |
| No circular dependencies | PASS | The library imports nothing from the hooks; the hooks import the library and `ux-workflow`; the twins import nothing. |
| Descriptive names | PASS | For example `Get-UxApprovalReceiptByHash`, `Test-UxWriteBoundaryPathMatch`, `Test-OrchestrationGateUxRecordPath`. |
| Docs/docstrings | PASS | Every function has comment-based help (one `.SYNOPSIS` per function plus the file help). |
| Comment why, not what | PASS | Comments state rules and reasons (for example the redirection operand comment, the limit statements). |
| 1. Formatting | PASS | `final-qc-static-powershell`, `-python`, `-typescript`: exit 0, nothing to format. |
| 2. Linting | PASS | Same artifacts: 0 findings in 1206 PowerShell files; `ruff` and `eslint` exit 0. |
| 3. Type checking | PASS | `pyright` 0 errors; `tsc` exit 0; not applicable for PowerShell. |
| 4. Testing | PASS | `pester-final` 38226 tests, 0 failed; `pytest-final` 17816 passed; `jest-extension-final` 7796 passed. Stage 4 (architecture) has no command in this repository for these languages; stage 6: the generator check and the Codex variant check exit 0; stage 7 runs in CI. |
| Full toolchain loop | PASS | Three passes were needed; the third completed every local stage in one pass on commit 85b6a6360. |
| Explicit reporting | PASS | Commands and results are in the `qa-gates` artifacts of Phase 7. |
| Summarize changes | PASS | The commit messages name the plan task; the restart records summarize the corrections. |
| Design choices explained | PASS | The spec design decisions DD-1 to DD-16 and the plan notes, with the split points added. |
| Update supporting documents | PASS | The execution-environment brief (four copies) and the `ux-approve` skill and standard. |
| Provide next steps | PASS | `ac-status`: four criteria and one user-story item wait for integration CI; the two live-session checks wait for the owner. |

### 3A. Python code change policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Formatting with Black | PASS | `poetry run black --check .`: 1090 files unchanged. |
| Linting with Ruff | PASS | `poetry run ruff check`: exit 0. |
| Type checking with Pyright | PASS | 0 errors, 0 warnings. |
| Testing with Pytest | PASS | 17816 passed, 7 skipped. |
| Strong typing | PASS | The added constant is a `Path` and the tuple entry has the type of its neighbours; no `Any`. |
| Dataclasses for value objects | N/A | No value object was added. |
| Protocols/ABCs for interfaces | N/A | No interface was added. |
| Avoid utility classes | N/A | No class was added. |
| Specific exceptions | N/A | No exception handling was added. |
| Logging over print | N/A | No output statement was added. |
| Invariants at construction | N/A | No constructor was added. |

### 3B. PowerShell code change policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Formatting with Invoke-Formatter | PASS | `final-qc-static-powershell`: 0 of 1206 files need format. |
| Linting with PSScriptAnalyzer | PASS | 0 findings in 1206 files. |
| Fix all findings | PASS | No finding is open. Two suppressions exist, each with a justification: `PSUseShouldProcessForStateChangingFunctions` on the in-memory builder `New-UxApprovalReceipt`, and `PSUseLiteralInitializerForHashtable` where a case-sensitive dictionary is required. |
| PowerShell 5.1 and 7.6+ compatible | N/A | The repository rule requires PowerShell 7+ only; the new files state PowerShell 7+ and ran on the host `pwsh`. Windows runs are part of the pending integration CI. |
| Advanced functions | PASS | Each of the functions of the new files has `[CmdletBinding()]` and `[OutputType()]` (counts equal the function counts). |
| Parameter validation | PASS | Mandatory parameters and typed parameters; invalid input returns a status or a reason code and does not throw to the dispatcher. |
| Avoid global state | PASS | No `$global:` variable; script-scoped names are constants (patterns, prefixes, reason codes) and the dependency-failure list of the guard contract. |
| Error handling | PASS | No empty `catch`; the boundary hook fails closed with a reason code while a run is active; the capture hook never blocks and reports why no receipt was written. |
| Cohesive and at or below the 800-line hard limit | PASS | See `isolation-and-size`. |
| Approved verbs | PASS | The analyzer reports no verb finding; verbs used are Get, New, Write, Find, Test, Read, Resolve, ConvertFrom, and Invoke. |
| Comment why | PASS | See row `Comment why, not what`. |
| Step 1: Format | PASS | Exit 0. |
| Step 2: Analyze | PASS | Exit 0, 0 findings. |
| Step 3: Type check | N/A | Not applicable for PowerShell. |
| Step 4: Test | PASS | `pester-final`. |
| Rerun loop if needed | PASS | Three passes; see the restart records. |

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
| Formatting with jq | N/A | `poetry run python -m scripts.dev_tools.format_json --check --verbose` lists none of the changed JSON files (the two dispatch registries, `.claude/settings.json`, the pack manifests, `config/harness-parity-matrix.json`): they are outside the governed globs. That command exits 1 on this tree for files under `.dev/` and `examples/` that this branch does not change. |
| Schema validation | N/A | Same reason; the changed files are validated by their contract suites (`HarnessParityMatrix.RepoGate`, `HarnessHookParity.RepoGate`, `claude-settings`, the pack-manifest tests), which pass. |
| Required $schema | N/A | The changed files are not governed JSON of that tool; no `$schema` key was added or removed. |
| Strict JSON only | PASS | Each changed JSON file is parsed by its contract suite; insertions only, no comment or trailing comma. |
| Deterministic key order | PASS | `config/harness-parity-matrix.json` keeps the serialization that its gate test pins (features sorted by `id`); manifest and registry lines were inserted in the existing order with no reorder. |

### 4A. Python unit test policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Use Pytest | PASS | Two tests added to `tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py`. |
| Coverage expectation | PASS | The changed file: 98.23% line, 88.89% branch. |
| Focused unit tests | PASS | One test for publication of the stored resources, one for identity with the Claude library sources. |
| Mocking sparingly | PASS | No mock was added. |
| Organization | PASS | The tests are in the existing file that mirrors the module. |
| Naming conventions | PASS | `test_ux_approval_directory_publishes_stored_resources`, `test_ux_approval_resources_match_claude_lib_sources`. |
| Docstrings/comments | PASS | Each test has a docstring. |
| Use Pytest (toolchain) | PASS | Launcher `pytest` suite, `-n auto`. |
| No alternative test runners | PASS | Only the launcher was used. |

### 4B. PowerShell unit test policy

| Requirement | Status | Evidence |
| --- | --- | --- |
| Use Pester v6.x | PASS | Pester 6.2.0 on the host; `BeforeAll`, `Describe`, `Context`, `It -ForEach`, `Mock`, `Should -Invoke`. |
| Use PoshQC configuration | PASS | One `Invoke-PoshQCParallelTest` run through the launcher `pester` suite. |
| PowerShell 5.1 and 7.6+ compatible | N/A | PowerShell 7+ only, by repository rule. |
| Focused unit tests | PASS | See row `Isolation`. |
| Test behavior over implementation | PASS | Tests assert decisions, reason codes, output text, and seam calls; the source-text tests are limited to the purity and no-write rules that the spec states as such. |
| Mocking used sparingly | PASS | 12 of the 22 suite files use no `Mock`; the others mock the isolation baseline seams and upstream library functions (at most 9 `Mock` lines a file). |
| Organization | PASS | `tests/scripts/claude-hooks`, `tests/scripts/codex-hooks`, `tests/scripts/claude-lib/ux-approval`, and `tests/scripts/claude-runtime` mirror the source folders. |
| File naming | PASS | Every suite ends in `.Tests.ps1`. |
| Describe/Context/It structure | PASS | Each suite has one or more `Describe` blocks by concern. |
| Logical grouping | PASS | Groups by criterion family; the split follows `Describe` boundaries. |
| Docstrings/comments | PASS | Header comment per suite; fixture functions have a synopsis. |
| Use PoshQCTest command | PASS | Launcher `pester` suite only. |
| No alternative test runners | PASS | No other runner was used; the CI-only lane file was not run locally. |

### Coverage evidence checklist and template sections 5 to 10

| Item | Status | Evidence |
| --- | --- | --- |
| TypeScript baseline coverage artifact | PASS | `evidence/baseline/jest-extension-baseline.2027-01-01T10-21.md`. |
| TypeScript post-change coverage artifact | PASS | `evidence/qa-gates/jest-extension-final.*.md`. |
| PowerShell baseline coverage artifact | PASS | `evidence/baseline/pester-baseline.2027-01-01T10-21.md`. |
| PowerShell post-change coverage artifact | PASS | `evidence/qa-gates/pester-final.*.md`. |
| Per-language comparison summary | PASS | `evidence/qa-gates/coverage-delta.*.md`; Python: `pytest-baseline` and `pytest-final`. |
| 5. Test coverage detail | PASS | `ac-status` lists each criterion with its inventory rows and tests. |
| 6. Test execution metrics | PASS | Durations and totals in the three final gate artifacts. |
| 7. Code quality checks | PASS | The three `final-qc-static` artifacts. |
| CI cross-check | N/A | This child opens no pull request and has no CI run on its head; AC-59 to AC-62 are pending integration CI. |
| 8. Gaps and exceptions | PASS | Listed in `Findings for review`; no test was removed or skipped; the three `expect-fail` tags of Phases 5 and 6 were removed in P6-T17. |
| 9. Summary of changes | PASS | `generation-and-scope` lists every changed file. |
| 10. Compliance verdict | PASS | The executor's reading is that the change complies, with the open points above; the verdict of record is that of the independent audit. |

## Code review template

| Item | Status | Evidence |
| --- | --- | --- |
| Executive summary and findings table | PASS | `Findings for review` above. |
| Python implementation audit | PASS | Two lines: one path constant and one tuple entry in the form of the `ux-workflow` entries; no new public function. |
| TypeScript implementation audit | PASS | One line: the pair `[".codex/lib/ux-approval", "lib/ux-approval"]` in `VIRTUAL_RESOURCE_DIRECTORIES`; no suppression; one test added. |
| PowerShell implementation audit: what changed well | PASS | Pure twins, seam-driven entries, one reason-code table, fail-closed boundary and never-blocking capture as the spec states. |
| PowerShell implementation audit: API and safety notes | PASS | `CmdletBinding` and `OutputType` on every function; see the `ShouldProcess` note under `Findings for review`. |
| PowerShell implementation audit: error handling and logging | PASS | Errors become reason codes or context text; no silent catch; the hooks write no log file. |
| C# implementation audit | N/A | No C# file changed. |
| Test quality audit: determinism | PASS | See row `Determinism`. |
| Test quality audit: isolation | PASS | See rows `Independence` and `Isolation`; the discovery guard for the gate suites passes after the correction of this loop. |
| Test quality audit: speed | PASS | See row `Fast execution`. |
| Test quality audit: diagnostics | PASS | See row `Clear failure messages`. |
| No secrets in code | PASS | No credential, key, or receipt is committed; the search for secret-like assignments in the new files finds only the local variable `$token` of the command scanner. Receipts are written outside the workspace and are never staged. |
| No unsafe subprocess or command construction | PASS | The new files contain no `Invoke-Expression`, no `Start-Process`, and no executable call; command text is parsed, never run. |
| Input validation at boundaries | PASS | Envelopes are parsed and checked field by field; the prompt has one fixed form; paths are normalized and a `..` segment is never exempt. |
| Error handling remains explicit | PASS | See row `Error handling`. |
| Configuration / path handling is safe | PASS | The store root is asserted to lie outside the repository (AC-10); the boundary denies a visible write to the store (AC-38); patterns are anchored and case-sensitive. |
| Research log | N/A | No external source was consulted in this task. |
| Verdict | PASS | No blocking finding in the executor's reading; the four points above are for the reviewer. |

## Feature audit template

| Item | Status | Evidence |
| --- | --- | --- |
| Scope and baseline | PASS | Scope base ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9; Phase 0 baseline artifacts under `evidence/baseline/`. |
| Acceptance criteria inventory | PASS | 86 criteria in `spec.md`, 23 in `user-story.md`; both files are checkbox-backed. |
| Acceptance criteria evaluation | PASS | `evidence/qa-gates/ac-status.*.md`: 82 and 22 pass; AC-59 to AC-62 and US-23 are pending integration CI and are not counted as pass. |
| Summary | PASS | `ac-status` output summary. |
| Acceptance criteria check-off | PASS | Done in P7-T10 in both source files. |
| AC Status Summary | PASS | `spec.md`: 86 total, 82 checked, 4 unchecked. `user-story.md`: 23 total, 22 checked, 1 unchecked. |
