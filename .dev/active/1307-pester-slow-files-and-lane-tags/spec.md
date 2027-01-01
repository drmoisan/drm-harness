# 2026-12-11-pester-slow-files-and-lane-tags (Spec)

- **Issue:** #1307
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Draft
- **Version:** 0.5

## Context

The Pester suite fails the runtime-tier diagnostic of issue #1244, so `resolve` keeps `pester` at the CURRENT cadence although its measured CI runtime qualifies for T6. Since issue #1334 the `Phase 0 baseline` at CURRENT is the CI merge-base evidence when it is usable, but every orchestrated item that touches PowerShell still runs the full Pester suite locally in the final QA loop.

The problem was measured in `evidence/baseline/pester-diagnostic-timings.2027-01-01T06-48.md` and `evidence/baseline/test-cadence-tier.2027-01-01T06-48.md`, against CI run 53097571034 (a green `CI` push run on `main`, head 49c91879d). In that run `diagnose -Suite pester` exits 1 with `DIAGNOSTIC_FAILED`:

- `parallel`: `PARALLEL_OK`.
- `lanes`: `DIAGNOSTIC_LANE_IN_UNIT_RUN`.
- `outliers`: `DIAGNOSTIC_OUTLIER` (threshold 60 s).

At that time `resolve` reported `pester` at measured tier T6 (1157 s) with effective cadence CURRENT and reason `DIAGNOSTIC_FAILED`.

Newer runs confirm the problem. `evidence/baseline/pester-diagnostic-timings.2027-01-01T19-52.md` covers five later CI runs: four green push runs on `main`, and pull-request run 53182870088, whose tree holds the #1364 change. All five fail the diagnostic with the same nine lane files. Their outliers come only from the same fifteen files. Issue #1364 changed the local runner only. It did not change the CI shards.

`main` has since moved to 245f8a0f1, which holds #1364. Its green `CI` push run is 53187705660, recorded in `evidence/baseline/test-cadence-tier.2027-01-01T19-56.md`. `baseline` reports this run for `pester` with reason `CI_BASELINE_OK`. `diagnose` still exits 1 for it, with the same nine lane files and fourteen outliers. Thirteen of the outliers are among the fifteen files. One is new: `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`, at 83.8 s. Issue #1331 added that file.

This spec fixes no run id or commit as the baseline. The baseline is the `CI` push run on the merge base that `Invoke-TestCadence.ps1 baseline` reports. In this spec, "the baseline run" means that run. All run ids in this spec are historical evidence.

The outlier set depends on the run near the threshold. This spec therefore uses every file that was an outlier in at least one run of the evidence tables defined below. In this spec, "the outlier file set" means the files of the five-run table plus `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`. The five later runs add no file to the five-run table. Run 53187705660 adds the direct-planner file. The earlier measurement (run 52841640722 and the `evidence/baseline/` files of 2026-12-31T01-24) and the issue's original run 48827490191 remain as history only.

The research note `research/research.2026-12-31T01-25.md` and its two addenda, `research/research-addendum.2027-01-01T06-53.md` and `research/research-addendum.2027-01-01T19-52.md`, are authoritative for the causes, the per-file decisions, and the recommended approach. Where they differ, the newest note is authoritative. In this spec, "the addendum" with a section number means the note of 2027-01-01T06-53, and "the second addendum" means the note of 2027-01-01T19-52.

Environment:
- CI: `_poshqc.yml` shard matrix `poshqc / PowerShell QC shard 1` to `shard 6` on `windows-latest`, with coverage. The aggregator is `poshqc / PowerShell QC`. Linux hook suites run in `poshqc / PowerShell hook suites (Linux)`.
- Diagnostic: `.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1` (`diagnose`, `resolve`). It reads the JUnit artifacts named in `suites.pester.junitArtifacts` of `config/test-cadence.json`.
- Ruleset 15241672 requires only the single context `CI Required Gate` (confirmed by the orchestrator for this item). It does not require any individual `_poshqc.yml` job context.

Impact / Severity:
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Repro & Evidence

Steps to Reproduce:
1. Run `Invoke-TestCadence.ps1 refresh`.
2. Run `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <run id>`, where the run id is the baseline run or any run of the evidence tables.
3. Read `checks` in the output.

Expected:
The `lanes` check reports `LANES_OK` and the `outliers` check reports `OUTLIERS_OK`, so `resolve` places the suite at its measured tier.

Actual (recorded evidence, run 53097571034 and the four preceding green `main` runs):

Outlier files (`DIAGNOSTIC_OUTLIER`; testsuite seconds summed across shards; `-` means below the 60 s threshold in that run):

