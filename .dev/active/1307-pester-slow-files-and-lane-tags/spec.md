# 2026-12-11-pester-slow-files-and-lane-tags (Spec)

- **Issue:** #1307
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T01-33
- **Status:** Draft
- **Version:** 0.2

## Context

The Pester suite fails the runtime-tier diagnostic of issue #1244, so `resolve` keeps `pester` at the CURRENT cadence although its measured CI runtime qualifies for T6. Every orchestrated item that touches PowerShell therefore runs a local full Pester baseline of about 20 minutes.

The current baseline is `evidence/baseline/pester-diagnostic-timings.2026-12-31T01-24.md` and `evidence/baseline/test-cadence-tier.2026-12-31T01-24.md`, taken against CI run 52841640722 (the newest green `CI` push run on `main`, head e263b6165). In that run `diagnose -Suite pester` exits 1 with `DIAGNOSTIC_FAILED`:

- `parallel`: `PARALLEL_OK`.
- `lanes`: `DIAGNOSTIC_LANE_IN_UNIT_RUN`.
- `outliers`: `DIAGNOSTIC_OUTLIER` (median 0.618 s, threshold 60 s).

`resolve` reports `pester` at measured tier T6 with effective cadence CURRENT and reason `DIAGNOSTIC_FAILED`.

The issue text was written against the older run 48827490191. The outlier set depends on the run near the threshold. This spec uses run 52841640722 as the baseline. The research note `research/research.2026-12-31T01-25.md` is authoritative for the causes, the per-file decisions, and the recommended approach (its section 4).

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
2. Run `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 52841640722`.
3. Read `checks` in the output.

Expected:
The `lanes` check reports `LANES_OK` and the `outliers` check reports `OUTLIERS_OK`, so `resolve` places the suite at its measured tier.

Actual (baseline evidence, run 52841640722):

Outlier files (`DIAGNOSTIC_OUTLIER`; testsuite seconds summed across shards):

| File | Seconds |
|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 503.1 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 186.4 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 157.5 |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 128.9 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 120.3 |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 115.9 |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 112.4 |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | 72.6 |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 60.5 |

Integration-lane files in the unit run (`DIAGNOSTIC_LANE_IN_UNIT_RUN`), with the cause from research section 1.2:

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
- Snippet: `{"check":"lanes","status":"fail","reason":"DIAGNOSTIC_LANE_IN_UNIT_RUN"}` and `{"check":"outliers","status":"fail","reason":"DIAGNOSTIC_OUTLIER","median_seconds":0.618,"threshold_seconds":60.0}` from `evidence/baseline/pester-diagnostic-timings.2026-12-31T01-24.md`.

## Scope & Non-Goals

- In scope:
  - The Pester lane classifier in `TestCadenceDiagnostic.psm1` and its mirror copies.
  - The CI lane exclusion in the `poshqc-shard` job, a new CI integration-lane job in `_poshqc.yml`, and the aggregator wiring for that job.
  - Moving tagged cases and process-level parity blocks into `*.Integration.Tests.ps1` files.
  - Removing repeated work in each outlier file of research section 3, including the production schema composition cache in `.claude/lib/docs/DocsSchema.psm1`.
  - Before-and-after per-file runtime measurements.
  - Updating the execution-environment brief for every fact that changes.
- Out of scope / non-goals:
  - Any change to `config/test-cadence.json`, including `outlier.medianMultiplier`, `outlier.floorSeconds`, the boundaries, the suite job prefixes, and the JUnit artifact list.
  - Any change to the lane suffix list or `pesterTags` in `config/test-execution-policy.json`.
  - Sharding, file reordering, shard-count changes, shard-weight tuning, or worker-count changes used as a fix.
  - Weakening, removing, or rewording any test assertion.
  - The `pytest` diagnostic failure. It is evaluated separately and stays out of scope.
  - Renaming the four suffix-classified lane files, or removing the bare `integration.tests.ps1` suffix.
- Explicitly excluded systems, integrations, or datasets:
  - `.claude/hooks/test-execution-policy.ps1` and its Codex twin (no change).
  - `config/poshqc-leak-allowlist.json` (no entry added or made stale).
  - Ruleset 15241672 (no edit; it requires only `CI Required Gate`).
  - `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` and `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1`. Both were outliers in run 48827490191 but are below the threshold in the baseline run (research 3.7).

## Root Cause Analysis

The full analysis is in research sections 1 to 3. In summary:

