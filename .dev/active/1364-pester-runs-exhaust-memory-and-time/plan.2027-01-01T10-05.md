# pester-runs-exhaust-memory-and-time (Plan)

- **Issue:** #1364
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Ready for preflight
- **Version:** 1.0
- **Work Mode:** full-bug
- **Requirements:** `spec.md` (D1 to D8, AC-01 to AC-28). Design input: `research/2027-01-01-runner-contracts-research.md`. Where they differ, `spec.md` governs.
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT

**Fail-closed evidence rule:** if a required baseline, QA, or coverage-comparison artifact is missing, the audit verdict is BLOCKED or INCOMPLETE, never PASS.

## Conventions

- `<FEATURE>` is `.dev/active/1364-pester-runs-exhaust-memory-and-time`. Evidence goes only to `<FEATURE>/evidence/<kind>/`.
- `SCRATCH` resolves to `<session scratchpad>/issue-1364/`. Artifacts record the token, never a host path.
- Tool routes and launcher forms are in the `execution-environment` and `test-execution-policy` skills. Every test run goes through the launcher. Exit 75 means: run the same command again within 60 seconds and record a queue timeout.
- The machine is shared. The executor stops its own run when available memory falls below 1 GB, records it, and repeats it later.
- POSHQC is `scripts/powershell/PoshQC/`; its bundle copy is `extensions/drm-harness/resources/powershell/PoshQC/`. PQTESTS is `tests/scripts/powershell/PoshQC/`. A task that changes a POSHQC file copies it to the bundle in the same task.
- Each implementation task ends with a task check over its `Test` files and the files named under "Selection", recorded in `<FEATURE>/evidence/other/task-check.P<N>-T<M>.<timestamp>.md`. Every task leaves the runner usable, because the next launcher run depends on it.
- SEL-PQ is every `*.Tests.ps1` file directly in PQTESTS, plus `tests/scripts/claude-skills/test-execution-policy/Invoke-PesterSuite.Tests.ps1`, which imports the module. SEL-160 is the file list `<FEATURE>/evidence/baseline/selection-160-files.2027-01-01T15-41.txt`. SEL-PY is `tests/scripts/dev_tools/test_poshqc_bundled_parity.py`.
- Module code loads in Windows PowerShell 5.1: no PowerShell 7 syntax, and a newer .NET member is called only after a check that it exists.
- New tests inject processes, time, waiting, memory text, and file access. They create no temporary file or process, do not wait, and never patch the real tracer.

## Design Decisions

Function names and seams below are binding, because tests cite them.

- **`PoshQC.ParallelSchedule.psm1`** (D4, D6, D7): `Get-PoshQCParallelBatchCount`, `Get-PoshQCAvailableMemory` (returns `$null` when unknown), `Stop-PoshQCParallelProcess`, and `Invoke-PoshQCParallelSchedule`. The schedule is a polling loop with seams for start, exited test, wait, sleep, monotonic time, log length, available memory, and stop. Limits apply at `>=`. Its `finally` stops every worker that still runs. A failed batch does not stop the others, as today.
- **`PoshQC.ParallelCoverage.psm1`** (D5): `Initialize-PoshQCParallelCoverage` (preparation in the runner), `Invoke-PoshQCTracedPester` (worker), and `New-PoshQCParallelCoverageReport` (union and report text). Pester internals run in the Pester module scope.
- **Points file:** UTF-8, tab-separated: path, line, column, breakpoint line, breakpoint column. **Hits file:** `coverage-hits.tsv` in the batch directory: path, breakpoint line, breakpoint column. A path with a tab or line break is rejected. A command is hit when file, `StartLine`, and `StartColumn` equal a hit row.
- **Worker parameters:** `Invoke-PoshQCTest` gets `-DisableCoverage`, `-CoveragePointPath`, and `-CoverageHitPath`. The last two carry step 3 of D5 and are used only by the runner. The default `InvokePester` body does not change.
- **After `Invoke-Pester`:** `Run.Exit = $true` ends the process on a failed test, so stopping the tracer and writing the hits are in `finally`.
- **Limits:** `-DurationLimitMinutes` (20) and `-ProgressLimitMinutes` (10) are positive `[double]` values. The duration starts when `Invoke-PoshQCParallelTest` starts and includes the preparation. Both limits use a monotonic seam; `Clock` is still read exactly twice.
- **Kept unchanged:** `Merge-PoshQCCoverageReport`, `Get-PoshQCParallelWorkerCount`, `Test-PoshQCShardCompleteness`, the settings file, the review hooks, and the exported-function list.