| File | 53097571034 | 53095935637 | 53084371080 | 53082194252 | 53075439845 |
|---|---|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 508.0 | 624.0 | 621.8 | 628.5 | 641.8 |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 148.7 | 141.8 | 251.3 | 119.6 | 147.5 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 75.9 | 217.5 | 106.3 | 102.4 | 138.3 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 194.8 | 178.6 | 141.4 | 113.4 | 181.9 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 167.3 | 161.3 | 140.0 | 97.5 | 163.7 |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 66.7 | 101.4 | 116.2 | 75.1 | 96.6 |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 77.5 | 111.5 | 61.6 | 65.4 | 76.5 |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 81.7 | 106.9 | 64.3 | 71.6 | 82.3 |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 68.5 | 98.7 | - | - | 70.4 |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | - | 70.5 | 88.7 | - | 68.3 |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | - | - | 74.6 | - | - |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` | - | 61.3 | 71.5 | 68.7 | 62.4 |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | - | 70.2 | - | - | - |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | - | 68.4 | - | - | - |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | 64.6 | 64.4 | - | - | 63.0 |

In this spec, "the five-run table" means this table. It has 15 files. `codex-pretooluse-integration.Tests.ps1` is a lane file, so it leaves the unit shards under R3; the other files are addressed by the rules below.

The five later runs have their own table in `evidence/baseline/pester-diagnostic-timings.2027-01-01T19-52.md`. In this spec, "the newer table" means that table. The newer table lists the same 15 files. In pull-request run 53182870088, eleven of them are outliers. The epic-state isolation guard is the slowest file in every run of the newer table (355 to 655 s).

Run 53187705660 on merge base 245f8a0f1 has its table in `evidence/baseline/test-cadence-tier.2027-01-01T19-56.md`. In this spec, "the merge-base table" means that table, and "the evidence tables" means the five-run table, the newer table, and the merge-base table. The merge-base table shows:
- The epic-state isolation guard is the slowest file (333.5 s). `hook-imported-modules-no-stdout.Tests.ps1` follows (255.0 s).
- The direct-planner file `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` is a new outlier (83.8 s). Its twin in `tests/scripts/claude-hooks/` runs the same cases in 38.2 s and is not an outlier (second addendum section 4).

Integration-lane files in the unit run (`DIAGNOSTIC_LANE_IN_UNIT_RUN`, identical in all eleven runs of the evidence tables), with the cause from research section 1.2:

| File | Cause |
|---|---|
| `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1` | suffix `.integration.tests.ps1` |
| `tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1` | bare suffix `integration.tests.ps1` |
| `tests/scripts/claude-lib/docs/DocsReferenceIntegration.Tests.ps1` | bare suffix |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` | bare suffix |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1` | one `It` tagged `Integration` |
| `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` | one `It` tagged `Integration` |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1` | `Describe 'Invoke-HookCostProcessSet' -Tag 'Integration'` |
| `tests/scripts/claude-hooks/test-execution-policy.Tests.ps1` | classifier false positive (tag-like test data) |
| `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1` | classifier false positive (tag-like test name text) |

Logs / Screenshots:
- [x] Attached minimal logs or screenshot
- Snippet: `lanes DIAGNOSTIC_LANE_IN_UNIT_RUN` and `outliers DIAGNOSTIC_OUTLIER`, exit code 1 in each of the eleven runs, from `evidence/baseline/pester-diagnostic-timings.2027-01-01T06-48.md`, `evidence/baseline/pester-diagnostic-timings.2027-01-01T19-52.md`, and `evidence/baseline/test-cadence-tier.2027-01-01T19-56.md`.

## Scope & Non-Goals

- In scope:
  - The Pester lane classifier in `TestCadenceDiagnostic.psm1` and its mirror copies.
  - The CI lane exclusion in the `poshqc-shard` job, a new CI integration-lane job in `_poshqc.yml`, and the aggregator wiring for that job.
  - Moving tagged cases and process-level parity blocks into `*.Integration.Tests.ps1` files.
  - Removing the repeated work behind each file of the outlier file set, including these production changes with their bundle copies:
    - the schema composition cache in `.claude/lib/docs/DocsSchema.psm1`;
    - the string escape in `.claude/lib/discovery-validation/DiscoveryEncoding.psm1`;
    - the mergeable-path verdict memo in `.claude/lib/blast-radius/BlastRadiusConflict.psm1`;
    - the NAME and WHITESPACE path of the lexer in `.claude/lib/docs/DocsPythonTokens.psm1`.
  - One shared observation per decision-table row for the aggregate cases of the direct-planner suites in both hook test folders (R20, test files only).
  - Before-and-after per-file runtime measurements.
  - Updating the execution-environment brief for every fact that changes.
- Out of scope / non-goals:
  - Any change to `config/test-cadence.json`, including `outlier.medianMultiplier`, `outlier.floorSeconds`, the boundaries, the suite job prefixes, and the JUnit artifact list.
  - Any change to `config/test-execution-policy.json`, including the lane suffix list and `pesterTags`.
  - Sharding, file splitting, file reordering, shard-count changes, shard-weight tuning, or worker-count changes used as a fix.
  - Weakening, removing, or rewording any test assertion.
  - Any change in the output of the four production functions above.
  - Any change to `enforce-epic-merge-gate-direct-planner.ps1` or to the fixture `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json`.
  - The `pytest` diagnostic failure. It is evaluated separately and stays out of scope.
  - Renaming the four suffix-classified lane files, or removing the bare `integration.tests.ps1` suffix.
  - Any change to `Invoke-PoshQCParallelTest`, `PoshQC.ParallelSchedule.psm1`, or `PoshQC.ParallelCoverage.psm1`, which hold the local runner of issue #1364.
  - Any change to `Install-PoshQCTools` in `PoshQC.psm1` (the alias of `Install-PoshQCTool`). Issue #1368 owns it.
- Explicitly excluded systems, integrations, or datasets:
  - `.claude/hooks/test-execution-policy.ps1` and its Codex twin (no change).
  - `config/poshqc-leak-allowlist.json` (no entry added or made stale).
  - Ruleset 15241672 (no edit; it requires only `CI Required Gate`).
  - The Python and TypeScript counterparts of the blast-radius and canonical-JSON code. Outputs do not change, so they need no edit.

## Root Cause Analysis

The full analysis is in research sections 1 to 3 and addendum sections 2 to 4. The second addendum confirms that #1364 removes none of these causes, and its section 4 covers the direct-planner file. In summary:

