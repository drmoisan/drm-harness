# Division of the slow Pester files (issue #1376)

- Scope: the 16 files with a sampled maximum of 55 s or more in `evidence/other/ci-pester-timing.2027-01-02T17-00.md` ("the timing evidence").
- Target: each resulting file has a projected worst time of 40 s or less. The gate limit stays 60 s.
- Change type: test files, test helpers, and `config/poshqc-shard-weights.json`. No production file changes.
- Status of the projections: arithmetic from the timing evidence. No part was run. "Uniform" marks a projection that uses the average time of the cases below 1 s, because the evidence does not list those cases one by one.

## 1. Current State

### Measured by the orchestrator

- Local single-file times without/with coverage (Linux, unloaded): ProbeTable 13.0/46.2 s; Claude direct-planner 9.3/17.8 s; Codex direct-planner 8.7/17.8 s; UpdateLedger 20.0/30.0 s.
- Run 53320702602, Linux hook-suite job without coverage against the Windows shard with coverage: PlainForms 114.5/271.9 s; ProbeTable 26.7/160.9 s; direct-planner 18.0/84.1 s; MultipleMerge 5.6/56.5 s; Classification 6.2/50.2 s; all shared hook files 1029/2902 s.
- Cost is the number of executed PowerShell statements, times the coverage tracer (about 2 to 3.5), times the load of four workers on a 4-processor Windows runner. The tracer is Pester's compiled one and stays.
- The `Test-Json` hypothesis of the issue is false. `Test-Json` with a composed schema takes 0.4 to 1.3 ms. `Test-DocsArtifactText` of the ledger snapshot fixture takes 105 to 110 ms, of which the interpreted structural walk is 64.5 ms.
- `Invoke-TestCadence.ps1 diagnose` works on a full pull_request run (53319148863 and 53313629528 complete). It returns `DIAGNOSTIC_ARTIFACTS_UNAVAILABLE` for a docs-only run, where job `CI full run` is skipped (53313733661). `OUTLIERS_OK` can therefore be checked before the merge on the newest full PR run.
- Full run 53319148863 took 12 min 13 s. Run 53320702602 took 18 min 49 s with queueing; shard 2 took 9 min 9 s because of the 272 s PlainForms file.

### Verified by reading

- The epic-state isolation guard (`enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`) enumerates every `*.Tests.ps1` directly in `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks`. A new file is covered without a list edit.
  - AC-4: the closure is seeded only from `hooks/<name>.ps1` string literals **in the suite text**. The baseline mocks must stand in the outermost `BeforeAll` of the suite, directly or as `Register-EpicStateBaselineMock` statements. A statement moved to a helper is not seen.
  - AC-6: a suite that complies for a named seam must call `Invoke-EpicStateInterceptionProbe` from inside an `It`. **Each new file that registers the baseline mocks therefore needs its own probe case.**
- `test-name-uniqueness.Tests.ps1` compares sibling names inside one file. Equal names in two files are allowed.
- `Get-EpicMergeGateDirectPlannerRowObservation` is memoized, and evaluates a row that has no observation. The aggregate cases of a direct-planner part must read only the rows of that part, or they evaluate the other parts again.
- `Invoke-DocsInventoryCommand` calls `Context.ListFile` once per source root, in profile order (`DocsInventory.psm1` line 230). `ListFile` occurs at no other call site of that command. The test profile has the roots `src` and `config`, so one build makes two calls.

## 2. Approach

**Recommended: divide by cases or by generated rows, and share code through helpers.**

Rules for every division:

1. The source file keeps its name. Blocks move out; the remaining text is not reordered.
2. A new file keeps the `Describe` and `Context` names of its source, so that a moved case keeps its full name.
3. Shared setup code moves to a helper that source and new files dot-source in `BeforeAll`. Hook dot-sources, baseline mocks, and hook literals stay in each suite (AC-4).
4. Each new file repeats the source's `AfterAll` cleanup (module removal, function removal, `Reset-EpicStateProbeModuleBinding`).
5. Generated rows are selected by a rule that covers every row, never by a hand-written id list.

Rejected alternatives:

- Faster production code (schema walk, lexer): outside a test-only change, and the `Test-Json` premise is false.
- Fewer generated rows or a smaller token limit: loses cases or weakens assertions.
- A higher 60 s limit, or coverage off for these files: excluded by the issue and by the coverage policy.
- One process per shard: raises the total CI time.

