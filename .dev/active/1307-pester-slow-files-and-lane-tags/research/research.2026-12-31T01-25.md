# Research: Pester slow files and lane tags (Issue #1307)

- Issue: #1307, work mode full-bug
- Branch: bug/pester-slow-files-and-lane-tags-1307
- Inputs read: `issue.md`; `evidence/baseline/pester-diagnostic-timings.2026-12-31T01-24.md` (CI run 52841640722); `evidence/baseline/test-cadence-tier.2026-12-31T01-24.md`; the `execution-environment` and `test-execution-policy` skills; the files cited below.
- Method limits: this agent has Read, Grep, Glob, and Write only. No test, profiler, `git`, or `gh` command was run. Every runtime figure for a proposed fix is an estimate derived from the per-testcase JUnit timings and from reading the code; none is measured. Items that need a run are listed under `## Items for the Orchestrator to Confirm`.

## 1. Current State

### 1.1 How the diagnostic classifies a lane file

`Test-TestCadenceLanes` in `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` reads `config/test-execution-policy.json` through its `ReadText` seam, builds the policy with `Get-TestExecutionPolicy`, and takes the excluded lanes from `Get-TestExecutionExcludedLane` (both defined in `.claude/hooks/test-execution-policy.ps1`, which the module dot-sources). For every distinct file path in the CI unit JUnit files it applies two tests in order:

1. File-name suffix: the file name ends (ordinal, case-insensitive) with a value of the lane's `fileNameSuffixes`.
2. Tag text: only when no suffix matched, `Get-TestCadenceTaggedLane` applies a regular expression to the whole file text. For Pester the pattern is `-Tags?\b[^\r\n]*['"]<tag>['"]`, evaluated with `-match` (case-insensitive). It is a line-level text match, not a parse.

The effective integration suffix list is the repository value in `config/test-execution-policy.json` (arrays replace the defaults): `.integration.test.ts`, `.integration.test.js`, `_integration.py`, `.integration.tests.ps1`, `-integration.test.ts`, and the bare `integration.tests.ps1`. The bare entry matches any file name that ends that way. `pesterTags` is not overridden, so it stays at the default `Integration` (golden: `Golden`).

### 1.2 Why each of the nine files is classified integration

