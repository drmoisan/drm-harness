# Self-Review: parallel-default-maximum-concurrency (#1294) (P5-T8)

Timestamp: 2026-12-31T23-18
Command: templates resolved through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`; each walked against `git diff 9aec8aca0 b645cdc6f` (merge base of `origin/main` and `HEAD`, and the reviewed head)
EXIT_CODE: 0
Output Summary: every checklist item is PASS or N/A; no FAIL row. Two non-blocking file-size Warnings (700 to 800 lines) are recorded.

- Template selectors used: `template`, `code-review-template`, `feature-audit-template`
- Code under test: merge base `9aec8aca0` and reviewed head `b645cdc6f`; 173 files changed (46 commits), of which the production code is 9 PowerShell files, 8 Python files, 2 TypeScript files, and 3 bash files, plus `config/blast-radius.json`, the rule source and generated rule, 4 skills, 2 agents, and the bundle copies.
- Evidence read: Phase 0 baseline artifacts under `evidence/baseline/`; phase gates P1 to P4; final-QC static artifacts `final-qc-static-{python,powershell,typescript,bash}.2026-12-31T22-47`; final-QC test artifacts `final-qc-test-pester.2026-12-31T23-03`, `final-qc-test-pytest.2026-12-31T23-07`, `final-qc-test-jest-extension.2026-12-31T23-07`, `final-qc-test-bats.2026-12-31T23-12`; `coverage-comparison.2026-12-31T23-14`; `evidence/other/replay-harness-learnings-2026-11-09.2026-12-31T19-30.md`; `evidence/other/estimate-durations.2026-12-31T23-14.md`.

## Selector `template` (policy audit)

### Coverage metrics by language

| Language | Files changed (production) | Tests | Result | Baseline | Post-change | New code |
|---|---|---|---|---|---|---|
| Python | 8 | 17360 passed, 7 skipped | 0 fail | 97.80% line, 95.20% branch | 98.01% line, 95.53% branch | 100% line and branch (both new modules) |
| PowerShell | 9 | 34708 (JUnit) | 0 fail | 97.07% line | 97.09% line | 100% line (both new modules) |
| TypeScript | 2 | 7428 passed, 1 skipped | 0 fail | 97.73% lines, 95.26% branches | 97.74% lines, 95.28% branches | 100% lines and branches (new module) |
| Bash | 3 | 816 ok | 0 not ok | 95.5% line | 95.50% line | changed libraries 100% line |
| JSON | 1 production config (`config/blast-radius.json`) plus fixtures | parsed by the config and fixture tests | pass | N/A (config) | N/A (config) | N/A |

### Coverage evidence checklist

| Item | Status | Evidence |
|---|---|---|
| TypeScript baseline coverage artifact | PASS | evidence/baseline/test-jest-extension.2026-12-31T15-27.md |
| TypeScript post-change coverage artifact | PASS | evidence/qa-gates/final-qc-test-jest-extension.2026-12-31T23-07.md |
| PowerShell baseline coverage artifact | PASS | evidence/baseline/test-pester.2026-12-31T15-23.md |
| PowerShell post-change coverage artifact | PASS | evidence/qa-gates/final-qc-test-pester.2026-12-31T23-03.md |
| Per-language comparison summary | PASS | evidence/qa-gates/coverage-comparison.2026-12-31T23-14.md |

### 1. General unit test policy

| Requirement | Status | Evidence |
|---|---|---|
| 1.1 Independence | PASS | pytest runs under `-n auto` (8 workers) and Pester under 4 shards with 0 failures; fixtures are read in place and no test writes shared state. |
| 1.1 Isolation | PASS | One test file per new module (`test_blast_radius_speed_first.py`, `test_parallel_state_scheduling_fields.py`, `parallel-state-scheduling-fields.test.ts`, `BlastRadiusSpeedFirst.Tests.ps1`, `ParallelSchedulingInput.Tests.ps1`), with cases grouped per rule. |
| 1.1 Fast execution | PASS | Full pytest 215.5 s for 17360 tests; full Jest 54.4 s; the P4 unit union ran in under 5 minutes. |
| 1.1 Determinism | PASS | The property tests use a seeded generator whose assertion messages name the failing seed (`test_blast_radius_speed_first_properties.py`); `estimate-durations` read and list seams are mocked; the clock is not read. |
| 1.1 Readability | PASS | Test names state the rule and outcome; modules carry purpose docstrings. |
| 1.2 Baseline coverage documented | PASS | Phase 0 baseline artifacts for all four suites (P0-T2 to P0-T5). |
| 1.2 No coverage regression | PASS | coverage-comparison: no repo-wide or per-file drop. |
| 1.2 Changed files meet thresholds | PASS | Every changed production file is at or above 85% line and 75% branch where measured; the lowest is `validate-parallel-manifest.sh` at 89.13% (unchanged from baseline). |
| 1.2 New code coverage >= 90% | PASS | The five new production files are each at 100% line (and 100% branch for Python and TypeScript). |
| 1.2 Comprehensive coverage | PASS | All new functions are exercised; per-file missing-line lists are empty for the changed Python files. |
| 1.2 Positive flows | PASS | AC-4 to AC-8 fixtures under `tests/fixtures/blast_radius/speed_first/`; accept fixtures under `tests/fixtures/parallel_state_scheduling/`. |
| 1.2 Negative flows | PASS | Reject fixtures (out-of-enum mode and cost class, boolean, zero, and non-integer minutes); invalid flag and directive values in `Invoke-ParallelAdmission.SchedulingMode.Tests.ps1`; M4 and M10 invalid manifests. |
| 1.2 Edge cases | PASS | Tie at `tolerance_percent` 100, absent config key, first-match-wins classes, fewer than five measured issues, absent `scheduling_mode` read as `safety_first`. |
| 1.2 Error handling | PASS | `speed-first-config-errors.json` and the helper exit-1 cases. |
| 1.2 Concurrency | N/A | The changed code is pure scheduling logic with no shared mutable state. |
| 1.2 State transitions | PASS | `reuse-edges` returns `recompute` with `scheduling_mode_changed` when the recorded mode differs; drift reads the recorded mode. |
| 1.3 Clear failure messages | PASS | Assertions name the fixture, the pair, or the seed. |
| 1.3 Arrange-Act-Assert | PASS | New tests use Arrange, Act, and Assert sections. |
| 1.3 Document intent | PASS | Descriptive test names and module docstrings. |
| 1.4 Avoid external dependencies | PASS | No network, database, or process; the one unmocked listing case reads the committed `stage-timing-tree` fixture read-only. |
| 1.4 Use mocks/stubs | PASS | List and read seams of `estimate-durations` are injected. |
| 1.4 Environment stability | PASS | No temporary files: a search of the changed tests for `tmp_path`, `tempfile`, `New-TemporaryFile`, `TestDrive`, `mkdtemp`, `os.tmpdir`, and `GetTempPath` found none. |
| 1.5 Pre-submission review | PASS | This file. |

### 2. General code change policy

| Requirement | Status | Evidence |
|---|---|---|
| 2.1 Clarify objective | PASS | spec.md, user-story.md, issue #1294. |
| 2.1 Read existing plans | PASS | plan.2026-12-30T19-37.md and research. |
| 2.1 Document the plan | PASS | The plan with 36 tasks, all checked. |
| 2.2 Simplicity first | PASS | Speed-first pricing is one new module per runtime, selected by a `mode` argument; `safety_first` keeps the existing code path. |
| 2.2 Reusability | PASS | The speed-first module reuses the glob, mergeable, and module-resolution helpers. |
| 2.2 Extensibility | PASS | Mode is a keyword argument with a `safety_first` default for existing callers. |
| 2.2 Separation of concerns | PASS | Pure pricing modules; stage-timing file I/O isolated in `ParallelSchedulingInput.psm1` behind seams. |
| 2.3 Cohesive modules | PASS | One concern per new module (pricing, scheduling input, state fields). |
| 2.3 At or below 800 lines | PASS | Largest changed code files: `Invoke-ParallelAdmission.ps1` 774, `_blast_radius_scheduling.py` 768, `Invoke-ParallelAdmission.Tests.ps1` 756; no file above 800 and no change to `config/file-size-baseline.json`. Warning (non-blocking): `Invoke-ParallelAdmission.ps1` (774) and `_blast_radius_scheduling.py` (768) are at or above 700; the test file `Invoke-ParallelAdmission.Tests.ps1` (756) also. |
| 2.3 Public vs internal | PASS | Private Python helpers use a leading underscore; PowerShell modules export named functions. |
| 2.3 No circular dependencies | PASS | `_blast_radius_speed_first.py` imports only the glob, guards, mergeable, and validation helpers; `_parallel_state_scheduling_fields.py` imports only `_parallel_state_common`. |
| 2.4 Descriptive names | PASS | For example `Get-BlastRadiusSpeedFirstPairDecision`, `checkpoint_scheduling_mode`. |
| 2.4 Docs/docstrings | PASS | Module and function docstrings and comment-based help in the new modules. |
| 2.4 Comment why | PASS | Comments state the rule source (spec AC) rather than restate code. |
| 2.5 Formatting | PASS | black, prettier, Invoke-Formatter, shfmt: 0 changes (final-qc-static artifacts). |
| 2.5 Linting | PASS | ruff, eslint, PSScriptAnalyzer, shellcheck: 0 findings. |
| 2.5 Type checking | PASS | pyright 0 errors; tsc (src and tests) 0. |
| 2.5 Testing | PASS | Four full suites, 0 failures. |
| 2.5 Full toolchain loop | PASS | Two passes: the first failed one pytest case (fixed in `parallel-orchestrate/SKILL.md`), and the restart from P5-T1 was clean. |
| 2.5 Explicit reporting | PASS | Commands and results recorded in the evidence artifacts. |
| 2.6 Summarize changes | PASS | Section 9. |
| 2.6 Design choices explained | PASS | spec.md and the rule paragraphs (scheduling modes, speed-first rule). |
| 2.6 Update supporting documents | PASS | Rule source and generated rule, 4 skills, 2 agents, bundle copies (byte-identical). |
| 2.6 Provide next steps | PASS | Section 10. |

### 3A. Python code change

| Requirement | Status | Evidence |
|---|---|---|
| Black | PASS | 1078 files unchanged. |
| Ruff | PASS | All checks passed. |
| Pyright | PASS | 0 errors, 0 warnings. |
| Pytest | PASS | 17360 passed, 0 failed. |
| Strong typing | PASS | No `Any` in the changed production Python; `cast` used at parsed-JSON boundaries. |
| Dataclasses for value objects | PASS | `_blast_radius_speed_first.py` uses frozen dataclasses `SpeedFirstConfig` and `SpeedFirstDecision`. |
| Protocols/ABCs | N/A | No new interface with multiple implementations. |
| Avoid utility classes | PASS | Module-level functions. |
| Specific exceptions | PASS | Config errors raise `TypeError` (wrong type) or `ValueError` (unknown member, value below 1) with the key named; no broad catch is added. |
| Logging over print | PASS | The two `print` calls in `parallel_drift_detection_cli.py` are its existing stdout/stderr contract and were not added by this branch. |
| Invariants at construction | PASS | Config parsed and validated once by the speed-first config reader. |

### 3B. PowerShell code change

| Requirement | Status | Evidence |
|---|---|---|
| Invoke-Formatter | PASS | 21 files, 0 changes. |
| PSScriptAnalyzer | PASS | 0 findings; repository `run_poshqc_analyze` ok. |
| Fix all findings | PASS | None found. |
| PowerShell 5.1 and 7.6+ compatible | PASS | The added lines use no 7-only operator (`??`, `?.`, ternary, `&&`, `||`, `ForEach-Object -Parallel`); the skills require `pwsh` for these modules because of the 5.1 execution policy, which is unchanged. |
| Advanced functions | PASS | Every function in the two new modules carries `[CmdletBinding()]` (10 of 10 and 11 of 11). |
| Parameter validation | PASS | Mode values validated by `Assert-SchedulingMode` (`BlastRadiusScheduling.psm1`). |
| Avoid global state | PASS | `$script:` defaults only; no `$global:`. |
| Error handling | PASS | `$ErrorActionPreference = 'Stop'` in the entry script; invalid values exit 1 with a named reason. |
| Cohesive and at or below 800 lines | PASS | See 2.3. |
| Approved verbs | PASS | Verbs used by the 32 new functions: Assert, ConvertTo, Get, Invoke, Resolve, Select, Test; all are in `Get-Verb`. |
| Comment why | PASS | Comment-based help states purpose and rule source. |
| Toolchain steps 1, 2, 4 | PASS | final-qc-static-powershell and final-qc-test-pester. |
| Step 3 type check | N/A | Not applicable for PowerShell. |
| Rerun loop | PASS | One restart (see 2.5). |

### 3C. Bash

| Requirement | Status | Evidence |
|---|---|---|
| shfmt | PASS | `shell-qc.sh check` exit 0. |
| shellcheck | PASS | `shell-qc.sh check` exit 0. |
| bats | PASS | 816 ok, 0 not ok. |
| Portable shebang | PASS | `#!/usr/bin/env bash` in all three files. |
| Error handling | PASS | The entry point `validate-parallel-manifest.sh` sets `set -euo pipefail`; the two changed files are sourced libraries and inherit it. |
| At or below 800 lines | PASS | All three files are below 500 lines. |