- Lanes, cause A: the CI unit shards apply no lane exclusion. `poshqc-shard` in `.github/workflows/_poshqc.yml` calls `Invoke-PoshQCTest` with neither `-ExcludeTag` nor `-ExcludeTestFileSuffix`. The local launcher does exclude the lane through `Get-TestExecutionLaneExclusionArgument`. The unit shards are also the only Windows CI execution of the lane files, and the only CI execution of the lane files outside the two hook folders.
- Lanes, cause B: `Get-TestCadenceTaggedLane` applies a line-level regular expression (`-Tags?\b[^\r\n]*['"]<tag>['"]`) to the whole file text instead of parsing tags. It therefore matches tag-like text in test data (`test-execution-policy.Tests.ps1`) and in a test name (`TestCadenceDiagnostic.Tests.ps1`).
- Lanes, cause C: three unit files each hold one real `Integration`-tagged block that starts processes. The diagnostic classifies whole files, so a tag filter alone cannot remove these files from the unit JUnit.
- Outliers: the cost comes from repeated work, not from inherent work, except in the parity file.
  - Epic-state isolation guard: a discovery-phase scan runs twice, and a requirement-independent AST analysis is repeated for every requirement.
  - Runtime guards: shared hook dependencies are re-parsed per hook, per row, and per root through `Get-HookScriptEdge`, and identical scans are recomputed for each row.
  - Docs modules, schema: every command rebuilds the composed schema set (`Get-DocsComposedSchemaSet` over `Read-DocsSchemaSet`).
  - Docs modules, encoding: `ConvertTo-DiscoveryJsonString` runs a `foreach` and a `switch` for every character of every string. The docs commands pass it sources and pages of up to about 1 MB. In the size-bound case of `DocsInventoryProperties.Tests.ps1`, 12.55 s of 13.9 s is attributed to `New-DocsPythonNativeRequest`, which calls it.
  - Python lexer: `Get-DocsPythonToken` runs the newline accounting and every group test for each NAME and WHITESPACE token.
  - Blast radius: `Test-MergeablePath` is re-evaluated for the same entry and pattern list once per pair of items.
  - Enforcement guards: `enforcement-hooks-no-python-invocation.Tests.ps1` scans the repository twice. `enforcement-hooks-checkpoint-path-explicit.Tests.ps1` parses every production file once per command name.
  - Direct-planner suite: each row of the decision table has its own case, which evaluates the gate with its mocks. The case `uses the git calls of the spec table for every row` evaluates every row again. The case `makes no git call beyond the listing for orders 1 to 8` evaluates the early rows once more. In run 53187705660, these two aggregate cases take 40.7 s of 83.3 s of test time. Reading the fixture is a small part of the cost.
  - `PreToolUseDispatch.Parity`: starts real processes by design. That cost is inherent, so those blocks are re-laned rather than optimized.

## Proposed Fix

### Design summary (what changes where):

The fix follows research section 4, addendum section 5, and second addendum section 4: remove the repeated work, and make the Pester integration lane a file-level lane. CI excludes that lane from the unit shards and runs it in its own job with coverage.

### Boundaries and invariants to preserve:

- `config/test-cadence.json` and `config/test-execution-policy.json` stay byte-unchanged.
- Every moved or restructured assertion keeps identical assertion text and keeps running in CI. Each moved test runs in the new integration-lane job. Moved tests under the hook folders also run, as today, in `poshqc / PowerShell hook suites (Linux)`.
- Shared `BeforeAll` values are immutable to the tests that read them. A test that mutates a shared fixture receives its own copy.
- Memos are deterministic and keyed by content (path plus text, pattern list plus entry, or AST instance). Dot-sourcing a helper, or re-importing a module with `-Force`, resets its memos.
- No test-order dependence is introduced. No new leak-scan finding is introduced.
- Coverage: every production file stays in the denominator. The merged CI coverage report includes the integration-lane job, so per-file figures for code reached only by lane tests are not lowered.
- File size: the repository policy applies (700 lines advisory, above 800 lines blocked), and no file crosses 700 lines in this item. New logic near a tier goes into a new file.

### Dependencies or blocked work:

- The post-merge validation needs the first green `CI` push run on `main` after the merge.
- The pre-merge approximation needs a green pull-request `CI` run on the branch head. `Invoke-TestCadence.ps1 diagnose -RunId` accepts a pull-request run id (orchestrator confirmation).

### Implementation strategy (what changes, not sequencing):

#### Numbered rules

- R1. Measure first. Before the change that affects a file of the outlier file set is made, the before figures of that file are recorded from a real local run: its per-`It` times, its `BeforeDiscovery` and `BeforeAll` times, and its process-start counts. The runs go through the launcher task-check selection and `SCRATCH` stopwatch scripts. A lane file that the launcher refuses is measured from CI only.
  - Local before and after figures both come from scoped launcher runs (`-TestPath`) without `-Coverage`. The `test-execution-policy` skill reserves `-Coverage` for other uses. The figures are labeled as runs without coverage.
  - The CI shards measure coverage, so a local time is not comparable with a CI time. Local figures give a ratio only. The 60-second limit applies to CI figures.
  - The change decisions for the docs and blast-radius files are supported by the prototype measurements of addendum section 4. Each rule's change is always made.
  - The after figures are measured in the same way (R13).
  - Decision rule for one further pass: take the slowest CI figure of the file in the evidence tables (the five-run table, the newer table, and the merge-base table), multiply it by the local after time, and divide it by the local before time. If the product is 60 s or more, one further pass of removing repeated work inside the same files is made.
  - The product is only a decision rule. It is never recorded as a result.
  - If the product is still 60 s or more after that pass, the residual and its measured attribution are recorded as a follow-up issue, and the related criterion stays unchecked. That record holds the measured figures, not the product.
  - Splitting a file, sharding, and weight changes are not used as a fix.
- R2. Lane classifier parses Pester tags. For the `pester` runner, `Get-TestCadenceTaggedLane` identifies a lane tag by parsing the file with the PowerShell AST. A file carries a lane tag only when a `Describe`, `Context`, or `It` command has a `-Tag` or `-Tags` argument that holds a string constant, or an array of string constants, equal (case-insensitive) to a lane tag from the policy. Tag-like text in data, strings, comments, or test names is not a tag. A file that fails to parse is classified by the previous text rule, so a parse failure never hides a lane file. The pytest branch is unchanged. The change is made in `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` and propagated to every mirror copy (research section 8).
- R3. CI unit shards exclude the integration lane by file suffix. The `Test PowerShell` step of `poshqc-shard` passes `-ExcludeTestFileSuffix` with the suffix list of every excluded lane. The list is derived at run time from `config/test-execution-policy.json` through `Get-TestExecutionPolicy` and `Get-TestExecutionExcludedLane`, the same source the diagnostic and the launcher use. No suffix is hard-coded in the workflow. `-ExcludeTag` is not passed to the shards.
- R4. A new CI integration-lane job runs the lane.
  - Placement: a new job in `_poshqc.yml` on `windows-latest`. Its check name must not start with `poshqc / PowerShell QC shard ` (the `pester` job prefix in `config/test-cadence.json`). Proposed name: `poshqc / PowerShell QC integration lane`.
  - Selection: it runs only the test files whose names match an excluded-lane suffix from the same policy source as R3, with coverage enabled.
  - Artifacts: it uploads its JUnit and coverage under an artifact name that is not in `suites.pester.junitArtifacts`.
  - Docs-only runs: it is gated on `run-heavy` in the same way as the shard jobs.
  - Selector code: if `Invoke-PoshQCTest` needs an include-by-suffix selector, the selector goes in a new module file under `scripts/powershell/PoshQC/`, with its bundle mirror, manifest entry, and unit tests. It is not added to `PoshQC.Testing.psm1`.
  - Local runner: nothing is added to `Invoke-PoshQCParallelTest`, `PoshQC.ParallelSchedule.psm1`, or `PoshQC.ParallelCoverage.psm1`. The local runner and its coverage preparation both call `Invoke-PoshQCTest`. Those calls stay unchanged, so any new parameter is optional and its default keeps the current behavior.
