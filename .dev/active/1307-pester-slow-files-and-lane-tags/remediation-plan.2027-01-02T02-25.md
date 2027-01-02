# pester-slow-files-and-lane-tags (Remediation Plan, Cycle 2)

- **Issue:** #1307
- **Owner:** drmoisan. **Last Updated:** 2027-01-02T02-25. **Status:** Ready for preflight
- **Work Mode:** full-bug (`spec.md` version 0.5; its 24 checkboxes under `## Acceptance Criteria` are AC-1 to AC-24 in document order)
- **Branch:** `bug/pester-slow-files-and-lane-tags-1307`; pull request #1372 is open
- **Remediation source:** `remediation-inputs.2027-01-02T02-25.md`, findings CR-7, CR-8, and CR-10, proportionate mode. CR-9 waits for CI and has no task.
- **Runtime tiers: pester=CURRENT pytest=CURRENT**

## Inputs, Conventions, and Scope

- `FEATURE` is `.dev/active/1307-pester-slow-files-and-lane-tags`. SCRATCH resolves to `<session scratchpad>/issue-1307/`. Evidence records only the token SCRATCH and no absolute path.
- Order: CR-8 and CR-10 are corrected and committed first. Then `origin/main` is merged with `git merge`, and CR-7 is resolved. The final QA loop runs on the merged tree. No rebase, no amended or rewritten pushed commit, and no force push.
- Not edited: `config/test-cadence.json`, `config/test-execution-policy.json`, `config/poshqc-leak-allowlist.json`, the 60 s limit, the shard count, `CLAUDE.md`, `AGENTS.md`, and permission settings. `PoshQC.Parallel.psm1`, `PoshQC.ParallelSchedule.psm1`, `PoshQC.ParallelCoverage.psm1`, and `Install-PoshQCTools` are taken from `origin/main` unchanged, with their bundle copies.
- No assertion, row, or denied case is lost. A `Should` line changes only where DD-4 names it.
- Tests run only through `.claude/skills/test-execution-policy/scripts/run-test-suite.sh`. `python` exists on this host only inside Poetry, so a full Pester run is started as `env -u VIRTUAL_ENV poetry -C <abs> run sh <abs>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`. Exit 75 is a queue timeout, recorded as such and run again. Lane files do not run locally.
- Command forms: absolute paths, no leading `cd`, no shell variable in a git operand. Each git commit is its own call. Every task that changes a tracked file ends with its commit, except [P2-T1] to [P2-T4], whose changes go into the one merge commit of [P2-T5].
- Test cadence and evidence fields follow the `atomic-plan-contract` and `evidence-and-timestamp-conventions` skills. Artifacts of this cycle carry the prefix `remediation2-`. Each one has `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.
- No task pushes, waits for CI, files an issue, or checks off a CI-dependent criterion.

## Design Decisions

- DD-1 (CR-8). `Get-EpicStateIsolationOrderedCommand` in `EpicStateIsolation.Helpers.ps1` passes both arguments of `[System.Array]::Sort` as `[System.Array]`. This selects the overload for two non-generic arrays, which reorders the second array in place. The keys stay an `[int[]]` of start offsets. The input array is still cloned, so a shared index list is never reordered. A comment states why the casts are needed.
- DD-2 (CR-10). `Get-EpicStateIsolationLoadExpression` in `EpicStateIsolation.HookReference.Helpers.ps1` emits the arguments of an `ArgumentList.Add` call only when `Arguments` is not null, as the merge-base code did.
- DD-3 (audit). The same two causes, and every other result that depends on inputs absent from the tree, are searched in all helpers and modules that this branch rewrote.
  - Known so far: the other `[System.Array]::Sort` call of the guard helpers, in `Get-EpicStateDiscoveredSuite`, has one `[string[]]` and a comparer, sorts in place, and is correct. The calls in `BlastRadiusConflict.psm1` and `DiscoveryEncoding.psm1` also have one array. The audit confirms this by execution.
  - Questions for each rewritten function: does a one-item or empty result change shape; does a null property enter a list; does tree order replace source order; does a comparer differ in letter case or culture; does a converted copy replace the array.
- DD-4 (CR-7, workflow and its suite).
  - Shard step: the call of `origin/main` with all its parameters and values, followed by `-ExcludeTestFileSuffix $laneSuffixes` as the last argument. The three policy lines of this branch stand before it. The child-log loop and `exit $result.ExitCode` stay last. `-Coverage` is not added, because an outer shard always collects coverage.
  - Lane job: this branch's job with `Invoke-PoshQCTest -IncludeTestFileSuffix`, plus `timeout-minutes: 15`. It has one process that writes to the job log, so it has no child logs. A selection that matches no file throws in `Select-PoshQCLaneIncludedTestFile`.
  - Aggregator: `needs`, result gate, both downloads, lane completeness, test count, and coverage merge of this branch, plus `timeout-minutes: 15`. The step name `Require the static and shard jobs to succeed` and all job names stay.
  - Static and Linux jobs: as on `origin/main`, with time limits and log artifacts.
  - A comment between two jobs belongs to the text of the job above it. The comment above the lane job therefore must not contain `Invoke-PoshQCTest` or `Invoke-PoshQCParallelTest`, because the shard assertions read that text.
  - Suite: `WF07` to `WF09` keep the names and meaning of `origin/main`. This branch's three cases with those numbers become `WF13-SHARD-EXCLUDES-LANE-FROM-POLICY`, `WF14-LANE-JOB-SHAPE`, and `WF15-LANE-SELECTS-FROM-POLICY`. `WF10` to `WF12` keep their names.
  - Changed assertions, and no others: the shard-call pattern of `WF13` names `$result = Invoke-PoshQCParallelTest` in place of `Invoke-PoshQCTest`; the job list has five jobs; the merge-job case keeps this branch's `needs` and `Test-PoshQCLaneCompleteness` patterns. `WF14` gains an assertion for `timeout-minutes: 15`.
- DD-5 (CR-7, manifests and count). Reading the runner code of #1370 gives this result, which [P2-T3] confirms on the merged tree:
  - `Invoke-PoshQCParallelTest` gives the suffixes, shard index, and shard count to `Initialize-PoshQCParallelCoverage`. That function calls `Invoke-PoshQCTest`, which removes the lane files before it divides the files. The captured manifest is written unchanged to `-ShardFileListPath`.
  - So `all` in each shard manifest leaves out the lane files, as it did before #1370. `Test-PoshQCLaneCompleteness` needs exactly this, because it takes the full list from `all` of the lane manifest. The inner batch manifests are checked by the runner and are not uploaded.
  - The runner sums `tests` of its batches in the merged JUnit root, so the count over shards and lane stays comparable with discovery.
  - The shards write the report of `New-PoshQCParallelCoverageReport`, and the lane job writes Pester's own JaCoCo report. Both name packages relative to the repository root and list the same lines, so `Merge-PoshQCCoverageReport` accepts both. No present case covers a mix of the two, so one is added.
- DD-6 (CR-7, weights). `config/poshqc-shard-weights.json` is the file of `origin/main` without `DocsCompleteIntegration`, `DocsReferenceIntegration`, `Invoke-ParallelAdmission.Integration`, and `codex-pretooluse-integration`. No number changes and no entry is added. A file without an entry weighs the median.
- DD-7 (CR-7, text). The `PowerShell CI` item of the brief states both changes: concurrent shards with 4 workers since #1370, and suffix exclusion, the lane job, and the three-job aggregator since #1307. The Pester item under the parallel-validation text follows `origin/main` and adds that the lane job runs `Invoke-PoshQCTest`. All other lane statements of this branch stay. `.agents/skills/execution-environment/SKILL.md` is the source; the other three copies come from the generator and the bundle copy. Ledger entry 0016 quotes the `PowerShell CI` line in the `Current` and in the `Prior` text of one block, and both take the merged line.

## Pre-Mortem

- Review checklists: a merge can drop an assertion without a visible conflict. [P2-T5] compares the `Should` lines of both parents with the merged tree, and [P3-T3] walks the three review templates.
- Coverage: no production PowerShell file is written by hand in this cycle. [P3-T2] reads the full run, requires 85% line coverage for every production file changed by the branch, and compares with the recorded figures. PowerShell has no branch gate.
- Mirror parity: [P2-T4] updates the four brief copies and, where the text is wrong, both `PoshQC/README.md` copies. [P2-T5] checks the runner modules against `origin/main` and every bundle copy.
- File size: new guard cases go to the `BlockContext` and `HookReference` suites, because the `SyntaxIndex` suite is close to the 700-line tier. [P3-T2] asserts the tiers.
- Test isolation: new cases use in-memory text and no temporary file. Gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run through the launcher. Jest is not applicable, because this cycle writes no TypeScript.
- CI-only behavior: workflow YAML, Windows timing, and lane results are not provable locally. [P2-T3] checks the manifest composition without running a test, and `## CI-Dependent Criteria` assigns the rest.
- Evidence: local figures are not presented as CI results, SCRATCH inputs are described by count and SHA-256, and a refused or failed command is recorded as it occurred.