### Existing tests that pin the replaced mechanism

No case is dropped. Each changed assertion is listed in the task-check artifact with its reason, for the pull request (AC-11).

| Case | Task | Disposition |
|---|---|---|
| PR01 | P2-T2 | Worker text no longer names a coverage output file. Replaced by exact assertions on `-DisableCoverage`, the points path, the hits path `shard-2/coverage-hits.tsv`, and the exact end of the command |
| PR02 | P2-T2 | Fixture uses hits files. Same three written files and the same covered-instruction value of 1; the reason text names the union of hits |
| PR06 | P2-T2 | A malformed hits file replaces malformed shard coverage XML. Same message, exit code 1, nothing written |
| PR07 | P2-T2, P2-T3 | The preparation fake reports at least as many files as the largest worker count. Assertions unchanged |
| PR09 | P2-T2, P2-T3 | Preparation is mocked and the fake process gains `HasExited`. Call counts and the exit-code-after-wait proof stay |
| PR03, PR04, PR05, PR08, PR10, PR11 | P2-T2, P2-T3 | New seams only. Assertions unchanged; PR08 still supplies exactly two `Clock` values |
| PS03, PS04, PS07, PS08 | P2-T2, P2-T3 | New seams only. Assertions unchanged; PS07 still proves that a full run never resolves test paths |
| PS01, PS02, PS05, PS06, PS09 to PS12, PM01 to PM11 | none | Unchanged. The PM cases test pure functions that stay |

## Implementation Plan (Atomic Tasks)

### Phase 0 — Baselines

- [ ] [P0-T1] Record the static baselines in `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md` and `<FEATURE>/evidence/baseline/static-python.<timestamp>.md`
  - PowerShell: format, analyzer, `Invoke-PoshQCLeakScan`, and `Invoke-HarnessGeneration.ps1 -Check`. Python: Black check, Ruff check, and Pyright for the SEL-PY file.
  - Acceptance: each command has its exit code and finding count. The format step states which files it rewrote; rewrites are reverted.
- [ ] [P0-T2] Record the test-suite baselines in `<FEATURE>/evidence/baseline/pester.<timestamp>.md` and `<FEATURE>/evidence/baseline/pytest.<timestamp>.md`
  - Source: `Invoke-TestCadence.ps1 baseline` for both suites. A suite that reports `ci-merge-base` needs no local run. A suite that reports `local-fallback` gets one full launcher run on the unchanged tree before P1-T1, with the reason code recorded, as `## Phase 0 Requirements` of the contract states.
  - Acceptance: each file has its source (the CI run, or the local run with its reason code), pass and fail counts, and repo-wide coverage. The pester file also has the line coverage of each POSHQC file in `## Write Set`.
- [ ] [P0-T3] Record a reference report of Pester's own writer in `<FEATURE>/evidence/baseline/reference-coverage.<timestamp>.md`
  - The reference run of SEL-160 on the unchanged runner already exists; `<FEATURE>/evidence/baseline/selection-before.2027-01-01T15-41.md` records it. Read `SCRATCH/issue-1364-s160-before-coverage.xml` and `SCRATCH/issue-1364-s160-before-junit.xml`. Start no run.
  - Acceptance: the artifact names both files, cites the recorded run, and has the test count and the number of measured and covered lines.

### Phase 1 — New Modules and Worker Parameters

- [ ] [P1-T1] Add `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` with batch count, memory reading, process stop, and the schedule loop
  - Context:
    - Edit: `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` | `Invoke-PoshQCParallelSchedule`
    - Edit: `scripts/powershell/PoshQC/PoshQC.psm1` | `PoshQC.Parallel.psm1`
    - Edit: `tests/scripts/dev_tools/test_poshqc_bundled_parity.py` | `POSHQC_PARITY_PATHS`
    - Match: `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` | `Invoke-PoshQCParallelTest`
    - Test: `tests/scripts/powershell/PoshQC/PoshQC.ParallelSchedule.Tests.ps1` | `SS01-INDEX-ORDER-NEXT-FREE`
  - Behavior: D4, D6, D7, and "Error handling and logging updates". The module is listed before `PoshQC.Parallel.psm1`. Process stop uses `Kill($true)` when that overload exists, otherwise `Kill()`, accepts a process that has already exited, and waits for the exit with a time limit (`WaitForExit` with milliseconds): the call without a limit also waits until every process that inherited the output pipe has closed it. The loop tests the exit state at each poll, so a worker that exits before the first poll is handled as any other. `GC.GetGCMemoryInfo()` is called only when it exists.
  - Selection: SEL-PQ, SEL-PY, `tests/scripts/dev_tools/test_quality_tiers_contract.py`.
  - Acceptance: every SB, SM, SK, SS, SL, and SR case of the inventory passes.
