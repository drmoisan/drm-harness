# Self-review (issue #1330)

Timestamp: 2027-01-02T11-55
Head: a4441980801bc785a15416338eae73a7bf64952a (the commit of the final gates; later commits change the feature folder only)
Scope: diff from BASE 338728e33 to `HEAD`
Command: `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and a review of the diff
EXIT_CODE: 0

## Policy audit (`template`)

| Section | Item | Result | Evidence |
| --- | --- | --- | --- |
| 1.1 | Independence | PASS | Each test builds its own in-memory run. The suites pass in parallel shards and workers. |
| 1.1 | Isolation | PASS | Writer tests cover one refusal, precedence pair, or render rule each. Acceptance tests cover one scenario each. |
| 1.1 | Fast Execution | PASS | The 10 acceptance files and the writer suites run in about 12 seconds together. |
| 1.1 | Determinism | PASS | Clock, receipts, files, and PNG bytes are injected. The golden run has no path-derived value. |
| 1.1 | Readability & Maintainability | PASS | Names state the scenario. Shared setup is in two fixture files. |
| 1.2 | Baseline Coverage Documented | PASS | `phase0-pester`, `phase0-pytest`, and `phase0-jest-extension` under `evidence/baseline/`. |
| 1.2 | No Coverage Regression | PASS | `coverage-comparison`: no drop in any file or repository figure. |
| 1.2 | Changed Files Meet Thresholds | PASS | Lowest line figure of a changed file 98.25%; lowest branch figure 88.89%. |
| 1.2 | New Code Coverage ≥90% | PASS | The three new PowerShell files have 100% line coverage. |
| 1.2 | Comprehensive Coverage | PASS | Each refusal code, adapter, render section, and command-line exit has tests. |
| 1.2 | Positive Flows | PASS | Created and Unchanged results; UX-02 on both runtimes. |
| 1.2 | Negative Flows | PASS | Eight refusal codes, seven precedence pairs, four UX-07 defects, and four approvals without an owner decision. |
| 1.2 | Edge Cases | PASS | CRLF input, a level-two marker in each input place and at each nesting level, members named `Keys`, `Values`, and `Count`, non-ASCII text, an entry without citations, and a backslash root. |
| 1.2 | Error Handling | PASS | Exit codes 1 and 2, resolver failure before a write, and unreadable files. |
| 1.2 | Concurrency | N/A | The writer is a single run. The Penpot session lock is covered by UX-12. |
| 1.2 | State Transitions | PASS | G1 to G4 in UX-02, invalidation in UX-08, and resumption in UX-09. |
| 1.3 | Clear Failure Messages | PASS | Assertions in loops carry `-Because` with the path or the reason code. |
| 1.3 | Arrange-Act-Assert Pattern | PASS | The longer tests mark the three parts. |
| 1.3 | Document Intent | PASS | Each new test file has a help block or a docstring. |
| 1.4 | Avoid External Dependencies | PASS | No process, network call, or temporary file; the traceability test scans the folders for the cmdlets. |
| 1.4 | Use Mocks/Stubs | PASS | Mocks stand only at host seams: Chrome, the Penpot journal file, and the `gh` client. |
| 1.4 | Environment Stability | PASS | No test reads an environment variable or the working directory. See the Windows section. |
| 1.5 | Pre-submission Review | PASS | This file. The independent review of the cycle follows after this delegation. |
| 2.1 | Clarify the objective | PASS | `spec.md` and `user-story.md` of #1330. |
| 2.1 | Read existing change plans | PASS | `upstream-contracts` and `epic-inventory` records of Phase 0. |
| 2.1 | Document the plan | PASS | `plan.2026-12-30T20-19.md` and `remediation-plan.2027-01-02T11-17.md`. |
| 2.2 | Simplicity first | PASS | Eight ordered checks and one renderer; no new scheduler, schema, or configuration key. |
| 2.2 | Reusability | PASS | The writer calls the UX library and the receipt library; the acceptance loader reuses three fixture files. |
| 2.2 | Extensibility | PASS | Seams are named parameters with defaults in the command line. |
| 2.2 | Separation of concerns | PASS | Decision, rendering, and command line are three files. |
| 2.3 | Cohesive modules | PASS | See the row above. |
| 2.3 | At or below the 800-line hard limit | PASS | Largest changed script file 541 lines; see `coverage-comparison`. |
| 2.3 | Public vs internal | PASS | Each module exports its public functions explicitly. |
| 2.3 | No circular dependencies | PASS | The writer imports the library; no library module imports the writer. |
| 2.4 | Descriptive names | PASS | Approved verbs and domain nouns. |
| 2.4 | Docs/docstrings | PASS | Public functions have help blocks. Python functions have docstrings. The user document is `docs/ux-gated-workflow.md`. |
| 2.4 | Comment why, not what | PASS | Comments state reasons, for example for the joined cmdlet name in the writer test. |
| 2.5 | 1. Formatting | PASS | Final-QC static artifacts: 0 files to change. |
| 2.5 | 2. Linting | PASS | Final-QC static artifacts: 0 findings. |
| 2.5 | 3. Type checking | PASS | Pyright and TSC: 0 errors. |
| 2.5 | 4. Testing | PASS | Pester 45488, pytest 18129, and Jest 7940 passed; 0 failed. |
| 2.5 | Full toolchain loop | PASS | One clean pass on one `Head:` without a restart. |
| 2.5 | Explicit reporting | PASS | Six final-QC artifacts with command and exit code. |
| 2.6 | Summarize changes | PASS | Commit messages and this evidence folder. |
| 2.6 | Design choices explained | PASS | `## Open Questions / Notes` of the plan, with MS-7, MS-8, and Q-A to Q-D. |
| 2.6 | Update supporting documents | PASS | `README.md`, `docs/ux-gated-workflow.md`, and four copies of the brief. |
| 2.6 | Provide next steps | PASS | `pending-integration-ci` record. |
| 3A.1 | Formatting with Black | PASS | 0 files to change. |
| 3A.1 | Linting with Ruff | PASS | 0 findings; no suppression added. |
| 3A.1 | Type checking with Pyright | PASS | 0 errors. |
| 3A.1 | Testing with Pytest | PASS | 18129 passed. |
| 3A.2 | Strong typing | PASS | All new test functions are typed; no `Any`. |
| 3A.2 | Dataclasses for value objects | N/A | No value object added. |
| 3A.2 | Protocols/ABCs for interfaces | N/A | No interface added. |
| 3A.2 | Avoid utility classes | PASS | No class added. |
| 3A.3 | Specific exceptions | N/A | No exception handling added in Python. |
| 3A.3 | Logging over print | PASS | No `print` added. |
| 3A.3 | Invariants at construction | N/A | No class added. |
| 3B.1 | Formatting with Invoke-Formatter | PASS | 0 of 1343 and 0 of 995 files to change. |
| 3B.1 | Linting with PSScriptAnalyzer | PASS | 0 findings. |
| 3B.1 | Fix all findings | PASS | No finding is open. Each suppression in new test fixtures states its justification. |
| 3B.1 | PowerShell 5.1 & 7.6+ compatible | N/A | The repository policy requires PowerShell 7 and later only. The gates ran on PowerShell 7. |
| 3B.2 | Advanced functions | PASS | Production functions declare `CmdletBinding`. |
| 3B.2 | Parameter validation | PASS | Mandatory parameters are declared; the command line validates its arguments and exits 2. |
| 3B.2 | Avoid global state | PASS | No global variable. Loader variables are in the script scope of the test file. |
| 3B.2 | Error handling | PASS | The modules stop on errors; the two typed catches map an unreadable file to null, and the writer then refuses. |
| 3B.3 | Cohesive and at or below the 800-line hard limit | PASS | Writer files have at most 499 lines. |
| 3B.3 | Approved verbs | PASS | PSScriptAnalyzer reports no verb finding. |
| 3B.3 | Comment why | PASS | See section 2.4. |
| 3B.4 | Step 1: Format | PASS | Exit 0. |
| 3B.4 | Step 2: Analyze | PASS | Exit 0. |
| 3B.4 | Step 3: Type check | N/A | Not applicable for PowerShell. |
| 3B.4 | Step 4: Test | PASS | Exit 0. |
| 3B.4 | Rerun loop if needed | PASS | One pass in this cycle; no restart was needed. |
| 3C.1 | Formatting with shfmt | N/A | No Bash file changed. |
| 3C.1 | Linting with shellcheck | N/A | No Bash file changed. |
| 3C.1 | Testing with bats | N/A | No Bash file changed. |
| 3C.2 | Portable shebang | N/A | No Bash file changed. |
| 3C.2 | Error handling | N/A | No Bash file changed. |
| 3C.2 | At or below the 800-line hard limit | N/A | No Bash file changed. |
| 3D.1 | Formatting with jq | N/A | None of the 7 changed JSON files is in the governed globs of `format_json`. |
| 3D.1 | Schema validation | N/A | None of the 7 files is governed. The matrix, pack manifest, and substitution suites check their shape, and the fixture state passes `validate_ux_state_text`. |
| 3D.1 | Required $schema | N/A | Not governed. The new substitutions file names its `$schema`. |
| 3D.2 | Strict JSON only | PASS | Strict parsers read all 7 files in the tests. |
| 3D.2 | Deterministic key order | N/A | Not governed. Matrix and manifest entries are at their sorted positions. |
| 4A.1 | Use Pytest | PASS | Launcher `pytest` suite. |
| 4A.1 | Coverage expectation | PASS | 98.25% line and 88.89% branch for the changed module. |
| 4A.2 | Focused unit tests | PASS | See section 1.1. |
| 4A.2 | Mocking sparingly | PASS | In-memory fakes of the existing test support only. |
| 4A.2 | Organization | PASS | Tests mirror the source tree; the acceptance suite has its own folder by plan. |
| 4A.3 | Naming conventions | PASS | `test_` names state the behavior. |
| 4A.3 | Docstrings/comments | PASS | Present. |
| 4A.4 | Use Pytest | PASS | Launcher `pytest` suite. |
| 4A.4 | No Alternative Test Runners | PASS | Every suite ran through the launcher. |
| 4B.1 | Use Pester v6.x | PASS | The suites use `-ForEach` data, `BeforeDiscovery`, and module-scoped mocks. |
| 4B.1 | Use PoshQC Configuration | PASS | `Invoke-PoshQCParallelTest` through the launcher. |
| 4B.1 | PowerShell 5.1 & 7.6+ Compatible | N/A | PowerShell 7 and later only. |
| 4B.2 | Focused Unit Tests | PASS | See section 1.1. |
| 4B.2 | Test Behavior Over Implementation | PASS | Tests assert exit codes, output, and written bytes. |
| 4B.2 | Mocking Used Sparingly | PASS | See section 1.4. |
| 4B.2 | Organization | PASS | Tests mirror the source tree; the acceptance suite has its own folder by plan. |
| 4B.3 | File Naming | PASS | `*.Tests.ps1`; the loader and the fixtures have other names. |
| 4B.3 | Describe/Context/It Structure | PASS | Used in each file. |
| 4B.3 | Logical Grouping | PASS | One acceptance file for each scenario group. |
| 4B.3 | Docstrings/Comments | PASS | Help blocks and helper comments. |
| 4B.4 | Use PoshQCTest Command | PASS | Through the launcher. |
| 4B.4 | No Alternative Test Runners | PASS | Every suite ran through the launcher. |
| Summary | Temporary scripts deleted | PASS | Helper scripts are outside the repository, in `SCRATCH`; none is committed. |
| Summary | Ongoing tooling scripts tested | PASS | The writer script is the only new tool, with 100% line coverage. |
| 5 | Coverage detail | PASS | `final-qc-pester`, `final-qc-pytest`, and `final-qc-jest-extension`. |
| 6 | Execution metrics | PASS | Pester 427 s, pytest 125 s, Jest 34 s. |
| 7 | Code quality checks | PASS | See sections 2.5 and 3. |
| CI Cross-check | Claimed CI outcomes | N/A | No CI result is claimed; see `pending-integration-ci`. |
| 8 | Gaps and exceptions | PASS | The gaps are the pending integration CI and the two open owner-session items. |
| 8 | Removed or skipped tests | PASS | None removed. The 13, 7, and 1 skipped tests are those of the baseline. |