### Phase 0 — Static Baselines and Before Snapshot
- [x] [P0-T1] Capture the static baseline in `<FEATURE>/evidence/baseline/remediation2-static-baseline.<timestamp>.md`: format in check-only mode, analyze, `Invoke-PoshQCLeakScan`, Black check, Ruff, Pyright, and the logical line counts of the `## Write Set` files.
  - No suite runs. The artifact cites the `Phase 0 baseline` `<FEATURE>/evidence/baseline/ci-baseline.2027-01-01T20-28.md`, and the 38193 cases of `<FEATURE>/evidence/qa-gates/remediation-final-pester.2027-01-02T02-00.md` as the count before this cycle.
  - Acceptance: `git status --porcelain` is equal before and after, and the artifact holds the result of each check.
- [x] [P0-T2] Record the guard snapshot before the correction in `<FEATURE>/evidence/regression-testing/remediation2-before-epic-guard.<timestamp>.md`.
  - The merge-base guard helpers are extracted to SCRATCH with `git show` at the merge base of `origin/main` and `HEAD`, before any merge.
  - Inputs: the saved list of committed hook suites of both surfaces, and generated suites with a fixed seed. The generated suites cover each of these forms with and without a finding: `end` before `begin`; `process` and `end` with `begin` last; an outermost `BeforeAll` inside a `trap`, inside both `try` and `catch`, and several at one depth; `ArgumentList.Add()` with no, one, and two arguments; `FileName` assignments beside commands; and the forms of the questions in DD-3.
  - Output compared per input, in returned order: compliance findings, probe findings, process-spawning and variable-load reports, census lines, closure paths, hook references, and block commands with anchors. An exception counts as an output.
  - Acceptance: the committed suites give 0 differences; the generated inputs give at least one difference for the CR-8 form and one for the CR-10 form; two runs give equal SHA-256 values.