## 3. Division per File

Seconds are for the slowest sampled run and include repeated setup. "Weight" is the interim shard weight in ms (section 7).

### 3.1 `claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` (271.9 s)

Prefix of each new name: `ux-write-boundary-command.PlainForms.`

| File | Rows of the loops | Arithmetic | Worst | Weight |
|---|---|---|---|---|
| source | `.claude` plain/store (864) + all other cases | 15.9 + 16.0 + 2.0 | 33.9 | 18900 |
| `ClaudePlain.Tests.ps1` | `.claude` plain/governed, plain/other (1728) | 31.9 + 1.5 | 33.4 | 18600 |
| `ClaudeExcludedGoverned.Tests.ps1` | `.claude` excluded/governed (907) | 34.1 + 1.5 | 35.6 | 19800 |
| `ClaudeExcludedOther.Tests.ps1` | `.claude` excluded/other (907) | 34.1 + 1.5 | 35.6 | 19800 |
| `ClaudeExcludedStore.Tests.ps1` | `.claude` excluded/store (907) | 34.1 + 1.5 | 35.6 | 19800 |
| `CodexGoverned.Tests.ps1` | `.codex` excluded/governed (907) + plain/governed (864) | 24.5 + 10.0 + 1.5 | 36.0 | 20100 |
| `CodexOther.Tests.ps1` | `.codex` excluded/other + plain/other (1771) | 24.5 + 10.0 + 1.5 | 36.0 | 20100 |
| `CodexStore.Tests.ps1` | `.codex` excluded/store + plain/store (1771) | 24.5 + 10.0 + 1.5 | 36.0 | 20100 |

- Eight files are the minimum: the loops take 253.9 s, and the source also keeps 17.9 s. Seven files would average 38.8 s before repeated setup.
- The setup of 1.5 s is an assumption. The source has 2.0 s for both copies.
- Risk: the `.codex` copy was faster than the `.claude` copy in the one run with case times. At the `.claude` rate a Codex part takes about 51.6 s: above the target, below the limit. Fallback: move the three `.codex` plain blocks to one further file (10.0 x 3, or 47.9 s at the `.claude` rate, which then needs two files).

### 3.2 `claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` (160.9 s)

Prefix: `ux-write-boundary-command.ProbeTable.`

| File | Rows | Arithmetic | Worst | Weight |
|---|---|---|---|---|
| source | none; all other cases | 17.1 + 2.1 | 19.2 | 17400 |
| `ClaudeGoverned.Tests.ps1` | `.claude` governed (1224) | 37.6 + 1.0 | 38.6 | 35000 |
| `ClaudeOther.Tests.ps1` | `.claude` other (1224) | 37.6 + 1.0 | 38.6 | 35000 |
| `CodexGoverned.Tests.ps1` | `.codex` governed (1224) | 33.3 + 1.0 | 34.3 | 31100 |
| `CodexOther.Tests.ps1` | `.codex` other (1224) | 33.3 + 1.0 | 34.3 | 31100 |

### 3.3 Partition design for 3.1 and 3.2

- New helper: `tests/scripts/claude-hooks/ux-write-boundary-command.LoopPartition.Helpers.ps1`. `ux-write-boundary-command.ProbeTable.Cases.ps1` stays unchanged, because `enforce-ux-write-boundary.Targets.Tests.ps1` of both surfaces also loads it.
- The helper holds:
  - one table of parts: `File`, `Table` (`probe` or `form`), `Copy`, `Set` (`plain`, `excluded`, or empty), `Path`, `Count`;
  - a selector that returns the rows with that `Set` whose `Id` ends with `.<Path>` (every generated id ends with the path label);
  - the two functions that evaluate rows, moved from the source files.
- Each loop case covers one part (copy, set, path) and asserts:
  1. the total count of the full table (2448, 2592, or 2721), as now;
  2. the uniqueness of all ids, as now;
  3. the count of its part (1224, 864, or 907);
  4. an empty list of differing ids, as now.
- One completeness case in each source file asserts, for each copy: the concatenated ids of all parts, sorted, equal the sorted generated ids, with no duplicate; every `File` of the table exists; and the text of that file names its own parts through the helper.
- A part file selects its parts by its own file name from the table. A file name that the table lacks throws.

