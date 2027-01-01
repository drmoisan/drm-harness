Timestamp: 2027-01-01T09-01
Command: resolve_policy_audit_template_asset with the selectors template, code-review-template, and feature-audit-template; the checklists walked against the branch diff from the merge base of origin/main and HEAD
EXIT_CODE: 0
Output Summary: 195 rows: 189 PASS, 0 FAIL, 6 N/A. Remediation cycle 1. The two CI-dependent criteria are pending.

Rows of the earlier walk (self-review 2027-01-01T07-47) whose covered code is unchanged are carried with their evidence. Rows touched by this cycle or by the later merge of `origin/main` were checked again and restated.

## Selector template (policy-audit)

| # | Item | Result | Evidence |
|---|---|---|---|
| 1 | Coverage evidence checklist: baseline, final, and comparison artifacts per language | PASS | `evidence/baseline/`, the final test artifacts of 07-46, and `coverage-comparison`; this cycle changed no production code file, so those figures stand |
| 2 | Temporary scripts: none remain in the repository | PASS | Helper scripts are in `SCRATCH` only; the branch diff adds no one-time script |
| 3 | 1.1 Independence, isolation, fast execution, determinism, readability | PASS | Unchanged corpus and hook cases; the two new rows read committed files only; the gate suites ran in parallel workers |
| 4 | 1.2 Baseline coverage documented, no regression, changed files meet the thresholds | PASS | `coverage-comparison` |
| 5 | 1.2 Positive, negative, edge, and error scenarios | PASS | Both corpora and the `BUD-*` and `ESC-*` suites; the inventory table below |
| 6 | 1.2 Concurrency | N/A | The changed rules are functions of their input |
| 7 | 1.2 State transitions | PASS | Escalated records and the `S2_research` insertion cases of the monotonic hook |
| 8 | 1.3 Failure messages and structure | PASS | Whole finding strings are compared; documentation tests name the missing text |
| 9 | 1.4 External dependencies and temporary files | PASS | No new test creates a temporary file; file readers are mocked and documentation tests read committed files |
| 10 | 1.5 Policy audit requirement | PASS | This artifact; the independent feature review still has to run |
| 11 | 2.1 Objective, existing plans, documented plan | PASS | `issue.md`, `spec.md`, `user-story.md`, research, and the plan |
| 12 | 2.2 Simplicity, reuse, extensibility, separation of concerns | PASS | One pure module per rule and runtime; G15 reuses the G14 placeholder rule and the plan-name rule of G13 |
| 13 | 2.3 Cohesive modules and the 800-line limit | PASS | Largest changed code file: `extensions/drm-harness/jest.config.cjs`, 719 lines; the route contract suite is far below 500 |
| 14 | 2.4 Names, docstrings, and comments | PASS | Each new module and function is documented; comments state reasons |
| 15 | 2.5 Toolchain in one clean pass | PASS | Remediation gate `phase-gate.P1.2027-01-01T09-02.md`: every stage exit 0, no file rewritten, 452 Pester, 162 pytest, and 394 Jest tests passed |
| 16 | 2.6 Changes summarized and documents updated | PASS | This cycle updated two shipped memory notes, the two route descriptions in three copies, ledger entry 0020, and its patch |
| 17 | 3A Python tooling, typing, error handling | PASS | 0 Black, Ruff, and Pyright findings; no suppression added. `dict[str, Any]` in the checkpoint function follows the existing validator signature |
| 18 | 3B PowerShell tooling, design, and structure | PASS | 0 analyzer findings; functions have help, `CmdletBinding`, and typed parameters; no file-system write was added |
| 19 | 3C Bash | N/A | No shell script changed |
| 20 | 3D JSON | PASS | The three routing copies parse in the gate tests and are byte-identical; their Prettier findings predate this cycle and the repository format check does not include them |
| 21 | 3 TypeScript tooling and types | PASS | 0 Prettier, ESLint, and tsc findings; no `any` and no suppression added |
| 22 | 4A Python unit tests | PASS | Pytest, parametrized, in the mirrored folder |
| 23 | 4B PowerShell unit tests | PASS | Pester through the launcher; analyzer, format, and leak scan are clean |
| 24 | 5 and 6 Coverage detail and execution metrics | PASS | `coverage-comparison` and the final test artifacts |
| 25 | 7 Code quality checks | PASS | The three final static artifacts |
| 26 | CI cross-check | N/A | No CI run exists for this head; the two CI criteria stay unchecked |
| 27 | 8 Gaps and exceptions | PASS | No exception is used and no test was removed or skipped. Known gaps are in the ledger entry and the instruction text |
| 28 | 9 and 10 Summary and verdict | PASS | No open executor item apart from the two CI criteria |