### 3D. JSON

| Requirement | Status | Evidence |
|---|---|---|
| Formatting with format_json | N/A | The changed JSON files (`config/blast-radius.json`, `core.json`, and test fixtures) are outside the tool's governed globs (none appears in its output). The repository-wide run exits 1 on existing files outside this change. |
| Schema validation with validate_json | N/A | Same reason; the repository-wide run exits 1 on existing `examples/docs/v1/*.json` files outside this change. `config/blast-radius.json` is validated by `test_blast_radius_config_parity.py` and `test_blast_radius_config_tolerance_keys.py`. |
| Required $schema | N/A | The changed files are not governed by `validate_json`. |
| Strict JSON only | PASS | All changed JSON files parse in the Python, PowerShell, and TypeScript tests. |
| Deterministic key order | N/A | Not governed by `format_json`. |

### 4A. Python unit tests

| Requirement | Status | Evidence |
|---|---|---|
| Use Pytest | PASS | pytest with xdist. |
| Coverage expectation | PASS | New code 100%; repo-wide 98.01% line from the final-QC artifact. |
| Focused unit tests | PASS | One rule per test. |
| Mocking sparingly | PASS | Only the file list and read seams. |
| Organization | PASS | Tests under `tests/scripts/dev_tools/` mirror `scripts/dev_tools/`. |
| Naming conventions | PASS | `test_<behavior>` names. |
| Docstrings/comments | PASS | Module and test docstrings. |
| Use Pytest / no alternative runners | PASS | Launcher `pytest` suite only. |