### Phase 1 — Guard Order and Null Argument (CR-8, CR-10)
- [x] [P1-T1] [expect-fail] Add the failing cases to `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.BlockContext.Tests.ps1` and `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.HookReference.Tests.ps1`.
  - `BC-ORDERED-COMMAND`, one row per case: the order C, A, B gives A, B, C; an ordered list, one command, and an empty list are returned unchanged. It also asserts that the input array keeps its order.
  - `BC-END-BEFORE-BEGIN`: the suite of finding CR-8 gives exactly `hook dot-source, Import-Module, Mock order violated` for its requirement.
  - `BC-TRAP-ORDER`: a suite with an outermost `BeforeAll` inside a `trap` and another one gives its blocks, and their findings, by start offset.
  - `F-3 skips an ArgumentList.Add call without arguments`: the call stands beside a hook reference that is still returned.
  - The fixtures name hooks only through the markers that these suites already use, so that the guard rows over the suites stay green.
  - Acceptance: `<FEATURE>/evidence/regression-testing/remediation2-fail-before.<timestamp>.md` shows the out-of-order row, `BC-END-BEFORE-BEGIN`, `BC-TRAP-ORDER`, and the `F-3` case failing for the reasons in CR-8 and CR-10, and every other case passing.
- [x] [P1-T2] Correct `Get-EpicStateIsolationOrderedCommand` in `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` as DD-1 states.
  - Acceptance: the three `BC-` cases pass, and all cases of the `BlockContext`, `Memo`, `Branches`, `Predicate`, and `SyntaxIndex` suites pass.