### 3.4 `claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` (110.7 s)

Helper: `DocsLedgerCommands.UpdateLedger.Helpers.ps1` (the functions of lines 35 to 109). Prefix of new names: `DocsLedgerCommands.UpdateLedger.`

| File | Cases (source lines) | Arithmetic | Worst | Weight |
|---|---|---|---|---|
| source | `Describe` 1, cases 1 to 5 (125-230) | 27.4 + 3.3 | 30.7 | 19700 |
| `RemoveEntry.Tests.ps1` | `Describe` 1, cases 6 to 11 (232-374) | 26.2 + 3.3 | 29.5 | 18900 |
| `PinsAndDimensions.Tests.ps1` | `Describe` 2, cases 1 to 5 (386-525) | 24.1 + 3.3 | 27.4 | 17600 |
| `WriteCommit.Tests.ps1` | `Describe` 2, cases 6 to 10 (527-650) | 29.7 + 3.3 | 33.0 | 21200 |

Each file repeats the `Describe`-level `BeforeAll` of its block. Three files would take about 39.1 s each.

### 3.5 `claude-lib/docs/DocsPythonTokens.Tests.ps1` (95.9 s)

| File | Cases | Arithmetic | Worst | Weight |
|---|---|---|---|---|
| source | all except the limit case | 16.5 + 0.2 | 16.7 | 11200 |
| `DocsPythonTokens.LimitAccepted.Tests.ps1` | `accepts exactly 262,144 tokens (built in test code, below 1,048,576 bytes)` | 39.6 + 0.2 | 39.8 | 26600 |
| `DocsPythonTokens.LimitExceeded.Tests.ps1` | `reports PYTHON_TOKEN_LIMIT above 262,144 tokens (built in test code, below 1,048,576 bytes)` | 39.6 + 0.2 | 39.8 | 26600 |

- Assertions of the accepted case: `Diagnostics.Count` is 0; the count of `NAME` tokens is 262144.
- Assertions of the exceeded case: the text length is below 1048576; `Diagnostics.Count` is 1; `Code`, `Severity`, and `Blocking` as now.
- One lex cannot be divided, so the margin is 0.2 s in the slowest run. The equal share per lex is an assumption.
- Count the `NAME` tokens with a `foreach` statement in place of the `Where-Object` pipeline. The assertion is the same, and the accepted case gets cheaper.
- No helper is needed: each new file needs only the module import and the `AfterAll`.

### 3.6 `claude-lib/docs/DocsInventoryProperties.Tests.ps1` (86.2 s)

One build takes about 15.5 s (46.6 / 3). Setup of 23.7 s is the baseline build (15.5) plus imports (8.2). Helper: `DocsInventoryProperties.Helpers.ps1` (the functions of lines 41 to 98). Prefix: `DocsInventoryProperties.`

| File | Cases | Arithmetic | Worst | Weight |
|---|---|---|---|---|
| source | id, digest, culture, census | 23.7 + 1.3 + 1.2 + 2.6 + 0.2 | 29.0 | 18700 |
| `RepeatedBuild.Tests.ps1` | repeated build equals the baseline; element count above 100 | 23.7 + 15.5 | 39.2 | 25300 |
| `PermutationFirst.Tests.ps1` | iteration 0 equals the baseline | 23.7 + 15.5 | 39.2 | 25300 |
| `PermutationSecond.Tests.ps1` | iteration 1 equals the baseline | 23.7 + 15.5 | 39.2 | 25300 |
| `InputVariants.Tests.ps1` | marker, size bound, unclassifiable input (189-256); no baseline build | 8.2 + 7.0 + 2.2 + 1.4 | 18.8 | 12100 |

- Seed 102260 stays in both permutation files. The repeated build draws no number, so iteration 0 starts from a fresh generator.
- Iteration 1: create the generator, create the permuted context of iteration 0, call its `ListFile` with `src` and then `config`, and discard the results. Then create the context of iteration 1 with the same generator and build. The calls use the same function as a build, so the generator advances by the same number of draws.
- The second file also asserts that the two discarded listings are not in the order of the in-memory context. This shows that the replay ran.
- Two builds plus imports are the minimum for a comparison. The margin is 0.8 s.

### 3.7 `claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` (84.1 s)