## Selector code-review-template

| # | Item | Result | Evidence |
|---|---|---|---|
| 29 | Finding, warning: file size | PASS | Unchanged: `jest.config.cjs` is above the 700-line advisory tier. Non-blocking |
| 30 | Finding, info: instruction text grew | PASS | Net +58 lines and +10535 bytes over all source copies counted by the size report; the contract itself is 40 lines and 698 bytes smaller |
| 31 | Finding, info: export outside the Write Set | PASS | `PLACEHOLDER_RE` of the G14 modules is now importable, so that G15 uses the same rule and not a copy |
| 32 | Finding, info: late hook correction | PASS | The no-Python scan rejected the first form of the route helper in Phase 4; commit `e00efa3a7` corrects the four identical copies |
| 33 | Python implementation audit | PASS | `plan_gate_context.py` and `_orchestrator_state_route_decision.py` were read against sections 1 and 2 of the spec |
| 34 | TypeScript implementation audit | PASS | Twins of the Python modules; the shared corpora compare routes, reasons, and whole messages |
| 35 | PowerShell implementation audit | PASS | Member reads use ordinal comparison, so a case variant or zero-width suffix is another name; an import failure blocks through the dependency guard |
| 36 | C# implementation audit | N/A | No C# file changed |
| 37 | Test quality audit | PASS | Fail-before results of the original tasks are in their task checks; this cycle's is `regression-testing/route-statement-fail.2027-01-01T08-34.md` |
| 38 | No secrets, no unsafe process or command construction | PASS | The branch diff was read for the first walk, and the diff of this cycle for this one; no secret and no process start is added |
| 39 | Input validation and explicit error handling | PASS | Each invalid signal form selects the full path; each invalid context block gives a finding |
| 40 | Configuration, paths, and regular expressions | PASS | Two Jest threshold entries were added; patterns are linear; `issue.md` is read beside the plan only |
| 41 | Research log and verdict | PASS | Research file under `research/`; ready for independent feature review |

## Selector feature-audit-template

| # | Item | Result | Evidence |
|---|---|---|---|
| 42 | Scope, baseline, and work mode | PASS | Merge base `b89bb1b70` of `origin/main` and `HEAD`, derived again after a fetch; work mode full-feature |
| 43 | `spec.md` criterion 1 | PASS | R-001 to R-033 |
| 44 | `spec.md` criterion 2 | PASS | R-012 to R-019 |
| 45 | `spec.md` criterion 3 | PASS | R-028 to R-031 |
| 46 | `spec.md` criterion 4 | PASS | R-038 to R-046 |
| 47 | `spec.md` criterion 5 | PASS | R-049 to R-060 |
| 48 | `spec.md` criterion 6 | PASS | R-062 to R-069 |
| 49 | `spec.md` criterion 7 | PASS | R-071 to R-076 |
| 50 | `spec.md` criterion 8 | PASS | R-073, R-074, R-077, R-078 |
| 51 | `spec.md` criterion 9 | PASS | R-081 to R-088 |
| 52 | `spec.md` criterion 10 | PASS | R-089 to R-092 |
| 53 | `spec.md` criterion 11 | PASS | R-097 and R-101 |
| 54 | `spec.md` criterion 12 | PASS | `evidence/other/net-size`; the files of this cycle are bundle and configuration files, outside the scope of section 5 |
| 55 | `spec.md` criterion 13 | PASS | R-104 and R-105 |
| 56 | `spec.md` criterion 14 | PASS | R-106, `coverage-comparison`, the sync check of 08-03, and the remediation gate |
| 57 | `spec.md` criterion 15, CI | N/A | Pending CI; unchecked |
| 58 | `user-story.md` criterion 1 | PASS | R-001 to R-033 |
| 59 | `user-story.md` criterion 2 | PASS | R-030, R-051 |
| 60 | `user-story.md` criterion 3 | PASS | R-040 to R-045 |
| 61 | `user-story.md` criterion 4 | PASS | R-062, R-071 to R-076 |
| 62 | `user-story.md` criterion 5 | PASS | R-079 to R-092 |
| 63 | `user-story.md` criterion 6 | PASS | `evidence/other/net-size`, R-104, R-105 |
| 64 | `user-story.md` criterion 7, CI | N/A | Pending CI; unchecked |
| 65 | Acceptance criteria check-off | PASS | Fourteen of fifteen in `spec.md` and six of seven in `user-story.md` |