- R5. The aggregator requires and merges the lane job.
  - `poshqc / PowerShell QC` lists the lane job in `needs` and fails unless the lane job succeeded on a full run.
  - It merges the lane job's coverage report with the shard reports.
  - Its completeness check accounts for every discovered test file exactly once across the shard jobs and the lane job.
  - Because `poshqc / PowerShell QC` is needed by `CI Required Gate`, a lane-job failure fails `CI Required Gate`. No ruleset or `ci.yml` `needs:` edit is required.
- R6. Tagged cases move to integration files. These tagged blocks move, with assertion text unchanged, to new files with the `.Integration.Tests.ps1` suffix:
  - the `Integration`-tagged `It` in `HookDispatchRunner.Tests.ps1` moves to `HookDispatchRunner.Integration.Tests.ps1`;
  - the `Integration`-tagged `It` in `codex-hooks/hook-dispatch.Tests.ps1` moves to `hook-dispatch.Integration.Tests.ps1`;
  - `Describe 'Invoke-HookCostProcessSet'` in `Measure-HookProcessCost.Tests.ps1` moves to `Measure-HookProcessCost.Integration.Tests.ps1`.

  Each new file sits beside its source. After the move, no unit file carries a lane tag under the R2 rule.
- R7. Process-level parity blocks move. `Describe 'PreToolUse dispatcher per-hook parity (issue #1159)'` and `Describe 'PreToolUse dispatcher module loading (issue #1159)'` move to `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1`. The process helpers and envelope discovery they need move with them. The registration-shape and stdin-reader-parity blocks stay in `PreToolUseDispatch.Parity.Tests.ps1`. Comment references in `PreToolUseDispatch.ParityCorpus.Claude.ps1` and `PreToolUseDispatch.ParityCorpus.Codex.ps1` are updated. The new file complies with the epic-state isolation guard's baseline form and with the case-sensitive Linux job rules.
- R8. Repeated-work removal for the epic-state isolation guard (`enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`, research 3.1):
  - Compute the requirement-independent block context of a suite AST once, memoized by AST instance in a new helper file.
  - `Get-EpicStateIsolationFinding` consumes that block context.
  - Memoize `Get-EpicStateSuiteState` per reader instance and path.
  - Reduce `BeforeDiscovery` to directory enumeration. Generate the `AC-6` row for every discovered suite, and call `Get-EpicStateProbeFinding` without `-Seam`.

  `enforce-gate-suites.EpicStateIsolation.Memo.Tests.ps1` and `enforce-gate-suites.EpicStateIsolation.HookReference.Tests.ps1` stay green without assertion edits.
- R9. Repeated-work removal for the three runtime guards (research 3.2 to 3.4):
  - Memoize `Get-HookScriptEdge` by source path and script text in `HookDependencyGraph.Helpers.ps1`. The memo is reset when the file is dot-sourced.
  - In `hook-imported-modules-no-stdout.Tests.ps1`, compute the repository and mirror finding lists once per `Describe`. `N1` asserts each list and `N2` compares the two.
  - In `hook-dependency-guard-completeness.Tests.ps1`, add a closure cache keyed by root and hook. `Get-TransitiveFinding`, `Get-RuntimeFinding`, and the `S9` loop use it with the default readers.
  - In `hook-import-failure-exemptions.Guard.Tests.ps1`, compute each root's findings once. `Get-HookScopedImportFailureHandler` returns before parsing when the text holds no `$script:<word>ImportFailure` token.

  Fixture cases that pass their own readers bypass the caches.
- R10. Docs schema composition cache (production). `.claude/lib/docs/DocsSchema.psm1` and its bundle copy memoize the composed schema set, keyed by the schema-set texts, so each distinct content is composed once per module instance.
  - Before the change, the plan confirms that no caller mutates the returned `Schemas` map or its `Value` dictionaries. If a caller does, it receives a copy.
  - The module header sentence that states no cache exists is updated.
  - New unit tests cover these behaviors:
    - the same texts return the cached set without recomposition (observed through a composition seam or counter);
    - a changed text recomposes;
    - re-importing the module with `-Force` starts with an empty cache.
- R11. Withdrawn. Sharing the first run of `DocsReferenceWriter.Split.Tests.ps1` is not needed: the R16 change removes the cost, and the test file needs no edit (addendum section 5).
- R12. Withdrawn. The conditional analyzer re-import change is not needed: with R10, R16, and R18 the docs files have a measured reduction, and no profile result requires the import change (addendum section 5).
- R13. Per-file measured runtime. For every file of the outlier file set and every new or reduced file from R6 and R7, the feature folder records before and after times taken from real runs, not estimates, under `evidence/regression-testing/`:
  - before: the CI testsuite time from the baseline run, the evidence tables, and a local scoped launcher run before the edit;
  - after: a local scoped launcher run after the edit and the testsuite time from the PR-head CI run's shard JUnit.

  The baseline run is the `CI` push run on the merge base that `Invoke-TestCadence.ps1 baseline` reports. The evidence records its run id. If the command reports the local fallback for `pester`, the CI before figures are those of the evidence tables, and the evidence states the reason.

  Local and CI figures are labeled separately. Both local runs are without `-Coverage` and are labeled as runs without coverage. They give a ratio only, and the 60-second limit applies to CI figures. The product of the R1 decision rule is not recorded as a result. Lane files that the launcher refuses are measured from CI JUnit only: the shard JUnit before the change and the lane job's JUnit after it. The prototype figures of addendum section 4 are not recorded as after figures.