### 4B. PowerShell unit tests

| Requirement | Status | Evidence |
|---|---|---|
| Use Pester v6 | PASS | Describe/Context/It with BeforeAll. |
| Use PoshQC configuration | PASS | Launcher `pester` suite, one `Invoke-PoshQCParallelTest` run. |
| PowerShell 5.1 and 7.6+ compatible | PASS | See 3B. |
| Focused unit tests | PASS | One behavior per It. |
| Behavior over implementation | PASS | Tests assert returned decisions and exit codes. |
| Mocking sparingly | PASS | Seams injected as script blocks. |
| Organization (mirrors code) | PASS | `tests/scripts/claude-lib/blast-radius/BlastRadiusSpeedFirst.Tests.ps1` for `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1`; `tests/scripts/claude-lib/parallel-admission/ParallelSchedulingInput.Tests.ps1` for `.claude/lib/parallel-admission/ParallelSchedulingInput.psm1`. |
| File naming *.Tests.ps1 | PASS | All PowerShell test files. |
| Describe/Context/It structure | PASS | Present. |
| Logical grouping | PASS | Grouped per AC. |
| Docstrings/comments | PASS | Descriptive names. |
| Use PoshQC test command / no alternative runners | PASS | Launcher only. |

### 6 and 7. Execution metrics and quality checks