- [ ] [P1-T2] Add `scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1` with the coverage preparation and the traced Pester call
  - Context:
    - Edit: `scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1` | `Initialize-PoshQCParallelCoverage`
    - Edit: `scripts/powershell/PoshQC/PoshQC.psm1` | `PoshQC.Parallel.psm1`
    - Edit: `tests/scripts/dev_tools/test_poshqc_bundled_parity.py` | `POSHQC_PARITY_PATHS`
    - Match: `scripts/powershell/PoshQC/PoshQC.Testing.psm1` | `Invoke-PoshQCTest`
    - Test: `tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverage.Tests.ps1` | `CP01-PREPARE-ARGUMENTS`
  - Behavior: D5 steps 1 to 3. The preparation call passes shard index 1, shard count 1, a list path, `-DisableKoverageCopy`, and the coverage output path `artifacts/pester/powershell-coverage.xml`, so the vendored-exemption report is beside the merged report. It returns only the file list and plain command records, so parsed scripts are released. It uses the scan folders, excluded tags, and excluded suffixes of the run, so its file list equals that of the workers, and it creates the directory of the points file when it is absent. It first checks all five internal functions: `Get-CoverageInfoFromUserInput`, `Get-CoverageBreakpoints`, `Get-TracerPoint`, `Start-TraceScript`, and `Stop-TraceScript`. The traced call holds the Pester module object that it obtained before the run. No test file or an empty population fails the run before a worker starts.
  - Selection: SEL-PQ, SEL-PY, `tests/scripts/dev_tools/test_quality_tiers_contract.py`.
  - Acceptance: every CP and CT case passes.
- [ ] [P1-T3] Add the union of hits and the report writer to `scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1`
  - Context:
    - Edit: `scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1` | `New-PoshQCParallelCoverageReport`
    - Match: `scripts/powershell/PoshQC/PoshQC.CoverageMerge.psm1` | `Merge-PoshQCCoverageReport`
    - Test: `tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverageReport.Tests.ps1` | `CR01-FIXED-TEXT`
  - Behavior: D5 step 4 and the report format in the spec. CR02 passes a small in-memory command list to Pester's `Get-JaCoCoReportXml` and to this writer and compares line and instruction counts per source file.
  - Selection: `PoshQC.CoverageMerge.Tests.ps1`, SEL-PY.
  - Acceptance: every CR case passes.
- [ ] [P1-T4] Add `-DisableCoverage`, `-CoveragePointPath`, and `-CoverageHitPath` to `Invoke-PoshQCTest` in `scripts/powershell/PoshQC/PoshQC.Testing.psm1`
  - Context:
    - Edit: `scripts/powershell/PoshQC/PoshQC.Testing.psm1` | `Invoke-PoshQCTest`
    - Match: `scripts/powershell/PoshQC/PoshQC.Testing.psm1` | `DisableKoverageCopy`
    - Test: `tests/scripts/powershell/PoshQC/PoshQC.TestingDisableCoverage.Tests.ps1` | `TD01-DEFAULT-ON`
  - Behavior: D1 and D5 step 3. Without the new parameters nothing changes for CI, MCP, and the VS Code tasks. With `-DisableCoverage` the coverage population, vendored report, and Koverage copy are skipped.
  - Selection: SEL-PQ, SEL-PY.
  - Acceptance: every TD case passes, existing cases are unedited, and `PoshQC.Testing.psm1` stays below 700 logical lines.
