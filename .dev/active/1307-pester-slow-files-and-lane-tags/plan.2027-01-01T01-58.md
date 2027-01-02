# 2026-12-11-pester-slow-files-and-lane-tags (Plan)

- **Issue:** #1307
- **Owner:** drmoisan. **Last Updated:** 2027-01-01T01-58. **Status:** Draft for preflight
- **Version:** 2.0. This plan supersedes `plan.2026-12-30T20-23.md`, which stays unchanged as history and is not executed.
- **Work Mode:** full-bug (`spec.md` version 0.3 is the only acceptance source; its 23 checkboxes are AC-1 to AC-23 in document order)
- **Branch:** `bug/pester-slow-files-and-lane-tags-1307`
- **Runtime tiers: pester=CURRENT pytest=CURRENT** (evidence: `evidence/baseline/test-cadence-tier.2027-01-01T06-48.md`)

## Inputs, Conventions, and Scope

- `FEATURE` is `.dev/active/1307-pester-slow-files-and-lane-tags`. Inputs: `spec.md` (R1 to R10 and R13 to R19; R11 and R12 are withdrawn), `issue.md`, `research/research.2026-12-31T01-25.md`, `research/research-addendum.2027-01-01T06-53.md` (authoritative where the two differ), and `evidence/baseline/pester-diagnostic-timings.2027-01-01T06-48.md` (CI run 53097571034 and the five-run table).
- SCRATCH resolves to `<session scratchpad>/issue-1307/`. Evidence records only the token SCRATCH.
- Tool routes, the launcher, the batch budget, and CI shape are owned by the `execution-environment` skill. Cadence, task-check evidence, gate evidence, and the concurrent-gate closing rule follow `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill. The change needs the orchestrator's large route.
- Each artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`. A missing baseline, QA, or coverage artifact makes the audit verdict BLOCKED or INCOMPLETE, never PASS, and a task is not checked before its artifact exists. Scope comparisons anchor on the merge base of `origin/main` and `HEAD`. A launcher exit 75 is a queue timeout and is re-run, not a failure.
- Timed local runs start only when no other launcher run, including a concurrent phase gate, is active, because machine load changes wall time. The 60-second judgement is the PR-head CI run; local figures give ratios. "Affected unit files" means the five-run table except `codex-pretooluse-integration.Tests.ps1`, plus the three R6 source files. Lane files have CI figures only.
- Mirror sources: `.agents/skills/` is the source of `TestCadenceDiagnostic.psm1` and the brief. `Invoke-HarnessGeneration.ps1` renders the `.claude` and `claude-customizations` copies (`config/harness-parity-matrix.json`, generator `harness-generation/skills`) and does not write the two `codex-and-agents-customizations` copies, which are copied by hand from the source. `.claude/lib/` and `scripts/powershell/PoshQC/` are the sources of their bundle copies, which are also copied by hand.
- The Pester runner bullet of `atomic-plan-contract` is not edited: it names the brief's `## CI Shape and Required Checks` as authoritative, and [P2-T5] updates that section. Weights of files that stay in the shards are not changed.
- Process-reduction ledger: the brief is the only `## Write Set` text that this plan edits inside a recorded region, in two blocks of entry 0016, and [P2-T5] updates them. The docs-only, ruleset, and not-in-ruleset items lie outside every block and hunk. No block or stored patch records another write-set file, except `test_execution_environment_brief_contracts.py` (patches 0001 and 0006), whose recorded hunks are not edited.

## Size Justification

The plan exceeds 250 lines because the one-row-per-requirement inventory and the complete write set are one line per entry; the plan holds 20 tasks.

## Design Decisions