| Item | Status | Evidence |
|---|---|---|
| Total tests and failures | PASS | Pester 34708 / 0, pytest 17360 / 0, Jest 7428 / 0, bats 816 / 0. |
| Execution time | PASS | Pester 689 s, pytest 218 s, Jest 56 s, bats 367 s. |
| Test file size | PASS | Largest changed test file 756 lines (Warning, non-blocking). |
| Code coverage | PASS | See coverage-comparison. |
| Code quality checks | PASS | See final-qc-static artifacts. |

### CI cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| Python format, lint, type, tests | pass | 17360 passed; line 98.01%, branch 95.53% | b645cdc6f | final-qc-static-python.2026-12-31T22-47, final-qc-test-pytest.2026-12-31T23-07 |
| PowerShell format, analyze, Pester | pass | 34708 tests, 0 failures; line 97.09% | b645cdc6f | final-qc-static-powershell.2026-12-31T22-47, final-qc-test-pester.2026-12-31T23-03 |
| TypeScript format, lint, type, Jest | pass | 7428 passed; coverageThreshold passed | b645cdc6f | final-qc-static-typescript.2026-12-31T22-47, final-qc-test-jest-extension.2026-12-31T23-07 |
| Bash shell-qc and bats | pass | 816 ok; line 95.5% | b645cdc6f | final-qc-static-bash.2026-12-31T22-47, final-qc-test-bats.2026-12-31T23-12 |