- [x] [P1-T3] Correct `Get-EpicStateIsolationLoadExpression` in `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1` as DD-2 states.
  - Acceptance: the new `F-3` case passes, and all cases of the `HookReference` and `SyntaxIndex` suites pass.
- [x] [P1-T4] Audit every helper and module that this branch rewrote, as DD-3 states, repeat the snapshot of [P0-T2] with the corrected helpers, and record both in `<FEATURE>/evidence/regression-testing/remediation2-after-epic-guard.<timestamp>.md`.
  - The file list comes from `git diff --name-only origin/main...HEAD`, which compares with the merge base, and `git status --porcelain` confirms that no other file is pending. It is limited to PowerShell files that are not test suites and not new lane files. It includes `HookDependencyGraph.Helpers.ps1`, the merge-gate observation helpers of R20, `DocsSchema.psm1`, `DocsPythonTokens.psm1`, `DiscoveryEncoding.psm1`, `BlastRadiusConflict.psm1`, `BlastRadiusSpeedFirst.psm1`, `TestCadenceDiagnostic.psm1`, and `PoshQC.Lane.psm1`.
  - The artifact has one row per rewritten function with the answer to each question of DD-3, and a run of each `Array.Sort` call with an unsorted input.
  - A further difference is corrected in this task, with a case that fails first, in the existing suite of that file and with its mirror copies. An intended change of the spec is recorded as such and not reverted.
  - Acceptance: 0 differences for the committed and the generated inputs, and no open row.
- [x] [P1-T5] [phase-gate] Run the gate over the union of the [P1-T1] to [P1-T4] selections (all `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation*.Tests.ps1` files and `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`, plus the suite of any file that [P1-T4] corrected) and record `<FEATURE>/evidence/qa-gates/remediation2-phase-gate.P1.<timestamp>.md`.
  - Acceptance: one clean pass of format, analyze, leak scan, and the unit stage with zero failures, and a clean `git status --porcelain` after the commit.

### Phase 2 — Merge of main (CR-7)
- [x] [P2-T1] Run `git fetch origin main` and `git merge --no-commit --no-ff origin/main`, and record the merge inputs in `<FEATURE>/evidence/other/remediation2-merge-inputs.<timestamp>.md`.
  - The artifact lists both parents, the unmerged paths, and the paths that changed on both sides and merged without a conflict.
  - The code of `origin/main` is read with `git show origin/main:<path>`. Each statement of DD-4 and DD-5 about it is confirmed. A statement that is not true is recorded, and the merged result follows the code of `origin/main` within the limits of `## Inputs, Conventions, and Scope`.
  - A conflict outside the eight known files is resolved so that both changes stay, and it is listed.
  - Acceptance: every unmerged path is listed with the resolution rule that applies to it. The merge stays open until [P2-T5].
- [x] [P2-T2] Resolve `.github/workflows/_poshqc.yml` and `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1` as DD-4 states.
  - Acceptance: the launcher selection of `PoshQcWorkflow.Tests.ps1`, `CiJobTimeLimit.Tests.ps1`, `CiChangeScopeWorkflow.Tests.ps1`, and `CiRequiredGateWorkflow.Tests.ps1` in `tests/scripts/workflows/` passes, and a search of the tree outside `.dev/` finds no use of a renumbered case name with its old number.