- [ ] [P1-T5] [phase-gate] Run the phase gate and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`
  - Static stages: PowerShell format, analyzer, leak scan, generator `-Check`; Black, Ruff, and Pyright for the SEL-PY file. Unit stage: the union of the selections of P1-T1 to P1-T4.
  - Acceptance: one clean pass; the format steps report no rewritten file.

### Phase 2 — Runner and Contract Texts

- [ ] [P2-T1] [expect-fail] Add the regression test CS01 for a scoped run without coverage work in `tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverageSwitch.Tests.ps1`
  - Context:
    - Edit: `tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverageSwitch.Tests.ps1` | `CS01-SCOPED-NO-COVERAGE`
    - Match: `tests/scripts/powershell/PoshQC/PoshQC.ParallelScoped.Tests.ps1` | `PS03-WORKERS-CAPPED-BY-FILES`
    - Test: `tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverageSwitch.Tests.ps1` | `CS01-SCOPED-NO-COVERAGE`
  - Behavior: the case uses only seams that exist today and asserts that each worker command has `-DisableCoverage`, that a run whose workers write no coverage file exits 0, and that only the merged JUnit file is written.
  - Acceptance: the case fails on the unchanged runner for that reason; `<FEATURE>/evidence/regression-testing/fail-before.<timestamp>.md` has the command, exit code, and failure text.
- [ ] [P2-T2] Wire coverage on request and the single preparation into the runner `scripts/powershell/PoshQC/PoshQC.Parallel.psm1`
  - Context:
    - Edit: `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` | `Invoke-PoshQCParallelTest`
    - Edit: `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` | `Get-PoshQCParallelShardArgument`
    - Edit: `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` | `Invoke-PoshQCParallelMerge`
    - Edit: `tests/scripts/powershell/PoshQC/PoshQC.ParallelRunner.Tests.ps1` | `PR01-STARTS-ONE-PROCESS-PER-SHARD`
    - Edit: `tests/scripts/powershell/PoshQC/PoshQC.ParallelScoped.Tests.ps1` | `PS03-WORKERS-CAPPED-BY-FILES`
    - Test: `tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverageSwitch.Tests.ps1` | `CS07-PREPARED-ONCE`
  - Behavior: D1, D2, and D5, with the file table under "Inputs/outputs and formats". The merge needs a hits file from each batch only in a run with coverage. Existing tests change only as the disposition table states. The sections "Local concurrent runs", "Scoped runs", and the vendored "Report" entry of the PoshQC `README.md` describe the new coverage behavior.
  - Selection: SEL-PQ, `tests/scripts/claude-hooks/validate-feature-review-coverage-freshness.Tests.ps1`, SEL-PY.
  - Acceptance: CS01 now passes, and so does every other CS case and every PR, PS, and PM case.
- [ ] [P2-T3] Wire batches, limits, the memory check, and the selection message into the runner `scripts/powershell/PoshQC/PoshQC.Parallel.psm1`
  - Context:
    - Edit: `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` | `Invoke-PoshQCParallelTest`
    - Edit: `scripts/powershell/PoshQC/README.md` | `Local concurrent runs`
    - Edit: `extensions/drm-harness/CHANGELOG.md` | `[Unreleased]`
    - Edit: `tests/scripts/powershell/PoshQC/PoshQC.ParallelRunner.Tests.ps1` | `PR09-DEFAULT-SEAMS`
    - Match: `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` | `Invoke-PoshQCParallelSchedule`
    - Test: `tests/scripts/powershell/PoshQC/PoshQC.ParallelLimits.Tests.ps1` | `PL04-LIMIT-EXIT-ONE-NO-REPORT`
  - Behavior: D4, D6, D7, D8, and "Error handling and logging updates". The worker count is at most the file count in full runs too. After the loop sees that a worker has exited, the default wait also has a time limit, so a process left behind by a test cannot block the loop beyond the limits of the run. `WorkerCount` in the result and summary stays the number of concurrent workers. The changelog entry covers both runner tasks. The CS, PS, and PR cases that start workers receive the new schedule seams and keep their assertions.
  - Selection: SEL-PQ, `tests/scripts/claude-hooks/test-execution-admission-cost.Tests.ps1`, SEL-PY.
  - Acceptance: every PL, PR, PS, and PM case passes, and `PoshQC.Parallel.psm1` stays below 700 logical lines.
- [ ] [P2-T4] Add `-Coverage` to the three contract texts under `.agents/skills/`, their copies, and the patches in `.dev/engineering/process-reductions/patches/`, in one commit
  - Context:
    - Edit: `.agents/skills/test-execution-policy/SKILL.md` | `### Scoped Pester runs`
    - Edit: `.agents/skills/powershell-qa-gate/SKILL.md` | `-TestPath`
    - Edit: `.agents/skills/feature-review-workflow/SKILL.md` | `-TestPath`
    - Edit: `.dev/engineering/process-reductions/patches/0014-targeted-test-cadence.patch` | `.agents/skills/test-execution-policy/SKILL.md`
    - Match: `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1` | `TCW-CANONICAL-DISCRIMINATES`
    - Test: `tests/scripts/claude-runtime/scoped-coverage-wording.Tests.ps1` | `SW01-DEFINITION`
  - Behavior: D3. `### Scoped Pester runs` defines that coverage mode of a scoped `pester` run means `-Coverage` after the last path, that no other scoped step uses it, and that a scoped run deletes earlier merged coverage files. This definition covers the T6 text of `atomic-plan-contract` without an edit there. The other two skills name `-Coverage` beside `-TestPath`. Existing wording stays.
  - Copies: the generator writes the `.claude` copy of `test-execution-policy` and its bundle. The `.claude` files of the other two skills are edited by hand. Every bundle copy listed in `## Write Set` is byte-identical.
  - Ledger: patch 0014 records all three texts, so both images of its hunks carry the edit. Check the same regions in patches 0001, 0006, and 0009 and in the revert blocks of entries 0003, 0011, 0012, 0016, and 0018, and update those that contain an edited text. The commit subject has `reduction: 0014` and the token of each other updated entry. No new entry is needed, because no gate, evidence, or review step is removed.
  - Selection: in `tests/scripts/claude-runtime/`: `test-cadence-wording`, `runtime-tier-wording`, `parallel-gate-wording`, `test-execution-admission-wording`, `ci-baseline-gate-wording`, `light-remediation-skill-contract`, and `less-evidence-contract`; `ProcessReductionChain.Ledger.Tests.ps1` and `ProcessReductionLedger.Tests.ps1` in `tests/scripts/dev-tools/`; `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`; pytest `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_issue_824_follow_ups.py`, `test_push_down_tier_rule_adoption_gate.py`, `test_ci_gate_epic_child_contracts.py`, and `test_orchestrator_state_remediation_docs.py` in `tests/scripts/dev_tools/`.
  - Acceptance: every SW case and the selection pass; the task-check artifact states the net change of instruction text in words, counted once per source text and once for all copies.