- Lanes, cause A: the CI unit shards apply no lane exclusion. `poshqc-shard` in `.github/workflows/_poshqc.yml` calls `Invoke-PoshQCTest` with neither `-ExcludeTag` nor `-ExcludeTestFileSuffix`. The local launcher does exclude the lane through `Get-TestExecutionLaneExclusionArgument`. The unit shards are also the only Windows CI execution of the lane files, and the only CI execution of the lane files outside the two hook folders.
- Lanes, cause B: `Get-TestCadenceTaggedLane` applies a line-level regular expression (`-Tags?\b[^\r\n]*['"]<tag>['"]`) to the whole file text instead of parsing tags. It therefore matches tag-like text in test data (`test-execution-policy.Tests.ps1`) and in a test name (`TestCadenceDiagnostic.Tests.ps1`).
- Lanes, cause C: three unit files each hold one real `Integration`-tagged block that starts processes. The diagnostic classifies whole files, so a tag filter alone cannot remove these files from the unit JUnit.
- Outliers: the cost comes from repeated work, not from inherent work, except in the parity file.
  - Epic-state isolation guard: a discovery-phase scan runs twice, and a requirement-independent AST analysis is repeated for every requirement.
  - Runtime guards: shared hook dependencies are re-parsed per hook, per row, and per root through `Get-HookScriptEdge`, and identical scans are recomputed for each row.
  - Docs modules: every command rebuilds the composed schema set (`Get-DocsComposedSchemaSet` over `Read-DocsSchemaSet`).
  - `DocsReferenceWriter.Split`: two cases compute the same first run.
  - `PreToolUseDispatch.Parity`: starts real processes by design. That cost is inherent, so those blocks are re-laned rather than optimized.

## Proposed Fix

### Design summary (what changes where):

The fix follows research section 4: remove the repeated work, and make the Pester integration lane a file-level lane. CI excludes that lane from the unit shards and runs it in its own job with coverage.

### Boundaries and invariants to preserve:

- `config/test-cadence.json` and `config/test-execution-policy.json` stay byte-unchanged.
- Every moved or restructured assertion keeps identical assertion text and keeps running in CI. Each moved test runs in the new integration-lane job. Moved tests under the hook folders also run, as today, in `poshqc / PowerShell hook suites (Linux)`.
- Shared `BeforeAll` values are immutable to the tests that read them. A test that mutates a shared fixture receives its own copy.
- Memos are deterministic and keyed by content (path plus text, or AST instance). Dot-sourcing a helper resets its memos.
- No test-order dependence is introduced. No new leak-scan finding is introduced.
- Coverage: every production file stays in the denominator. The merged CI coverage report includes the integration-lane job, so per-file figures for code reached only by lane tests are not lowered.
- File size: no file crosses 700 lines. New logic near a tier goes into a new file.

### Dependencies or blocked work:

- The post-merge validation needs the first green `CI` push run on `main` after the merge.
- The pre-merge approximation needs a green pull-request `CI` run on the branch head. `Invoke-TestCadence.ps1 diagnose -RunId` accepts a pull-request run id (orchestrator confirmation).

### Implementation strategy (what changes, not sequencing):

#### Numbered rules