- [ ] [P2-T3] Add two cases and confirm DD-5 on the merged tree in `<FEATURE>/evidence/regression-testing/remediation2-lane-manifest-check.<timestamp>.md`.
  - `TLI05-SHARDS-AND-LANE-COMPLETE` in `tests/scripts/powershell/PoshQC/PoshQC.TestingLaneInclusion.Tests.ps1`: with an in-memory file list, `Invoke-PoshQCTest` with the parameters that `Initialize-PoshQCParallelCoverage` gives it, for each of two shards and for the lane, writes manifests for which no shard `all` or `selected` holds a lane file, and `Test-PoshQCLaneCompleteness` returns true. A second assertion runs the shards without the suffixes and expects that function to throw.
  - `CM-MIXED-RUNNER-AND-PESTER` in `tests/scripts/powershell/PoshQC/PoshQC.CoverageMerge.Tests.ps1`: a report of `New-PoshQCParallelCoverageReport` and a report of Pester's `Get-JaCoCoReportXml` over the same commands, with different hits and with a file at the root, merge to the union of hits. The Pester report is built in memory, as `CR02-EQUALS-PESTER-COUNTS` does.
  - Tree check, without running a test: a SCRATCH script imports the merged module and builds the six shard manifests and the lane manifest from the real tree and the policy suffixes, with capturing `WriteShardFileList` and empty `InvokePester` seams. It then calls `Test-PoshQCLaneCompleteness`.
  - Acceptance: both cases pass, the tree check returns true, no shard `all` holds a lane file, and the lane `selected` list equals the files with a lane suffix in the tree.
- [x] [P2-T4] Resolve `config/poshqc-shard-weights.json`, the four copies of `.agents/skills/execution-environment/SKILL.md`, and `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` as DD-6 and DD-7 state, and read the three files that merged without a conflict.
  - Brief: edit `.agents/skills/execution-environment/SKILL.md`, run `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, and update the bundle copies. Ledger: `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md`.
  - `.github/workflows/README.md` and both `PoshQC/README.md` copies must state that the shards run the concurrent runner and exclude the lane files, and that the lane job runs `Invoke-PoshQCTest`. Wrong text is corrected, in both copies of a pair.
  - Acceptance for the weights: parsed, the file equals that of `origin/main` without the four keys; no key names a file that this branch moved or removed; and any other key without a file is listed as present on `origin/main` and left.
  - Acceptance for the text: the generator with `-Check` reports no drift, the four brief copies have one SHA-256 value, and these pass: `runtime-tier-ledger.Tests.ps1`, `runtime-tier-wording.Tests.ps1`, and `test-cadence-wording.Tests.ps1` in `tests/scripts/claude-runtime/`, `HarnessGeneration.RepoGate.Tests.ps1`, and `test_execution_environment_brief_contracts.py`.
- [x] [P2-T5] Verify the merge, commit it as a merge commit with two parents, and record `<FEATURE>/evidence/qa-gates/remediation2-merge-check.<timestamp>.md`.
  - No conflict marker is left in a tracked file that the merge changed.
  - `PoshQC.Parallel.psm1`, `PoshQC.ParallelSchedule.psm1`, `PoshQC.ParallelCoverage.psm1`, their bundle copies, and the definition of `Install-PoshQCTools` equal `origin/main`.
  - The artifact holds the weights comparison and the brief SHA-256 values of [P2-T4].
  - Files whose merged content differs from both parents are listed. Apart from clean merges, they are the `## Write Set` files.
  - Assertion identity: each `Should` line of `PoshQcWorkflow.Tests.ps1` in either parent is present in the merged file or listed with the DD-4 entry that replaces it. No other test file loses a `Should` line, row, or case against the parent that changed it.
  - Acceptance: every check passes, and `git status --porcelain` is empty after the commit.
- [ ] [P2-T6] [phase-gate] Run the gate on the merge commit over the union of the [P2-T1] to [P2-T5] selections and record `<FEATURE>/evidence/qa-gates/remediation2-phase-gate.P2.<timestamp>.md`.
  - Pester selection: all suites in `tests/scripts/workflows/`; the `PoshQC.Parallel*`, `PoshQC.Lane`, `PoshQC.TestingLane*`, `PoshQC.Shard*`, and `PoshQC.CoverageMerge` suites in `tests/scripts/powershell/PoshQC/`; the suites named in [P2-T4]; the guard suites of [P1-T5]; `test-name-uniqueness.Tests.ps1`; and the suites of the files that changed on both sides.
  - Pytest selection in `tests/scripts/dev_tools/`: the brief contract test, both push-down resource contract tests, both pack-manifest completeness tests, `test_poshqc_bundled_parity.py`, and the dependency-closure test.
  - Acceptance: one clean pass of format, analyze, leak scan, and both selections with zero failures. A correction gets its own commit.