- [ ] [P2-T5] [phase-gate] Run the phase gate and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`
  - Static stages as in P1-T5. Unit stage: the union of the selections of P2-T1 to P2-T4.
  - Acceptance: one clean pass; the format steps report no rewritten file.

### Phase 3 — Final QA

A failure or a rewrite restarts this phase from P3-T1. Scoped runs delete the coverage report, so no scoped `pester` run follows P3-T4; if one is needed, P3-T4 runs again.

- [ ] [P3-T1] Record the final PowerShell static checks in `<FEATURE>/evidence/qa-gates/static-powershell.<timestamp>.md`
  - Acceptance: format rewrites no file, no analyzer finding, leak scan passes, generator `-Check` reports no drift, and every bundle and skill copy has the hash of its source.
- [ ] [P3-T2] Record the final Python static checks in `<FEATURE>/evidence/qa-gates/static-python.<timestamp>.md`
  - Acceptance: Black check, Ruff check, and Pyright pass for the SEL-PY file, and Black would rewrite no file.
- [ ] [P3-T3] Record the scoped measurements and the live checks in `<FEATURE>/evidence/qa-gates/scoped-measurements.<timestamp>.md`
  - A script under `SCRATCH` samples the worker RSS, the process tree, and the machine load beside each launcher run.
  - One file, `tests/scripts/ci/CiChangeScope.Tests.ps1`: wall time minus test time (AC-23), and no merged coverage file afterward (AC-02).
  - Five files, `PoshQC.ParallelRunner`, `PoshQC.ParallelScoped`, `PoshQC.ParallelMerge`, `PoshQC.Shard`, and `PoshQC.TestingShard`: wall time and peak (AC-26; before: 95.2 s, 5,591 MB process tree, longest worker test time 1.0 s). The artifact states that the before figure belongs to the base content of these files, and gives both test counts.
  - SEL-160 without `-Coverage` and with it: wall time and peak memory of each run against the before figures in `selection-before.2027-01-01T15-41.md` (175.2 s, 7,547 MB process tree), and the test count against P0-T3.
  - SEL-160 with `-Coverage`: copy the report to `SCRATCH/issue-1364-s160-after-coverage.xml` and compare it by script with `SCRATCH/issue-1364-s160-before-coverage.xml`. For every source file that the branch does not change, the set of measured lines is equal and no line covered in the reference is lost (AC-10). Added covered lines are listed with their cause.
  - Limit stop: the five files with `-DurationLimitMinutes 0.02`. Expected: exit code 1, the limit message, no remaining worker or child process, and a following one-file run that starts and passes (AC-17).
  - Acceptance: every figure and check is recorded. A missed time or memory target is reported, not changed; a failed live check or a lost line is a defect to fix.
- [ ] [P3-T4] Run the full launcher `pester` suite and record `<FEATURE>/evidence/qa-gates/pester.<timestamp>.md`
  - The sampler runs beside it. This run is the only source of the full-run figures: wall time without queue wait (AC-25), peak sum of worker RSS plus runner (AC-24), and machine load.
  - Acceptance: no failing test; figures and repo-wide line coverage are recorded; a missed target is reported and not changed.
- [ ] [P3-T5] Run the full launcher `pytest` suite and record `<FEATURE>/evidence/qa-gates/pytest.<timestamp>.md`
  - Acceptance: no failing test, and counts compared with P0-T2. New-code coverage is not applicable, because only a test file changes in Python.
- [ ] [P3-T6] Verify coverage and test counts against P0-T2 in `<FEATURE>/evidence/qa-gates/coverage-comparison.<timestamp>.md`
  - File level: local coverage of P3-T4 against the baseline of P0-T2. For each unchanged file that is lower, show the cause from the line comparison of P3-T3 or, only with a CI baseline, from the platform difference; otherwise it is a defect. A report from another worktree is not evidence.
  - Count: the merged test count equals the base count plus the added cases; a platform difference is listed by test name (AC-11).
  - Acceptance: each new or changed POSHQC module has at least 85 percent line coverage, no changed line that was covered is uncovered, repo-wide line coverage is at least 85 percent, and every exception has its evidence.
- [ ] [P3-T7] Complete the self-review and record `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates with `resolve_policy_audit_template_asset` (`template`, `code-review-template`, `feature-audit-template`) and check them against the branch diff from the merge base of `origin/main` and `HEAD`.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item, per acceptance criterion, and for "Superseded statements" and "Multi-runtime edge values"; no FAIL row. `.claude/settings.json` and `settings/pester.runsettings.psd1` have no difference from the merge base (AC-28, AC-05). Criteria with evidence are checked off in `spec.md`. The artifact lists what the pull request must state: changed assertions with reasons, net change of instruction text, and missed targets. AC-27 stays open for the orchestrator until CI on the pull request head is green.