| File | Cause | Evidence |
|---|---|---|
| `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1` | suffix `.integration.tests.ps1` | file name |
| `tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1` | bare suffix `integration.tests.ps1` | file name |
| `tests/scripts/claude-lib/docs/DocsReferenceIntegration.Tests.ps1` | bare suffix | file name |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` | bare suffix | file name |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1` | real tag | one `It` (`starts pwsh -NoProfile -File with the payload on stdin through the default process seam`) carries `-Tag 'Integration'` |
| `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` | real tag | the same `It` name carries `-Tag 'Integration'` |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1` | real tag | `Describe 'Invoke-HookCostProcessSet' -Tag 'Integration'` |
| `tests/scripts/claude-hooks/test-execution-policy.Tests.ps1` | classifier false positive | test data rows `@{ Runner = 'pester'; Arguments = @('-Tag', 'Integration'); ... }` in the lane-selection cases; no `Describe`, `Context`, or `It` in the file carries a tag |
| `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1` | classifier false positive | the test name `TCD-LANES-PESTER-TAG adds a file tagged <Tag>` followed on the same line by `-ForEach @(@{ Tag = 'Integration'; ...` matches `-TAG` ... `'Integration'`; the `It` has no `-Tag` parameter |

The four suffix-classified files are intended lane members: `tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1` (`classifies <Name> as an integration-lane name`) asserts all four by name against the committed configuration.

### 1.3 How CI and the local launcher treat the lane

- Local launcher: `New-TestExecutionSuiteCommand` appends the words from `Get-TestExecutionLaneExclusionArgument`, which for the `pester` runner are `-ExcludeTag <tags>` and `-ExcludeTestFileSuffix <suffixes>`. `Invoke-PesterSuite.ps1` binds them onto `Invoke-PoshQCParallelTest`, which passes them to each shard's `Invoke-PoshQCTest`. There `-ExcludeTag` is appended to `Filter.ExcludeTag`, and `Select-PoshQCLaneTestFile` removes suffix-matching files before sharding (`scripts/powershell/PoshQC/PoshQC.Testing.psm1`). The local lane is excluded.
- CI unit shards: job `poshqc-shard` in `.github/workflows/_poshqc.yml` runs `Invoke-PoshQCTest -Root ... -ShardIndex ... -ShardCount ... -ShardFileListPath ... -DisableKoverageCopy` with no `-ExcludeTag` and no `-ExcludeTestFileSuffix`. `config/poshqc-scan.json` names only scan folders, and no file under `scripts/powershell/PoshQC/settings/` sets a tag filter (no match for `ExcludeTag` there). The CI unit shards therefore run every integration-lane test.
- No CI job runs a Pester integration lane as a lane. A search of `.github/workflows` for `ExcludeTag`, `Invoke-PoshQCTest`, and `Invoke-Pester` finds the shard step above, the unfiltered `poshqc-linux-hooks` step (folders `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks`, coverage disabled), the aggregator's discovery-only run, and the destination workflow `harness-powershell.yml`. The unit shards are today the only Windows CI execution of all nine files, and the only CI execution at all of the five that are outside the two hook folders.

Conclusion: the `lanes` finding has two independent causes, a CI unit job that does not apply the lane exclusion the launcher applies, and a tag classifier that matches text that is not a tag.

### 1.4 Outlier check

`Test-TestCadenceOutliers` sums the `time` of every `testsuite` entry per path across the shard JUnit files and fails a file whose sum is strictly greater than `max(medianMultiplier x median, floorSeconds)`. With `config/test-cadence.json` at 10 and 60 and a median of 0.618 s, the threshold is 60 s. A file's `testsuite` time includes time outside its testcases (discovery, `BeforeAll`, framework overhead); for the largest outlier that share is more than half (503.1 s against a 219.8 s testcase sum).

## 2. Lane Decisions per File

Coverage rule used below: a test that only starts child `pwsh` processes contributes no line coverage to the shard report, because child processes are not instrumented; a test that calls a production function in-process does contribute.

| File | Decision | Reason |
|---|---|---|
| `Invoke-ParallelAdmission.Integration.Tests.ps1` | Integration (keep name and lane) | Its own synopsis states local integration scenarios; it drives the entry script end to end over committed fixtures. Pinned as lane by the RepoConfig test. Runs in-process, so it contributes coverage of `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`. |
| `DocsCompleteIntegration.Tests.ps1` | Integration (keep) | Multi-command scenario (`validate`, `update-ledger -Write`, `pin -Write`) through `Invoke-DocsCommandCli` on one context. Pinned by the RepoConfig test. In-process; contributes coverage. |
| `DocsReferenceIntegration.Tests.ps1` | Integration (keep) | `generate-reference` combined with the check command over seeded variations. Pinned by the RepoConfig test. In-process; contributes coverage. |
| `codex-pretooluse-integration.Tests.ps1` | Integration (keep) | Starts every registered Codex handler as a process for every admitted tool name (26 s, 7.8 s, 7.7 s cases). Pinned by the RepoConfig test. Mostly child processes. |
| `HookDispatchRunner.Tests.ps1` | Unit file; move the one tagged `It` to a new `HookDispatchRunner.Integration.Tests.ps1` | Eleven of twelve cases use seams. The tagged case starts a real `pwsh` through `Invoke-HookDispatchChildProcess` and is the in-process caller of that default process seam. |
| `codex-hooks/hook-dispatch.Tests.ps1` | Unit file; move the one tagged `It` to a new `hook-dispatch.Integration.Tests.ps1` | Same shape as the Claude file (32 seam cases, one process case). |
| `Measure-HookProcessCost.Tests.ps1` | Unit file; move `Describe 'Invoke-HookCostProcessSet' -Tag 'Integration'` to a new `Measure-HookProcessCost.Integration.Tests.ps1` | The first `Describe` is seam-driven. The tagged `Describe` starts real processes and is the in-process caller of `Invoke-HookCostProcessSet`. |
| `test-execution-policy.Tests.ps1` | Unit; no test change | False positive of the tag regular expression. Correct the classifier (section 4, Lane change L3). |
| `TestCadenceDiagnostic.Tests.ps1` | Unit; no test change | False positive of the tag regular expression. Correct the classifier. |

Why the tagged cases move to their own files instead of staying tagged in place: the diagnostic classifies whole files. A unit file that keeps one tagged case still appears in the unit JUnit (its other cases run) and still matches the tag rule, so `LANES_OK` cannot be reached by a tag filter alone. A file-level lane also keeps the aggregator's completeness check consistent (section 4, L1).

Effect of excluding the lane from the unit shards:

- Sole CI execution: yes for all of these tests on Windows, as stated in 1.3. Exclusion without a replacement job would remove the only Windows CI run and, for five files, the only CI run. A CI integration-lane job is therefore part of the fix, not optional.
- Coverage: the in-process integration tests (`Invoke-ParallelAdmission`, the two docs files, `Invoke-HookDispatchChildProcess`, `Invoke-CodexHookDispatchRunner`'s default process seam, `Invoke-HookCostProcessSet`) contribute lines to the merged CI report. Whether any production file would fall below 85% without them cannot be determined without a run. The recommended design removes the question: the integration-lane job runs with coverage and the aggregator merges its report with the shard reports (`Merge-PoshQCCoverageReport` already takes an array), so the merged per-file figures are unchanged. Local coverage is unaffected because the launcher already excludes the lane.

## 3. Outlier Analysis per File

Times are from CI run 52841640722. "Estimate" marks an unmeasured projection.

### 3.1 `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` (503.1 s; 683 cases; testcase sum 219.8 s)

Repeated cost, from the test file and `EpicStateIsolation.Discovery.Helpers.ps1`, `EpicStateIsolation.Compliance.Helpers.ps1`, and `EpicStateIsolation.Helpers.ps1`:

1. The whole suite scan runs twice. `BeforeDiscovery` calls `Get-EpicStateProbeSeam` for every discovered suite (suite state, closure, census, and form-F1 findings). The top-level `BeforeAll` then dot-sources the helper files again, which, as the helper header states, replaces `$script:EpicStateParseCache`, `$script:EpicStateCensusCache`, `$script:EpicStateClosureNodeCache`, and `$script:EpicStateReaderCache` with empty ones. The run phase (`AC-4`, `AC-6`, `AC-5`, and the `Describe` `BeforeAll` variable-load report) re-parses and re-walks every suite and every hook from cold. The 283 s outside the testcases is consistent with the discovery pass plus the `BeforeAll` report.
2. Per-requirement repetition of a requirement-independent analysis. `Get-EpicStateSuiteCompliance` calls `Get-EpicStateIsolationFinding -Ast ... -Requirement @($item)` once per seam requirement. Each call recomputes `Get-EpicStateIsolationOutermostBlock` (a full-tree `FindAll` with a script-block predicate plus two `Get-EpicStateIsolationCommandDepth` walks per `BeforeAll`), `Get-EpicStateIsolationDirectCommand` (a `FindAll` plus a parent walk that calls `Test-EpicStateIsolationConditionalAncestor` per ancestor), the dot-source selection, and `Get-EpicStateIsolationHelperSeam`. None of these depends on the requirement. The slowest rows (14.66 s, 9.22 s, 6.01 s) are the suites that load the most hooks and therefore carry the most requirements. `Get-EpicStateProbeSeam` repeats the same call per named seam.
3. `Test-EpicStateSeamUnderTestForm` repeats a full-tree `FindAll` per requirement that fails form F1.

Fix (test-support only):

- Compute the block context of a suite AST once (outermost blocks, direct commands, anchor, helper seams, and the two block-level findings) in a new helper and have `Get-EpicStateIsolationFinding` consume it; key the memo by the AST instance, which `Get-EpicStateParsedSource` already returns unchanged for the same text. Per-requirement work is then only `Get-EpicStateIsolationPairFinding` over the cached direct commands.
- Memoize `Get-EpicStateSuiteState` per reader instance and path, so `AC-4` and `AC-6` of one suite share one state.
- Remove the discovery-time scan: reduce `BeforeDiscovery` to directory enumeration, generate the `AC-6` row for every discovered suite, and call `Get-EpicStateProbeFinding` without `-Seam`. That function already returns nothing for a suite with no probe seam, so the assertion for probe suites is identical and the added rows assert the same expression. The memo then lives in one phase and nothing is computed twice.

Assertions and independence: every `It` keeps its assertion text. The memos are deterministic and content-keyed, the pattern the helper header already documents as a deliberate exception. The test count rises (one `AC-6` row per suite instead of per probe suite). `enforce-gate-suites.EpicStateIsolation.Memo.Tests.ps1` and `...HookReference.Tests.ps1` dot-source the same helpers and must stay green.

Expected runtime (estimate): the two-pass removal and the per-requirement hoist remove more than half of the non-testcase time and most of the per-row time. A result below 60 s is plausible but not established by reading alone, because the residual is one parse and one block analysis for each of roughly 340 suites under the coverage tracer. This is the file with the highest risk of remaining above the threshold. The plan must measure it after the change (section 7) before choosing any further step. Splitting the guard into one file per hook surface is not recommended as a first step, because it divides the time without removing work.

### 3.2 `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` (128.9 s; 25 cases)

Repeated cost: `N1` (repository) 31.6 s, `N1` (mirror) 32.3 s, and `N2` 64.7 s. `N2` recomputes both scans that the two `N1` rows already computed. Inside one scan, the local function `Get-ImportedModuleStdoutFinding` calls `Get-HookDependencyClosure` once per registered hook, and `Get-HookScriptEdge` (in `HookDependencyGraph.Helpers.ps1`) re-parses every shared dependency for every hook that reaches it: one parse plus two full-tree `FindAll` passes and a parent walk per command, per file, per registration.

Fix (test-support only):

- Memoize `Get-HookScriptEdge` by source path and script text in `HookDependencyGraph.Helpers.ps1`, reset when the file is dot-sourced. Each distinct file is then parsed once per session. The mirror roots hold byte-identical text at the same root-relative paths, so the mirror scan becomes cache hits while still reading the mirror text; a mirror file that differs is a cache miss and is analysed.
- Build the repository and mirror finding lists once in the `Describe` `BeforeAll` as immutable string arrays; `N1` asserts each list and `N2` compares the two.

Assertions and independence: unchanged assertions; the shared values are string arrays that no test mutates; the synthetic cases `N3` to `N8` keep their own readers. Expected runtime (estimate): one cold scan of the distinct closure files, 10 to 25 s.

### 3.3 `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` (120.3 s; 816 cases)

Repeated cost: for every registered hook on both roots, the `S4` row and the `S5` row each call `Get-HookDependencyClosure` (through `Get-TransitiveFinding` and `Get-RuntimeFinding`), and `S9` walks every closure a third time. Each closure re-parses shared dependencies through `Get-HookScriptEdge`. The slowest rows (about 2 s each) are the hooks with the largest closures, repeated for repository and mirror and for `S4` and `S5`. The shape rows already share `$script:ShapeCache`.

Fix (test-support only): the `Get-HookScriptEdge` memo of 3.2 serves this file without a further change to the helper; add a closure cache beside the existing `$script:ShapeCache` keyed by root path and hook, used by `Get-TransitiveFinding`, `Get-RuntimeFinding`, and the `S9` loop when the default readers are in use (the fixture cases pass their own readers and bypass it).

Assertions and independence: unchanged; cached closures are read-only record arrays. Expected runtime (estimate): 15 to 30 s, bounded below by per-test framework overhead for 816 cases.

### 3.4 `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` (157.5 s; 10 cases)

Repeated cost: `G1`, `G2`, and `G3` for each of two roots call `Get-RootFinding`, about 26 s each, six times; each row then filters the same result by a different prefix. Inside one call, `Get-HookExemptionFinding` (in `HookImportFailureExemptions.Helpers.ps1`) runs `Get-HookScopedImportFailureHandler` on every `*.ps1` in the hook root; that function parses the file and also calls `Get-HookScriptEdge`, which parses it again and walks every command, although only a file that assigns `$script:<Name>ImportFailure` can yield a handler.

Fix (test-support only):

- Compute the findings of each root once in `BeforeAll`; the six rows filter the stored string arrays.
- In `Get-HookScopedImportFailureHandler`, return before parsing when the text holds no `$script:<word>ImportFailure` token. The function already discards every `try` whose catch clauses hold no such assignment, and an assignment's extent text is a substring of the script text, so the result is identical.
- The `Get-HookScriptEdge` memo of 3.2 covers the remaining files and the mirror pass.

Assertions and independence: unchanged; fixtures `GF1` to `GF4` use their own in-memory readers. Expected runtime (estimate): under 10 s.

### 3.5 `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` (186.4 s; 92 cases)

Cost: inherent. The `per-hook parity` rows start every registry hook selected for the envelope as its own `pwsh -NoProfile -File` process and the dispatcher once more, about 8 to 10 s per envelope; the `module loading` rows start the dispatcher. The purpose of the test is the comparison with per-process mode, so in-process invocation would remove the assertion. The file's own synopsis calls it process-level parity.

Recommendation: re-lane, not weaken. Move `Describe 'PreToolUse dispatcher per-hook parity (issue #1159)'` and `Describe 'PreToolUse dispatcher module loading (issue #1159)'`, with the process helpers and the envelope discovery they need, to a new `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1`. Keep `Describe 'PreToolUse dispatcher registration shape (issue #1159)'` and `Describe 'PreToolUse dispatcher stdin reader parity (issue #1187)'`, which start no process, in the existing file. Every assertion is preserved and runs in the CI integration-lane job and, as today, in `poshqc-linux-hooks`. The moved rows contribute no in-process coverage, so the unit coverage report is unchanged. Expected unit-file runtime (estimate): under 5 s.

### 3.6 The four docs files

- `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` (115.9 s; 8 cases): 47.0 s for three inventory builds over a file of about 1 MB, 36.4 s for three further builds over both corpora, and about 15 s outside the testcases (imports and the baseline build).
- `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` (112.4 s; 21 cases): about 5 s per case, each making two or three `Invoke-DocsCommandCli` calls on a small in-memory estate.
- `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` (72.6 s; 26 cases): the first case makes eight `validate` calls in 12.8 s, about 1.6 s per call on a small estate.
- `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` (60.5 s; 3 cases; 127.4 s in the issue's earlier run): about 12 s per `generate-reference -Write` run over three 350,000-character declarations; the second case runs it twice (23.4 s); about 13 s is outside the testcases.

Repeated cost identified by reading (production code, `.claude/lib/docs/`):

1. Every command rebuilds the schema registry. `Invoke-DocsInventoryCommand` (`DocsInventory.psm1`), the ledger command path (`DocsLedgerCommands.psm1`), and the reference writer (`DocsReferenceWriter.psm1`) each call `Get-DocsComposedSchemaSet -SchemaSet (Read-DocsSchemaSet ...)` on every invocation. That reads nine schema files and, for eight of them, parses, rewrites references, and re-serializes the schema in `Join-DocsSchemaText`. The header of `DocsSchema.psm1` states that no module keeps a schema or composition cache. This is the same class as the precedent the issue cites and as the brief's `## Test Runtime` rule for an immutable registry rebuilt on every call.
2. `Test-DocsArtifactText` passes the composed schema text to `Test-Json` for every artifact, so the schema is parsed again per validation, followed by a PowerShell structural walk.
3. `Invoke-DocsAnalyzer` (`DocsAnalyzerRegistry.psm1`) re-imports the analyzer module with `-Force` on every call (default `ImportModule` seam), once per analyzer per inventory build.
4. Test-level: each test file imports 15 to 16 docs modules with `-Force` in `BeforeAll`; `DocsReferenceWriter.Split` computes the same first run in two cases.

The roughly constant 1.6 to 2 s per command call on a small estate indicates a fixed per-call cost, which points at items 1 and 2. The share of each item is not established: no profile was run. For the two large-input files (`DocsInventoryProperties` size-bound case and `DocsReferenceWriter.Split`), part of the cost may be per-character or per-line processing of inputs near 1 MB, which the size contracts under test require (1,048,576-byte bound; 921,600-byte page budget), so the inputs cannot be made smaller.

Fix direction (to be confirmed by the profile in section 7 before any edit):

- Production: memoize the composed schema set in `DocsSchema.psm1`, keyed by the schema-set texts, so a set is composed once per distinct content per process. The plan must first confirm that no caller mutates the returned `Schemas` map or its `Value` dictionaries, update the module header sentence that states there is no cache, and add tests for the cache (same text returns the composed set without recomposition; a changed text recomposes). This also shortens every real documentation command and every other `Docs*.Tests.ps1` file.
- Production, only if the profile attributes material time to it: avoid the per-call `-Force` re-import in `Invoke-DocsAnalyzer` when the module is already loaded from the same path. The existing behaviour is noted in a test comment in `DocsInventoryProperties.Tests.ps1`, so this needs its own disposition.
- Test: in `DocsReferenceWriter.Split.Tests.ps1`, build the no-page first run once and give the second case its own copy of the resulting file map through `New-DocsReferenceMemoryContext`, since that case mutates the map and the write log.
- If the profile shows a superlinear path on a single long line or large page in `DocsReferenceWriter.psm1`, `DocsReferenceSplit.psm1`, `DocsReferenceMarkers.psm1`, or the Python tokenizer, fix that production path.

Assertions and independence: the schema memo is content-keyed and returns values the commands treat as read-only; no test assertion changes. Expected runtime (estimate, conditional on the profile): `DocsLedgerCommands.UpdateLedger` and `DocsValidateCommands` to 20 to 40 s if items 1 and 2 hold the fixed cost; `DocsInventoryProperties` and `DocsReferenceWriter.Split` are not predictable without the profile. `DocsReferenceWriter.Split` sits at 60.5 s against a 60 s threshold and has varied by a factor of two between runs, so it needs a real reduction, not a marginal one.

### 3.7 Files in the issue text that are no longer outliers

`DocsPythonTokens.Tests.ps1`, `enforcement-hooks-checkpoint-path-explicit.Tests.ps1`, and `codex-pretooluse-integration.Tests.ps1` (42.7 s) are below the threshold in run 52841640722 and were not analysed as outliers. The first two were not read. The outlier set is run-dependent near the threshold; the validation run in section 6 is the arbiter.

## 4. Recommended Approach

One approach is recommended: remove the repeated work, and make the Pester integration lane a file-level lane that CI excludes from the unit shards and runs in its own job.

Outlier changes: as stated per file in section 3.

Lane changes:

- L1. Unit shards exclude the lane by file suffix. The `Test PowerShell` step of `poshqc-shard` derives the suffix list from `config/test-execution-policy.json` through `Get-TestExecutionPolicy` and `Get-TestExecutionExcludedLane` (the same source the diagnostic and the launcher use) and passes `-ExcludeTestFileSuffix`. `Invoke-PoshQCTest` already removes those files before `Select-PoshQCShardTestFile`, whose manifest field `all` is built from the kept files (`PoshQC.Shard.psm1`), so the aggregator's `Test-PoshQCShardCompleteness` and discovery count stay consistent. `-ExcludeTag` is not passed to the shards: a tag filter would make the shard JUnit counts differ from the unfiltered discovery count in the aggregator.
- L2. A new job in `_poshqc.yml` runs only the lane files, on `windows-latest`, with coverage, and uploads its JUnit and coverage under an artifact name that is not in `suites.pester.junitArtifacts` of `config/test-cadence.json`. The aggregator `poshqc` adds the job to `needs`, requires its success, and merges its coverage report with the shard reports. `Invoke-PoshQCTest` has no include-by-suffix selector today; the plan adds the smallest one (the complement of `Select-PoshQCLaneTestFile`) or selects the files in the step. `PoshQC.Testing.psm1` is at 567 lines, so new logic belongs in a new module file.
- L3. `Get-TestCadenceTaggedLane` identifies Pester tags by parsing: a `Describe`, `Context`, or `It` command whose `-Tag` or `-Tags` argument holds a string constant equal to a lane tag. This removes both false positives and keeps true positives. The pytest branch is unchanged.
- L4. The three tagged cases move to new `*.Integration.Tests.ps1` files (section 2). After L4 no unit file carries a lane tag, so L1 needs no tag filter.
- L5. The process-level parity `Describe` blocks move to `PreToolUseDispatch.Parity.Integration.Tests.ps1` (section 3.5).

Rejected alternatives:

- Removing the bare `integration.tests.ps1` suffix or renaming the four suffix files so they stop matching: contradicts `test-execution-policy.RepoConfig.Tests.ps1`, would run 100 s of integration tests in every local gate, and leaves three of the four as real integration tests.
- Excluding the lane from the shards with no replacement job: removes the only Windows CI execution of these tests and an unknown amount of merged coverage.
- Passing `-ExcludeTag` to the shards and leaving tagged cases in unit files: the files still appear in the unit JUnit and still match the classifier, and the completeness count diverges.
- Changing `medianMultiplier` or `floorSeconds`, changing shard count or weights, or reordering files: excluded by the issue and by the delegation; none removes work.

## 5. Behavior Semantics

- Success: for the first green `CI` push run on `main` after the change, `Invoke-TestCadence.ps1 diagnose -Suite pester` reports `PARALLEL_OK`, `LANES_OK`, and `OUTLIERS_OK` and exits 0, and `resolve` reports the measured tier as the effective cadence for `pester`, subject to the caps the tier rules apply.
- Failure: any file in the unit JUnit above the computed threshold, or any unit JUnit file that matches a lane suffix or carries a lane tag.
- Edge cases: a file near 60 s can cross the threshold on runner variance; a newly added slow file fails the check independently of this change; the threshold moves with the median (it stays 60 s while the median is below 6 s); `pytest` still fails its own diagnostic, which does not affect the `pester` result because `Invoke-TestCadenceDiagnose` evaluates each suite separately.
- Shared cause with pytest: none identified. The two runners share `Test-TestCadenceLanes` but use separate tag and marker patterns, and the pytest lane and outlier files were not examined. pytest stays out of scope.

## 6. Validation Criterion and Thresholds

The thresholds in `config/test-cadence.json` (`outlier.medianMultiplier` 10, `outlier.floorSeconds` 60) stay unchanged. The issue's validation criterion is confirmed as stated: `diagnose -Suite pester` against the first green `CI` push run on `main` after the fix reports `OUTLIERS_OK` and `LANES_OK`, and `resolve` reports the measured tier. This criterion is CI-dependent and post-merge: it cannot be met inside the branch. A pre-merge approximation is to run `diagnose` with `-RunId` set to the pull-request `CI` run of the branch head, whose shard artifacts carry the same names; that run executes on different runners and is evidence of likelihood, not the criterion.

## 7. Testing Implications

- Measure before editing (the issue requires a profile first). Run each outlier file as a task-check selection through the launcher (`run-test-suite.sh pester -TestPath <file>`) and read per-case times from the shard JUnit under `artifacts/pester/parallel/`; time the discovery phase and `BeforeAll` separately with a stopwatch script under `SCRATCH` that calls the helper functions directly. For the docs files, time `Read-DocsSchemaSet`, `Get-DocsComposedSchemaSet`, `Test-DocsArtifactText`, and one `Invoke-DocsAnalyzer` call in the same way to attribute the per-command cost. Local times differ from CI (CI uses Windows runners); use ratios, not absolute values.
- Lane files cannot be run through the local launcher (the hook denies a lane path in `-TestPath`, and the launcher excludes the lane). The new and moved integration files are therefore proven by CI; the plan records a non-blocking deviation under `evidence/other/` naming the CI job, as the `test-execution-policy` skill requires.
- New or changed tests: classifier cases in `TestCadenceDiagnostic.Tests.ps1` (tag on `Describe`, `Context`, `It`; `-Tags`; tag-like text in data and in a test name is not a tag); `PoshQcWorkflow.Tests.ps1` (job set, `needs`, result gate, suffix exclusion in the shard step, coverage merge including the lane job; the existing case that counts `1..$shardCount` occurrences); cache tests for `DocsSchema.psm1`; any new PoshQC selector; the existing `Memo`, `HookReference`, and RepoConfig suites unchanged and green.
- Fail-before evidence: the baseline artifact already records the failing diagnose output. Pass-after is the post-merge run; the classifier and workflow tests supply in-branch fail-before and pass-after pairs.

## 8. Inventory

Counts are not asserted for any acceptance criterion; the lists below are the files identified by reading and are to be confirmed by the planner.

Test and test-support files (not mirrored; do not count against the production batch budget):

- `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`
- `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` (435 lines), `EpicStateIsolation.Compliance.Helpers.ps1`, `EpicStateIsolation.Discovery.Helpers.ps1` (381 lines); a new helper file is preferable to growing the 435-line file
- `tests/scripts/claude-runtime/HookDependencyGraph.Helpers.ps1` (367 lines), `HookImportFailureExemptions.Helpers.ps1`
- `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, `hook-import-failure-exemptions.Guard.Tests.ps1`
- `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1`, new `PreToolUseDispatch.Parity.Integration.Tests.ps1`, comment references in `PreToolUseDispatch.ParityCorpus.Claude.ps1` and `PreToolUseDispatch.ParityCorpus.Codex.ps1`
- `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1` and new `HookDispatchRunner.Integration.Tests.ps1`
- `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` and new `hook-dispatch.Integration.Tests.ps1`
- `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1` and new `Measure-HookProcessCost.Integration.Tests.ps1`
- `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1`; a new or existing `DocsSchema` test file for the cache
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1`
- `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1`
- `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` (pins the PowerShell CI wording of the brief)
- Possibly `tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1` (add the new lane file names to the classification rows)

Production files and mirrors:

- `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` and its three copies: `.agents/skills/test-execution-policy/scripts/`, `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/`, `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/`
- `.claude/lib/docs/DocsSchema.psm1` (406 lines) and `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsSchema.psm1`; `DocsAnalyzerRegistry.psm1` (382 lines) and its bundle copy only if the profile supports it
- `.github/workflows/_poshqc.yml` (single copy) and `.github/workflows/README.md`
- `scripts/powershell/PoshQC/` (a new module for an include-by-suffix selector, or `PoshQC.Testing.psm1` at 567 lines) with the mirror under `extensions/drm-harness/resources/powershell/PoshQC/`, the module manifest, and its tests, only if the selector is implemented in PoshQC
- `config/poshqc-shard-weights.json` (entries for moved or new files; stale weights for the shortened files affect balance, not correctness)
- No change: `config/test-cadence.json`, `config/test-execution-policy.json`, `config/poshqc-leak-allowlist.json`, `.claude/hooks/test-execution-policy.ps1`

Execution-environment brief (four byte-identical copies: `.claude/skills/execution-environment/SKILL.md`, `.agents/skills/execution-environment/SKILL.md`, and the two bundle copies). Facts that change:

- `## CI Shape and Required Checks`, the PowerShell CI item: the shards exclude the integration lane; a new job runs it; the aggregator requires it and merges its coverage. The docs-only item and the list of contexts that are not in the ruleset gain the new job.
- `## Runtime-Tiered Test Cadence`: the sentence that the diagnostic fails for `pester` and `pytest`, so no suite relaxes a requirement.
- `## Test Execution Policy` or `## Test Isolation Checks`: where the brief says CI lanes are evidence, the name of the CI job that runs the Pester lane.

The `test-execution-policy` skill (four copies) changes only if the plan documents the CI lane job or the parsed tag rule there. Generated copies are produced by `scripts/harness-generation/Invoke-HarnessGeneration.ps1` from their source; none is edited by hand.

File-size notes: `DocsLedgerCommands.UpdateLedger.Tests.ps1` is at 651 lines and `DocsValidateCommands.Tests.ps1` at 519; neither needs an edit under the recommended fix. `DocsReference.TestSupport.psm1` (646) and `DocsLedger.TestSupport.psm1` (596) should not grow. `PoshQC.Testing.psm1` (567) and `PoshQC.Parallel.psm1` (543) are above the 500-line guidance tier.

## 9. Test-Isolation Risks

- `Invoke-PoshQCLeakScan` flags environment variables, global variables, global functions, and location or process-directory changes without a paired restore. The proposed changes add script-scope memos in dot-sourced helpers and `$script:` values in `BeforeAll`; none of those kinds is scanned, and no entry in `config/poshqc-leak-allowlist.json` is added or made stale. The existing entries concern `run-actionlint.EnvironmentIsolation.Tests.ps1` only.
- Moved code must keep its restores with it. The process helpers in the parity file set no environment variable in the parent (they set the child's `ProcessStartInfo.Environment`), and `DocsInventoryProperties.Tests.ps1` restores culture in `AfterAll`; that file is not restructured.
- Shared `BeforeAll` results must be immutable to the tests: string arrays and read-only record arrays are; the `DocsReferenceWriter.Split` second case mutates its context and therefore receives its own copy.
- Memo scope: files in one shard share a process. The helper memos are keyed by content (path plus text, or AST instance), so an entry left by another suite yields the same value the suite would compute. Each suite still dot-sources the helper first, which resets the memos, as the existing header describes.
- A production cache in `DocsSchema.psm1` persists for the life of the module instance. Test files import the docs modules with `-Force`, which creates a new instance and an empty cache; a content-keyed cache cannot return a set composed from different schema text.
- Moving cases between files changes shard contents, which is the condition under which an existing leak surfaces (brief, `## CI-Only Failure Classes`). The full confirmation pass and the CI run cover this.
- The two new files under `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks` are discovered by the epic-state isolation guard and must comply with its baseline isolation form; they also run in `poshqc-linux-hooks` on a case-sensitive file system.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for a `spec.md` acceptance criterion. The acceptance signals are the diagnose statuses (`LANES_OK`, `OUTLIERS_OK`), not counts. The lane-file set is cross-checked below for information only.

- Complete Family: Pester test files in the CI unit JUnit of run 52841640722 that `Test-TestCadenceLanes` places in an excluded lane.
- Exhaustive Search Scope: `tests/` and `scripts/` (the scan folders of `config/poshqc-scan.json` are `scripts`, `tests/powershell`, `tests/scripts`).
- Inclusion Rules: file name ends with a configured lane suffix, or file text matches the Pester tag pattern for `Integration` or `Golden`.
- Exclusion Rules: non-`.Tests.ps1` helper files (not JUnit entries).
- Primary Search Strategy or Query Expression: the `lanes` check of the recorded diagnose output.
- Primary Member Set: the nine paths listed in section 1.2.
- Primary Count: 9.
- Cross-check Search Strategy or Query Expression: a file-name glob for `*ntegration.Tests.ps1` and `*olden.Tests.ps1` under `tests` and `scripts`, united with a content search of `tests/**/*.ps1` for the tag pattern with `Integration` or `Golden`.
- Cross-check Member Set: glob, 4 files (`DocsCompleteIntegration`, `DocsReferenceIntegration`, `Invoke-ParallelAdmission.Integration`, `codex-pretooluse-integration`); content search, 5 files (`test-execution-policy.Tests.ps1`, `HookDispatchRunner.Tests.ps1`, `TestCadenceDiagnostic.Tests.ps1`, `codex-hooks/hook-dispatch.Tests.ps1`, `Measure-HookProcessCost.Tests.ps1`).
- Cross-check Count: 9.
- Member-set Comparison: the two sets are equal. No file with a golden suffix or a `Golden` tag exists.

## Automation Feasibility

No human interaction is expected. Every step (profiling through the launcher and `SCRATCH` scripts, edits, mirror regeneration, the toolchain loop, the pull request, and the CI runs) is executable by agents. One step is time-dependent, not human-dependent: the issue's validation criterion needs the first green `CI` push run on `main` after the merge, so it is recorded after merge by the orchestrator. If the ruleset still lists individual job contexts instead of the single `CI Required Gate`, a new job needs no ruleset edit because it is not a required context; the orchestrator confirms the ruleset state with a read-only `gh api` call.

## Pre-Mortem

- Review checklists: a reviewer could treat the re-laning of the parity cases, or any reduction in what a guard scans, as weakening an assertion. Mitigation: the plan records, per moved or restructured case, the unchanged assertion text and the CI job that runs it, and forbids any assertion edit other than relocation.
- Coverage: excluding the lane from the unit shards could lower merged per-file coverage for `Invoke-ParallelAdmission.ps1`, the docs modules, the hook dispatch runners, and `Measure-HookProcessCost.ps1`; a new PoshQC selector and the `DocsSchema` cache add lines that need tests. Mitigation: the lane job runs with coverage and the aggregator merges it; new production lines get unit tests; per-file figures are compared with the baseline.
- Mirror parity: `TestCadenceDiagnostic.psm1` has four copies, `DocsSchema.psm1` two, PoshQC modules two, and the brief four; a missed copy fails the push-down contract tests or the brief contract test. Mitigation: one task per mirrored file that runs the generator or copy step and the contract suites named in the brief, and a brief-update task for the facts in section 8.
- File size: `PoshQC.Testing.psm1` (567), `EpicStateIsolation.Helpers.ps1` (435), and `EpicStateIsolation.HookReference.Helpers.ps1` (456) are near or above the 500-line tier. Mitigation: new logic goes into new files; no file crosses 700 lines.
- Test isolation: shared `BeforeAll` values or memos could couple cases, and changed shard contents can surface an existing leak. Mitigation: only immutable shared values, content-keyed memos, a private copy for the one mutating case, the leak scan in the static stage, and one full confirmation pass.
- CI-only behavior: the lane job, the suffix exclusion in the shard step, the coverage merge, and the completeness check run only in CI, and lane files cannot run through the local launcher; a workflow error appears only on the pull-request run. The post-merge diagnose result also depends on runner speed. Mitigation: workflow-text tests in `PoshQcWorkflow.Tests.ps1`, a green pull-request run before merge as the `modified-workflow-needs-green-run` rule requires, a `diagnose -RunId` check against that run, and margin (target well below 60 s per file, not just below).
- Evidence: runtime claims in this note are estimates; a plan that copies them as results would record unverified figures, and the validation criterion cannot be evidenced in-branch. Mitigation: before-and-after per-file times from real runs under `evidence/regression-testing/`, the lane deviation under `evidence/other/`, and the post-merge diagnose output recorded by the orchestrator.

## Items for the Orchestrator to Confirm

- That `Invoke-TestCadence.ps1 diagnose` accepts the run id of a pull-request `CI` run (the entry script was not read).
- The current required contexts of ruleset 15241672 (read-only `gh api`).
- Whether a test pins `config/poshqc-shard-weights.json` against the set of test files (not found by search; not exhaustively checked).
- Whether a contract test pins equality of `scripts/powershell/PoshQC/` with `extensions/drm-harness/resources/powershell/PoshQC/` beyond the push-down resource tests.
- Local profile results for the four docs files and the epic-state guard before the plan fixes their task scope.

VERDICT: NOT FULLY FIXED

Evidence: `diagnose -Suite pester -RunId 52841640722` (newest green `CI` push run on `main`) exits 1 with `DIAGNOSTIC_LANE_IN_UNIT_RUN` for nine files and `DIAGNOSTIC_OUTLIER` for nine files, and `resolve` keeps `pester` at `CURRENT` with reason `DIAGNOSTIC_FAILED`. The causes are present in the tree: the `poshqc-shard` step passes no lane exclusion, `Get-TestCadenceTaggedLane` matches tag-like text, and the repeated-work patterns in section 3 are in the committed test helpers and docs modules.