### Phase 3 — Final QA on the Merged Tree
- [ ] [P3-T1] Run the final QA loop in order until one clean pass, and record it under `<FEATURE>/evidence/qa-gates/`: PowerShell format, analyze, and leak scan in `remediation2-final-static-powershell.<timestamp>.md`; Black, Ruff, and Pyright in `remediation2-final-static-python.<timestamp>.md`; one full `pester` run with coverage in `remediation2-final-pester.<timestamp>.md`; one full `pytest` run with coverage in `remediation2-final-pytest.<timestamp>.md`.
  - Acceptance: format changes no file (`git status --porcelain` equal before and after), zero findings, and zero failing tests. The Pester case count is not below 38193 plus the cases added in this cycle, or each missing case is named as one that `origin/main` removed. Each test artifact carries the evidence fields of `### Runtime Tiers`.
- [ ] [P3-T2] Verify coverage, scope, and size in `<FEATURE>/evidence/qa-gates/remediation2-coverage-and-scope.<timestamp>.md`.
  - Coverage: baseline, post-change, and new-code line figures of each production file that the branch changes against the merge base of `origin/main` and `HEAD`. Each is at or above 85% and not below its recorded figure.
  - Scope: the files written in this cycle, other than content taken from `origin/main`, equal the `## Write Set` plus the feature folder and any correction of [P1-T4]. None of the files listed as not edited differs from `origin/main`.
  - Size: no file that this branch changes crosses the 700-line tier, and none is above the 800-line limit.
  - Acceptance: every stated check passes.
- [ ] [P3-T3] Perform the final self-review of this cycle in `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`. Resolve the three templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the merge-base diff, including this plan and its evidence.
  - It includes the rows `Superseded statements` (comments and documents that name the earlier shard command, a job list of four, or the old case numbers) and `Multi-runtime edge values` (the lane suffixes give the same file set in the runner, in the lane selection, and in the launcher).
  - Checked criteria stay checked only where evidence on the merged tree supports them. CI-dependent criteria are left as they are.
  - Acceptance: no FAIL row, and CR-7, CR-8, and CR-10 each name their evidence.

## CI-Dependent Criteria

- The orchestrator owns these after CI. No task waits for CI, and the executor does not check them off.
- On the new PR-head run: CR-9, AC-9 (the lane job succeeds, and no shard JUnit holds a lane file), AC-16 (PR-head figures), AC-17 (`diagnose` output and time per file, which the concurrent runner can raise), and AC-20. The time of the lane job is compared with its 15-minute limit.
- After the merge: AC-23.

## Requirement Test Inventory

