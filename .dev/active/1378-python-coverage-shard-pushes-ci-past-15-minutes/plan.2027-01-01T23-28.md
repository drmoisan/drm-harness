# python-coverage-shard-pushes-ci-past-15-minutes (Plan)

- **Issue:** #1378
- **Parent (optional):** #1370
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Ready for preflight
- **Version:** 1.0
- **Work Mode:** full-bug
- **Requirements:** `spec.md` in this folder
- **Runtime tiers:** pester=CURRENT pytest=CURRENT

`<FEATURE>` is `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes`. `SCRATCH` is `<session scratchpad>/issue-1378/`. Tool routes follow the `execution-environment` skill. Evidence filenames take the UTC time of the write, and every artifact has `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.

## Scope and Design

- The write set is four files: `.github/workflows/_quality-checks.yml`, `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py`, `scripts/ci/Select-PythonTestShard.ps1`, and `tests/scripts/ci/Select-PythonTestShard.Tests.ps1`. Evidence, this plan, and the criteria in `spec.md` are also updated.
- Not edited: the step `Upload combined Python coverage` (pinned by ledger entry 0016), `pyproject.toml`, the test launcher, the files of #1368 and #1367, and any other step of the workflow.
- Order inside `Test-PythonTestShardResult`: file completeness, then repeated test ids, then the count comparison. A repeated id changes the count, so the check for ids comes first and its message names the test. A test file in two shards keeps its current, more specific message.
- Statements about the shard command and Verify mode were searched. `.github/workflows/README.md` and the four copies of the execution-environment brief stay true: they name `pytest -n auto`, the assignment by size, and the completeness and count checks, and they do not claim a complete list of options. Only the help text in `scripts/ci/Select-PythonTestShard.ps1` lists the Verify checks in full, so P1-T2 updates it.
- The test-suite baselines exist: `<FEATURE>/evidence/baseline/ci-baseline.2027-01-02T04-29.md` holds CI merge-base evidence for pester and pytest. No local baseline suite is run.
- The machine is shared. The two full suites run one after the other. Launcher exit 75 is a queue timeout: run the gate again and record it as such.

## Pre-Mortem

- Review checklists: a reviewer can object that no time saving is proven. The plan claims none; the timing criteria stay open in `## Pending CI-Dependent Criteria`. P2-T4 walks the three review templates against the branch diff.
- Coverage: new branches in `Test-PythonTestShardResult` without tests would lower the 89.86% line coverage of the script. P1-T2 tests each branch, and P2-T2 records the figure. No Python production file changes, so only the repository totals apply to Python.
- Mirror parity: not applicable, because none of the four files has a bundle copy, and no fact in the execution-environment brief changes (job names, contexts, and tool routes stay the same), so no brief-update task is needed.
- File size: all four files stay below 700 lines; the contract test file is the longest, at about 530 lines plus one test.
- Test isolation: one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run are the gates, each re-run only after a fix; Jest is not run because no TypeScript changes. `worksteal` gives tests new neighbours. A failure that it exposes is a test defect to fix, not a reason to repeat the run until it passes.
- CI-only behavior: the changed command runs in CI only, with 4 workers. A local full run with the same mode checks the tests, not the time. A test that fails in the call and again in teardown has two JUnit entries, but then the shard job has already failed and Verify does not run.
- Evidence: the failing runs must be recorded before the change that makes them pass. P1-T1 and P1-T2 name these artifacts and require them for completion.

### Phase 0 — Static Baselines

- [x] [P0-T1] Record the PowerShell static baseline in `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`.
  - Run the PoshQC format check and PSScriptAnalyzer with the repository settings on `scripts/ci/Select-PythonTestShard.ps1` and `tests/scripts/ci/Select-PythonTestShard.Tests.ps1`.
  - Acceptance: the artifact has the command, exit code, and finding count of each step, and states whether the formatter would change either file.
- [x] [P0-T2] Record the Python and workflow static baseline in `<FEATURE>/evidence/baseline/static-python.<timestamp>.md`.
  - Run Black in check mode, Ruff without fixes, and Pyright for the repository, and actionlint (the version pinned in the `execution-environment` skill) on `.github/workflows/_quality-checks.yml`.
  - actionlint is not installed on the host. Every actionlint step of this plan runs version 1.7.12 from the local devcontainer image `vsc-drm-harness-e85d5073930e56a1c478cb48a0e920b26bd0176aa05f7feafea65331db6d781d:latest`: `docker run --rm -i --network none --entrypoint actionlint <image> -no-color -`, with the workflow file as standard input. The image also has ShellCheck, which actionlint uses for the `run` text. A clean file gives exit 0 and no output. Do not use `scripts/dev-tools/run-actionlint.ps1`, because it downloads a Windows program.
  - Acceptance: the artifact has the command, exit code, and finding count of each of the four steps.

### Phase 1 — Tests and Changes