The branch was not pushed in this run (the delegation did not require it), so no CI run exists at the reviewed head; the orchestrator compares these rows with CI after the push.

### 8. Gaps and exceptions

| Item | Status | Evidence |
|---|---|---|
| Identified gaps | PASS | None. |
| Approved exceptions | PASS | None. |
| Removed/skipped tests | PASS | No test removed. Final skips: pytest 7, Jest 1, Pester 19; the Phase 0 baselines record 6, 1, and 18. The one added skip in each of pytest and Pester is a conditional per-fixture skip this branch adds (see note), and the skipped case is tested elsewhere. |

Note on skips: the added test lines carry two skips, `pytest.skip("the absent-key fixture is decided by the entry point (P1-T2)")` and `Set-ItResult -Skipped -Because 'the absent-key fixture is decided by the entry point (P1-T5)'`. Each sits in a parametrized loop over the speed_first fixtures that checks the per-pair decisions, and skips only the fixture marked `entry_point_only`, `speed-first-ac7-absent-key.json`. That fixture carries no `conflict_tolerance` key, so there is no per-pair speed-first decision to pin: the entry point applies the strict rule and speed_first equals safety_first (AC-7). `test_speed_first_without_key_is_strict_with_no_cost_class` in `test_blast_radius_scheduling.py` and the matching case in `BlastRadiusScheduling.Tests.ps1` assert that behavior. No behavior goes untested.

### 9. Summary of changes

The branch adds a `speed_first` scheduling mode, the default for a new parallel run, which prices each overlapping pair once per reconciliation class against the items' estimated remaining minutes and has no hard class; `safety_first` keeps the previous rule unchanged, and the default `max_concurrency` becomes 32.

### 10. Compliance verdict

| Item | Status | Evidence |
|---|---|---|
| Overall status | PASS | Fully compliant; every required baseline, QA, and coverage-comparison artifact exists. |
| Recommendation | PASS | Ready for PR authoring and CI. |

## Selector `code-review-template` (code review)