- R1. Profile first. Before a file listed under Actual is edited, its per-`It` times, its `BeforeDiscovery` and `BeforeAll` times, and its process-start counts are recorded from a real local run. The runs go through the launcher task-check selection and `SCRATCH` stopwatch scripts. For the docs files, the same profile also times `Read-DocsSchemaSet`, `Get-DocsComposedSchemaSet`, `Test-DocsArtifactText`, and one `Invoke-DocsAnalyzer` call. These measurements are a gate: an outlier change that the profile does not support is not made.
- R2. Lane classifier parses Pester tags. For the `pester` runner, `Get-TestCadenceTaggedLane` identifies a lane tag by parsing the file with the PowerShell AST. A file carries a lane tag only when a `Describe`, `Context`, or `It` command has a `-Tag` or `-Tags` argument that holds a string constant, or an array of string constants, equal (case-insensitive) to a lane tag from the policy. Tag-like text in data, strings, comments, or test names is not a tag. A file that fails to parse is classified by the previous text rule, so a parse failure never hides a lane file. The pytest branch is unchanged. The change is made in `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` and propagated to every mirror copy (research section 8).
- R3. CI unit shards exclude the integration lane by file suffix. The `Test PowerShell` step of `poshqc-shard` passes `-ExcludeTestFileSuffix` with the suffix list of every excluded lane. The list is derived at run time from `config/test-execution-policy.json` through `Get-TestExecutionPolicy` and `Get-TestExecutionExcludedLane`, the same source the diagnostic and the launcher use. No suffix is hard-coded in the workflow. `-ExcludeTag` is not passed to the shards.
- R4. A new CI integration-lane job runs the lane.
  - Placement: a new job in `_poshqc.yml` on `windows-latest`. Its check name must not start with `poshqc / PowerShell QC shard ` (the `pester` job prefix in `config/test-cadence.json`). Proposed name: `poshqc / PowerShell QC integration lane`.
  - Selection: it runs only the test files whose names match an excluded-lane suffix from the same policy source as R3, with coverage enabled.
  - Artifacts: it uploads its JUnit and coverage under an artifact name that is not in `suites.pester.junitArtifacts`.
  - Docs-only runs: it is gated on `run-heavy` in the same way as the shard jobs.
  - Selector code: if `Invoke-PoshQCTest` needs an include-by-suffix selector, the selector goes in a new module file under `scripts/powershell/PoshQC/`, with its bundle mirror, manifest entry, and unit tests. It is not added to `PoshQC.Testing.psm1`.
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
- R11. `DocsReferenceWriter.Split.Tests.ps1` builds the no-page first run once. The case that mutates the file map and the write log receives its own copy through `New-DocsReferenceMemoryContext`.
- R12. Profile-gated docs work. The docs outlier files are addressed by R10 and R11. The per-call `-Force` re-import in `Invoke-DocsAnalyzer` (`DocsAnalyzerRegistry.psm1`) is changed only if the R1 profile attributes material per-call time to it. If it is changed, the change has its own unit tests and its own disposition of the test comment in `DocsInventoryProperties.Tests.ps1`. Any other production path (for example a superlinear path in the reference writer or the Python tokenizer) is out of scope for this item. If a docs file stays at or above 60 s in the PR-head run after R10 to R12, the plan records the measured residual and the profile attribution as a follow-up issue, and the related criterion stays unchecked.
- R13. Per-file measured runtime. For every file listed under Actual (outliers) and every new or reduced file from R6 and R7, the feature folder records before and after times taken from real runs, not estimates, under `evidence/regression-testing/`:
  - before: the CI testsuite time from run 52841640722 and a local launcher run before the edit;
  - after: a local launcher run after the edit and the testsuite time from the PR-head CI run's shard JUnit.

  Local and CI figures are labeled separately. Lane files that the launcher refuses are measured from the CI lane job's JUnit only.
- R14. Execution-environment brief. In the same change, the brief is updated for every fact that changes. The update is applied to all copies named in its `## Purpose and Maintenance` section, which stay byte-identical, through the generator where the copies are generated. The affected facts are:
  - `## CI Shape and Required Checks`: the PowerShell CI item (the shards exclude the integration lane; the new lane job, its runner, and coverage; the aggregator requires the lane job and merges its coverage); the docs-only item (the lane job is skipped at job level); the not-in-ruleset context list; the ruleset bullet, restated as confirmed for this item (single required context `CI Required Gate`).
  - `## Runtime-Tiered Test Cadence`: the sentence that the diagnostic fails for `pester` and `pytest` is restated so that it remains accurate after this change.
  - `## Test Execution Policy`: names the CI job that runs the Pester integration lane.

  `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` is updated to pin the new job name.
- R15. Lane-test bookkeeping.
  - Local lane deviation: new or moved lane files cannot run through the local launcher, so a non-blocking deviation naming the CI lane job is recorded under `evidence/other/`.
  - Classification rows: if `test-execution-policy.RepoConfig.Tests.ps1` classifies lane file names, the new lane files are added to it.
  - Shard weights: `config/poshqc-shard-weights.json` changes only by adding or removing entries for files that are created, moved, or leave the unit shards. No weight is re-tuned to meet the threshold.

#### Files/modules to change:

See research section 8 for the full inventory. Production:
- `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` and its mirror copies.
- `.claude/lib/docs/DocsSchema.psm1` and its bundle copy.
- `DocsAnalyzerRegistry.psm1` and its bundle copy, only under R12.
- `.github/workflows/_poshqc.yml` and `.github/workflows/README.md`.
- A new PoshQC selector module and its mirror, only if needed.
- `config/poshqc-shard-weights.json`.
- The execution-environment brief copies.

Tests:
- The outlier test files and their helpers (R8 to R11).
- The three source files of R6 and the parity file of R7, with the new integration files.
- `TestCadenceDiagnostic.Tests.ps1`, `PoshQcWorkflow.Tests.ps1`, a `DocsSchema` cache test file, and the brief contract test.

#### Functions/classes/CLI commands impacted:

- `Get-TestCadenceTaggedLane` (Pester branch).
- `Get-DocsComposedSchemaSet` (cache).
- `Get-HookScriptEdge` (memo).
- `Get-HookScopedImportFailureHandler` (early return).
- `Get-EpicStateIsolationFinding` and `Get-EpicStateSuiteState` (memo).
- `Invoke-DocsAnalyzer` (only under R12).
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

The `diagnose` and `resolve` output schemas are unchanged.

#### Required configuration keys and defaults:

No configuration key is added or changed.

#### Backward-compatibility expectations:

- The local launcher behavior is unchanged.
- Destination workflows (`harness-powershell.yml`) are unchanged unless a test pins them to `_poshqc.yml`.

#### Performance constraints (latency/throughput/memory):

- Every file in the unit shards stays at or below the outlier threshold, with margin.
- The planning target for each former outlier is well below 60 s, not just below.

## Assumptions, Constraints, Dependencies

- Assumptions:
  - The research runtime projections are estimates. Only R1 and R13 measurements count as results.
  - CI Windows runners are slower than local runs, so ratios are compared, not absolute values.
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
  - `DocsSchema.psm1` gains an in-process cache. It has no external interface change.

## Test Strategy

- Regression tests to add or update:
  - `TestCadenceDiagnostic.Tests.ps1` tag cases. True tags: a tag on `Describe`, `Context`, and `It`; `-Tags`; an array value. Not tags: tag-like text in a data hashtable, in a test name followed by `-ForEach`, in a string, and in a comment. Also the parse-failure fallback.
  - `PoshQcWorkflow.Tests.ps1`: the job set, the lane job's runner and coverage, the aggregator `needs` and result gate, the suffix exclusion in the shard step sourced from the policy, the coverage merge including the lane job, and the existing shard-count case.
  - `DocsSchema` cache tests (R10).
  - Tests for any new PoshQC selector.
  - Unit tests for the `Invoke-DocsAnalyzer` change, only under R12.
- Unchanged and green: the `Memo`, `HookReference`, and `RepoConfig` suites, every edited outlier file (identical assertion text), and the remaining blocks of the parity file.
- Fail-before and pass-after:
  - The classifier and workflow tests fail before the change and pass after it.
  - Running `Get-TestCadenceTaggedLane` against the two false-positive files fails before the change and passes after it.
  - Diagnose output fails in the baseline and passes in the PR-head run.
- Coverage:
  - Every changed production file stays at 85% line coverage or higher (PowerShell has no branch gate).
  - Merged per-file CI coverage for files reached by lane tests is compared with the baseline CI coverage.