The fixture has 303 entries. Helper: `tests/scripts/claude-hooks/RowPartition.Helpers.ps1` with `Select-TestRowPartition -Row -Part -PartCount` (row index modulo `PartCount`).

| File | Cases | Arithmetic (uniform) | Worst | Weight |
|---|---|---|---|---|
| source | part 1 of 3 (101 rows), its two aggregates, the two fixture cases, probe | 26.6 + 4.3 | 30.9 | 25500 |
| `enforce-epic-merge-gate-direct-planner.RowsPart2.Tests.ps1` | part 2 (101 rows), its two aggregates, probe | 26.6 + 4.3 | 30.9 | 25500 |
| `enforce-epic-merge-gate-direct-planner.RowsPart3.Tests.ps1` | part 3 (101 rows), its two aggregates, probe | 26.6 + 4.3 | 30.9 | 25500 |

- The aggregates `uses the git calls of the spec table for every row` and `makes no git call beyond the listing for orders 1 to 8` filter their entries by the same selector. The `BeGreaterThan 0` assertion holds in each part: the fixture starts with ten consecutive `T` rows.
- The modulo rule stays complete when a row is added. A case in the source asserts that parts 1 to 3 together hold every entry id exactly once.
- `EpicMergeGateDirectPlanner.Cases.Helpers.ps1` stays unchanged; `EpicMergeGateDirectPlanner.Observation.Tests.ps1` parses it.

### 3.8 `claude-hooks/hook-dependency-failure.Claude.Tests.ps1` (82.9 s)

Helper: `HookDependencyFailure.Claude.Helpers.ps1` (range selector, `Invoke-HookProcess`, `Initialize-HookDependencyState`, and the bodies of B1, B2, and B3 as functions). The ranges use the ordinal order of the hook leaf name, so every present or future hook is in exactly one.

| File | Hook range | Share (estimate) | Worst | Weight |
|---|---|---|---|---|
| source | below `enforce-orchestration` | 32% of 75.9 + 7.0 | 31.3 | 20800 |
| `hook-dependency-failure.Claude.LaterGates.Tests.ps1` | from `enforce-orchestration` to below `validate-` | 36% of 75.9 + 7.0 | 34.3 | 22900 |
| `hook-dependency-failure.Claude.Validators.Tests.ps1` | from `validate-` | 32% of 75.9 + 7.0 | 31.3 | 20800 |

- The shares come from the count of `Add-HookDependencyFailure` calls per registered hook plus two cases per registration. This is an approximation; discovery gives the exact counts. Move a range bound if a part has more than 43% of the cases (the 40 s point).
- Each file has in its `BeforeAll`: the `Register-EpicStateBaselineMock` statements (lines 44 to 73), and the `ReasonPrefix` entries of its own range only. The table is not duplicated, and the hook literals that seed the AC-4 closure stay in the suites.
- B4 becomes one case per file: the discovered hooks of the range equal the table keys of the file.
- The comment about literal scriptblocks (lines 156 and 157) applies to the moved code: do not use `[scriptblock]::Create`.

### 3.9 `codex-hooks/codex-pretooluse-transport.Tests.ps1` (71.8 s)

Helper: `CodexPreToolUseTransport.Helpers.ps1` (`ConvertTo-CodexPreToolPayload`, `Invoke-CodexHookProcess`).

| File | Cases (source lines) | Arithmetic | Worst | Weight |
|---|---|---|---|---|
| source | deny envelope, preimplementation gate, completion-consistency context | 13.9 + 0.5 | 14.4 | 10800 |
| `codex-pretooluse-transport.SafePayload.Tests.ps1` | safe payload, three rows (92-106) | 27.7 + 0.5 | 28.2 | 21200 |
| `codex-pretooluse-transport.PayloadShape.Tests.ps1` | unmapped patch, missing `session_id`, missing source, `tool_input` faults (108-152, 258-272) | 29.7 + 0.5 | 30.2 | 22700 |

The new files run hooks only as child processes, so they need no gate dot-source and no mock. Two files would put one at about 40 s.

### 3.10 `claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1` (70.3 s)

Helper: `EpicMergeGateReviewGuard.Helpers.ps1` (`Invoke-ReviewGuardRow`, `Get-ReviewGuardRow`).