- R14. Execution-environment brief. In the same change, the brief is updated for every fact that changes. The update is applied to all copies named in its `## Purpose and Maintenance` section, which stay byte-identical, through the generator where the copies are generated. The brief now also carries the wording of issues #1334 and #1339; that wording is kept, and only the facts this item changes are edited. The affected facts are:
  - `## CI Shape and Required Checks`: the PowerShell CI item (the shards exclude the integration lane; the new lane job, its runner, and coverage; the aggregator requires the lane job and merges its coverage); the docs-only item (the lane job is skipped at job level); the not-in-ruleset context list; the ruleset bullet, restated as confirmed for this item (single required context `CI Required Gate`).
  - `## Runtime-Tiered Test Cadence`: the sentence that the diagnostic fails for `pester` and `pytest` is restated so that it remains accurate after this change.
  - `## Test Execution Policy`: names the CI job that runs the Pester integration lane.

  `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` is updated to pin the new job name.
- R15. Lane-test bookkeeping.
  - Local lane deviation: new or moved lane files cannot run through the local launcher, so a non-blocking deviation naming the CI lane job is recorded under `evidence/other/`.
  - Classification rows: if `test-execution-policy.RepoConfig.Tests.ps1` classifies lane file names, the new lane files are added to it.
  - Shard weights: `config/poshqc-shard-weights.json` changes only by adding or removing entries for files that are created, moved, or leave the unit shards. No weight is re-tuned to meet the threshold.
- R16. String escape by literal runs (production). `ConvertTo-DiscoveryJsonString` in `DiscoveryEncoding.psm1` appends the literal runs between the matches of one escape pattern instead of visiting every character. The output is identical for every string:
  - the quote, the backslash, U+0008, U+0009, U+000A, U+000C, and U+000D keep their current short escapes;
  - every other C0 control keeps the form `\u00xx` with lowercase hexadecimal digits;
  - every other character stays literal, including U+007F, surrogates (paired or lone), and U+2028.

  The change is applied to all three copies: `.claude/lib/discovery-validation/`, `extensions/drm-harness/resources/lib/discovery-validation/`, and `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/`. The function is not exported, and its export status does not change. New unit tests cover each escape class, adjacent escapes, an escape at the start and at the end, the empty string, non-ASCII text and surrogate pairs, and a seeded comparison with a character-by-character reference implementation held in the test. The seed is printed on failure.
- R17. Mergeable-path verdict memo (production). `Test-MergeablePath` in `BlastRadiusConflict.psm1` and its bundle copy memoizes its verdict by content, so each distinct combination of pattern list and entry is evaluated once per module instance.
  - Verdicts are unchanged.
  - The key is ordinal and case-sensitive and covers the whole pattern list and the entry. It is unambiguous: two different pattern lists never produce the same key, including lists whose joined texts are equal (for example `a`, `b` and the single entry `a<separator>b`), an empty list, and a list that holds an empty string.
  - Re-importing the module with `-Force` starts with an empty memo.
  - New unit tests show that a second call with equal content does not re-evaluate (observed through a seam or counter), that different pattern lists and case variants stay distinct, and that a `-Force` re-import resets the memo. The existing blast-radius suites stay green without assertion edits.
- R18. Lexer path for NAME and WHITESPACE tokens (production). In `Get-DocsPythonToken` of `DocsPythonTokens.psm1` and its bundle copy, a matched NAME or WHITESPACE token, which cannot contain a newline, is added directly with its line and column. It skips the newline accounting and the remaining group tests.
  - Tokens, token members, diagnostics, window behavior, and the token-limit check are identical. WHITESPACE tokens stay uncounted.
  - The whole existing `DocsPythonTokens.Tests.ps1`, including its structural scaling guard, passes with no edit to that file.
  - A new test, in a new file beside it, compares the Line, Column, EndLine, and (for NAME tokens) IsKeyword values of mixed NAME and WHITESPACE tokens across several lines and across window ends. No existing case covers this combination: the window-boundary cases filter out WHITESPACE tokens, and the reconstruction properties do not check Column, EndLine, or IsKeyword.
- R19. Shared scans in two enforcement guards (test files only).
  - In `enforcement-hooks-no-python-invocation.Tests.ps1`, one repository scan is computed once and shared by the two repository-scan cases (`reports no Python invocation beyond the allowlist across the guarded tree` and `carries no stale allowlist entry`).
  - In `enforcement-hooks-checkpoint-path-explicit.Tests.ps1`, each production file is parsed once for the call-site search, and the parsed calls are shared by the six call-site cases.
  - The shared values are read-only to the cases. Assertion text and the set of scanned files are unchanged.
- R20. Shared row observations in the direct-planner suites (test files only). `EpicMergeGateDirectPlanner.Cases.Helpers.ps1` keeps one observation per decision-table row. The two aggregate cases (`uses the git calls of the spec table for every row` and `makes no git call beyond the listing for orders 1 to 8`) read it instead of evaluating the row again. The change is made in both twins of `enforce-epic-merge-gate-direct-planner.Tests.ps1`, in `tests/scripts/codex-hooks/` and `tests/scripts/claude-hooks/`.
  - Key and content: the observation is keyed by row id. The key is case-sensitive, like the row lookup. The observation holds the git calls, the expected git calls, and the gh call count of that row.
  - Recording: each completed evaluation of a row records its observation. An evaluation that throws records none.
  - Missing observation: an aggregate case evaluates a row that has no observation. The result therefore does not depend on case order or on a filter.
  - Start state: loading the helper starts with no observations.
  - gh calls: the gh mock still throws, and the call is counted before the throw. The first aggregate case also reports each row whose gh call count is not zero. Its `Should -Invoke Invoke-DocsOnlyGhExe` line sees only calls made in its own case, so without this report it would prove less than today.
  - Read-only: a case does not change an observation, and the evaluation of another row does not change it.
  - Unchanged: the per-row cases, which still evaluate their own row, all `Should` lines, and the fixture.
  - Clean-up: `Remove-EpicMergeGateDirectPlannerCaseFunction` also removes each function that this rule adds to the helper.