- R-001 | CR-8 commands out of order, in order, single, and none are returned by start offset, and the input is not reordered | P1-T1, P1-T2 | TEST: BC-ORDERED-COMMAND, one row per case
- R-002 | CR-8 a BeforeAll that writes end before begin reports its order finding | P1-T1, P1-T2 | TEST: BC-END-BEFORE-BEGIN
- R-003 | CR-8 blocks of a suite with a trap are in source order | P1-T1, P1-T2 | TEST: BC-TRAP-ORDER
- R-004 | CR-10 an ArgumentList.Add call without arguments is skipped and other references stay | P1-T1, P1-T3 | TEST: F-3 skips an ArgumentList.Add call without arguments
- R-005 | DD-3 guard output equals the merge-base output for committed and generated suites | P0-T2, P1-T4 | NO-TEST: a comparison with merge-base code; remediation2-after-epic-guard evidence
- R-006 | DD-3 every rewritten helper and module is audited for the two causes | P1-T4 | NO-TEST: a reading and execution audit; remediation2-after-epic-guard evidence, with a case for each further defect
- R-007 | CR-7 item 1 the shard step calls the concurrent runner with the parameters of main and the policy suffixes | P2-T2 | TEST: WF13-SHARD-EXCLUDES-LANE-FROM-POLICY, WF04-SHARD-COUNT-FROM-MATRIX, and the case for the concurrent runner with the shard parameters
- R-008 | CR-7 item 1 child logs and the exit code stay | P2-T2 | TEST: WF08-FAILURE-LOGS-AND-EXIT, WF09-LOG-ARTIFACTS
- R-009 | CR-7 item 2 the lane job selects by policy suffix and has a 15-minute limit | P2-T2 | TEST: WF14-LANE-JOB-SHAPE, WF15-LANE-SELECTS-FROM-POLICY, TL01-EVERY-JOB-HAS-LIMIT
- R-010 | CR-7 a lane selection that matches no file fails | P2-T6 | TEST: TLI03-NO-LANE-FILE (existing)
- R-011 | CR-7 item 3 the aggregator requires, verifies, counts, and merges the lane | P2-T2 | TEST: WF10-AGGREGATOR-REQUIRES-LANE, WF11-AGGREGATOR-MERGES-LANE, WF12-AGGREGATOR-VERIFIES-LANE-COMPLETENESS
- R-012 | CR-7 item 3 the time limits of #1370 stay | P2-T2 | TEST: WF07-DURATION-BELOW-JOB-LIMIT, TL01-EVERY-JOB-HAS-LIMIT, TL02-MISSING-LIMIT-DETECTED
- R-013 | DD-5 shard manifests leave out lane files and are complete together with the lane manifest | P2-T3 | TEST: TLI05-SHARDS-AND-LANE-COMPLETE, with the tree check in remediation2-lane-manifest-check evidence
- R-014 | DD-5 a runner report and a Pester report merge to the union of hits | P2-T3 | TEST: CM-MIXED-RUNNER-AND-PESTER
- R-015 | CR-7 item 4 five jobs, distinct case names, and no lost assertion | P2-T2, P2-T5 | TEST: the job-list case and test-name-uniqueness.Tests.ps1, with the line comparison in remediation2-merge-check evidence
- R-016 | CR-7 item 5 the weights file is that of main without the lane files | P2-T4, P2-T5 | NO-TEST: a comparison with origin/main; remediation2-merge-check evidence
- R-017 | CR-7 item 6 four identical brief copies state both changes | P2-T4 | TEST: test_execution_environment_brief_contracts.py, runtime-tier-wording.Tests.ps1, HarnessGeneration.RepoGate.Tests.ps1
- R-018 | CR-7 item 6 ledger entry 0016 quotes the merged text | P2-T4 | TEST: runtime-tier-ledger.Tests.ps1, all RTL-BLOCK-ORDER and RTL-LK-CASE cases
- R-019 | CR-7 the runner modules and Install-PoshQCTools equal main | P2-T5 | NO-TEST: a file comparison; remediation2-merge-check evidence
- R-020 | AC-1, AC-19, AC-21, AC-22 configuration, coverage, sizes, and one clean loop hold on the merged tree | P3-T1, P3-T2 | NO-TEST: gate results; the remediation2-final and remediation2-coverage-and-scope artifacts

## Write Set

- `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.BlockContext.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.HookReference.Tests.ps1` (modify)
- `.github/workflows/_poshqc.yml` (modify)
- `.github/workflows/README.md` (modify)
- `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1` (modify)
- `tests/scripts/powershell/PoshQC/PoshQC.TestingLaneInclusion.Tests.ps1` (modify)
- `tests/scripts/powershell/PoshQC/PoshQC.CoverageMerge.Tests.ps1` (modify)
- `config/poshqc-shard-weights.json` (modify)
- `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
- `scripts/powershell/PoshQC/README.md` (modify)
- `extensions/drm-harness/resources/powershell/PoshQC/README.md` (modify)