- Toolchain: the PowerShell loop (format, analyze, leak scan, Pester through the launcher), plus pytest for the brief contract test, in the order of `.claude/rules/general-code-change.md`. Test cadence follows `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill.
- Manual validation steps: none. CI and the post-merge diagnose are run by agents.

## Acceptance Criteria

- [ ] `config/test-cadence.json` and `config/test-execution-policy.json` are byte-identical to their merge-base versions.
- [ ] No test assertion is removed, weakened, or reworded. For every moved or restructured case, an evidence file under `evidence/other/` records the unchanged assertion text and the CI job that runs it.
- [ ] `TestCadenceDiagnostic.Tests.ps1` contains cases for parsed Pester tags on `Describe`, `Context`, and `It` (including `-Tags`) and for tag-like text in data, a test name, a string, and a comment. Those cases fail against the previous regular-expression classifier and pass after the change. Every mirror copy of `TestCadenceDiagnostic.psm1` is byte-identical to the source, and the push-down contract tests pass.
- [ ] Under the changed classifier, neither `tests/scripts/claude-hooks/test-execution-policy.Tests.ps1` nor `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1` is classified into a lane, with no edit to either file's test data or names for that purpose.
- [ ] The tagged block of each of `HookDispatchRunner.Tests.ps1`, `codex-hooks/hook-dispatch.Tests.ps1`, and `Measure-HookProcessCost.Tests.ps1` exists only in its new `*.Integration.Tests.ps1` file beside the source. Under the changed classifier, none of those source files carries a lane tag.
- [ ] The per-hook parity and module-loading `Describe` blocks exist only in `PreToolUseDispatch.Parity.Integration.Tests.ps1`. The registration-shape and stdin-reader-parity blocks remain in `PreToolUseDispatch.Parity.Tests.ps1`, and both files pass the epic-state isolation guard.
- [ ] `PoshQcWorkflow.Tests.ps1` asserts each of these, and passes: the `poshqc-shard` step passes `-ExcludeTestFileSuffix` derived from `config/test-execution-policy.json` through `Get-TestExecutionExcludedLane`; a lane job on `windows-latest` with coverage runs only the lane files; the aggregator needs the lane job, requires its success, and merges its coverage.
- [ ] In the PR-head `CI` run, the lane job succeeds and `poshqc / PowerShell QC` and `CI Required Gate` are green. The lane job's JUnit contains every lane file, and no shard JUnit contains a lane file. (CI-dependent; verified on the PR-head run before merge.)
- [ ] `DocsSchema.psm1` and its bundle copy cache the composed schema set keyed by content. The new unit tests show no recomposition for unchanged texts, recomposition for changed texts, and show an empty cache after a `-Force` re-import. The module header no longer states that no cache exists.
- [ ] Each repeated-work change of R8 to R11 is present, and the evidence records the R1 profile that supports it. Any R12 analyzer change is either present with its own tests or recorded as not supported by the profile.
- [ ] Before-and-after per-file times from real runs (CI baseline run 52841640722, local launcher runs before and after the edit, and the PR-head CI run) are recorded under `evidence/regression-testing/` for every outlier file of the baseline evidence and every new or reduced file of R6 and R7. No figure in that evidence is an estimate.
- [ ] Pre-merge approximation (CI-dependent; verified in-branch against the PR-head run): `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <PR-head CI run id>` reports `LANES_OK` for `pester`. In that run's shard JUnit, the testsuite time of each file in the `outliers` list of `evidence/baseline/pester-diagnostic-timings.2026-12-31T01-24.md` is below 60 s. The output and the per-file times are recorded under `evidence/regression-testing/`.
- [ ] Every copy of the execution-environment brief named in its `## Purpose and Maintenance` section is byte-identical, and each states the changed facts of R14. `test_execution_environment_brief_contracts.py`, `runtime-tier-wording.Tests.ps1`, and `HarnessGeneration.RepoGate.Tests.ps1` pass.
- [ ] Every changed production file has at least 85% line coverage. In the PR-head CI merged report, the per-file line coverage of each production file reached by lane tests is not lower than in baseline run 52841640722.
- [ ] The leak scan reports no new finding. No entry of `config/poshqc-leak-allowlist.json` is added or made stale. No file crosses 700 lines.
- [ ] The full toolchain loop passes in one clean pass (format, analyze, leak scan, Pester through the launcher, and pytest for the brief contract test).
- [ ] Post-merge (CI-dependent; cannot be verified in-branch; recorded by the orchestrator after merge): `Invoke-TestCadence.ps1 diagnose -Suite pester` against the first green `CI` push run on `main` after the merge reports `LANES_OK` and `OUTLIERS_OK`, and `Invoke-TestCadence.ps1 resolve` reports `pester` at its measured tier as the effective cadence, subject to the tier caps.

## Risks & Mitigations

- Technical or operational risks:
  - The epic-state guard may stay above 60 s after R8 (research 3.1 marks it highest risk).
  - The docs files may keep a residual cost that the profile attributes outside R10 to R12.
  - Files near 60 s can cross the threshold on runner variance.
  - Excluding lane files from the shards could lower merged coverage if the lane job's report is not merged.
  - A workflow error appears only on the PR run.
  - Changed shard contents can surface an existing leak.
  - A reviewer could read the re-laning as weakening an assertion.
- Mitigations and rollbacks:
  - Measure after R8 before any further step. Do not split files as a first step.
  - Record residuals as a follow-up with the criterion left unchecked.
  - Target margin well below 60 s.
  - The lane job runs with coverage and its report is merged.
  - `PoshQcWorkflow.Tests.ps1` pins the workflow, and a green PR run is required before merge.
  - Run the leak scan and one full confirmation pass.
  - Record each moved case's unchanged assertion text and the job that runs it.
  - Revert the single pull request.

## Rollout & Follow-up

- Release/rollout steps: merge after a green PR-head `CI` run and a recorded pre-merge diagnose.
- Post-fix monitoring or clean-up tasks:
  - After merge, the orchestrator runs `refresh`, `diagnose -Suite pester`, and `resolve` against the first green `CI` push run on `main`, and records the output in the feature folder.
  - Any docs residual recorded under R12 is filed as a follow-up issue.
  - The `pytest` diagnostic failure remains a separate item.
- Links: issue #1307; research `research/research.2026-12-31T01-25.md`; baseline evidence `evidence/baseline/pester-diagnostic-timings.2026-12-31T01-24.md` and `evidence/baseline/test-cadence-tier.2026-12-31T01-24.md`; parent diagnostic issue #1244.