## Code review (`code-review-template`)

| Item | Result | Evidence |
| --- | --- | --- |
| Findings table | PASS | No open finding. F1 to F5 of the first review are corrected, see `## Findings of the First Review`. F6 to F8 need no change by the remediation inputs. |
| Python: typing and API | PASS | The publisher gains one constant pair list entry for each folder; its API is unchanged. |
| Python: error handling and logging | PASS | Unchanged. |
| TypeScript: type safety | PASS | Two entries in a typed constant; no suppression. |
| TypeScript: error handling | PASS | Unchanged. |
| PowerShell: API and safety | PASS | The fixture switch works only together with injected seams, and a test proves it. |
| PowerShell: error handling | PASS | A refusal is one line with a code and a relative path, and it writes nothing. |
| C# implementation | N/A | No C# file changed. |
| Test quality: determinism, isolation, speed, diagnostics | PASS | See sections 1.1 and 1.3. |
| No secrets in code | PASS | The leak scan reports 0 failures. No receipt or credential is committed; fixture receipts have repeated-digit hashes. |
| No unsafe subprocess or command construction | PASS | The writer starts no process. |
| Input validation at boundaries | PASS | Slug, slice number, state, records, manifests, and handoff input are validated before a write. |
| Error handling remains explicit | PASS | Each failure has its own code. |
| Configuration and path handling is safe | PASS | Record paths outside the approvals folder and absolute paths are refused. |