## Mandatory rows

| # | Item | Result | Evidence |
|---|---|---|---|
| 66 | **Superseded statements.** | PASS | Searched for both old route descriptions, for `1-3`, `1–3`, `three production`, `three files`, and `file count` in the shipped memory notes. The old descriptions remain only as forbidden text in the new contract row. `inside the applicable language budget` in the Codex `orchestrate` skill is still correct, because Codex keeps its file budget. `search-dispositions.2027-01-01T08-36.md` states both notes as updated |
| 67 | **Multi-runtime edge values.** | PASS | The route corpus has rows for null, whitespace-only, case-variant, non-ASCII, and zero-width values and states its two omissions; the context corpus has blank, whitespace-only, case-variant, and non-ASCII rows |
| 68 | The size report matches the final tree | PASS | The size report covers instruction source text only; no covered file changed in this cycle |
| 69 | The stored ledger patch matches the final tree | PASS | The patch generated again from merge base `b89bb1b70` over the 128 listed paths is byte-identical to the stored file; `git apply -R --check` exits 0 |
| 70 | The merge of `origin/main` does not overlap this change | PASS | The later merge of `origin/main` overlaps in `parallel-orchestrate` only; `sync-check.2027-01-01T08-03.md` records the review of it |
| 71 | The ledger merge line | PASS | `ProcessReductionLedger.psm1` accepts only `pending (PR #N)` or a commit identifier, so the line keeps a number. It holds the issue number until the orchestrator writes the pull-request number |
| 72 | R-103: `evaluate_minor_audit_eligibility` and its twin are not edited | PASS | The branch diff changes neither `potential_to_issue_content.py` nor `potential-to-issue/content.ts` |
| 73 | Every inventory test exists and passes | PASS | The first walk matched each name of the original inventory; the three tests named by the remediation inventory exist and pass. The R-003 row of that inventory is `NO-TEST` and is checked by row 192 |

## Remediation finding F1 and route descriptions

| # | Item | Result | Evidence |
|---|---|---|---|
| 189 | F1 required result 1: note and index line select by the risk rule and name no file count | PASS | Both files cite `## Route Decision and Small Path`; the `minor-audit`, acceptance-criteria, and no-`spec.md` statements, the file name, and the `name` field are unchanged |
| 190 | F1 required result 2: a contract row reads both files, fails before and passes after | PASS | `RSR-MEMORY-RISK-RULE`: failed in `route-statement-fail`, passes in the remediation gate |
| 191 | `## Do Not Do` of the remediation inputs | PASS | No other shipped note, risk rule, validator, hook, or criterion was edited; the note and its manifest entry stay; nothing below the repository-root `.claude/agent-memory/` was staged |
| 192 | F1 required result 3: a newly stamped disposition record states both files as updated | PASS | `evidence/other/search-dispositions.2027-01-01T08-36.md` |
| 193 | F1 required result 4: ledger 0020 lists both files and the patch is written last, subject carries `reduction: 0020` | PASS | Commit `827f12e1e`; `RSR-LEDGER-ENTRY` and `ProcessReductionChain.Ledger` pass |
| 194 | Route descriptions are true for Claude and Codex in all three copies | PASS | `RSR-ROUTE-DESCRIPTION` passes for each copy; no other value changed |
| 195 | The stored patch matches the listed files | PASS | Regenerated after the cycle commit and compared byte for byte with the stored file; 128 paths |

## Requirement Test Inventory of the original plan