- DD-1 (R2): `Get-TestCadenceTaggedLane` keeps its signature. For `pester` it parses the text, visits each `Describe`, `Context`, and `It` command, and reads the `-Tag` or `-Tags` argument (colon form or next element) when it is a string constant or an array of string constants. A parse error applies the previous text rule. The pytest branch is unchanged.
- DD-2 (R3 to R5): new `PoshQC.Lane.psm1` holds `Select-PoshQCLaneIncludedTestFile`, `New-PoshQCLaneManifest` (`all`, `selected`), and `Test-PoshQCLaneCompleteness` (throws unless each file of the lane manifest's `all` is selected exactly once across the shard manifests and the lane manifest). `Invoke-PoshQCTest` gains only the wiring parameters `-IncludeTestFileSuffix` and `-LaneFileListPath`; the manifest is written through the `WriteShardFileList` seam.
- DD-3 (R3 to R5): job `poshqc-integration-lane`, name `PowerShell QC integration lane`, artifact `poshqc-test-results-integration-lane` (JUnit, coverage, `lane-files.json`). Both test steps build the suffix list from `Get-TestExecutionPolicy` and `Get-TestExecutionExcludedLane`. The aggregator keeps one step whose name begins with `Require` (`CiChangeScopeWorkflow.Tests.ps1`, AC-21 rows) and adds a second result condition in it. The merge appends the lane report without a third `1..$shardCount` (row WF05).
- DD-4 (R10): the cache key is a digest of the ordered, length-prefixed names and texts. A throw is not cached. Recomposition is observed with a module-scoped mock of `Join-DocsSchemaText`.
- DD-5 (R17): an ordinal dictionary whose key holds the list count, each length-prefixed pattern, and the entry. Re-evaluation is observed with a module-scoped mock of `Test-MandateRead`.
- DD-6 (R1): one further pass is allowed per file. A file whose local after time is still at or above 60 s is recorded as a residual with its measured attribution for a follow-up issue, AC-17 and AC-23 stay unchecked for it, and the task then closes. No task loops on a time.

## Pre-Mortem

- Review checklists: a re-laned case could be read as a weakened assertion. [P3-T1] writes the assertion-identity record with the CI job of each moved case, each restructuring task extends it, and [P5-T3] walks the three review templates.
- Coverage: new branches are tested in the task that adds them. The lane job measures coverage and the aggregator merges it ([P2-T4]). [P5-T2] checks 85% line coverage per changed file; CI-to-CI comparison belongs to S9. PowerShell has no branch gate.
- Mirror parity: [P2-T5] updates the brief in all four byte-identical copies, and ledger entry 0016 in the same commit so that the revert chain holds. [P2-T2] changes four `TestCadenceDiagnostic.psm1` copies, [P2-T3] two PoshQC trees, [P4-T2] two copies of two modules, and [P4-T3] three copies of `DiscoveryEncoding.psm1` and two of `DocsPythonTokens.psm1`, each in the same task as its source.
- File size: new logic goes to new files. `PoshQC.Testing.psm1` (567) gains wiring only, and `test_execution_environment_brief_contracts.py` (676) gains one context entry and one short test. [P0-T1] records counts and [P5-T2] asserts that no file crosses the 700 tier.
- Test isolation: memos are content-keyed and reset on dot-source or `-Force` import, shared values are read-only, and no test uses a temporary file. Gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run through the launcher, each re-run only after a fix. Jest is not applicable because no TypeScript changes. `Invoke-PoshQCLeakScan` runs in every gate.
- CI-only behavior: shard exclusion, the lane job, the merge, and lane files run only in CI. `PoshQcWorkflow.Tests.ps1` pins the workflow text, and `## CI-Dependent Criteria` lists what the PR-head run must show. New files in hook folders use `Join-Path`, forward slashes, and exact case for the Linux job.
- Evidence: every runtime figure comes from a real run ([P0-T2], [P1-T1], [P3-T1], [P3-T2], [P4-T3]). Prototype figures of addendum section 4 are not recorded as results.

### Phase 0 — Baselines
- [ ] [P0-T1] Capture the static and suite baselines for the `## Write Set` files under `<FEATURE>/evidence/baseline/`. Static: format in check-only mode (`git status --porcelain` equal before and after), analyze, `Invoke-PoshQCLeakScan`, Black check, Ruff, Pyright, `Invoke-HarnessGeneration.ps1 -Check`, physical line counts, and byte identity of each mirrored set, in `static-baseline.<timestamp>.md`.
  - Suites: `Invoke-TestCadence.ps1 baseline -Suite pester,pytest`. `ci-merge-base` is the baseline and is recorded in `ci-baseline.<timestamp>.md`. For a suite reported as `local-fallback`, run one full local gate with coverage and record the reason code. Acceptance: both artifacts exist with pass and fail counts, repo-wide and in-scope per-file coverage, elapsed seconds, and the run id or the reason code.
- [ ] [P0-T2] Record the local before figures of every affected unit file in `<FEATURE>/evidence/regression-testing/runtime-local-before.<timestamp>.md` (R1, R13).
  - Launcher `pester` runs with `-TestPath` give testsuite and per-`It` seconds. SCRATCH stopwatch scripts give `BeforeDiscovery` and `BeforeAll` seconds and process-start counts. Acceptance: one row per affected unit file with all five measures and no estimate; `codex-pretooluse-integration.Tests.ps1` and the R7 lane blocks are listed as CI-only, with their run 53097571034 figure.

### Phase 1 — Epic-State Guard
- [ ] [P1-T1] Remove the repeated work of the epic-state guard (R8) in `tests/scripts/claude-hooks/EpicStateIsolation.BlockContext.Helpers.ps1` (new), `EpicStateIsolation.Helpers.ps1`, `EpicStateIsolation.Compliance.Helpers.ps1`, and `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`.
  - `Get-EpicStateIsolationBlockContext -Ast` returns the requirement-independent context, memoized by AST instance; `Get-EpicStateIsolationFinding` consumes it; `Get-EpicStateSuiteState` is memoized per reader instance and path; `BeforeDiscovery` only enumerates; an `AC-6` row exists for every discovered suite and calls `Get-EpicStateProbeFinding` without `-Seam`. The Discovery file's header and `BeforeDiscovery` comments, which describe the discovery-phase probe-seam scan, are restated to match.
  - Tests: new `enforce-gate-suites.EpicStateIsolation.BlockContext.Tests.ps1`. Unchanged and green: the guard's `Memo`, `HookReference`, `Branches`, `Predicate`, `Probe`, and base suites, and every `Should` line of the Discovery file. Measure after the change; if the file is at or above 60 s, make the one further pass of DD-6 in the same files and measure again. Acceptance: the selection passes, and `<FEATURE>/evidence/regression-testing/runtime-epic-state.<timestamp>.md` holds before, after, and any residual.
- [ ] [P1-T2] [phase-gate] Run the gate over the [P1-T1] selection, concurrently through `Invoke-PhaseGate.ps1`, and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`. Acceptance: static stages, leak scan, and contract checks pass; the gate's own run exits 0 with result `passed` for its commit, zero failures; `check` exits 0.

### Phase 2 — Classifier, Lane Job, and Brief
- [ ] [P2-T1] [expect-fail] Add the classifier cases to `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1` and the workflow rows to `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1`.
  - Classifier cases: the `TCD-LANES-*` names of the inventory. Expected failures: the not-a-tag cases for data, test name, string, and comment, the line-continued array case, and both `TCD-LANES-REPO-FILE` rows; the other cases pin behavior that already holds. The file header sentence that no test reads a file is restated, because the `TCD-LANES-REPO-FILE` rows read two committed test files.
  - Workflow rows: new WF07 to WF12 and the two updated rows, all expected failures. Updated because the job set changes: `declares exactly the poshqc, poshqc-linux-hooks, poshqc-shard, and poshqc-static jobs` and `keeps the poshqc job as the PowerShell QC merge job on windows-latest after the static and shard jobs`. Unchanged: WF01 to WF06 and the other rows. Acceptance: `<FEATURE>/evidence/regression-testing/fail-before-lanes.<timestamp>.md` lists exactly the expected failures; each passes by [P2-T4].
- [ ] [P2-T2] Implement DD-1 in `.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`, run the generator, and copy the source to the `codex-and-agents-customizations` bundle. Existing tests that assert the behavior, all unchanged: `TCD-LANES-PESTER-TAG`, `TCD-LANES-PYTEST-MARKER`, `TCD-LANES-SUFFIX-CASE`, `TCD-LANES-CLEAN`. Acceptance: every `TCD-*` case passes, the four copies are byte-identical, `Invoke-HarnessGeneration.ps1 -Check` reports no drift, and the two push-down resource contract tests pass.
- [ ] [P2-T3] Implement DD-2 in `scripts/powershell/PoshQC/PoshQC.Lane.psm1` with the wiring in `PoshQC.Testing.psm1`, the sub-module entry and exports in `PoshQC.psm1` and `PoshQC.psd1`, the function entries in `README.md`, and the bundle copies under `extensions/drm-harness/resources/powershell/PoshQC/`.
  - Tests: new `PoshQC.Lane.Tests.ps1` and `PoshQC.TestingLaneInclusion.Tests.ps1` in `tests/scripts/powershell/PoshQC/`; `POSHQC_PARITY_PATHS` of `test_poshqc_bundled_parity.py` gains the module. Unchanged: `PoshQC.TestingLaneExclusion`, `PoshQC.TestingShard`, `PoshQC.TestingCommands`, `PoshQC.Shard`, and `PoshQC.Tests.ps1`, because the default parameters keep today's behavior. Acceptance: the new and named suites and `test_poshqc_bundled_module_files_match_repo_root_sources` pass.
- [ ] [P2-T4] Implement DD-3 in `.github/workflows/_poshqc.yml`: the shard exclusion, the lane job, and the aggregator's need, result gate, download, completeness and test-count checks, coverage merge, and lane JUnit upload.
  - `.github/workflows/README.md`: a row 29 for `poshqc / PowerShell QC integration lane` (not in the ruleset; skipped at job level), one lane sentence below the table, and the ruleset text restated as the single required context `CI Required Gate`. `config/poshqc-shard-weights.json`: remove only the four entries of the suffix-classified lane files, which leave the shards. Acceptance: every row of `PoshQcWorkflow.Tests.ps1`, `CiChangeScopeWorkflow.Tests.ps1`, `CiRequiredGateWorkflow.Tests.ps1`, and `PoshQC.RunSettings.Tests.ps1` passes, the last three unedited.
- [ ] [P2-T5] Update the brief for R14 in `.agents/skills/execution-environment/SKILL.md`, run the generator, and copy the source to the `codex-and-agents-customizations` bundle.
  - `## CI Shape and Required Checks`: the PowerShell CI item, the docs-only item (including its statements that eight contexts are currently required and that a docs-only head stays blocked under the 20-context ruleset), the not-in-ruleset list, and the ruleset bullet (confirmed single context; the dated 20-context list stays as history because the contract test pins it). `## Runtime-Tiered Test Cadence`: the diagnostic sentence is worded so that it stays true after this change. `## Test Execution Policy`: names the CI lane job in a new paragraph directly after the sentence that begins `Local test gates exclude the integration and golden lanes:`, which stays verbatim and occurs once (entry 0012 records it); the bullets below it are not edited. The wording of #1334 and #1339 stays.
  - Ledger: `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` is updated under its `.claude/skills/execution-environment/SKILL.md` key. The block that holds the PowerShell CI item gets that item's edit in its `Current` and its `Prior` fence; the block that holds `## Runtime-Tiered Test Cadence` gets the diagnostic-sentence edit in its `Current` fence only. The key keeps three blocks, the edited item and sentence equal their brief text exactly, every other line of the fences is unchanged (the brief's later #1334 wording belongs to entry 0018, which is not edited), and no `### Later Landing` heading is added. The brief copies and the entry are committed together, before [P2-T6], with `reduction: 0016` in the commit subject.
  - Tests: `test_execution_environment_brief_contracts.py` gains the lane context in `_ADDED_CONTEXTS` and, directly after `test_brief_ci_section_names_jobs_and_required_contexts` and so outside the hunks of patches 0001 and 0006, `test_brief_names_pester_integration_lane_job`. Unchanged ledger suites: `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`, `tests/scripts/dev-tools/ProcessReductionLedger.Index.Tests.ps1`, and `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`. Unchanged: `test_brief_ci_section_names_jobs_and_required_contexts`, `test_brief_copies_are_byte_identical`, `runtime-tier-wording.Tests.ps1`, `ci-baseline-gate-wording.Tests.ps1`, `test-cadence-wording.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, and the other suites that read the brief. Acceptance: those suites, the three ledger suites, and `HarnessGeneration.RepoGate.Tests.ps1` pass, the four copies are byte-identical, and one commit whose subject contains `reduction: 0016` holds the brief copies and the entry.
- [ ] [P2-T6] [phase-gate] Run the gate over the union of the [P2-T1] to [P2-T5] selections, concurrently, and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`. Acceptance: as [P1-T2], with zero failures, including the former expected failures, in both the Pester and pytest unit stages.

### Phase 3 — Re-Laned Blocks and Shared Scans
- [ ] [P3-T1] Move the tagged and process-level blocks (R6, R7) to `HookDispatchRunner.Integration.Tests.ps1`, `hook-dispatch.Integration.Tests.ps1`, `Measure-HookProcessCost.Integration.Tests.ps1`, and `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1`, each beside its source.
  - The helpers and discovery that the moved blocks need move with them. The header of each of the four source files is restated to describe only the blocks that remain. Comments that name the old location change in the two `PreToolUseDispatch.ParityCorpus` files and `tests/fixtures/dev-tools/hook-process-cost/stdin-exit-hook.ps1`. `test-execution-policy.RepoConfig.Tests.ps1` gains four rows of `classifies <Name> as an integration-lane name`. New row `TCD-LANES-SOURCES-CLEAN` in `TestCadenceDiagnostic.Tests.ps1` covers the four source files.
  - Evidence: `<FEATURE>/evidence/other/assertion-identity.<timestamp>.md` pairs each removed `Should` line (merge base) with the identical line in its new file and names the CI job that runs it; it also lists the unchanged `Should` lines of the Discovery suite that [P1-T1] restructured, with their CI job. `<FEATURE>/evidence/other/lane-deviation.<timestamp>.md` records that the local launcher refuses the four new files and that they run in CI in `poshqc / PowerShell QC integration lane`; the two under the hook folders also run in `poshqc / PowerShell hook suites (Linux)`. After times of the four source files go to `runtime-local-after.<timestamp>.md` in `evidence/regression-testing/`. Acceptance: the remaining blocks, the RepoConfig suite, and the epic-state Discovery rows of both parity files and both `codex-hooks/hook-dispatch` files pass; each moved block exists only in its new file; a parse-only check finds no error in the new files.
- [ ] [P3-T2] Remove the repeated work of the runtime guards (R9) and the enforcement guards (R19) under `tests/scripts/claude-runtime/`.
  - R9: the `Get-HookScriptEdge` memo in `HookDependencyGraph.Helpers.ps1`; the early return in `HookImportFailureExemptions.Helpers.ps1`; one finding list per root in `hook-imported-modules-no-stdout.Tests.ps1`; the root-and-hook closure cache in `hook-dependency-guard-completeness.Tests.ps1`; one `Get-RootFinding` result per root in `hook-import-failure-exemptions.Guard.Tests.ps1`. Fixture readers bypass the caches. R19: one shared scan in `enforcement-hooks-no-python-invocation.Tests.ps1`, and one parse per production file shared by the six call-site cases in `enforcement-hooks-checkpoint-path-explicit.Tests.ps1`.
  - Tests: new `HookDependencyGraph.EdgeMemo.Tests.ps1`. Unchanged because signatures and results are unchanged: the five guard files' `Should` lines and the `hook-dependency-failure.Claude`, `.SpecialCases`, and `.Codex` suites and `validate-task-researcher-output.Coverage.Tests.ps1`. Acceptance: the selection passes, the assertion-identity record covers the five guards, `<FEATURE>/evidence/other/shared-scan-identity.<timestamp>.md` shows equal scanned file sets before and after, and the after times with any DD-6 residual are recorded.
- [ ] [P3-T3] [phase-gate] Run the gate over the union of the [P3-T1] and [P3-T2] selections, concurrently, and record `<FEATURE>/evidence/qa-gates/phase-gate.P3.<timestamp>.md`. Acceptance: as [P1-T2], with the epic-state Discovery file in the union.

### Phase 4 — Production Repeated Work
- [ ] [P4-T1] [expect-fail] Add `tests/scripts/claude-lib/docs/DocsSchema.Cache.Tests.ps1`, `tests/scripts/claude-lib/blast-radius/BlastRadiusConflict.MergeableMemo.Tests.ps1`, `tests/scripts/claude-lib/discovery-validation/DiscoveryEncoding.StringEscape.Tests.ps1`, and `tests/scripts/claude-lib/docs/DocsPythonTokens.NameWhitespacePosition.Tests.ps1`.
  - Expected failures: `DSC-SAME-TEXT` and `MPM-SECOND-CALL`. All `ENC-*` and `NWP-*` cases pass now, because they pin output that must not change. Acceptance: `<FEATURE>/evidence/regression-testing/fail-before-caches.<timestamp>.md` lists exactly those two failures and the passing counts.
- [ ] [P4-T2] Implement DD-4 in `.claude/lib/docs/DocsSchema.psm1` and DD-5 in `.claude/lib/blast-radius/BlastRadiusConflict.psm1`, with their `claude-customizations` copies.
  - Before the edit, `<FEATURE>/evidence/other/schema-mutation-check.<timestamp>.md` lists every production and test caller of `Get-DocsComposedSchemaSet` and whether it writes to `Schemas` or a `Value` dictionary; a writer receives a copy. The header sentence that no composition cache exists is replaced. Existing tests, all unchanged: `DocsSchema.Tests.ps1`, `DocsSchemaContract.Tests.ps1`, the other docs suites, `BlastRadiusConflict.Tests.ps1`, and the other blast-radius suites. Acceptance: these and both new files pass, and each copy pair is byte-identical.
- [ ] [P4-T3] Implement R16 in `.claude/lib/discovery-validation/DiscoveryEncoding.psm1` (`ConvertTo-DiscoveryJsonString`, two further copies) and R18 in `.claude/lib/docs/DocsPythonTokens.psm1` (`Get-DocsPythonToken`, one further copy).
  - Existing tests, all unchanged: the discovery-validation suites, `DocsJson.Tests.ps1`, `DocsAnalyzerPythonNative.Parity.Tests.ps1`, and `DocsPythonTokens.Tests.ps1`, which stays byte-identical to the merge base. Then measure the docs and blast-radius files of the five-run table, with the DD-6 pass limited to the four production modules, and record them in `<FEATURE>/evidence/regression-testing/runtime-local-after.<timestamp>.md`. Acceptance: the new and named suites pass, the copies are byte-identical, and every docs and blast-radius file of the table has a local after figure.
- [ ] [P4-T4] [phase-gate] Run the gate inline over the union of the [P4-T1] to [P4-T3] selections and record `<FEATURE>/evidence/qa-gates/phase-gate.P4.<timestamp>.md`. Acceptance: one clean pass of the static stages, leak scan, contract checks, and unit stage with zero failures, and `Invoke-PhaseGate.ps1 check` exits 0 for the earlier gates.

### Phase 5 — Final QA
- [ ] [P5-T1] Run the final QA loop in order until one clean pass, and record it under `<FEATURE>/evidence/qa-gates/`: format, analyze, and leak scan (`final-static-powershell.<timestamp>.md`); Black, Ruff, and Pyright (`final-static-python.<timestamp>.md`); `Invoke-HarnessGeneration.ps1 -Check`; the full `pester` suite with coverage (`final-pester.<timestamp>.md`); the full `pytest` suite with coverage (`final-pytest.<timestamp>.md`). Acceptance: format changes no file (`git status --porcelain` equal before and after), zero findings, zero failing tests, and each test artifact carries the `### Runtime Tiers` evidence fields.
- [ ] [P5-T2] Verify coverage, size, and scope and compile the runtime table in `<FEATURE>/evidence/qa-gates/coverage-and-scope.<timestamp>.md` and `<FEATURE>/evidence/regression-testing/runtime-before-after.<timestamp>.md`.
  - Coverage: baseline, post-change, and new-code line figures per changed production PowerShell file, each at or above 85%, and the Python totals at or above 85% line and 75% branch. A drop is judged here only against a local baseline; against a CI baseline S9 compares CI with CI. Scope: no diff from the merge base in `config/test-cadence.json`, `config/test-execution-policy.json`, `config/poshqc-leak-allowlist.json`, and `DocsPythonTokens.Tests.ps1`; no file crosses the 700 tier; the changed paths equal the `## Write Set`; the weights diff removes four entries and changes no value.
  - Table: one row per five-run file and per R6 or R7 file, with local and CI columns labeled and the PR-head cell marked pending CI. Residuals are listed with their attribution. Acceptance: every stated check passes, and the table has no estimate.
- [ ] [P5-T3] Perform the final self-review and the acceptance-criteria check. Resolve the three templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the merge-base diff, and include the `Superseded statements` and `Multi-runtime edge values` rows. Check each `spec.md` criterion whose evidence exists; leave pending-CI criteria and residuals unchecked with the reason. Acceptance: `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` has no FAIL row and names the evidence of every checked criterion.

## CI-Dependent Criteria

- These criteria are pending CI. The orchestrator owns them, and no plan task requires them.
- At S9, on the PR-head `CI` run: AC-9 (lane job green, every lane file in its JUnit and in no shard JUnit), AC-17 (`diagnose` reports `LANES_OK`; each five-run file that stays in the shards is below 60 s), AC-20 (per-file merged coverage against run 53097571034), and the PR-head cells of AC-16.
- After merge, on the first green `main` push run: AC-23 (`LANES_OK`, `OUTLIERS_OK`, and `resolve` at the measured tier, subject to the tier caps). Residuals are filed as follow-up issues.

## Requirement Test Inventory

- R-001 | R1 before figures of each affected file recorded before its change | P0-T2 | NO-TEST: a measurement; runtime-local-before evidence predates the edits
- R-002 | R1 one further pass, then residual and follow-up, no split or weight fix | P1-T1, P3-T2, P4-T3 | NO-TEST: a process rule; the runtime evidence and the weights diff of P5-T2 show it
- R-003 | R2 tag on Describe is a lane tag | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-PARSED-TAG row Describe
- R-004 | R2 tag on Context is a lane tag | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-PARSED-TAG row Context
- R-005 | R2 tag on It is a lane tag | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-PARSED-TAG row It
- R-006 | R2 parameter spelled -Tags | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-PARSED-TAG row Tags
- R-007 | R2 array of string constants, including one continued on the next line | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-PARSED-TAG rows array and continued array
- R-008 | R2 tag value compared case-insensitively | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-PARSED-TAG row lowercase
- R-009 | R2 tag-like text in a data hashtable is not a tag | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-NOT-A-TAG row data
- R-010 | R2 tag-like test name followed by -ForEach is not a tag | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-NOT-A-TAG row test name
- R-011 | R2 tag-like text in a string is not a tag | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-NOT-A-TAG row string
- R-012 | R2 tag-like text in a comment is not a tag | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-NOT-A-TAG row comment
- R-013 | R2 a parse failure falls back to the text rule | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-PARSE-FALLBACK
- R-014 | R2 the pytest branch is unchanged | P2-T2 | TEST: TCD-LANES-PYTEST-MARKER (existing)
- R-015 | AC-5 the two false-positive files are in no lane | P2-T1, P2-T2 | TEST: TCD-LANES-REPO-FILE, two rows
- R-016 | R2 mirror copies equal the source | P2-T2 | TEST: test_push_down_claude_resource_contracts.py, test_push_down_codex_and_agents_resource_contracts.py, HarnessGeneration.RepoGate.Tests.ps1
- R-017 | R3 shard step passes -ExcludeTestFileSuffix from every excluded lane of the policy, with no literal suffix | P2-T1, P2-T4 | TEST: WF07-SHARD-EXCLUDES-LANE-FROM-POLICY
- R-018 | R3 shard step passes no -ExcludeTag | P2-T1, P2-T4 | TEST: WF07-SHARD-EXCLUDES-LANE-FROM-POLICY
- R-019 | R4 lane job name, windows-latest, coverage, and run-heavy gate; name outside the shard prefix | P2-T1, P2-T4 | TEST: WF08-LANE-JOB-SHAPE
- R-020 | R4 lane job selects by the same policy source | P2-T1, P2-T4 | TEST: WF09-LANE-SELECTS-FROM-POLICY
- R-021 | R4 lane artifact name is absent from suites.pester.junitArtifacts | P2-T1, P2-T4 | TEST: WF08-LANE-JOB-SHAPE
- R-022 | R4 selector returns only files with a listed suffix, ignoring case | P2-T3 | TEST: PoshQC.Lane.Tests.ps1 include selection rows
- R-023 | R4 selection that matches no file fails before Pester runs | P2-T3 | TEST: PoshQC.TestingLaneInclusion.Tests.ps1 no lane file
- R-024 | R4 lane run keeps coverage on and writes the manifest | P2-T3 | TEST: PoshQC.TestingLaneInclusion.Tests.ps1 coverage and manifest
- R-025 | R4 selector module has its bundle mirror and export entry | P2-T3 | TEST: test_poshqc_bundled_module_files_match_repo_root_sources
- R-026 | R5 aggregator needs the lane job | P2-T1, P2-T4 | TEST: keeps the poshqc job as the PowerShell QC merge job (updated row)
- R-027 | R5 aggregator fails unless the lane job succeeded | P2-T1, P2-T4 | TEST: WF10-AGGREGATOR-REQUIRES-LANE
- R-028 | R5 lane coverage is merged with the shard reports | P2-T1, P2-T4 | TEST: WF11-AGGREGATOR-MERGES-LANE
- R-029 | R5 each discovered file is counted exactly once across shards and lane | P2-T3 | TEST: PoshQC.Lane.Tests.ps1 completeness: exact, missing, duplicate
- R-030 | R5 aggregator runs the completeness and test-count checks with the lane | P2-T1, P2-T4 | TEST: WF12-AGGREGATOR-VERIFIES-LANE-COMPLETENESS
- R-031 | R5 a lane failure reaches CI Required Gate with no ci.yml edit | P2-T4 | TEST: CiRequiredGateWorkflow.Tests.ps1 (existing)
- R-032 | R4 docs-only run skips the lane job at job level | P2-T4 | TEST: skips every _poshqc.yml job other than poshqc at job level unless run-heavy (existing)
- R-033 | R6 three tagged blocks exist only in the new files, and no source carries a lane tag | P3-T1 | TEST: TCD-LANES-SOURCES-CLEAN
- R-034 | AC-3 assertion text of every moved or restructured case unchanged and its CI job named | P3-T1, P3-T2 | NO-TEST: a comparison with the merge base; assertion-identity evidence
- R-035 | R7 registration-shape and stdin-reader-parity blocks stay | P3-T1 | TEST: PreToolUseDispatch.Parity.Tests.ps1 (both remaining Describe blocks)
- R-036 | R6, R7 both parity files and both codex hook-dispatch files comply with the epic-state guard | P3-T1, P3-T3 | TEST: AC-4 row of each of the four files in the Discovery suite
- R-037 | R7 moved blocks pass on Windows and Linux | P3-T1 | NO-TEST: the launcher refuses lane files; the CI lane and Linux hook jobs run them
- R-038 | R8 block context computed once per AST instance | P1-T1 | TEST: BC-SAME-AST, BC-OTHER-AST
- R-039 | R8 findings equal for one and for several requirements through the shared context | P1-T1 | TEST: BC-FINDING-EQUAL
- R-040 | R8 suite state memoized per reader instance and path | P1-T1 | TEST: SS-SAME-READER, SS-OTHER-READER, SS-OTHER-PATH
- R-041 | R8 memos reset on dot-source | P1-T1 | TEST: BC-RESET
- R-042 | R8 BeforeDiscovery only enumerates, and every suite has an AC-6 row without -Seam | P1-T1 | TEST: AC-6 calls the interception probe from inside an It, one row per suite
- R-043 | R8 Memo and HookReference suites unedited and green | P1-T1 | TEST: both existing suites
- R-044 | R9 edge memo keyed by path and text, reset on dot-source | P3-T2 | TEST: EDGE-SAME, EDGE-OTHER-PATH, EDGE-OTHER-TEXT, EDGE-RESET
- R-045 | R9 N1 and N2 read one finding list per root | P3-T2 | TEST: N1 and N2 (existing)
- R-046 | R9 closure cache keyed by root and hook serves S4, S5, and S9 | P3-T2 | TEST: S4, S5, and S9 (existing)
- R-047 | R9 one finding result per root in the exemption guard | P3-T2 | TEST: G1, G2, and G3 (existing)
- R-048 | R9 handler search returns nothing for text without the token and still finds a handler with it | P3-T2 | TEST: HANDLER-NO-TOKEN (new, in the EdgeMemo file), GF2 (existing)
- R-049 | R9 fixture readers bypass the caches | P3-T2 | TEST: F1 to F8, N6, and GF1 to GF4 (existing)
- R-050 | R10 same texts return the cached set without recomposition | P4-T1, P4-T2 | TEST: DSC-SAME-TEXT
- R-051 | R10 a changed text, a changed name, and a changed order recompose | P4-T1, P4-T2 | TEST: DSC-CHANGED-TEXT, DSC-CHANGED-NAME, DSC-CHANGED-ORDER
- R-052 | R10 -Force re-import starts with an empty cache | P4-T1, P4-T2 | TEST: DSC-FORCE-RESET
- R-053 | R10 an unknown kind still throws on every call | P4-T1, P4-T2 | TEST: DSC-THROW-NOT-CACHED
- R-054 | R10 no caller mutates the cached set, or the writer gets a copy | P4-T2 | NO-TEST: a caller audit; schema-mutation-check evidence
- R-055 | R10 module header no longer states that no cache exists | P4-T2 | NO-TEST: comment text; the P5-T3 superseded-statements row reads it
- R-056 | R13 before and after figures of every file, local and CI labeled, no estimate | P0-T2, P1-T1, P3-T1, P3-T2, P4-T3, P5-T2 | NO-TEST: measurements; runtime-before-after evidence
- R-057 | R14 CI shape names the lane job, its runner, coverage, and the aggregator rule | P2-T5 | TEST: test_brief_names_pester_integration_lane_job
- R-058 | R14 docs-only, not-in-ruleset, and ruleset facts | P2-T5 | TEST: test_brief_ci_section_names_jobs_and_required_contexts with the extended _ADDED_CONTEXTS
- R-059 | R14 cadence sentence stays accurate | P2-T5 | TEST: runtime-tier-wording.Tests.ps1, and the P5-T3 superseded-statements row for its meaning
- R-060 | R14 Test Execution Policy names the lane job | P2-T5 | TEST: test_brief_names_pester_integration_lane_job
- R-061 | R14 four copies identical; #1334 and #1339 wording kept | P2-T5 | TEST: test_brief_copies_are_byte_identical, ci-baseline-gate-wording.Tests.ps1
- R-062 | R15 lane deviation recorded | P3-T1 | NO-TEST: an evidence record; lane-deviation evidence
- R-063 | R15 new lane files are classified | P3-T1 | TEST: classifies <Name> as an integration-lane name, four new rows
- R-064 | R15 weights only lose the entries of files that leave the shards | P2-T4, P5-T2 | NO-TEST: a diff property; coverage-and-scope evidence
- R-065 | R16 quote, backslash, U+0008, U+0009, U+000A, U+000C, and U+000D short escapes | P4-T1, P4-T3 | TEST: ENC-SHORT, seven rows
- R-066 | R16 every other C0 control as lowercase \u00xx | P4-T1, P4-T3 | TEST: ENC-C0
- R-067 | R16 U+007F, paired and lone surrogates, and U+2028 stay literal | P4-T1, P4-T3 | TEST: ENC-LITERAL
- R-068 | R16 adjacent escapes, and an escape at the start and at the end | P4-T1, P4-T3 | TEST: ENC-ADJACENT, ENC-START, ENC-END
- R-069 | R16 empty string and non-ASCII text | P4-T1, P4-T3 | TEST: ENC-EMPTY, ENC-NON-ASCII
- R-070 | R16 seeded comparison with the reference, seed printed on failure | P4-T1, P4-T3 | TEST: ENC-SEEDED
- R-071 | R16 three copies byte-identical and the function not exported | P4-T1, P4-T3 | TEST: ENC-COPIES, ENC-NOT-EXPORTED
- R-072 | R17 second call with equal content does not re-evaluate, for a true and a false verdict | P4-T1, P4-T2 | TEST: MPM-SECOND-CALL
- R-073 | R17 lists with equal joined text stay distinct | P4-T1, P4-T2 | TEST: MPM-JOINED-EQUAL
- R-074 | R17 empty list and list holding an empty string stay distinct | P4-T1, P4-T2 | TEST: MPM-EMPTY-LIST
- R-075 | R17 case variants of the entry and of a pattern stay distinct | P4-T1, P4-T2 | TEST: MPM-CASE
- R-076 | R17 -Force re-import starts with an empty memo | P4-T1, P4-T2 | TEST: MPM-FORCE-RESET
- R-077 | R17 verdicts unchanged | P4-T2 | TEST: BlastRadiusConflict.Tests.ps1 and the other blast-radius suites (existing)
- R-078 | R18 Line, Column, EndLine, and IsKeyword of mixed tokens across lines | P4-T1, P4-T3 | TEST: NWP-LINES
- R-079 | R18 the same values across window ends | P4-T1, P4-T3 | TEST: NWP-WINDOW
- R-080 | R18 token limit kept and WHITESPACE uncounted; diagnostics and scaling unchanged | P4-T3 | TEST: DocsPythonTokens.Tests.ps1 (existing, unedited)
- R-081 | R19 one repository scan serves both scan cases | P3-T2 | TEST: reports no Python invocation beyond the allowlist across the guarded tree, carries no stale allowlist entry (existing)
- R-082 | R19 one parse per production file serves the six call-site cases, same file set | P3-T2 | TEST: the six supplies CheckpointPath explicitly cases (existing), with shared-scan-identity evidence
- R-083 | AC-1, AC-21 policy, cadence, and allowlist files unchanged; no new leak finding; no file crosses 700 | P5-T1, P5-T2 | NO-TEST: diff and scan results; final-static-powershell and coverage-and-scope evidence
- R-084 | AC-2, AC-19, AC-22 baseline source, 85% line coverage, clean loop | P0-T1, P5-T1, P5-T2 | NO-TEST: gate results; ci-baseline, coverage-and-scope, and final artifacts
- PF-001 | R14 edits inside recorded ledger regions keep the revert chain valid, with the entry 0012 lane sentence verbatim and three 0016 blocks under the brief key | P2-T5 | TEST: PRC-LEDGER-CHAIN-HOLDS, PRC-LEDGER-SUBCHAIN-HOLDS, RTL-BLOCK-ORDER, RTL-LK-CASE LK-26 (existing)
- PF-002 | R2 the colon form, a comma list without `@()`, and an `@()` array are each read as a tag argument, and a tag that is not a lane tag gives no lane | P2-T1, P2-T2 | TEST: TCD-LANES-PESTER-PARSED-TAG rows colon form, comma list, and array; TCD-LANES-PESTER-NOT-A-TAG row other tag (passes before and after)
- PF-003 | R4 lane job uploads its JUnit, coverage, and manifest under the lane artifact name | P2-T1, P2-T4 | TEST: WF08-LANE-JOB-SHAPE

## Write Set

- `.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` (modify)
- `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
- `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` (modify)
- `.claude/lib/docs/DocsSchema.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsSchema.psm1` (modify)
- `.claude/lib/docs/DocsPythonTokens.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsPythonTokens.psm1` (modify)
- `.claude/lib/blast-radius/BlastRadiusConflict.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusConflict.psm1` (modify)
- `.claude/lib/discovery-validation/DiscoveryEncoding.psm1` (modify)
- `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryEncoding.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryEncoding.psm1` (modify)
- `scripts/powershell/PoshQC/PoshQC.Lane.psm1` (create)
- `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Lane.psm1` (create)
- `scripts/powershell/PoshQC/PoshQC.Testing.psm1` (modify)
- `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Testing.psm1` (modify)
- `scripts/powershell/PoshQC/PoshQC.psm1` (modify)
- `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1` (modify)
- `scripts/powershell/PoshQC/PoshQC.psd1` (modify)
- `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psd1` (modify)
- `scripts/powershell/PoshQC/README.md` (modify)
- `extensions/drm-harness/resources/powershell/PoshQC/README.md` (modify)
- `.github/workflows/_poshqc.yml` (modify)
- `.github/workflows/README.md` (modify)
- `config/poshqc-shard-weights.json` (modify)
- `tests/fixtures/dev-tools/hook-process-cost/stdin-exit-hook.ps1` (modify)
- `tests/scripts/claude-hooks/EpicStateIsolation.BlockContext.Helpers.ps1` (create)
- `tests/scripts/claude-hooks/EpicStateIsolation.Compliance.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.BlockContext.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1` (create)
- `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Claude.ps1` (modify)
- `tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Codex.ps1` (modify)
- `tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1` (modify)
- `tests/scripts/claude-lib/blast-radius/BlastRadiusConflict.MergeableMemo.Tests.ps1` (create)
- `tests/scripts/claude-lib/discovery-validation/DiscoveryEncoding.StringEscape.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsPythonTokens.NameWhitespacePosition.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsSchema.Cache.Tests.ps1` (create)
- `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Integration.Tests.ps1` (create)
- `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/HookDependencyGraph.EdgeMemo.Tests.ps1` (create)
- `tests/scripts/claude-runtime/HookDependencyGraph.Helpers.ps1` (modify)
- `tests/scripts/claude-runtime/HookImportFailureExemptions.Helpers.ps1` (modify)
- `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` (modify)
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/hook-dispatch.Integration.Tests.ps1` (create)
- `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` (modify)
- `tests/scripts/dev-tools/Measure-HookProcessCost.Integration.Tests.ps1` (create)
- `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1` (modify)
- `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` (modify)
- `tests/scripts/dev_tools/test_poshqc_bundled_parity.py` (modify)
- `tests/scripts/powershell/PoshQC/PoshQC.Lane.Tests.ps1` (create)
- `tests/scripts/powershell/PoshQC/PoshQC.TestingLaneInclusion.Tests.ps1` (create)
- `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1` (modify)
- `.dev/active/1307-pester-slow-files-and-lane-tags/**`
