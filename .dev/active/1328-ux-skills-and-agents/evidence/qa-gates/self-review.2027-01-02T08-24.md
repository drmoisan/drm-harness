# Self-review (#1328)

Timestamp: 2027-01-02T08-24
Command: resolve_policy_audit_template_asset (template, code-review-template, feature-audit-template); git diff of the merge base of origin/main and HEAD; git diff against the integration branch
EXIT_CODE: 0
Output Summary: 153 PASS, 0 FAIL, 20 N/A. No finding needed a fix, so no gate was run again.

Head reviewed: 827a8a2bf5eebfa55ffb489daf77a31679e90287
Merge base of origin/main and HEAD: 633d0cbb45a65eacdcf48aa5bffe05cdf7284954
Scope: that diff also contains the merged children of the epic, which their own reviews cover. The rows below judge the part of this child, which is the diff against the integration branch at 128a6b99208422720a4fca8f44d0ac510fab9cb9.
Templates: resolved through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`.
Languages: PowerShell, Python, TypeScript, JSON, and Markdown. TypeScript has no section of its own in the policy template; its results are in `final-qc.static.typescript` and `final-qc.jest-extension` (0 findings, 7928 passed, no coverage drop).
Scratch scripts: they live in SCRATCH, outside the repository, and none is committed.
This is a self-review. It does not replace the independent review.

## Policy audit checklist

| Section | Item | Result | Evidence |
| --- | --- | --- | --- |
| 1.1 Core Principles | Independence | PASS | rows build their own payloads; no order dependence; the launcher runs the files in parallel shards |
| 1.1 Core Principles | Isolation | PASS | one rule or one structural statement per case |
| 1.1 Core Principles | Fast Execution | PASS | hook suite about 1 second; contract suite about 3 seconds for 385 cases |
| 1.1 Core Principles | Determinism | PASS | synthetic payloads and an injected profile resolver; no clock, no random value, no network |
| 1.1 Core Principles | Readability & Maintainability | PASS | case names state the rule and its identifier; the contract suite is table-driven |
| 1.2 Coverage and Scenarios | Baseline Coverage Documented | PASS | the three phase0-baseline artifacts of 2027-01-02T07-10 |
| 1.2 Coverage and Scenarios | No Coverage Regression | PASS | coverage-comparison: no per-file and no repo-wide drop |
| 1.2 Coverage and Scenarios | Changed Files Meet Thresholds | PASS | lowest changed file: 95.28% line and 90.91% branch coverage |
| 1.2 Coverage and Scenarios | New Code Coverage ≥90% | PASS | the new hook has 100.00% line coverage (84 of 84); the added lines of the changed files are covered |
| 1.2 Coverage and Scenarios | Comprehensive Coverage | PASS | each hook function has a case; each rule U0 to U6 has allow and deny cases where both exist |
| 1.2 Coverage and Scenarios | Positive Flows | PASS | findings writes, unprotected calls, per-band routing, accepted receipts |
| 1.2 Coverage and Scenarios | Negative Flows | PASS | every deny rule, missing target, malformed envelope, rejected receipt |
| 1.2 Coverage and Scenarios | Edge Cases | PASS | .., ., and empty segments, backslashes, repeated slashes, case variant, look-alike names, sibling folder, quoted paths |
| 1.2 Coverage and Scenarios | Error Handling | PASS | resolver that throws or returns nothing, empty tool_input, failed imports, failed guard |
| 1.2 Coverage and Scenarios | Concurrency | N/A | the change has no concurrent code |
| 1.2 Coverage and Scenarios | State Transitions | N/A | the code has no state; the skill text defines the gate states |
| 1.3 Test Structure and Diagnostics | Clear Failure Messages | PASS | -Because text names the file, the label, or the reason |
| 1.3 Test Structure and Diagnostics | Arrange-Act-Assert Pattern | PASS | short cases in the three steps; table rows hold the arranged input |
| 1.3 Test Structure and Diagnostics | Document Intent | PASS | each new test file has a help block with scope and fixture rules |
| 1.4 External Dependencies and Environment | Avoid External Dependencies | PASS | no process, network, or temporary file; the leak scan reports 0 failures |
| 1.4 External Dependencies and Environment | Use Mocks/Stubs | PASS | two mocks: tool_input reader (U0 order) and Join-Path (import failures) |
| 1.4 External Dependencies and Environment | Environment Stability | PASS | no case reads the user profile; console streams and the variable are restored in finally |
| 1.5 Policy Audit Requirement | Pre-submission Review | PASS | this file; the independent review follows in S8 |
| 2.1 Before Making Changes | Clarify the objective | PASS | issue #1328, spec.md, and user-story.md |
| 2.1 Before Making Changes | Read existing change plans | PASS | epic #1325, the reconciliation record, and the merged #1326, #1327, #1329, and #1369 code |
| 2.1 Before Making Changes | Document the plan | PASS | plan.2026-12-30T20-19.md, executed in order |
| 2.2 Design Principles | Simplicity first | PASS | one function per hook rule; no new library; the skills call the merged functions |
| 2.2 Design Principles | Reusability | PASS | the hook uses the shared payload reader, the dependency guard, and the receipt-store function |
| 2.2 Design Principles | Extensibility | PASS | write-scope areas and agent families are extended through their existing tables |
| 2.2 Design Principles | Separation of concerns | PASS | rule functions return decisions; the entry point reads and writes |
| 2.3 Module & File Structure | Cohesive modules | PASS | one hook, four skills, and three agents, each with one purpose |
| 2.3 Module & File Structure | At or below the 800-line hard limit | PASS | largest changed code or test file with a measured count: 541 lines (the contract suite, guidance tier); the hook has 241; the file-size check is part of the pytest gate |
| 2.3 Module & File Structure | Public vs internal | PASS | hook functions carry the UxAgentWriteScope noun; no new public TypeScript or Python function |
| 2.3 Module & File Structure | No circular dependencies | PASS | the hook imports two leaf modules; the TypeScript changes add no import |
| 2.4 Naming, Docs, and Comments | Descriptive names | PASS | names follow the sibling hooks and the Planned Contract Names |
| 2.4 Naming, Docs, and Comments | Docs/docstrings | PASS | help block with all rules and limits; docstrings in the new Python tests |
| 2.4 Naming, Docs, and Comments | Comment why, not what | PASS | comments give reasons, for example for the catch block and for the notebook_path key |
| 2.5 After Making Changes - Toolchain Execution | 1. Formatting | PASS | the three final-qc.static artifacts |
| 2.5 After Making Changes - Toolchain Execution | 2. Linting | PASS | the three final-qc.static artifacts: 0 findings |
| 2.5 After Making Changes - Toolchain Execution | 3. Type checking | PASS | Pyright and both TSC projects: 0 errors; not applicable for PowerShell |
| 2.5 After Making Changes - Toolchain Execution | 4. Testing | PASS | pester, pytest, and jest-extension: 0 failures |
| 2.5 After Making Changes - Toolchain Execution | Full toolchain loop | PASS | one pass; no restart was needed in the final loop |
| 2.5 After Making Changes - Toolchain Execution | Explicit reporting | PASS | each command, exit code, and count is in an artifact under evidence/ |
| 2.6 Summarize and Document | Summarize changes | PASS | one commit per task with its identifier |
| 2.6 Summarize and Document | Design choices explained | PASS | spec decisions DEC-1 and DEC-2; the choices inside the hook rules are in task-check.P2-T1 |
| 2.6 Summarize and Document | Update supporting documents | PASS | the execution-environment brief names the suite and the hook in its four copies |
| 2.6 Summarize and Document | Provide next steps | PASS | local-final-qc lists the criteria that wait for integration CI |
| 3A.1 Tooling & Baseline | Formatting with Black | PASS | final-qc.static.python: 0 findings |
| 3A.1 Tooling & Baseline | Linting with Ruff | PASS | final-qc.static.python: 0 findings |
| 3A.1 Tooling & Baseline | Type checking with Pyright | PASS | final-qc.static.python: 0 findings |
| 3A.1 Tooling & Baseline | Testing with Pytest | PASS | final-qc.pytest: 18118 passed, 0 failed |
| 3A.2 Python Design & Typing | Strong typing | PASS | new tests are fully annotated; Any only in casts of parsed JSON |
| 3A.2 Python Design & Typing | Dataclasses for value objects | N/A | no new value object |
| 3A.2 Python Design & Typing | Protocols/ABCs for interfaces | N/A | no new interface |
| 3A.2 Python Design & Typing | Avoid utility classes | PASS | no class added |
| 3A.3 Python Error Handling | Specific exceptions | N/A | no exception handling changed |
| 3A.3 Python Error Handling | Logging over print | PASS | no print added |
| 3A.3 Python Error Handling | Invariants at construction | N/A | no class added |
| 3B.1 Tooling & Baseline | Formatting with Invoke-Formatter | PASS | final-qc.static.powershell: 0 files to format, 0 findings |
| 3B.1 Tooling & Baseline | Linting with PSScriptAnalyzer | PASS | final-qc.static.powershell: 0 files to format, 0 findings |
| 3B.1 Tooling & Baseline | Fix all findings | PASS | 56 findings of the first draft of the contract suite were corrected in [P1-T10]; 0 remain |
| 3B.1 Tooling & Baseline | PowerShell 5.1 & 7.6+ compatible | N/A | the repository standard is PowerShell 7 and later; the code uses no feature above 7.0 |
| 3B.2 PowerShell Design & Safety | Advanced functions | PASS | each hook function has CmdletBinding and OutputType |
| 3B.2 PowerShell Design & Safety | Parameter validation | PASS | Mandatory, AllowNull, and AllowEmptyString state the accepted input |
| 3B.2 PowerShell Design & Safety | Avoid global state | PASS | script-scope constants only |
| 3B.2 PowerShell Design & Safety | Error handling | PASS | every error path of a UX agent call denies; no error is discarded |
| 3B.3 Structure, Naming, and Comments | Cohesive and at or below the 800-line hard limit | PASS | 241 lines |
| 3B.3 Structure, Naming, and Comments | Approved verbs | PASS | Get, Resolve, and Invoke; the analyzer reports nothing |
| 3B.3 Structure, Naming, and Comments | Comment why | PASS | see above |
| 3B.4 Running the Toolchain | Step 1: Format | PASS | final-qc.static.powershell: 0 files to format, 0 findings |
| 3B.4 Running the Toolchain | Step 2: Analyze | PASS | final-qc.static.powershell: 0 files to format, 0 findings |
| 3B.4 Running the Toolchain | Step 3: Type check | N/A | not applicable for PowerShell |
| 3B.4 Running the Toolchain | Step 4: Test | PASS | final-qc.pester: 44324 passed, 0 failed |
| 3B.4 Running the Toolchain | Rerun loop if needed | PASS | not needed in the final loop |
| 3C.1 Tooling & Baseline | Formatting with shfmt | N/A | no Bash file changed |
| 3C.1 Tooling & Baseline | Linting with shellcheck | N/A | no Bash file changed |
| 3C.1 Tooling & Baseline | Testing with bats | N/A | no Bash file changed |
| 3C.2 Bash Script Design | Portable shebang | N/A | no Bash file changed |
| 3C.2 Bash Script Design | Error handling | N/A | no Bash file changed |
| 3C.2 Bash Script Design | At or below the 800-line hard limit | N/A | no Bash file changed |
| 3D.1 JSON Tooling | Formatting with jq | PASS | format_json --check: the four new JSON sources are already formatted. The parity matrix, the routing configuration, and the dispatch registry keep their existing layout, which is not key-sorted |
| 3D.1 JSON Tooling | Schema validation | PASS | validate_json reports no changed file; its findings concern other files |
| 3D.1 JSON Tooling | Required $schema | PASS | present in the new JSON sources |
| 3D.2 JSON Structure | Strict JSON only | PASS | every changed file parses as strict JSON |
| 3D.2 JSON Structure | Deterministic key order | PASS | new sources are key-sorted; matrix entries are in ordinal order, which the repository gate checks |
| 4A.1 Framework and Scope | Use Pytest | PASS | final-qc.pytest: 18118 passed, 0 failed |
| 4A.1 Framework and Scope | Coverage expectation | PASS | repository 98.04% line, 95.60% branch |
| 4A.2 Test Style and Structure | Focused unit tests | PASS | one behavior per test |
| 4A.2 Test Style and Structure | Mocking sparingly | PASS | no mock in the Python tests |
| 4A.2 Test Style and Structure | Organization | PASS | tests mirror the source folders |
| 4A.3 Naming and Readability | Naming conventions | PASS | for example test_resolves_ux_agent_families_per_band |
| 4A.3 Naming and Readability | Docstrings/comments | PASS | present where the name does not suffice |
| 4A.4 Running the Toolchain | Use Pytest | PASS | final-qc.pytest: 18118 passed, 0 failed |
| 4A.4 Running the Toolchain | No Alternative Test Runners | PASS | only the launcher suites were used |
| 4B.1 Framework and Scope | Use Pester v6.x | PASS | final-qc.pester: 44324 passed, 0 failed |
| 4B.1 Framework and Scope | Use PoshQC Configuration | PASS | the launcher runs Invoke-PoshQCParallelTest with the repository settings |
| 4B.1 Framework and Scope | PowerShell 5.1 & 7.6+ Compatible | N/A | the repository standard is PowerShell 7 and later |
| 4B.2 Test Style and Structure | Focused Unit Tests | PASS | one rule per case |
| 4B.2 Test Style and Structure | Test Behavior Over Implementation | PASS | the cases judge the decision of a payload |
| 4B.2 Test Style and Structure | Mocking Used Sparingly | PASS | two mocks, see above |
| 4B.2 Test Style and Structure | Organization | PASS | tests mirror the source folders |
| 4B.3 Naming and Readability | File Naming | PASS | *.Tests.ps1 |
| 4B.3 Naming and Readability | Describe/Context/It Structure | PASS | contexts follow the rules U0 to U6 |
| 4B.3 Naming and Readability | Logical Grouping | PASS | by rule and by skill |
| 4B.3 Naming and Readability | Docstrings/Comments | PASS | help block in each new suite |
| 4B.4 Running the Toolchain | Use PoshQCTest Command | PASS | final-qc.pester: 44324 passed, 0 failed |
| 4B.4 Running the Toolchain | No Alternative Test Runners | PASS | only the launcher suites were used |

## Code review checklist

| Item | Result | Evidence |
| --- | --- | --- |
| No secrets in code | PASS | diff inspected; fixtures are synthetic and no receipt or credential is committed |
| No unsafe subprocess or command construction | PASS | no process is started; U4 reads the command as text and runs nothing |
| Input validation at boundaries | PASS | the envelope, the agent type, the tool name, and the target are checked; an unreadable UX call is denied |
| Error handling remains explicit | PASS | an error while a UX call is evaluated gives a U6 denial, which a case proves |
| Configuration / path handling is safe | PASS | lexical resolution of .., ., and empty segments; the store root comes from the merged function and fails closed |
| Findings table: Blocker or Major | PASS | none found in the self-review |
| Hook decision through the real dispatcher | PASS | three synthetic payloads gave the same decision through the dispatcher and through the hook alone (reviewer Bash, reviewer findings write, designer record write) |
| Skill text agrees with the merged functions | PASS | the worked call block ran on in-memory fixtures in [P1-T1]; a contract case checks every named function |

## Feature audit checklist

| Criterion | Result | Text | Evidence |
| --- | --- | --- | --- |
| AC-01 | PASS | `ux-orchestrate` source and every generated copy contain `## Operations` with the subsecti... | verified against the named cases and files of the final run |
| AC-02 | PASS | The Claude copy of `ux-orchestrate` has frontmatter `argument-hint` and an `## Invocation ... | verified against the named cases and files of the final run |
| AC-03 | PASS | `ux-orchestrate` `## Gate Order` contains a table whose gate rows are G1, G2, G3, G4 in th... | verified against the named cases and files of the final run |
| AC-04 | PASS | `ux-orchestrate` `## Gate Presentation` contains the labeled items `Review material:`, `Re... | verified against the named cases and files of the final run |
| AC-05 | PASS | `ux-orchestrate` `## Approval Recording` contains the labeled conditions `Gate match:`, `O... | verified against the named cases and files of the final run |
| AC-06 | PASS | `ux-orchestrate` `## Not Consent` lists agent recommendation, planning directive, owner-di... | verified against the named cases and files of the final run |
| AC-07 | PASS | `### Handoff Request` states the preconditions (G4 approved, not stale, no unresolved bloc... | verified against the named cases and files of the final run |
| AC-08 | PASS | `ux-brief` contains `## Application Audit`, `## Interview Batches`, `## Fact and Assumptio... | verified against the named cases and files of the final run |
| AC-09 | PASS | Every cited skill, agent, and repository path in the four skills resolves to an existing f... | verified against the named cases and files of the final run |
| AC-10 | PASS | UX-03: `ux-design` contains `## Structural Alternatives`, `## Visual Alternatives`, and `#... | verified against the named cases and files of the final run |
| AC-11 | PASS | UX-04: `ux-design` contains `## Revised and Combined Candidates`, which states that the ca... | verified against the named cases and files of the final run |
| AC-12 | PASS | UX-10: `ux-orchestrate` contains `## Readiness`, and `ux-review` contains `## Blocking Fin... | verified against the named cases and files of the final run |
| AC-13 | PASS | UX-15: `ux-orchestrate` `### Start` and `ux-design` `## Shared Visual Foundation Reuse` re... | verified against the named cases and files of the final run |
| AC-14 | PASS | `ux-review` contains `## Review Independence`, `## Findings`, `## Blocking Findings and Re... | verified against the named cases and files of the final run |
| AC-15 | PASS | `ux-design` contains `## State and Interaction Coverage` naming the states default, loadin... | verified against the named cases and files of the final run |
| AC-16 | PASS | `.claude/agents/ux-brief-facilitator.md`, `.claude/agents/ux-designer.md`, and `.claude/ag... | verified against the named cases and files of the final run |
| AC-17 | PASS | `ux-reviewer` `tools` contains no `Bash`, `Edit`, `MultiEdit`, `NotebookEdit`, or MCP entr... | verified against the named cases and files of the final run |
| AC-18 | PASS | `.codex/agents/<agent>.toml` exists for the three agents with the C3 model pair inserted b... | verified against the named cases and files of the final run |
| AC-19 | PASS | `ux-brief-facilitator`, `ux-designer`, and `ux-reviewer` are members of `codex_model_polic... | verified against the named cases and files of the final run |
| AC-20 | PASS | `resolve_codex_deployment` and `Resolve-CodexDeployment` return `<agent>-c<n>` for each ne... | verified against the named cases and files of the final run |
| AC-21 | PASS | `resolve_delegation_model` returns the base table model for each new agent under each `fab... | verified against the named cases and files of the final run |
| AC-22 | PASS | `ux-orchestrate` `## Model Routing` cites `## Model Selection` of the `orchestrate` skill ... | verified against the named cases and files of the final run |
| AC-23 | PASS | `enforce-ux-agent-write-scope.ps1` emits no output for a payload without `agent_type` and ... | verified against the named cases and files of the final run |
| AC-24 | PASS | The hook denies `ux-reviewer` Bash (U1) and denies `ux-reviewer` Write, Edit, MultiEdit, a... | verified against the named cases and files of the final run |
| AC-25 | PASS | The hook denies each of the three agents a file write to the approval-record path, `artifa... | verified against the named cases and files of the final run |
| AC-26 | PASS | Every deny reason starts with `UX_AGENT_WRITE_SCOPE_BLOCKED: rule <id> - `, and a dependen... | verified against the named cases and files of the final run |
| AC-27 | PASS | The hook reaches at least 85% line coverage, and `Invoke-PoshQCLeakScan` reports no leak f... | verified against the named cases and files of the final run |
| AC-28 | PASS | The hook is registered once in `.claude/hooks/pretooluse-dispatch.json` in the `Write/Edit... | verified against the named cases and files of the final run |
| AC-29 | PASS | `ux-review` `## No Approval Authority` and `ux-orchestrate` `## Enforcement Boundaries` st... | verified against the named cases and files of the final run |
| AC-30 | PASS | `Invoke-HarnessGeneration.ps1 -Check` reports no drift, missing, or extra file, and `Harne... | verified against the named cases and files of the final run |
| AC-31 | PASS | `config/harness-parity-matrix.json` contains the skill, agent, variant, and hook-registrat... | verified against the named cases and files of the final run |
| AC-32 | PASS | The push-down resource tests, both pack-manifest completeness tests (Python and TypeScript... | verified against the named cases and files of the final run |
| AC-33 | PASS | `test_scratch_location_contracts.py` and `test_push_down_issue_824_follow_ups.py` pass ove... | verified against the named cases and files of the final run |
| AC-34 | PASS | spec.md contains `## Scope Note for Wave 3` listing every new file of this child.... | verified against the named cases and files of the final run |
| AC-35 | PASS | A Phase 0 evidence file under `evidence/other/` records each Planned Contract Name with it... | verified against the named cases and files of the final run |
| AC-36 | PASS | Local final QC passes for `pester`, `pytest`, and `jest-extension` at the cadence recorded... | verified against the named cases and files of the final run |
| AC-37 | N/A | `poshqc / PowerShell hook suites (Linux)` passes for `tests/scripts/claude-hooks/enforce-u... | pending integration CI; stays unchecked |
| AC-38 | N/A | `drm-harness-extension-tests` passes on `ubuntu-latest` and `windows-latest` with the Type... | pending integration CI; stays unchecked |
| AC-39 | N/A | `CI Required Gate` is green on the integration pull request into `main` that contains this... | pending integration CI; stays unchecked |
| US-1 | PASS | UX-01: `ux-orchestrate` provides the operations Start, Resume, Status, Revise, Select, App... | verified against the named cases and files of the final run |
| US-2 | PASS | UX-01: `ux-orchestrate` runs in the main session (Claude copy has `argument-hint` and `$AR... | verified against the named cases and files of the final run |
| US-3 | PASS | UX-01: `ux-brief` requires an application audit before questions, small interview batches,... | verified against the named cases and files of the final run |
| US-4 | PASS | Gate order G1, G2, G3, G4 is stated in `ux-orchestrate` `## Gate Order` with the rule that... | verified against the named cases and files of the final run |
| US-5 | PASS | Every gate presentation lists review material with hashes, recommendation, tradeoffs, unce... | verified against the named cases and files of the final run |
| US-6 | PASS | An approval is recorded only after the coordinator consumes a receipt with gate match, opt... | verified against the named cases and files of the final run |
| US-7 | PASS | UX-03: `ux-design` requires two or three structurally different alternatives with equivale... | verified against the named cases and files of the final run |
| US-8 | PASS | UX-04: `ux-design` requires revised and combined candidates to be rendered and captured be... | verified against the named cases and files of the final run |
| US-9 | PASS | UX-10: `ux-orchestrate` `## Readiness` and `ux-review` `## Blocking Findings and Readiness... | verified against the named cases and files of the final run |
| US-10 | PASS | UX-15: shared visual foundation reuse is explicit, by approval reference and `depends_on` ... | verified against the named cases and files of the final run |
| US-11 | PASS | The agents `ux-brief-facilitator`, `ux-designer`, and `ux-reviewer` exist on Claude and Co... | verified against the named cases and files of the final run |
| US-12 | PASS | The three agents resolve through Codex model routing in Python, PowerShell, and TypeScript... | verified against the named cases and files of the final run |
| US-13 | PASS | `ux-reviewer` has no Bash, Edit, MultiEdit, NotebookEdit, or MCP tool and one `Write(...)`... | verified against the named cases and files of the final run |
| US-14 | PASS | The Claude hook `enforce-ux-agent-write-scope.ps1` passes through non-UX payloads, denies ... | verified against the named cases and files of the final run |
| US-15 | PASS | The Codex policy-only reviewer restriction and the Copilot CLI and cloud agent gap are dis... | verified against the named cases and files of the final run |
| US-16 | PASS | `Invoke-HarnessGeneration.ps1 -Check` is clean, the parity-matrix gate passes with the new... | verified against the named cases and files of the final run |
| US-17 | PASS | Phase 0 records each upstream Planned Contract Name as resolved on `origin/epic/ux-gated-w... | verified against the named cases and files of the final run |
| US-18 | N/A | The Linux hook-suite job passes the new hook tests on the integration branch (pending inte... | pending integration CI; stays unchecked |
| US-19 | N/A | `CI Required Gate` is green on the integration pull request into `main` (pending integrati... | pending integration CI; stays unchecked |

## Limits recorded for the reviewer

- U4 reads literal text. A path that a command builds at run time is not found (D14, D18), and a designer command that only reads a protected file is denied as well.
- The comparison follows no symbolic link and is case-sensitive on every platform, as the spec states.
- The reviewer restriction of Codex is policy only, and an isolated Claude subagent runs the hook scripts of `main`, so the hook takes effect there after the integration pull request is merged.
- Checks that need the live session of the owner were not run and are not claimed.