## Requirement Test Inventory

- R-001 | AC-01 scoped run without coverage work succeeds and writes JUnit | P2-T1, P2-T2 | TEST: CS01-SCOPED-NO-COVERAGE
- R-002 | AC-02 old coverage files are deleted after the selection resolves; an empty selection deletes nothing | P2-T2, P3-T3 | TEST: CS02-SCOPED-DELETES-OLD-FIRST, CS03-EMPTY-SELECTION-KEEPS
- R-003 | AC-02 the unchanged review hook blocks on an absent report | P2-T2 | TEST: validate-feature-review-coverage-freshness "blocks repairably on an absent report naming the language, the expected path, and the item root"
- R-004 | AC-03 scoped run with the switch writes both files; a failed run leaves neither | P2-T2 | TEST: CS04-SCOPED-COVERAGE-WRITES-BOTH, CS05-SCOPED-COVERAGE-FAILURE-LEAVES-NONE
- R-005 | AC-04 full run collects coverage and the switch changes nothing; a failed full run keeps older files | P2-T2 | TEST: CS06-FULL-SWITCH-NO-EFFECT, CS10-FULL-FAILURE-KEEPS-OLD
- R-006 | AC-05 coverage default on, none with the switch, trace parameters only as a pair | P1-T4 | TEST: TD01-DEFAULT-ON, TD02-DISABLED, TD03-TRACED-CALL, TD04-PARAMETER-PAIR
- R-007 | AC-06 points prepared once; workers parse no population and write no report | P1-T2, P2-T2 | TEST: CP01-PREPARE-ARGUMENTS, CP02-POINTS-FILE, CS07-PREPARED-ONCE, PR01-STARTS-ONE-PROCESS-PER-SHARD
- R-008 | D5 invalid preparation: path with tab or line break, no test file, empty population | P1-T2 | TEST: CP04-PATH-REJECTED, CP05-NO-TEST-FILE, CP06-EMPTY-POPULATION
- R-009 | AC-07 tracer starts directly before Pester, and stops and writes hits after a pass, a throw, and an exit | P1-T2 | TEST: CT01-START-BEFORE-PESTER, CT02-THROW-STOPS, CT03-EXIT-STOPS (exit raised in an in-process runspace)
- R-010 | AC-08 each of the five missing functions is named, exit code 1, no worker | P1-T2, P2-T2 | TEST: CP03-MISSING-FUNCTION, CS08-MISSING-FUNCTION-NO-WORKER
- R-011 | AC-09 report format and its readers | P1-T3 | TEST: CR01-FIXED-TEXT, CR02-EQUALS-PESTER-COUNTS, CR09-READERS (one row per reader)
- R-012 | D5 union of hits: two batches, empty, malformed, missing, non-ASCII path, both separators | P1-T3, P2-T2 | TEST: CR03-UNION, CR04-EMPTY-HITS, CR05-MALFORMED-HITS, CR06-MISSING-HITS, CR07-NON-ASCII-PATH, CR08-SEPARATORS, CS09-MISSING-HITS-FAILS, PR06-MERGE-FAILURE-EXITS-NONZERO
- R-013 | AC-10 same measured lines and no lost line | P0-T3, P3-T3, P3-T6 | NO-TEST: comparison of two reports; evidence is scoped-measurements and coverage-comparison
- R-014 | AC-11 test count and changed assertions | P2-T2, P2-T3, P3-T6 | NO-TEST: comparison with the baseline of P0-T2; evidence is coverage-comparison and the task-check artifacts
- R-015 | AC-12 batch count, 4 workers: 1, 3, 4, 200, 201, 400, 401, and 871 files give 1, 3, 4, 4, 8, 8, 12, and 20 | P1-T1 | TEST: SB01-BATCH-COUNT
- R-016 | AC-13 index order, next free worker, own process, worker maximum, failed batch does not stop others | P1-T1, P2-T3 | TEST: SS01-INDEX-ORDER-NEXT-FREE, SS02-NEVER-ABOVE-WORKERS, SS03-FAILED-BATCH-CONTINUES, PL01-BATCHES-PASSED-AS-SHARDS, PL02-WORKERCOUNT-CONCURRENT
- R-017 | AC-14 missing or repeated file writes no merged file | P2-T3 | TEST: PL03-COMPLETENESS-OVER-BATCHES, PR05-INCOMPLETE-MANIFESTS-EXIT-NONZERO
- R-018 | AC-15 duration limit just below and at the boundary, preparation counted, default 20, non-positive value rejected | P1-T1, P2-T3 | TEST: SL01-DURATION-BOUNDARY, PL08-DEFAULT-LIMITS, PL09-NONPOSITIVE-REJECTED, PL10-PREPARATION-COUNTS
- R-019 | AC-16 progress limit just below and at the boundary; log growth of any worker or a finished batch restarts it | P1-T1 | TEST: SL02-PROGRESS-BOUNDARY, SL03-LOG-GROWTH-RESTARTS, SL04-FINISHED-BATCH-RESTARTS
- R-020 | AC-15, AC-16 stop behavior for each limit: no further batch, one log line with limit, elapsed time, and unfinished batches, no report, exit code 1 | P1-T1, P2-T3 | TEST: SL05-LIMIT-STOPS-ALL, PL04-LIMIT-EXIT-ONE-NO-REPORT, PL05-LIMIT-LOG-LINE
- R-021 | AC-17 no worker remains, also after an exception | P1-T1, P3-T3 | TEST: SK01-STOP-TREE, SK02-STOP-WITHOUT-OVERLOAD, SK03-ALREADY-EXITED, SS04-EXCEPTION-STOPS-WORKERS
- R-022 | AC-18 low memory with and without a running batch, exactly 2 GB starts, every batch checked | P1-T1 | TEST: SR01-LOW-MEMORY-WAITS, SR02-LOW-MEMORY-ALONE-WARNS, SR03-EVERY-BATCH-CHECKED, SR04-EXACTLY-RESERVE-STARTS
- R-023 | AC-19 memory sources and unreadable value | P1-T1 | TEST: SM01-MEMAVAILABLE-PARSED, SM02-GC-FALLBACK, SM03-UNREADABLE-NULL, SR05-UNREADABLE-NO-CHECK
- R-024 | AC-20 message at 201 files before the first worker, none at 200, none for a full run | P2-T3 | TEST: PL06-MESSAGE-ABOVE-200, PL07-NO-MESSAGE-AT-200-OR-FULL
- R-025 | AC-21 each of the three steps leads to the switch and no other scoped step asks for it | P2-T4 | TEST: SW01-DEFINITION, SW02-REMEDIATION-GATE, SW03-REVIEWER-RERUN, SW04-NO-OTHER-STEP, PRC-LEDGER-CHAIN-HOLDS
- R-026 | AC-22 copies in sync and modules in the parity list | P1-T1, P1-T2, P2-T4, P3-T1 | TEST: test_poshqc_bundled_module_files_match_repo_root_sources, SW05-COPIES-IDENTICAL
- R-027 | AC-23, AC-24, AC-25, AC-26 measured targets | P3-T3, P3-T4 | NO-TEST: machine measurements; evidence is scoped-measurements and the final pester artifact
- R-028 | AC-27 CI green on the pull request head; AC-28 settings file unchanged | P3-T7 | NO-TEST: CI result recorded by the orchestrator after the pull request opens, and the branch diff recorded in the self-review
- PF-001 | D6, AC-15 a worker that exited before the first poll is collected with its exit code | P1-T1 | TEST: SS05-EXITED-BEFORE-FIRST-POLL
- PF-002 | D6, AC-15, AC-17 the wait after a stop or an exit has a time limit | P1-T1, P2-T3 | TEST: SK04-STOP-WAIT-BOUNDED, PL11-EXIT-WAIT-BOUNDED
- PF-003 | D4 no more workers than files in a full run | P2-T3 | TEST: PL12-FULL-RUN-WORKERS-CAPPED
- PF-004 | D5 preparation creates the points directory and passes the scan folders and lane exclusions of the run | P1-T2 | TEST: CP07-DIRECTORY-CREATED, CP08-SELECTION-PASSED
- PF-005 | the launcher passes a final `-Coverage` as a switch | P2-T2 | TEST: Invoke-PesterSuite.Tests.ps1 "gives a key with no value the value $true"