| File | Cases | Arithmetic (uniform) | Worst | Weight |
|---|---|---|---|---|
| source | all except the two blocks below (194 cases) | 34.5 + 1.1 | 35.6 | 26500 |
| `enforce-epic-merge-gate.ReviewGuardDeny.Tests.ps1` | `RG-GATE-TOKEN-LEADS-EVERY-DENY` (141), `RG-<Name>` rows whose name starts with `nokey-` (54), probe | 34.9 + 1.1 | 36.0 | 26800 |

The source selects the rows with `-cnotlike 'nokey-*'`, and the new file with `-clike 'nokey-*'`, from the same function. The division is complete by construction.

### 3.11 `claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` (68.4 s)

Helper: `BlastRadius.HistoricalRuns.Helpers.ps1` (`Read-HistoricalRun`, `Get-PinnedEdge`).

| File | Cases | Arithmetic | Worst | Weight |
|---|---|---|---|---|
| source | BEFORE, AFTER, and mode cases | 33.4 + 3.6 | 37.0 | 22300 |
| `BlastRadius.HistoricalRuns.ToleranceZero.Tests.ps1` | `matches detection at tolerance 0`, three runs (95-117) | 31.5 + 3.6 | 35.1 | 21100 |

### 3.12 `claude-lib/docs/DocsValidation.Tests.ps1` (61.5 s)

Helper: `DocsValidation.Helpers.ps1` (the functions of lines 36 to 112).

| File | Cases | Arithmetic | Worst | Weight |
|---|---|---|---|---|
| source | `Describe` 1, profile and ledger layers | 24.5 + 1.8 | 26.3 | 17100 |
| `DocsValidation.MatrixAndComplete.Tests.ps1` | `Describe` 2, matrix and docs-complete layers (298-492) | 35.2 + 1.8 | 37.0 | 24100 |

### 3.13 `codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1` (60.8 s)

Helper: `CodexRoutingParity.Helpers.ps1` (the five functions of lines 44 to 172).

| File | Cases | Arithmetic (uniform over the 76 process cases) | Worst | Weight |
|---|---|---|---|---|
| source | topology cases, fallback case, frozen-row case | 34.3 + 0.2 | 34.5 | 31000 |
| `Resolve-CodexRouting.Parity.Deployment.Tests.ps1` | the three deployment blocks (33 process, 33 in-process, 3 entry) | 26.3 + 0.2 | 26.5 | 23900 |

The frozen-row case stays whole in the source. It reads both corpus files and asserts 43 and 33 rows.

### 3.14 `claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1` (60.4 s)

Helper: `EpicMergeGateDirect.Cases.Helpers.ps1` (the functions, reader fakes, and git mocks of lines 34 to 125). The gate dot-source and the baseline statements stay in each suite. The rows use `Select-TestRowPartition` with two parts.

| File | Cases | Arithmetic (uniform) | Worst | Weight |
|---|---|---|---|---|
| source | part 1 of 2 (118 rows) and all other cases | 25.7 + 4.7 + 4.4 | 34.8 | 26200 |
| `enforce-epic-merge-gate-direct.RowsPart2.Tests.ps1` | part 2 (118 rows), probe | 25.9 + 4.4 | 30.3 | 22800 |

The aggregate cases of the source probably cost more than the average case. They are below 1 s each, so the source stays below 40 s. A case in the source asserts that the two parts hold every entry exactly once.

### 3.15 `claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` (57.6 s)

| File | Cases | Arithmetic (uniform) | Worst | Weight |
|---|---|---|---|---|
| source | MM-01 to MM-06 denials of `MultipleRows` (76), probe | 34.2 + 3.1 | 37.3 | 30000 |
| `enforce-epic-merge-gate.SingleMerge.Tests.ps1` | `SafetyStopRows` (8), `SingleRows` (42), MM-09 (2), parallel checkpoint (2), probe | 20.9 + 3.1 | 24.0 | 19300 |

Helper: `EpicMergeGateMultipleMerge.Helpers.ps1` with `Invoke-MultipleMergeGate` and the shared command texts of lines 20 to 31. The Codex twin `enforce-epic-merge-gate-multiple-merge.Tests.ps1` holds the same texts; no test that compares the two files was found, and it needs no edit.

### 3.16 `claude-lib/docs/DocsScannerContract.Tests.ps1` (57.5 s)

Helper: `DocsScannerContract.Helpers.ps1` (the tables, fixture texts, and functions of lines 31 to 211).