## Feature audit (`feature-audit-template`)

The number is the line of the criterion in its file. `N/A` marks a criterion that only the integration pull request can decide; it stays unchecked.

| Criterion | Result | Evidence |
| --- | --- | --- |
| spec.md:212 | PASS | `UX-14 handoff output equals the golden fixture entry`; `success exits 0 and prints Created (fixture)` |
| spec.md:213 | PASS | `entry subsections appear in order and are non-empty (fixture)`; `acceptance criteria carry their evidence (fixture)` |
| spec.md:214 | PASS | `cites each manifest entry with its recomputed hash (fixture)`; `citations sort ordinally by gate then target (fixture)` |
| spec.md:215 | PASS | `cites a Penpot target by IDs and export hash (fixture)`; `cites a G3 combined candidate alone (fixture)`; `cites a shared foundation with its own approval (fixture)` |
| spec.md:216 | PASS | `manifest hash equals the citations text hash (fixture)`; `citations path is under the ux handoff folder (fixture)` |
| spec.md:217 | PASS | `rerun exits 0 with Unchanged and no write (fixture)`; `UX-14 handoff rerun over the fixture reports Unchanged` |
| spec.md:218 | PASS | `refusal <Case> exits 1 with one stderr line and no write (fixture)` |
| spec.md:219 | PASS | `precedence <Case> reports the earlier code (fixture)`, seven pairs |
| spec.md:220 | PASS | `APPROVAL_RECORD_INVALID for <Case> (fixture)` |
| spec.md:221 | PASS | `MANIFEST_HASH_MISMATCH for <Case> (fixture)`, the ordinal-first test, and `MANIFEST_HASH_MISMATCH names an evidence file called Keys (fixture)`; `UPSTREAM_GATE_NOT_CURRENT for <Case> (fixture)` |
| spec.md:222 | PASS | `exits 2 for <Case> with no write`; `the script ends with exit code 2 for an unknown argument`; the seams are injected |
| spec.md:223 | PASS | `golden fixture entry is ASCII with six section headings`; `heading guard escapes <Name> (fixture)`; `input text in <Place> starts no section for the <Reader> reader (fixture)`; `renders U+2014 and emits only ASCII (fixture)` |
| spec.md:224 | PASS | `writer files contain no gh, git, or mcp__ invocation`; `writer file and parameter names avoid denied tokens` |
| spec.md:225 | PASS | `upstream function <Case> occurs only inside its adapter` |
| spec.md:226 | PASS | `test_golden_entry_promotes_with_every_subsection_and_citation`. The issue title is `Feature: ux-sample-slice-1`; the criterion names the part after the prefix, as [P4-T4] states. |
| spec.md:227 | PASS | `writer file <Case> is byte-identical in each copy`, for all three writer files |
| spec.md:231 | PASS | `ux-implementation-handoff-skill-contract.Tests.ps1`; `test_push_down_codex_and_agents_resource_contracts.py` |
| spec.md:232 | PASS | `Invoke-HarnessGeneration.ps1 -Check` exit 0 in `final-qc-static-powershell` |
| spec.md:233 | PASS | `<Case> names the post-success procedure in order`; `<Case> enforcement boundary names each uncovered path`; the skill names `docs/ux-gated-workflow.md` |
| spec.md:234 | PASS | `parity matrix holds the <Id> entry`; both RepoGate suites in `final-qc-pester` |
| spec.md:238 | PASS | `epic-inventory.2027-01-02T09-37.md`; `test_ux_epic_pack_manifest_placement.py`. By decision Q-D, `references/standard.md` of a shared skill is listed in the Codex `shared.json` only. |
| spec.md:239 | PASS | The route existed upstream and is verified in both publishers by the `ux-workflow` directory tests, which also cover the writer files |
| spec.md:240 | PASS | `final-qc-pytest`, `final-qc-jest-extension`, and `final-qc-static-python` |
| spec.md:241 | PASS | `codex-only-ux-install.test.ts`, 8 tests |
| spec.md:242 | PASS | The two UX-16 tests of `UxAcceptance.Distribution.Tests.ps1`; `coverage-comparison`: no new failing test |
| spec.md:243 | PASS | Scope check in `coverage-comparison` |
| spec.md:247 | PASS | `fixture tree holds txt sources and no dev or artifacts folder` |
| spec.md:248 | PASS | `every fixture approval, receipt, and Penpot object is labeled`; `every test using a fixture object names fixture`; `UX-02 writes fixture receipts only to the in-memory seam` |
| spec.md:249 | PASS | `UX-02 drives G1 to G4 and hands off the approved scope (fixture)`, on both runtimes |
| spec.md:250 | PASS | `traceability holds one row per scenario` |
| spec.md:251 | PASS | `UxAcceptance.Traceability.Tests.ps1` |
| spec.md:252 | PASS | `UX-12 note names Penpot authentication and the runbook`; `UX-12 <Case> is reported and scope is preserved (fixture)` |
| spec.md:253 | PASS | The three final test gates; `no acceptance or writer test file starts a process, writes a temporary file, or uses the network` |
| spec.md:254 | N/A | Pending integration CI |
| spec.md:255 | N/A | Pending integration CI |
| spec.md:259 | PASS | `mechanically enforced names <Case>`; `agent policy names <Case>` |
| spec.md:260 | PASS | The `Documentation` context of `UxAcceptance.Traceability.Tests.ps1` |
| spec.md:261 | PASS | `brief copy <Case> names both pinning tests`; `test_execution_environment_brief_contracts.py` |
| spec.md:265 | PASS | `coverage-comparison` |
| spec.md:266 | PASS | `coverage-comparison`, section File size |
| spec.md:267 | PASS | The six final-QC artifacts on one `Head:` |
| spec.md:268 | N/A | Pending integration CI |
| spec.md:272 | PASS | This table and the traceability data |
| spec.md:273 | N/A | Pending integration CI, because the Windows jobs have not run |
| spec.md:274 | PASS | The test files of the diff |
| spec.md:275 | PASS | The refusal, precedence, render, and command-line suites |
| spec.md:276 | PASS | `README.md`, `docs/ux-gated-workflow.md`, and the brief |
| spec.md:277 | PASS | Not applicable: the spec adds no telemetry. The result and refusal lines are tested. |
| spec.md:278 | PASS | The six final-QC artifacts |
| spec.md:281 | PASS | The writer suites, 100% line coverage |
| spec.md:282 | PASS | The ten files under `tests/scripts/ux-workflow/acceptance/` |
| spec.md:283 | PASS | See spec.md:238 to spec.md:241 |
| user-story.md:46 | PASS | See spec.md:212 to spec.md:215; `renders an object with a member named Keys`; `refuses evidence that is an object of blank members (fixture)` |
| user-story.md:47 | PASS | See spec.md:218 to spec.md:221 |
| user-story.md:48 | PASS | `two renders are byte-identical (fixture)`; see spec.md:217 |
| user-story.md:49 | PASS | See spec.md:226; `test_escaped_markers_start_no_section`; `input text in <Place> starts no section for the <Reader> reader (fixture)` |
| user-story.md:50 | PASS | See spec.md:224 and spec.md:233 |
| user-story.md:51 | PASS | See spec.md:231, spec.md:232, and spec.md:234 |
| user-story.md:52 | PASS | See spec.md:238 to spec.md:240 |
| user-story.md:53 | PASS | See spec.md:241 |
| user-story.md:54 | PASS | See spec.md:242 |
| user-story.md:55 | PASS | The acceptance suite on fixtures and the traceability table; the live part of UX-12 stays open |
| user-story.md:56 | PASS | See spec.md:248 |
| user-story.md:57 | PASS | `docs/ux-gated-workflow.md`, section Limits; `only UX-12 is unverified-live` |
| user-story.md:58 | PASS | See spec.md:259 and spec.md:260 |
| user-story.md:59 | N/A | Pending integration CI |