| Check | Status | Evidence |
|---|---|---|
| Findings: Blocker | PASS | None. |
| Findings: Major | PASS | None. |
| Findings: Minor | PASS | None open; the final-QA pytest failure (command-shaped code spans in `parallel-orchestrate/SKILL.md`) was fixed in a7597f54c before the restart. |
| Findings: Warning (file size) | PASS | `Invoke-ParallelAdmission.ps1` 774 lines and `_blast_radius_scheduling.py` 768 lines, both below the 800-line block; non-blocking. |
| Python: implementation quality | PASS | Mode dispatch in `schedule_conflict_edges` and `decide_pair`; pricing in `_blast_radius_speed_first.py`. |
| Python: typing and API | PASS | Keyword `mode` and `remediation_minutes` with defaults; no `Any`. |
| Python: error handling | PASS | `ValueError` for invalid config. |
| TypeScript: implementation quality | PASS | `parallel-state-scheduling-fields.ts` mirrors `_parallel_state_scheduling_fields.py`; parity suite passes. |
| TypeScript: type safety | PASS | No suppression added (search of added lines for `eslint-disable`, `ts-ignore`, and `ts-expect-error` found none); a `coverageThreshold` entry exists for the new file. |
| TypeScript: error handling | PASS | Validation returns error strings that match the Python authority. |
| PowerShell: implementation quality | PASS | Port of the Python pricing with parity tests over the shared fixtures. |
| PowerShell: API and safety | PASS | Approved verbs, CmdletBinding, validated mode values. |
| PowerShell: error handling | PASS | Exit 1 with a named reason for an invalid flag or directive. |
| Test quality: reviewed artifacts | PASS | Final-QC artifacts, replay evidence (28 detected pairs: safety_first 28 edges and 8 cohorts; speed_first 0 edges and 1 cohort), estimate-durations evidence. |
| Test quality: determinism, isolation, speed, diagnostics | PASS | See section 1.1. |
| Security: no secrets in code | PASS | A search of the added lines for key, secret, password, and token assignments matched only a test token string `'speed_first is the default for a new run'`. |
| Security: no unsafe subprocess or command construction | PASS | No `subprocess`, `os.system`, or `Invoke-Expression` added; the matches are docstrings stating the functions are pure. |
| Security: input validation at boundaries | PASS | Validators reject out-of-enum modes and cost classes and non-positive or non-integer minutes. |
| Security: error handling explicit | PASS | See above. |
| Security: configuration and path handling | PASS | Stage-timing paths are listed under the resolved `.dev` root and read through seams; no write. |
| Research log | N/A | No external research was required. |
| Verdict | PASS | Go. |

## Selector `feature-audit-template` (feature audit)

- Work mode: `full-feature` (issue.md). Authoritative AC sources: `spec.md` and `user-story.md`. The `issue.md` checkboxes are the early-draft list of the potential entry and are not authoritative for this work mode.

| Criterion | Status | Evidence |
|---|---|---|
| AC-1 mode resolution helper | PASS | `Invoke-ParallelAdmission.SchedulingMode.Tests.ps1`; checked in spec.md. |
| AC-2 planner instructions and argument-hint | PASS | Wording test, task-check.P4-T4 and P4-T5. |
| AC-3 safety_first identity | PASS | Existing scheduling, aggregate, and historical-run fixtures unchanged under safety_first (P1 tests). |
| AC-4 to AC-8 speed-first pricing | PASS | speed_first fixtures in pytest and Pester. |
| AC-9 properties | PASS | `test_blast_radius_speed_first_properties.py`. |
| AC-10 config key | PASS | `test_blast_radius_config_tolerance_keys.py`. |
| AC-11 to AC-13 duration estimates | PASS | `ParallelSchedulingInput.Tests.ps1`; estimate-durations evidence (review `measured`, plan_task_count 36). |
| AC-14 to AC-16 recorded mode for admission, drift, reuse-edges | PASS | `ParallelAdmissionPrecedence*.Tests.ps1`, `ParallelDrift.Tests.ps1`, `test_parallel_drift_scheduling.py`. |
| AC-17 to AC-19 records and validators | PASS | `test_parallel_state_scheduling_fields.py`, `parallel-state-scheduling-fields.test.ts`, parity tests. |
| AC-20 replay | PASS | replay-harness-learnings-2026-11-09 evidence and the historical-run tests. |
| AC-21 default concurrency 32 | PASS | `test_parallel_manifest_contract.py`, `parallel_manifest_validate.bats`. |
| AC-22 skill and agent statements | PASS | Wording test, 0 failures. |
| AC-23 generation, mirrors, core.json, push-down tests | PASS | `-Check` no drift; `cmp` equal for every changed `.claude/` file; `core.json` lists both new `.psm1` files; resource-contract, pack-manifest completeness, and dependency-closure tests pass. |
| user-story.md items 1 to 9 | PASS | Each maps to the spec ACs above; all checked. |
| spec.md seeded test conditions (3) | PASS | Checked; map to AC-4/5/6, AC-14, AC-20. |
| spec.md done-when items (7) | PASS | Evidence of replay and estimate-durations checked at P5-T7; the remaining six are satisfied by this review and the final-QC artifacts and are checked with this task. |

### AC status summary

| Source file | Total | Checked | Unchecked | Notes |
|---|---|---|---|---|
| spec.md | 33 | 33 after this task | 0 | Checkbox-backed |
| user-story.md | 9 | 9 | 0 | Checkbox-backed |