- [x] [P1-T1] Pin and set the scheduling mode in `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py` and `.github/workflows/_quality-checks.yml`.
  - First add the test `test_shard_pytest_step_distributes_with_worksteal`. In job `python-coverage-shard`, step `Run tests with Pytest and coverage`, the token `--dist` occurs once and the next token is `worksteal`. The compatibility step `Run tests with Pytest (compatibility, no coverage)` has no token that starts with `--dist`.
  - Record two failing runs of this test in `<FEATURE>/evidence/regression-testing/worksteal-flag-fail-before.<timestamp>.md`: one with the unchanged workflow (flag missing), and one with the flag temporarily set to `load` (value wrong).
  - Then add `--dist worksteal` to the pytest command of the shard step, and a short YAML comment above the step with the reason: the default mode leaves one worker alone with the slow tests at the end. Put the comment outside the `run` text.
  - Existing tests of this step stay unchanged and pass, among them `test_pytest_step_runs_xdist_workers`, `test_pytest_step_uses_bare_cov_with_branch`, and `test_pyproject_addopts_carries_no_xdist_flag`; they assert other tokens.
  - Acceptance: both failing runs are recorded, every test in the contract file passes, and the diff of the workflow against the merge base of `origin/main` and `HEAD` contains only the flag and the comment.
- [ ] [P1-T2] Reject repeated test ids in `scripts/ci/Select-PythonTestShard.ps1`, function `Test-PythonTestShardResult`, with tests in `tests/scripts/ci/Select-PythonTestShard.Tests.ps1`.
  - First add these cases. Each fixture has complete shards, and its collected count equals its JUnit sum unless stated otherwise:
    - `SH13-DUPLICATE-ID-ONE-REPORT`: a repeated id inside one report throws, and the message holds the class name and the test name.
    - `SH13-DUPLICATE-ID-TWO-REPORTS`: the same for an id that occurs in two reports.
    - `SH13-DUPLICATE-ID-BEFORE-COUNT`: with a repeated id and a wrong collected count, the message names the test.
    - `SH13-CASE-DIFFERENCE-PASSES`: ids that differ only in case return true.
    - `SH13-UNIQUE-IDS-PASS`: unique ids return true, including one test name in two classes.
    - `SH13-ENTRY-DUPLICATE-EXIT-ONE`: `Invoke-PythonTestShardEntry` in Verify mode returns 1 for a repeated id.
  - Record the failing run in `<FEATURE>/evidence/regression-testing/duplicate-id-fail-before.<timestamp>.md`. The three duplicate cases and the entry case must fail; the two passing cases already pass.
  - Then add the check in the order given in `## Scope and Design`. The id is `classname` and `name` of each `testcase` element, joined with `::`, in a set with ordinal comparison across all reports. The error text names the repeated id.
  - Update the Verify paragraph in the script help and the synopsis and description of `Test-PythonTestShardResult`.
  - The existing `SH09` and `SH10` cases stay unchanged and pass: their reports have no `testcase` elements or fail for an earlier reason.
  - Acceptance: the failing run is recorded with exactly those four failures, and every test in the suite passes after the change.
- [ ] [P1-T3] [phase-gate] Run the phase gate and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Stages 1 to 6 across the repository: PoshQC format and analyze, the leak scan, Black, Ruff, Pyright, actionlint on the changed workflow, the Codex generator check, and the tier check.
  - Unit stage, pytest: the contract file of P1-T1, `tests/scripts/dev_tools/test_host_environment_contracts.py`, `tests/scripts/dev_tools/test_ruff_config_alignment.py`, and `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`.
  - Unit stage, Pester: the suite of P1-T2, `tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1`, `tests/scripts/workflows/CiJobTimeLimit.Tests.ps1` (reads the workflow through `ci.yml`), `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`, `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`, and `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`.
  - Acceptance: one clean pass with zero failures; the artifact lists the union and the rule that produced it (files that name, read, or test a changed file).

### Phase 2 — Final QA Loop

Run the tasks in order. After a failure or an automatic fix, correct the cause and start again from P2-T1. Jest is out of scope.

- [ ] [P2-T1] Run the final static checks and record `<FEATURE>/evidence/qa-gates/static-powershell.<timestamp>.md` and `<FEATURE>/evidence/qa-gates/static-python.<timestamp>.md`.
  - PowerShell: PoshQC format, then PSScriptAnalyzer. Python and workflow: Black, Ruff, Pyright, actionlint.
  - Acceptance: every step exits 0 with zero findings, and a tree status before and after shows that the formatters changed no file.
- [ ] [P2-T2] Run the full Pester suite with coverage through the launcher and record `<FEATURE>/evidence/qa-gates/pester-full.<timestamp>.md`.
  - Acceptance: zero failures. Line coverage of `scripts/ci/Select-PythonTestShard.ps1`, read from `artifacts/pester/powershell-coverage.xml`, is at least 85% and not below 89.86%. Repository line coverage is at least 85%. The artifact compares both with the CI baseline, names the platform of each figure, and has the evidence fields of `### Runtime Tiers`.