## Findings of the First Review

| Finding | Result | Evidence |
| --- | --- | --- |
| F1 | PASS | `ConvertTo-UxHandoffBlock` and `Get-UxHandoffManifestRefusal` read the table through `PSBase`. Tests: `renders an object with a member named Keys`, `renders an object with members named Values and Count`, `MANIFEST_HASH_MISMATCH names an evidence file called Keys (fixture)`. |
| F2 | PASS | A backslash stands before the marker at every nesting level (text, list item with its first line, nested object value, criterion, evidence, uncertainty), so neither the promotion reader nor the folder reader ends a section there. Tests: 13 input places for each of the 2 readers, the render rows, and the real section functions of both steps in `test_escaped_markers_start_no_section`. |
| F3 | PASS | Row A02 names the existing test of `UxAcceptance.Traceability.Tests.ps1`. |
| F4 | PASS | An object without a member that states something is incomplete. Tests: `reads <Case> as <Expected>` and the two refusals and one acceptance of the refusal file. |
| F5 | PASS | Trailing dots end a protected name. Tests: three denied forms for each of two agents, and four admitted look-alikes. |

## Contract Rows

| Row | Result | Evidence |
| --- | --- | --- |
| Superseded statements | PASS | A search for `leading space`, `leading blank`, `one leading`, and `heading guard indents` over the three module locations, the tests, every copy of the handoff skill, `docs/ux-gated-workflow.md`, and the main plan finds one line, the docstring of `test_blank_before_a_marker_ends_a_section_for_the_folder_reader`, which states why a blank is not enough and is correct. The review and remediation records and the evidence of the first pass keep their text as history. The U4 paragraph of the hook states the dot rule, and the brief bullet of the hook stays correct. |
| Multi-runtime edge values | N/A | No rule that two runtimes implement changed. The writer and the hook exist in PowerShell only, and the two section readers were not changed. |
| Requirement test inventory | PASS | The test of each `TEST:` row of `remediation-plan.2027-01-02T11-17.md` exists and passed in the final gates. |

