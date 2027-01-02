# ci-run-exceeds-fifteen-minutes (Remediation Plan, Cycle 1)

- **Issue:** #1370
- **Work Mode:** full-bug
- **Remediation-Mode:** proportionate
- **Branch:** `bug/ci-run-exceeds-fifteen-minutes-1370`
- **Inputs:** `remediation-inputs.2027-01-02T00-30.md` in the same folder

Conventions:

- `<FEATURE>` is `.dev/active/1370-ci-run-exceeds-fifteen-minutes`.
- Only Markdown changes. No code, test, or workflow file changes, so no formatter, linter, type checker, coverage run, or full test suite applies.
- The `Phase 0 baseline` of the item stays valid: `<FEATURE>/evidence/baseline/ci-baseline.*.md` and `<FEATURE>/evidence/baseline/powershell-static.*.md`.
- F1 and M1 are in scope. F2 is carried forward: the orchestrator closes it with a successful `ci.yml` run for the final head, after the pull request is opened. It has no task here.
- P1-T1 and P1-T2 have no selected tests. The selection of P1-T3 is the selection of the gate P1-T4, so it runs once and is recorded there.

## Replacement Text

Each text replaces the whole named line or adds the whole entry. Statements were checked against `Invoke-PoshQCParallelTest`, `Get-PoshQCParallelShardArgument`, and `Initialize-PoshQCParallelTestRegistry`, the tests named below, and the Linux step of `.github/workflows/_poshqc.yml`.

**T-1**, last bullet of spec section 1:

```text
- Without the new parameters, a full run keeps its behavior, child arguments, and test assertions, except that on Windows the runner opens or creates the registry key of Pester before the first child starts. A scoped run (`-TestPath`) now writes its files to the same list file, and its children read that file. The tests of this path are updated.
```

**T-2**, text of AC3 after the checkbox:

```text
AC3: Without the new parameters, a full run keeps its behavior and child arguments, apart from the registry key named in section 1, and its existing runner tests pass with their assertions unchanged. A scoped run (`-TestPath`) passes its files to the children through `artifacts/pester/parallel/test-files.txt`. Unit tests show both.
```

**T-3**, plan rows:

```text
- R-011 | Without the new parameters, a full run keeps its behavior and child arguments, apart from the registry key on Windows; a scoped run passes its files through the list file | P1-T1, P3-T2 | TEST: PR01-STARTS-ONE-PROCESS-PER-SHARD, PS07-NO-TESTPATH-NEVER-CALLS-SEAM, CS07-PREPARED-ONCE, TR01-CREATED, and PS14-LIST-FILE-BEFORE-START
- R-012 | The length of the child command does not depend on the number of files | P3-T2 | TEST: PS15-COMMAND-LENGTH-CONSTANT
- R-018 | The Linux job passes exactly both hook folders, 3 workers, and no coverage | P2-T1, P3-T2 | TEST: the updated Linux folder test and Linux fail and no-coverage test
```

**T-4**, changelog entry:

```text
- Outer shards for concurrent Pester runs (issue #1370): `Invoke-PoshQCParallelTest` accepts
  `-ShardIndex`, `-ShardCount`, and `-ShardFileListPath`, which run the files of one shard, for
  example of one CI job, and write its manifest. `-FilesPerBatch` (50) sets the batch size. An
  outer shard or a scoped run (`-TestPath`) now passes its files to the child processes through
  `artifacts/pester/parallel/test-files.txt` and not in the command text.
```

### Phase 0 — Baseline

- [x] [P0-T1] Record the state before the change in `<FEATURE>/evidence/remediation-baseline/documents-before.<timestamp>.md`
  - Acceptance: the artifact cites the two baseline artifacts above and records the MCP plan validation of `<FEATURE>/plan.2027-01-01T15-56.md`, that AC3 is unchecked in `<FEATURE>/spec.md`, and that `extensions/drm-harness/CHANGELOG.md` has no entry for issue #1370.

### Phase 1 — Corrections and Final Checks

- [x] [P1-T1] Replace the last bullet of section 1 with T-1 and the text of AC3 with T-2 in `.dev/active/1370-ci-run-exceeds-fifteen-minutes/spec.md`
  - AC3 stays unchecked in this task.
  - Acceptance: both texts are in the file exactly once, both former sentences are absent, and the comparison with the state before the task shows no other changed line.