- [ ] [P2-T3] After P2-T2 has ended, run the full pytest suite with coverage through the launcher and record `<FEATURE>/evidence/qa-gates/pytest-full.<timestamp>.md`.
  - Extra launcher arguments: `--dist worksteal --cov --cov-branch --cov-report=term-missing --cov-report=json:artifacts/python/coverage.json`. The launcher policy has no rule against `--dist`; its worker rule covers only `-n`, `--numprocesses`, and `-p no:xdist`.
  - Acceptance: zero failures, line coverage at least 85%, and branch coverage at least 75%, both read from the JSON report. The artifact states the test count and coverage next to the CI baseline, explains any difference, and has the evidence fields of `### Runtime Tiers`.
- [ ] [P2-T4] Write the self-review `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` against the branch diff from the merge base.
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`.
  - Include the rows `Superseded statements` (search again for the shard command and the Verify checks) and `Multi-runtime edge values` (N/A: one runtime).
  - Check off the first five acceptance criteria in `spec.md` with their evidence. Leave the CI-dependent criteria open.
  - Acceptance: each checklist item has one PASS, FAIL, or N/A row, and no row is FAIL.

## Pending CI-Dependent Criteria

The orchestrator measures these after the pull request opens and stores the results under `<FEATURE>/evidence/qa-gates/`. No task in this plan covers them, and plan completion does not mean that they are met.

- AC-6: same jobs, job names, and artifact names as an earlier run of the same event type.
- AC-7: same set of Python test ids as run 53244560893, apart from tests that this change adds.
- AC-8: combined Python line and branch coverage not below 98.02% and 95.56%.
- AC-9: two full runs each end within 15 minutes of the first job start.
- AC-10: no Python shard job takes more than 10.5 minutes.
- AC-11: worker use is at least 0.75 in each Python shard job of both runs.
- AC-12: a missed target is reported, its criterion stays open, and a second measure is decided; otherwise it is recorded that no target was missed.

## Requirement Test Inventory

- R-001 | The shard step runs pytest with the distribution flag and the value worksteal | P1-T1 | TEST: test_shard_pytest_step_distributes_with_worksteal
- R-002 | A comment gives the reason for the mode | P1-T1 | NO-TEST: the YAML parser drops comments; the diff check in P1-T1 and the self-review confirm it
- R-003 | The pytest command of the Python 3.11 and 3.12 jobs has no distribution flag | P1-T1 | TEST: test_shard_pytest_step_distributes_with_worksteal
- R-004 | The shard matrix stays 1 and 2 | P1-T1 | TEST: test_shard_job_matrix_and_shard_count_wiring
- R-005 | The shard artifact name and contents are unchanged | P1-T1 | TEST: test_shard_uploads_python_coverage_shard_artifact
- R-006 | The combine job name is unchanged | P1-T1 | TEST: test_combine_job_name_needs_and_always
- R-007 | The thresholds stay at 85 and 75 | P1-T1 | TEST: test_threshold_step_invokes_the_checker_with_both_floors
- R-008 | Every job keeps a time limit of at most 15 minutes | P1-T1 | TEST: TL01-EVERY-JOB-HAS-LIMIT
- R-009 | The project pytest options get no xdist flag | P1-T1 | TEST: test_pyproject_addopts_carries_no_xdist_flag
- R-010 | A repeated id inside one report throws and names the test | P1-T2 | TEST: SH13-DUPLICATE-ID-ONE-REPORT
- R-011 | A repeated id across two reports throws and names the test | P1-T2 | TEST: SH13-DUPLICATE-ID-TWO-REPORTS
- R-012 | The message names the test even when the count is also wrong | P1-T2 | TEST: SH13-DUPLICATE-ID-BEFORE-COUNT
- R-013 | The comparison is case-sensitive | P1-T2 | TEST: SH13-CASE-DIFFERENCE-PASSES
- R-014 | The id uses both the class name and the test name, and unique ids pass | P1-T2 | TEST: SH13-UNIQUE-IDS-PASS
- R-015 | Reports without testcase elements stay valid | P1-T2 | TEST: SH09-VERIFY-PASSES
- R-016 | The entry function returns 1 for a repeated id | P1-T2 | TEST: SH13-ENTRY-DUPLICATE-EXIT-ONE
- R-017 | The count comparison still rejects a wrong sum | P1-T2 | TEST: SH09-VERIFY-JUNIT-SUM-MISMATCH
- R-018 | Line coverage of the script is at least 85% and not below 89.86% | P2-T2 | NO-TEST: a coverage figure is read from the gate run, not asserted by a unit test
- R-019 | The CI-dependent criteria AC-6 to AC-12 | P1-T1 | NO-TEST: only CI runs of the pull request can show them; the orchestrator measures them as listed in the pending section
- PF-001 | The exact time limits and the other job names are unchanged | P1-T1 | NO-TEST: this is a property of the branch diff, and a unit test has no earlier version to compare; the diff check in P1-T1 shows that only the flag and the comment changed
- PF-002 | The step that uploads the combined coverage artifact is unchanged | P1-T1 | TEST: RTL-BLOCK-ORDER (runtime-tier-ledger.Tests.ps1)