## Windows-Sensitive Points

Files checked: every production and test file of the diff. No Windows host was available, so each result is a review of the code; the Windows jobs of the integration pull request decide.

| Point | Files checked | Result | Finding |
| --- | --- | --- | --- |
| Path separators in compared and hashed paths | `Invoke-UxImplementationHandoff.ps1`, `UxImplementationHandoff.psm1`, `UxEvidenceCapture.psm1`, `UxAcceptanceFixture.ps1`, `UxAcceptance.*.Tests.ps1`, `codex-only-ux-install.test.ts`, the three pytest files, `enforce-ux-agent-write-scope.ps1` | PASS | The writer replaces `\` in the root, and every hashed or cited path is repository-relative with `/`. The seams of the loader replace `\` before each lookup. The traceability test replaces it after `GetRelativePath`. Python uses `as_posix()`, and the Jest test converts its root. |
| Line endings in byte comparisons and hashes | `expected/ux-sample-slice-1.md`, the `.txt` fixtures, the stored library copies, the golden, parity, and publisher tests, the files changed in this cycle | PASS | `.gitattributes` sets `* text=auto eol=lf`, so these files have LF on each host. No changed file holds CR. The writer writes LF and hashes raw bytes. The skill section reader of UX-01 normalizes CRLF. |
| Executable file modes | all added files | PASS | Each added file has the mode 100644. No test reads a mode, and scripts start through `pwsh -File`. |
| Case-insensitive paths | all added files, `test-name-uniqueness.Tests.ps1` | PASS | No two paths of the tree differ by letter case only. The test-name suite passes. Comparisons of paths and names are ordinal. The write-scope hook compares the two protected names of rule U4 without letter case, and trailing dots, which Windows removes from a path segment, now end a name. Limit: rule U3 compares file-tool paths as resolved text, with letter case and without dot removal. The remediation plan keeps U3 unchanged, so a file-tool path such as `approvals./x` is not judged as the protected folder; this is recorded for the coordinator as an observation outside F5. |
| Absolute-path forms with a drive letter | `UxAcceptanceFixture.ps1`, `UxAcceptance.DiscoveryToHandoff.Tests.ps1`, `Invoke-UxImplementationHandoff.ps1`, `UxImplementationHandoff.Render.Tests.ps1`, the publisher tests | PASS | `GetFullPath` can add a drive letter to the synthetic root only inside the repository key. Each side computes the key with the same function, and the golden run uses a fixed repository value. A test runs the writer with a root below `C:\`. |
| Child-process quoting | all added files | PASS | No added production file or test starts a process. The capture test replaces the process seam. The traceability test forbids the process cmdlet in both folders. |

Output Summary: no FAIL row. One observation outside the plan: the limit of rule U3 under case-insensitive paths. Open for the integration pull request: the Windows jobs, the integration lane, and the required checks.