| File | Cases | Arithmetic | Worst | Weight |
|---|---|---|---|---|
| source | everything else, and the oversize case for the three `dotnet-*` rows | 20.9 + 9.2 + 1.5 | 31.6 | 23800 |
| `DocsScannerContract.OversizeInput.Tests.ps1` | the oversize case for the three `typescript-*` rows, and the `extension-import` oversize case (272-283) | 18.6 + 7.3 + 1.5 | 27.4 | 20600 |

### 3.17 `claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1` (57.3 s)

Helper: `BlastRadiusScheduling.Helpers.ps1` (`Format-TestEdge`, `Format-TestTolerated`, `Invoke-SafetySchedule`, `Get-CostClassCount`).

| File | Cases | Arithmetic | Worst | Weight |
|---|---|---|---|---|
| source | everything else | 25.3 + 5.7 | 31.0 | 19000 |
| `BlastRadiusScheduling.HistoricalIdentity.Tests.ps1` | `reproduces the AFTER output of ...`, three runs in two modes (425-439) | 26.3 + 5.7 | 32.0 | 19600 |

## 4. Behavior Semantics

- Success: every old case runs, unchanged or as its stated replacement; every generated row is evaluated exactly once per copy; no file exceeds 60 s on the newest full PR run.
- Failure: a missing old case, an old assertion without a counterpart, a row in no part or in two parts, or a `DIAGNOSTIC_OUTLIER`.
- Order: parts are independent. No part reads an observation, module, or variable of another part.
- A part file is a full suite: it passes when it is the only `-TestPath`.

### Divided cases

| Old case | New cases |
|---|---|
| PlainForms `has no differing row among the plain rows` (2, one per copy) | 6: one per copy and path |
| PlainForms `has no differing row among the excluded rows` (2) | 6: one per copy and path |
| ProbeTable `has no differing row in the generated probe table` (2) | 4: one per copy and path |
| DocsPythonTokens limit case (1) | 2: accepted, exceeded |
| DocsInventoryProperties permutation case (1) | 3: repeated build, iteration 0, iteration 1 |
| direct-planner git-call aggregate (1) and listing aggregate (1) | 3 each: same name, one per part |
| hook-dependency-failure B4 (1) | 3: same name, one per range |

Additional cases with no old counterpart: one probe in each new file of 3.7, 3.8, 3.10, 3.14, and 3.15; one completeness case in the sources of 3.1, 3.2, 3.7, and 3.14; direct tests of the selector functions, if added.

### Inventory comparison

1. Before: run `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the 16 files>` on the base commit. Take (file, full expanded case name, result) from the JUnit report.
2. After: run the same command with the 16 files and all new files.
3. Remove from both lists the cases of the two lists above.
4. The remaining names, compared as a multiset without the file column, must be equal. Every result must be `passed`.
5. Each old divided case must have exactly its stated new cases in the after list.
6. Every other name that is only in the after list must be in the list of additional cases.

Keep the names with multiplicity: a `Describe -ForEach` over the copies can repeat a name.

## 5. Requirements Mapping

| Requirement | Design element |
|---|---|
| Each file at 60 s or less; `OUTLIERS_OK` | Section 3, target 40 s; check with `diagnose` on the newest full PR run |
| Same cases and results | Section 4, inventory comparison |
| No row lost | Completeness cases (3.3, 3.7, 3.14); complementary filters (3.8, 3.10) |
| Limit not raised | `config/test-execution-policy.json` unchanged |
| Two smaller defects named in the issue (`compare -Format evidence`, the `PowerShell CI` bullet) | Not examined; outside this research and outside a test-only change |

### Files that name the divided files

Searched: `tests/`, `scripts/`, `config/`, `.claude/`, `.agents/`, `.codex/`, `.github/`, `extensions/`. The hidden directories were searched with an explicit path.