- [x] [P1-T2] Replace rows R-011, R-012, and R-018 with T-3 in `.dev/active/1370-ci-run-exceeds-fifteen-minutes/plan.2027-01-01T15-56.md`
  - Acceptance: the three rows equal T-3, and the comparison with the state before the task shows no other changed line.
- [x] [P1-T3] Add T-4 as the last entry of `### Added` under `## [Unreleased]` in `extensions/drm-harness/CHANGELOG.md`
  - Existing test that reads this file: `CLR-WRITER-CHANGELOG` in `tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1`. It is unchanged, because it reads only the `### Removed` subsection. No existing test reads the spec or the plan of this item.
  - Acceptance: the entry equals T-4, stands directly before `### Changed` with one empty line between them, and no other line of the file changes.
- [x] [P1-T4] Run the remediation gate and record `<FEATURE>/evidence/qa-gates/remediation-gate.<timestamp>.md`
  - Run `copilot-layer-retirement.Tests.ps1` once through the launcher, and validate the corrected plan and this plan with the MCP validator.
  - For AC3, compare the existing tests with the merge base of `origin/main` and `HEAD`: `PoshQC.ParallelRunner.Tests.ps1` has no difference, and the full-run cases PS02, PS07, CS06, CS07, CS08, and CS10 lose or change no assertion. That these suites pass is shown by the selection run in `<FEATURE>/policy-audit.2027-01-02T00-30.md`, because no code or test file has changed since the reviewed head.
  - Acceptance: zero failed tests, both plans pass validation, both AC3 comparisons hold, and the changed files of this cycle are only Markdown. The artifact records these results, and "not applicable: Markdown only" for format, lint, type check, and coverage.
- [x] [P1-T5] Check off AC3 in `.dev/active/1370-ci-run-exceeds-fifteen-minutes/spec.md` on the evidence of P1-T4
  - Acceptance: AC3 is checked, and the state and text of every other acceptance criterion equal those before this cycle. If an AC3 comparison in P1-T4 does not hold, AC3 stays open and the result is reported.
- [x] [P1-T6] Walk the review templates against the branch and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`. For items that this cycle does not touch, one row can cite the earlier self-review.
  - Include the rows `Superseded statements` and `Multi-runtime edge values` (N/A: no rule changes). The first row covers the other statements in `<FEATURE>/spec.md` and `scripts/powershell/PoshQC/README.md` on existing calls and on the scoped run.
  - Acceptance: every item has a PASS, FAIL, or N/A row, and no FAIL row remains. F2 and AC10 to AC14 are listed as open for the orchestrator.

## Requirement Test Inventory

- R-001 | Section 1 and AC3 are true for the delivered change, and AC3 is checked again | P1-T1, P1-T4, P1-T5 | NO-TEST: document text; the gate artifact records the comparison with the code and the tests
- R-002 | Rows R-011, R-012, and R-018 are true for the delivered change | P1-T2 | NO-TEST: document text; the gate artifact records the plan validation
- R-003 | The changelog has one entry for issue #1370, and its other content stays valid | P1-T3 | TEST: CLR-WRITER-CHANGELOG

## Pre-Mortem

- Review checklists: a corrected sentence could again be too wide. T-1 and T-2 name the one change of a full run (the registry key) and the changed scoped run; P1-T6 looks for other superseded statements.
- Coverage: not applicable, because no code changes.
- Mirror parity: not applicable. The spec, the plan, and the extension changelog have no mirror, and no fact of the execution-environment brief changes.
- File size: not applicable, because Markdown is exempt.
- Test isolation: no test changes. The only test run is one `Invoke-PoshQCParallelTest` run of one file through the launcher. No `pytest -n auto` or Jest run is needed, because no Python or TypeScript file changes. A launcher queue timeout is repeated and is not a failure.
- CI-only behavior: F2 and AC10 to AC14 need runs on the pull request. They stay open.
- Evidence: the check of AC3 rests on a recorded comparison and the reviewer's run, not on the changed text alone.

## Write Set

- `.dev/active/1370-ci-run-exceeds-fifteen-minutes/spec.md` (modify)
- `.dev/active/1370-ci-run-exceeds-fifteen-minutes/plan.2027-01-01T15-56.md` (modify)
- `extensions/drm-harness/CHANGELOG.md` (modify)