#### Files/modules to change:

See research section 8, addendum section 6, and second addendum sections 3 and 4 for the inventory. Production:
- `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` and its mirror copies.
- `.claude/lib/docs/DocsSchema.psm1` and its bundle copy.
- `.claude/lib/docs/DocsPythonTokens.psm1` and its bundle copy.
- `.claude/lib/blast-radius/BlastRadiusConflict.psm1` and its bundle copy.
- `.claude/lib/discovery-validation/DiscoveryEncoding.psm1` and its two bundle copies.
- `.github/workflows/_poshqc.yml` and `.github/workflows/README.md`.
- A new PoshQC selector module and its mirror, only if needed.
- `config/poshqc-shard-weights.json`.
- The execution-environment brief copies.

Tests:
- The epic-state guard, the three runtime guards, and their helpers (R8, R9), and the two enforcement guards (R19).
- `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1` and both twins of `enforce-epic-merge-gate-direct-planner.Tests.ps1` (R20).
- The three source files of R6 and the parity file of R7, with the new integration files.
- `TestCadenceDiagnostic.Tests.ps1`, `PoshQcWorkflow.Tests.ps1`, and the brief contract test.
- New tests for the `DocsSchema` cache (R10), the string escape (R16), the mergeable-path memo (R17), the lexer path (R18), and the row observations (R20).
- Not edited: the docs and blast-radius outlier test files, which get faster through the production changes.

#### Functions/classes/CLI commands impacted:

- `Get-TestCadenceTaggedLane` (Pester branch).
- `Get-DocsComposedSchemaSet` (cache).
- `ConvertTo-DiscoveryJsonString` (literal runs).
- `Test-MergeablePath` (memo).
- `Get-DocsPythonToken` (NAME and WHITESPACE path).
- `Get-HookScriptEdge` (memo).
- `Get-HookScopedImportFailureHandler` (early return).
- `Get-EpicStateIsolationFinding` and `Get-EpicStateSuiteState` (memo).
- `Get-RepositoryPythonInvocationFinding` callers and `Get-CheckpointCallSite` (shared scan and parse; test-local functions).
- `Initialize-EpicMergeGateDirectPlannerCase`, `Register-EpicMergeGateDirectPlannerMock`, `Invoke-EpicMergeGateDirectPlannerCase`, and `Remove-EpicMergeGateDirectPlannerCaseFunction` (row observations; test helper functions).
- `Invoke-PoshQCTest` callers in `_poshqc.yml`.
- The `poshqc` aggregator job steps.

#### Data flow and validation changes:

- CI unit JUnit no longer contains lane files. The lane job's JUnit is not read by `diagnose`.
- Merged CI coverage is built from the shard reports plus the lane report.

#### Error handling and logging updates:

- If the lane job fails, the aggregator fails, so `CI Required Gate` fails.
- If the classifier cannot parse a file, it falls back to the text rule. No silent omission.

#### Rollback/feature-flag considerations (if applicable):

The change is reverted as one pull request. No feature flag is used.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

The `diagnose` and `resolve` output schemas are unchanged. Canonical JSON text, and therefore every digest computed over it, is unchanged. Token lists and mergeable-path verdicts are unchanged.

#### Required configuration keys and defaults:

No configuration key is added or changed.

#### Backward-compatibility expectations:

- The local launcher and local runner behavior is unchanged. The local runner's calls of `Invoke-PoshQCTest` are unchanged (R4).
- Destination workflows (`harness-powershell.yml`) are unchanged unless a test pins them to `_poshqc.yml`.

#### Performance constraints (latency/throughput/memory):

- Every file in the unit shards stays at or below the outlier threshold, with margin.
- The planning target for each file of the outlier file set that stays in the unit shards is well below 60 s, not just below.

## Assumptions, Constraints, Dependencies

- Assumptions:
  - The research runtime projections are estimates, and the addendum section 4 figures are local prototype measurements. Only R1 and R13 measurements count as results.
  - CI Windows runners are slower than local runs, and the CI shards measure coverage while the local scoped runs do not. Ratios are therefore compared, not absolute values.
- Constraints:
  - The plan stays within about 20 tasks.
  - The mirror parity contract tests in the brief's `## Contract Tests That Pin Mirrored Files` must pass.
- External dependencies:
  - The GitHub Actions `CI` workflow and the green pull-request and post-merge `main` runs.

## Data / API / Config Impact

- User-facing or API changes:
  - A new CI check context, `poshqc / PowerShell QC integration lane` (proposed name). It is not a ruleset context.
- Data or migration considerations: none.
- Logging/telemetry updates: none.
- Compatibility notes:
  - `config/test-cadence.json` and `config/test-execution-policy.json` are unchanged.
  - `DocsSchema.psm1` and `BlastRadiusConflict.psm1` each gain an in-process cache. They have no external interface change.
  - `DiscoveryEncoding.psm1` and `DocsPythonTokens.psm1` have no interface or output change.

## Test Strategy