## Size Justification

The inventory has one row per testable requirement of 28 acceptance criteria, and preflight added five rows; the plan stays at 20 tasks.

## Pre-Mortem

- Review checklists: a reviewer could report a weakened test or an unlisted changed assertion. The disposition table names every affected case, and P2-T2 and P2-T3 list each changed assertion with its reason.
- Coverage: default seams and the 5.1 branches are hard to reach. Each default performs one operation, the missing-overload and missing-method branches take a fake, and P3-T6 checks each module.
- Mirror parity: each POSHQC task copies its files to the bundle, SEL-PY and the generator's `-Check` verify it. The `execution-environment` brief needs no edit: it states that merged files exist only after a green run and that task-check files are not gate evidence, and both remain true.
- File size: `PoshQC.Parallel.psm1` and `PoshQC.Testing.psm1` are above the 500-line guidance. New logic goes to two new modules and new cases to new test files; P1-T4 and P2-T3 check the 700 limit. Issue #1307 edits some of the same files: the second item to merge keeps both additions, copies the bundles again, and rechecks the size.
- Test isolation: a missing seam could start a process, wait, or replace the tracer of the run that tests it. Tests pass every seam and use fakes for tracer start and stop. Gates use one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run; Jest is not applicable, because no TypeScript file changes.
- CI-only behavior: CI runs on Windows and Linux through `Invoke-PoshQCTest`, which keeps its defaults. Separator, case, and memory-source tests take their input as parameters, so they give the same result on both systems.
- Evidence: a scoped run deletes the coverage report. The order of Phase 3 places the full run after all scoped runs, so the report is present for review. Samples are in `SCRATCH`, so the artifacts contain the figures themselves.