| File | Edit |
|---|---|
| `config/poshqc-shard-weights.json` | Yes, section 7 |
| `DocsInventoryProperties.Tests.ps1` lines 309-311 (comment that places `PYTHON_TOKEN_LIMIT` in `DocsPythonTokens.Tests.ps1`) | Yes, name the new file |
| `DocsPythonTokens.Tests.ps1` description (names the token limit) | Yes |
| Comments in both `*.Cases.Helpers.ps1` merge-gate helpers, `epic-invocation-nesting-depth`, `validate-feature-review-coverage.ThresholdsGuard`, `enforce-completion-consistency-edit-target` (Codex), `DocsValidation.Properties`, `DocsPythonTokens.NameWhitespacePosition` | No: the source files keep their names |
| Blast-radius fixtures `followups-2026-09-27.json`, `harness-learnings-2026-11-09.json` | No: recorded data |
| `config/file-size-baseline.json`, `config/poshqc-leak-allowlist.json` | No entry |
| `ux-write-boundary.Parity.Tests.ps1` | No: it pins three other test paths |
| `.claude`, `.agents`, `.codex` | No: the hits are hook files and the `*-direct*.Parity.Tests.ps1` suites, which do not change |

### Conflict risk with parallel items

- Merge-gate cases: 3.7, 3.10, 3.14, 3.15. New fixture rows are absorbed by the modulo rule. New rows in `EpicMergeGateReview.Cases.Helpers.ps1` are absorbed by the name filter.
- Docs analyzer tests: 3.5, 3.6, 3.16. The highest risk is 3.16, because its fixture texts move to a helper.
- `config/poshqc-shard-weights.json`: any item that refreshes weights.

Rebase before the final inventory run, and take the "before" list from the merge base.

## 6. Testing Implications

- After each division: run the affected files and compare the inventory. Run `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` after each new hook suite, and `test-name-uniqueness.Tests.ps1` after each new file.
- Prove each completeness case once by a temporary change that must fail: remove one part from the table, and assign one path to two parts.
- For 3.8, run each part alone: the bodies of B1 to B3 then run in helper functions, and their mocks must still apply.
- Local runs cannot show the Windows time. The only valid evidence for the limit is `diagnose` on a full PR run.

## 7. Shard Weights

- A file without an entry weighs the median of all listed values (`Get-PoshQCShardTestFileWeight`, case SW02). A wrong or missing weight affects the time only; the completeness and test-count checks still prove that each file runs once.
- PlainForms, ProbeTable, and MultipleMerge have no entry now, so the largest file (271.9 s) is planned as a median file. This is consistent with the 9 min 9 s shard.
- Without new entries, every part would weigh the median, and the 13 sources with an entry would keep values up to 160439 for parts of 11 to 37 s.
- **Decision:** add the interim values of section 3 for the 16 sources and all new files. Each value is the projected worst time, times the median of the source, divided by the maximum of the source.
- Keep the values of all unchanged files. Sort the keys as now.
- These values are not measured medians, so they differ from the README rule. Record this in the plan. Replace them with the values of the first full PR run, and with medians at the next regular refresh.
- The repeated setup adds about 150 s of test time in total over all workers; the three extra baseline builds of 3.6 are about half of it. The removed 272 s file is expected to shorten the slowest shard. Not measured.

## Numeric Derivation Evidence

These are the only counts proposed for an acceptance criterion. The case counts, file counts, and shares in section 3 are planning values and need the discovery output first.

### Claim 1: the probe table has 2448 rows, 1224 per path

- **Complete Family:** every row that `Get-UxBoundaryProbeRow` returns.
- **Exhaustive Search Scope:** all functions of `ux-write-boundary-command.ProbeTable.Cases.ps1`, lines 17 to 220.
- **Inclusion Rules:** each wrapper with each write and read command and each path.
- **Exclusion Rules:** form rows; the command `read-grep-case`, which only the form rows use.
- **Primary Search Strategy or Query Expression:** read the generator loop (lines 215 to 219) and count the entries of each factor list.
- **Primary Member Set:** {72 wrappers} x {9 write commands, 8 read commands} x {governed, other}.
- **Primary Count:** 72 x 17 x 2 = 2448; 72 x 17 = 1224 per path.
- **Cross-check Search Strategy or Query Expression:** the executed assertions of `ProbeTable.Tests.ps1` lines 92 and 93, which CI runs for both copies.
- **Cross-check Member Set:** the unique ids `<wrapper>.<command>.<path>`, described there as 72 wrappers, 17 commands, and 2 paths.
- **Cross-check Count:** 2448 rows and 2448 unique ids.
- **Member-set Comparison:** equal factors and equal product. The path is the last factor of every id, so the two path sets are disjoint and equal in size.

### Claim 2: the plain form rows are 2592, 864 per path