- Regression tests to add or update:
  - `TestCadenceDiagnostic.Tests.ps1` tag cases. True tags: a tag on `Describe`, `Context`, and `It`; `-Tags`; an array value. Not tags: tag-like text in a data hashtable, in a test name followed by `-ForEach`, in a string, and in a comment. Also the parse-failure fallback.
  - `PoshQcWorkflow.Tests.ps1`: the job set, the lane job's runner and coverage, the aggregator `needs` and result gate, the suffix exclusion in the shard step sourced from the policy, the coverage merge including the lane job, and the existing shard-count case.
  - `DocsSchema` cache tests (R10).
  - String escape tests, including the seeded reference comparison (R16).
  - Mergeable-path memo tests (R17).
  - The mixed NAME and WHITESPACE position test (R18).
  - Row observation tests (R20): a second read of a row does not evaluate it again, a missing observation is evaluated, and a recorded gh call is reported.
  - Tests for any new PoshQC selector.
- Unchanged and green:
  - the `Memo`, `HookReference`, and `RepoConfig` suites (R15 rows excepted);
  - `DocsPythonTokens.Tests.ps1` and the existing docs, discovery-validation, and blast-radius suites;
  - every edited outlier file (identical assertion text) and the remaining blocks of the parity file.
- Fail-before and pass-after:
  - The classifier and workflow tests fail before the change and pass after it.
  - Running `Get-TestCadenceTaggedLane` against the two false-positive files fails before the change and passes after it.
  - The no-recomposition and no-re-evaluation tests of R10, R17, and R20 fail before the change and pass after it.
  - The R16 and R18 output tests pass both before and after the change, because they pin unchanged behavior.
  - Diagnose output fails in the recorded evidence runs and reports `LANES_OK` in the PR-head run.
- Coverage:
  - Every changed production file stays at 85% line coverage or higher (PowerShell has no branch gate).
  - Merged per-file CI coverage for files reached by lane tests is compared with the coverage of the recorded `Phase 0 baseline`, which is the baseline run when its evidence is usable.
- Toolchain: the PowerShell loop (format, analyze, leak scan, Pester through the launcher), plus pytest for the brief contract test, in the order of `.claude/rules/general-code-change.md`. Test cadence follows `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill. The `Phase 0 baseline` is the CI merge-base evidence when it is usable.
- Manual validation steps: none. CI and the post-merge diagnose are run by agents.

## Acceptance Criteria

- [x] `config/test-cadence.json` and `config/test-execution-policy.json` are byte-identical to their merge-base versions.
- [x] The `Phase 0 baseline` is the CI merge-base evidence when that evidence is usable: the `CI` push run on the merge base that `Invoke-TestCadence.ps1 baseline` reports. It is recorded under `evidence/baseline/`. If it is not usable, the recorded baseline is a local full run and the evidence states the reason.
- [x] No test assertion is removed, weakened, or reworded. For every moved or restructured case, an evidence file under `evidence/other/` records the unchanged assertion text and the CI job that runs it.
- [x] `TestCadenceDiagnostic.Tests.ps1` contains cases for parsed Pester tags on `Describe`, `Context`, and `It` (including `-Tags`) and for tag-like text in data, a test name, a string, and a comment. Those of the cases that the previous regular-expression classifier decides wrongly fail before the change, and all of them pass after it. Every mirror copy of `TestCadenceDiagnostic.psm1` is byte-identical to the source, and the push-down contract tests pass.
- [x] Under the changed classifier, neither `tests/scripts/claude-hooks/test-execution-policy.Tests.ps1` nor `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1` is classified into a lane, with no edit to either file's test data or names for that purpose.
- [x] The tagged block of each of `HookDispatchRunner.Tests.ps1`, `codex-hooks/hook-dispatch.Tests.ps1`, and `Measure-HookProcessCost.Tests.ps1` exists only in its new `*.Integration.Tests.ps1` file beside the source. Under the changed classifier, none of those source files carries a lane tag.
- [x] The per-hook parity and module-loading `Describe` blocks exist only in `PreToolUseDispatch.Parity.Integration.Tests.ps1`. The registration-shape and stdin-reader-parity blocks remain in `PreToolUseDispatch.Parity.Tests.ps1`, and both files pass the epic-state isolation guard.
- [x] `PoshQcWorkflow.Tests.ps1` asserts each of these, and passes: the `poshqc-shard` step passes `-ExcludeTestFileSuffix` derived from `config/test-execution-policy.json` through `Get-TestExecutionExcludedLane`; a lane job on `windows-latest` with coverage runs only the lane files; the aggregator needs the lane job, requires its success, and merges its coverage.
- [ ] In the PR-head `CI` run, the lane job succeeds and `poshqc / PowerShell QC` and `CI Required Gate` are green. The lane job's JUnit contains every lane file, and no shard JUnit contains a lane file. (CI-dependent; verified on the PR-head run before merge.)
- [x] `DocsSchema.psm1` and its bundle copy cache the composed schema set keyed by content. The new unit tests show no recomposition for unchanged texts, recomposition for changed texts, and show an empty cache after a `-Force` re-import. The module header no longer states that no cache exists.
- [x] `ConvertTo-DiscoveryJsonString` appends literal runs between matches of one escape pattern in every copy of `DiscoveryEncoding.psm1`, and the copies are byte-identical. The new unit tests cover the R16 cases, including the seeded comparison with the character-by-character reference, and pass. The existing discovery-validation suites pass without assertion edits.
- [x] `Test-MergeablePath` memoizes its verdict by content in `BlastRadiusConflict.psm1` and its bundle copy. The new unit tests show no re-evaluation for equal content, distinct results for different pattern lists (including lists whose joined texts are equal) and for case variants, and an empty memo after a `-Force` re-import. The existing blast-radius suites pass without assertion edits.
- [x] `Get-DocsPythonToken` adds NAME and WHITESPACE tokens through the R18 path in `DocsPythonTokens.psm1` and its bundle copy. `DocsPythonTokens.Tests.ps1` is byte-identical to its merge-base version and passes in full. The new test of Line, Column, EndLine, and IsKeyword for mixed NAME and WHITESPACE tokens across lines and window ends passes.
- [x] The repeated-work changes of R8 and R9 are present, and the epic-state `Memo` and `HookReference` suites pass without assertion edits.
- [x] `enforcement-hooks-no-python-invocation.Tests.ps1` computes the repository scan once for its repository-scan cases. `enforcement-hooks-checkpoint-path-explicit.Tests.ps1` parses each production file once for its call-site cases. Both files pass with unchanged assertion text.
- [ ] Before-and-after per-file times from real runs (the baseline run that `Invoke-TestCadence.ps1 baseline` reports, or the R13 fallback; the evidence tables; local scoped launcher runs without `-Coverage` before and after the edit; and the PR-head CI run) are recorded under `evidence/regression-testing/` for every file of the outlier file set defined in `## Context` and every new or reduced file of R6 and R7. Lane files that the launcher refuses have CI figures only. Local figures are labeled as runs without coverage. No figure in that evidence is an estimate, and the product of the R1 decision rule is not recorded as a result. (CI-dependent for the PR-head figures.)
- [ ] Pre-merge approximation (CI-dependent; verified in-branch against the PR-head run): `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <PR-head CI run id>` reports `LANES_OK` for `pester`. In that run's shard JUnit, the testsuite time of each file of the outlier file set defined in `## Context` that still runs in the shards is below 60 s. The output and the per-file times are recorded under `evidence/regression-testing/`.
- [x] Every copy of the execution-environment brief named in its `## Purpose and Maintenance` section is byte-identical, and each states the changed facts of R14. `test_execution_environment_brief_contracts.py`, `runtime-tier-wording.Tests.ps1`, and `HarnessGeneration.RepoGate.Tests.ps1` pass.
- [x] Every changed production PowerShell file has at least 85% line coverage in the final QA run.
- [ ] In the PR-head CI merged report, the per-file line coverage of each production file reached by lane tests is not lower than in the recorded `Phase 0 baseline`. (CI-dependent; verified on the PR-head run before merge.)
- [x] The leak scan reports no new finding. No entry of `config/poshqc-leak-allowlist.json` is added or made stale. No file crosses 700 lines.
- [x] The full toolchain loop passes in one clean pass (format, analyze, leak scan, Pester through the launcher, and pytest for the brief contract test).
- [ ] Post-merge (CI-dependent; cannot be verified in-branch; recorded by the orchestrator after merge): `Invoke-TestCadence.ps1 diagnose -Suite pester` against the first green `CI` push run on `main` after the merge reports `LANES_OK` and `OUTLIERS_OK`, and `Invoke-TestCadence.ps1 resolve` reports `pester` at its measured tier as the effective cadence, subject to the tier caps.
- [x] In both twins of `enforce-epic-merge-gate-direct-planner.Tests.ps1`, the aggregate cases read the shared row observations of R20 and evaluate only a row that has no observation. New tests show that a second read of a row does not evaluate it again, that a missing observation is evaluated, and that a recorded gh call is reported. Both twins pass, also when only the aggregate cases are selected. The per-row cases, every `Should` line, and `decision-table.json` are unchanged.