| # | Item | Result | Evidence |
|---|---|---|---|
| 74 | R-001 | PASS | `CTX[header-trailing-blank]`, `CTX[header-wrong-indent]` |
| 75 | R-002 | PASS | `CTX[block-ends-blank]`, `CTX[block-ends-fence]`, `CTX[block-ends-indent]` |
| 76 | R-003 | PASS | `CTX[three-kinds]`, `CTX[row-no-backticks]` |
| 77 | R-004 | PASS | `CTX[kind-case-variant]` |
| 78 | R-005 | PASS | `CTX[path-space]`, `CTX[path-nbsp]` |
| 79 | R-006 | PASS | `CTX[symbol-bar]`, `CTX[symbol-non-ascii]` |
| 80 | R-007 | PASS | `CTX[path-blank]`, `CTX[symbol-whitespace-only]` |
| 81 | R-008 | PASS | `CTX[placeholder-each]`, `CTX[placeholder-case-variant]`, `CTX[placeholder-padded]` |
| 82 | R-009 | PASS | `CTX[one-row]`, `CTX[six-rows]` |
| 83 | R-010 | PASS | `CTX[no-test-row]` |
| 84 | R-011 | PASS | `test_g11_and_g12_apply_inside_context_block` and its Jest twin |
| 85 | R-012 | PASS | `CTX[window-next-task]`, `CTX[window-heading]`, `CTX[window-fenced]` |
| 86 | R-013 | PASS | `CTX[exempt-phase-0]` |
| 87 | R-014 | PASS | `CTX[exempt-highest-2]`, `CTX[highest-1-checked]` |
| 88 | R-015 | PASS | `CTX[exempt-phase-gate]`, `CTX[exempt-second-tag]`, `CTX[expect-fail-checked]` |
| 89 | R-016 | PASS | `CTX[exempt-verb-each]`, `CTX[verb-case-variant]`, `CTX[verb-prefix-word]` |
| 90 | R-017 | PASS | `CTX[suffix-each]`, `CTX[suffix-upper]` |
| 91 | R-018 | PASS | `CTX[span-with-space]`, `CTX[suffix-markdown]`, `CTX[path-in-sub-bullet]` |
| 92 | R-019 | PASS | `CTX[test-writing-task]`, `CTX[non-code-malformed]` |
| 93 | R-020 | PASS | `CTX[missing-block]` |
| 94 | R-021 | PASS | `CTX[seven-rows]` |
| 95 | R-022 | PASS | `CTX[no-edit-row]`, `CTX[empty-block]` |
| 96 | R-023 | PASS | `CTX[two-malformed-rows]` |
| 97 | R-024 | PASS | `CTX[repeated-header-twice]`, `CTX[second-block-malformed]` |
| 98 | R-025 | PASS | `CTX[combined-order]`, `CTX[two-tasks-order]` |
| 99 | R-026 | PASS | `test_context_findings_are_blocking` and its Jest twin |
| 100 | R-027 | PASS | `TCC-TRIVIAL-DEFECT` |
| 101 | R-028 | PASS | `test_context_cutoff_values` and its Jest twin |
| 102 | R-029 | PASS | `CTX[ny-before]`, `CTX[ny-at]`, `CTX[ny-after]`, `CTX[utc-before]`, `CTX[utc-at]`, `CTX[utc-after]` |
| 103 | R-030 | PASS | `CTX[no-path]`, `CTX[unrecognized-name]` |
| 104 | R-031 | PASS | `test_zone_without_cutoff_gives_no_finding` and its Jest twin |
| 105 | R-032 | PASS | `test_plan_route_passes_path_and_runs_g15_after_g14` and its Jest twin |
| 106 | R-033 | PASS | `test_plan_gate_guideline_cutoff.py` and `plan-gate-guideline-cutoff.test.ts`, existing |
| 107 | R-034 | PASS | `TCC-BLOCK-FORM`, `TCC-TEST-ROW-REQUIRED`, `TCC-TASK-LINE` |
| 108 | R-035 | PASS | `TCC-START-FROM-BLOCK`, `TCC-MATCH-LANGUAGE` |
| 109 | R-036 | PASS | `TCC-LIMITS` |
| 110 | R-037 | PASS | `test_rule_file_states_g15_section`, `test_context_cutoff_is_identical_in_rule_file_and_both_validators` |
| 111 | R-038 | PASS | `test_route_known_names`, `holds exactly the signal names of the corpus`, `RD-KNOWN-NAMES` |
| 112 | R-039 | PASS | `test_model_policy_signals_are_unchanged` |
| 113 | R-040 | PASS | `ROUTE[all-false]` |
| 114 | R-041 | PASS | `ROUTE[only-gate_or_validator_change]`, `ROUTE[only-cross_module_contract_change]`, `ROUTE[only-security_sensitive_change]`, `ROUTE[only-concurrency_or_ordering]`, `ROUTE[only-persistent_data_change]`, `ROUTE[only-classifier_or_model_logic]`, `ROUTE[only-cause_unknown]`, `ROUTE[all-true]` |
| 115 | R-042 | PASS | `ROUTE[signals-null]`, `ROUTE[signals-list]`, `ROUTE[signals-string]`, `ROUTE[signals-empty]` |
| 116 | R-043 | PASS | `ROUTE[name-missing]`, `ROUTE[name-unknown]`, `ROUTE[name-whitespace]`, `ROUTE[name-non-ascii]`, `ROUTE[name-case-variant]` |
| 117 | R-044 | PASS | `ROUTE[name-zero-width-extra]`, `ROUTE[name-zero-width-replace]` |
| 118 | R-045 | PASS | `ROUTE[value-string]`, `ROUTE[value-case-variant]`, `ROUTE[value-zero]`, `ROUTE[value-one]`, `ROUTE[value-null]`, `ROUTE[invalid-beside-true]` |
| 119 | R-046 | PASS | `RSR-FILE-COUNT-NOT-INPUT`, `RSR-SIZE-TAKES-LARGE` |
| 120 | R-047 | PASS | `ROUTE[extra-field]` |
| 121 | R-048 | PASS | `RSR-RECORD-REQUIRED` |
| 122 | R-049 | PASS | `test_route_decision_ignored_without_completion`, its Jest twin, and `RD-ONLY-COMPLETION` |
| 123 | R-050 | PASS | `test_route_decision_errors_follow_child_ci_error`, its Jest twin, and `RD-ORDER` |
| 124 | R-051 | PASS | `ROUTE[key-absent]`, `ROUTE[key-null]` |
| 125 | R-052 | PASS | `ROUTE[selected-route-id-wins]`, `ROUTE[selected-path-fallback]` |
| 126 | R-053 | PASS | `ROUTE[check-1-list]`, `ROUTE[check-1-stops]` |
| 127 | R-054 | PASS | `ROUTE[check-2]`, `ROUTE[check-2-with-5-and-6]` |
| 128 | R-055 | PASS | `ROUTE[check-3]`, `ROUTE[route-missing]` |
| 129 | R-056 | PASS | `ROUTE[check-4]`, `ROUTE[reason-missing]` |
| 130 | R-057 | PASS | `ROUTE[check-5]`, `ROUTE[longer-path-allowed]` |
| 131 | R-058 | PASS | `ROUTE[check-6-large]`, `ROUTE[check-6-case]`, `ROUTE[escalated-null]` |
| 132 | R-059 | PASS | `ROUTE[check-7]` |
| 133 | R-060 | PASS | `ROUTE[combined-order]` |
| 134 | R-061 | PASS | `RD-EXPORTS`, `OrchestratorState.Manifest.Tests.ps1` |
| 135 | R-062 | PASS | `BUD-VALID-SMALL`, `BUD-ESCALATED-NULL` |
| 136 | R-063 | PASS | `BUD-NO-RECORD`, `BUD-NULL-RECORD` |
| 137 | R-064 | PASS | `BUD-SIGNAL-TRUE` |
| 138 | R-065 | PASS | `BUD-SIGNALS-INVALID` |
| 139 | R-066 | PASS | `BUD-ROUTE-MISMATCH`, `BUD-SELECTED-CASE` |
| 140 | R-067 | PASS | `BUD-ESCALATED-SMALL` |
| 141 | R-068 | PASS | `BUD-TERMINAL` |
| 142 | R-069 | PASS | `BUD-DIRECT-MODE` |
| 143 | R-070 | PASS | `BUD-NAMES-EQUAL-MODULE`, `cross-tree-helper-identity.Tests.ps1` |
| 144 | R-071 | PASS | `RSR-SMALL-INPUTS` |
| 145 | R-072 | PASS | `RSR-SMALL-THREE-PHASES` |
| 146 | R-073 | PASS | `RSR-SMALL-COMBINED` |
| 147 | R-074 | PASS | `RSR-NO-PHASE0-ONLY` |
| 148 | R-075 | PASS | `RSR-SMALL-CONTROLS` |
| 149 | R-076 | PASS | `RSR-ROUTE-CONFIG`, `test_small_route_completion_requires_ci_gate` |
| 150 | R-077 | PASS | `RSR-SMALL-ONE-REVISION` |
| 151 | R-078 | PASS | `RSR-BOOTSTRAP` |
| 152 | R-079 | PASS | `RSR-EXEC-ESCALATION` |
| 153 | R-080 | PASS | `RSR-EXEC-ONE-STOP` |
| 154 | R-081 | PASS | `ESC-VALID`, `ESC-BLANKS`, `ESC-EACH-SIGNAL` |
| 155 | R-082 | PASS | `ESC-NONE`, `ESC-TWO`, `ESC-VALID-AND-MALFORMED` |
| 156 | R-083 | PASS | `ESC-MALFORMED`, `ESC-CASE` |
| 157 | R-084 | PASS | `ESC-UNKNOWN-SIGNAL` |
| 158 | R-085 | PASS | `ESC-TASK-ABSENT`, `ESC-TASK-DUPLICATE`, `ESC-TASK-CHECKED` |
| 159 | R-086 | PASS | `ESC-FULL-MODE`, `ESC-ISSUE-MISSING`, `ESC-MARKER-MISSING` |
| 160 | R-087 | PASS | `ESC-BLOCKED-TOKEN`, `ESC-REFUSAL-TEXT` |
| 161 | R-088 | PASS | `ESC-IMPORT-FAILURE`, `hook-dependency-guard-completeness.Tests.ps1` |
| 162 | R-089 | PASS | `RSR-ORCH-ESCALATION-STEPS` |
| 163 | R-090 | PASS | `allows S2_research inserted before S3_promotion`, `denies S2_research appended after S4_atomic_planning` |
| 164 | R-091 | PASS | `ROUTE[escalated-large-accepted]`, `ROUTE[escalated-small-rejected]` |
| 165 | R-092 | PASS | `test_escalated_large_requires_receipts_and_pr_gate` |
| 166 | R-093 | PASS | `RSR-SMALL-ONE-SECTION` |
| 167 | R-094 | PASS | `RSR-ORCH-RISK-RULE`, `RSR-ROUTER-RISK-RULE`, `RSR-DIRECT-MODE-LIMIT` |
| 168 | R-095 | PASS | `test_brief_batch_budget_section_states_cap_codes_and_exemptions` |
| 169 | R-096 | PASS | `RSR-NO-FILE-COUNT-DRIVEN` |
| 170 | R-097 | PASS | No test, as planned: a disposition is a recorded judgment; `search-dispositions.<timestamp>.md` is the evidence |
| 171 | R-098 | PASS | `PCW-INV-PHASE0-ONCE-CLAUDE`, `test_output_summary_paragraph_appears_once` |
| 172 | R-099 | PASS | No test, as planned: it is a one-time measurement of the branch diff; the evidence file and the P5-T7 row verify it |
| 173 | R-100 | PASS | `test_context_corpus_has_required_cases`, `test_route_corpus_has_required_cases_and_omissions` |
| 174 | R-101 | PASS | `RSR-GAPS` |
| 175 | R-102 | PASS | `test_csharp_change_budget_router_requires_orchestrated_small_path_wording`, `RSR-CODEX-UNCHANGED` |
| 176 | R-103 | PASS | No test, as planned: an absence of edits is visible only in the branch diff, which the self-review reads |
| 177 | R-104 | PASS | `PRC-LEDGER-CHAIN-HOLDS`, `PRC-LEDGER-END-STATE-RECORDED`, `PRC-LEDGER-SUBCHAIN-HOLDS` |
| 178 | R-105 | PASS | `RSR-LEDGER-ENTRY` |
| 179 | R-106 | PASS | `HarnessGeneration.RepoGate.Tests.ps1`, `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py` |
| 180 | R-107 | PASS | `RSR-STANDARD-SMALL-PATH` |
| 181 | R-108 | PASS | `RSR-STANDARD-ROUTING` |
| 182 | R-109 | PASS | `BUD-DENY-TEXT` |
| 183 | PF-001 | PASS | `CTX[block-ends-whitespace-only]` |
| 184 | PF-002 | PASS | `ROUTE[route-zero-width]`, `ROUTE[reason-zero-width]`, `ROUTE[escalated-zero-width]`, `ROUTE[selected-zero-width]` |
| 185 | PF-003 | PASS | `ROUTE[key-case-variant]`, `ROUTE[route-id-key-case-variant]` |
| 186 | PF-004 | PASS | `ROUTE[route-id-null]` |
| 187 | PF-005 | PASS | `BUD-VALUE-ZERO-WIDTH` |
| 188 | PF-006 | PASS | `RSR-SMALL-DIRECTIVE` |