- **Complete Family:** every row of `Get-UxBoundaryProbeFormRow` with `Set` equal to `plain`.
- **Exhaustive Search Scope:** lines 17 to 52, 222 to 268, and 321 to 334 of the same file.
- **Inclusion Rules:** each plain wrapper with each command and each path.
- **Exclusion Rules:** excluded rows.
- **Primary Search Strategy or Query Expression:** count the kept labels and the form table entries, the commands, and the paths in the source text.
- **Primary Member Set:** {23 kept + 25 form wrappers} x {17 commands + `read-grep-case`} x {governed, other, store}.
- **Primary Count:** 48 x 18 x 3 = 2592; 48 x 18 = 864 per path.
- **Cross-check Search Strategy or Query Expression:** the executed assertion of `PlainForms.Tests.ps1` line 289.
- **Cross-check Member Set:** 48 wrappers, 18 commands, and 3 paths, as its message states.
- **Cross-check Count:** 2592.
- **Member-set Comparison:** equal factors and equal product.

### Claim 3: the excluded form rows are 2721, 907 per path

- **Complete Family:** every row of `Get-UxBoundaryProbeFormRow` with `Set` equal to `excluded`.
- **Exhaustive Search Scope:** lines 270 to 307 and 335 to 356 of the same file.
- **Inclusion Rules:** positions before and around with each command, and one beside row, for each path.
- **Exclusion Rules:** the around position of a fragment with `Once`.
- **Primary Search Strategy or Query Expression:** count the fragments and the `Once` keys, then follow the loop.
- **Primary Member Set:** for each path: {25 before + 24 around} x {18 commands} + {25 beside}.
- **Primary Count:** 49 x 18 + 25 = 907 per path; 907 x 3 = 2721.
- **Cross-check Search Strategy or Query Expression:** the executed assertion of `PlainForms.Tests.ps1` line 306.
- **Cross-check Member Set:** 25 fragments before and around 18 commands and beside a redirection with 3 paths, without the around row of the unterminated span.
- **Cross-check Count:** 2721.
- **Member-set Comparison:** equal. The path loop encloses all three positions, so each path has the same 907 members.

## Pre-Mortem

- **Review checklists:** a reviewer can report lost or weakened cases, or copied setup code. Mitigation: commit the before and after inventories with the mapping of section 4, and use the helpers of section 3.
- **Coverage:** a division can lose a production line that only one case reached. Mitigation: no production file changes and no coverage setting changes; compare the merged line coverage of the full run with the baseline.
- **Mirror parity:** not applicable, because no file with a bundle or runtime copy changes; test files, test helpers, and the shard weights are not mirrored.
- **File size:** a helper or a part can pass the 800-line limit. Mitigation: the largest source (UpdateLedger) has 651 lines and shrinks, and no planned helper exceeds the 388 lines of the existing case helper; check each new file with the repository size check.
- **Test isolation:** a new hook suite can fail AC-4 or AC-6, leave functions or modules behind, or rely on a module that another part loaded. Mitigation: keep the baseline statements, the hook literals, and a probe case in each suite, repeat the `AfterAll`, and run each new file alone.
- **CI-only behavior:** a part can exceed 40 s or 60 s only on the loaded Windows runner. The smallest margins are the two token-limit files (0.2 s) and the three inventory build files (0.8 s) against the target. The added hook suites also add rows to the isolation discovery suite, which has a maximum of 46.4 s. Mitigation: run `diagnose` on the newest full PR run before the merge, and use the fallback of 3.1 if needed.
- **Evidence:** a docs-only run gives no timing artifacts, and a local run does not prove the limit. Mitigation: use a full pull_request run, record its id, and write the results under `evidence/` of this feature folder.

## Facts Not Verified

- No part was run. Every projected time is arithmetic from one slowest run per file.
- The times of single cases below 1 s are not in the evidence. This affects 3.7, 3.8, 3.10, 3.13, 3.14, and 3.15.
- The edge rows per hook in 3.8 are estimated, not discovered.
- The order assertion on the discarded listings in 3.6 was not run. If the seed gives an unchanged order for one root, assert it for the other root or for the pair.
- The result of each existing count assertion in a CI run was not read; the assertions were read in the test files.
- The setup of a single-copy file in 3.1 and 3.2 is assumed.
- The added time of the isolation discovery suite for the new hook suites was not measured.
- The median of the values in `config/poshqc-shard-weights.json` was not computed.