## Risks & Mitigations

- Technical or operational risks:
  - The epic-state guard (333.5 to 655 s in the eleven runs of the evidence tables) may stay above 60 s after R8. Its fix has not been prototyped, and it is the highest risk.
  - `DocsLedgerCommands.UpdateLedger.Tests.ps1` (111.5 s in the slowest run) may stay above 60 s on a runner as slow as that one.
  - Files near 60 s can cross the threshold on runner variance.
  - Local runs carry no coverage cost, so a local time below 60 s does not show that the CI limit is met.
  - The R16 escape is used for every discovery digest. An output difference would invalidate digests across runtimes.
  - An ambiguous or case-insensitive R17 key would return a wrong verdict and change conflict edges.
  - The R18 path could change a token position or the token-limit behavior.
  - A shared R20 observation could hide a gh call from the aggregate case or make a case depend on case order.
  - The direct-planner file keeps the cost of its per-row cases after R20, so a slow runner can still bring it near 60 s.
  - Excluding lane files from the shards could lower merged coverage if the lane job's report is not merged.
  - A workflow error appears only on the PR run.
  - Changed shard contents can surface an existing leak.
  - A reviewer could read the re-laning as weakening an assertion.
- Mitigations and rollbacks:
  - Measure after each rule. The R1 decision rule states when one further pass inside the same files is made and when the residual is recorded as a follow-up with the criterion left unchecked.
  - Judge the 60-second limit on CI figures only.
  - Target margin well below 60 s.
  - Compare the R16 output with a reference implementation over seeded inputs, and keep the discovery suites green.
  - Use an unambiguous ordinal key for R17, with tests for list boundaries and case variants.
  - Keep `DocsPythonTokens.Tests.ps1` unedited and green, and add the R18 position test.
  - Record the gh call count in each R20 observation and report a count that is not zero. Evaluate a row that has no observation, and run the aggregate cases alone once to show that they do not need the per-row cases.
  - The lane job runs with coverage and its report is merged.
  - `PoshQcWorkflow.Tests.ps1` pins the workflow, and a green PR run is required before merge.
  - Run the leak scan and one full confirmation pass.
  - Record each moved case's unchanged assertion text and the job that runs it.
  - Revert the single pull request.

## Rollout & Follow-up

- Release/rollout steps: merge after a green PR-head `CI` run and a recorded pre-merge diagnose.
- Post-fix monitoring or clean-up tasks:
  - After merge, the orchestrator runs `refresh`, `diagnose -Suite pester`, and `resolve` against the first green `CI` push run on `main`, and records the output in the feature folder.
  - Any residual recorded under R1 is filed as a follow-up issue.
  - The `pytest` diagnostic failure remains a separate item.
- Links: issue #1307; research `research/research.2026-12-31T01-25.md`, `research/research-addendum.2027-01-01T06-53.md`, and `research/research-addendum.2027-01-01T19-52.md`; diagnostic evidence `evidence/baseline/test-cadence-tier.2027-01-01T19-56.md`, `evidence/baseline/pester-diagnostic-timings.2027-01-01T19-52.md`, `evidence/baseline/pester-diagnostic-timings.2027-01-01T06-48.md`, and `evidence/baseline/test-cadence-tier.2027-01-01T06-48.md`; parent diagnostic issue #1244; local runner issue #1364; tool installation issue #1368.