## Write Set

- `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` (create)
- `scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1` (create)
- `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` (modify)
- `scripts/powershell/PoshQC/PoshQC.Testing.psm1` (modify)
- `scripts/powershell/PoshQC/PoshQC.psm1` (modify)
- `scripts/powershell/PoshQC/README.md` (modify)
- `extensions/drm-harness/resources/powershell/PoshQC/**`
- `extensions/drm-harness/CHANGELOG.md` (modify)
- `tests/scripts/powershell/PoshQC/PoshQC.Parallel*.Tests.ps1`
- `tests/scripts/powershell/PoshQC/PoshQC.TestingDisableCoverage.Tests.ps1` (create)
- `tests/scripts/claude-runtime/scoped-coverage-wording.Tests.ps1` (create)
- `tests/scripts/dev_tools/test_poshqc_bundled_parity.py` (modify)
- `.agents/skills/test-execution-policy/SKILL.md` (modify)
- `.agents/skills/powershell-qa-gate/SKILL.md` (modify)
- `.agents/skills/feature-review-workflow/SKILL.md` (modify)
- `.claude/skills/test-execution-policy/SKILL.md` (modify)
- `.claude/skills/powershell-qa-gate/SKILL.md` (modify)
- `.claude/skills/feature-review-workflow/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/*/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/*/SKILL.md` (modify)
- `.dev/engineering/process-reductions/**` (modify)
- `.dev/active/1364-pester-runs-exhaust-memory-and-time/**`
