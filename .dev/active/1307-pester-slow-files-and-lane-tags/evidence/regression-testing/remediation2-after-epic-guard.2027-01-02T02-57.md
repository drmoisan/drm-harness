Timestamp: 2027-01-02T02-57
Command: SCRATCH/c2/issue-1307-after.sh (snapshots with the merge-base helpers once and the corrected helpers twice, comparison, Array.Sort runs); SCRATCH/c2/issue-1307-audit.sh (35556 output lines per tree, seed 1307, merge base 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1 and the branch); SCRATCH/rem/issue-1307-snap-br.ps1 per tree
EXIT_CODE: 0
Output Summary: with the corrected helpers, 456 committed and 2811 generated suites give 0 differences from the merge base. The audit of every rewritten function found no further difference, and no row is open. No file was changed in this task.

### Snapshot after the correction

| Snapshot | Suites | Output lines | Exceptions | SHA-256 |
|---|---|---|---|---|
| Merge base, committed | 456 | 25866 | 0 | `fcc72d76b19147b2982c8a154382e663770c391e8a38f29cc842050818c706ce` |
| Corrected, committed, runs 1 and 2 | 456 | 25866 | 0 | `fcc72d76b19147b2982c8a154382e663770c391e8a38f29cc842050818c706ce` |
| Merge base, generated | 2811 | 172265 | 0 | `2a7a2ce5214271169e0e0c0868e1dd7b155734fdf0cba9cae8efd045390fe651` |
| Corrected, generated, runs 1 and 2 | 2811 | 172265 | 0 | `2a7a2ce5214271169e0e0c0868e1dd7b155734fdf0cba9cae8efd045390fe651` |

Differences: committed 0, generated 0. The inputs are those of `remediation2-before-epic-guard`. The committed value differs from that artifact because [P1-T1] changed two of the 456 suites; both sides were run again on the changed suites.

### Execution of each Array.Sort call with unsorted input

| Call | Input | Output |
|---|---|---|
| `Get-EpicStateIsolationOrderedCommand` | commands D, B, A, C | A, B, C, D |
| `Get-EpicStateDiscoveredSuite` (one array and a comparer) | b, a, B, _ | B, _, a, b (ordinal) |
| `ConvertTo-DiscoveryCanonicalFragment` in `DiscoveryEncoding.psm1` (one array and a comparer) | keys b, a, _, B2 | B2, _, a, b (ordinal) |
| `Get-OverlappingPathPair` in `BlastRadiusConflict.psm1` (one array) | b, a, C | a, b, C |

### Audit

The file list is `git diff --name-only origin/main...HEAD`, limited to PowerShell files that are not `*.Tests.ps1` suites: 35 files, which are 22 sources and 13 byte-identical copies of them (compared by SHA-256).

Questions: Q1, does a one-item or empty result change shape. Q2, does a null property enter a list. Q3, does tree order replace source order. Q4, does a comparer differ in letter case or culture. Q5, does a converted copy replace the array. "Snapshot" means the 3267 suites above, and "audit run" the 35556 lines below.

| File and function | Q1 | Q2 | Q3 | Q4 | Q5 | Checked by |
|---|---|---|---|---|---|---|
| `EpicStateIsolation.Helpers.ps1`: `Get-EpicStateIsolationOrderedCommand` | no, one array object for 0, 1, and more | no | corrected (CR-8) | no comparer | corrected (CR-8) | snapshot, BC-ORDERED-COMMAND |
| `Get-EpicStateIsolationOutermostBlock` | no, enumerated by the caller | no, a block without a script block is skipped as before | corrected through the sort | no | no | snapshot, BC-TRAP-ORDER |
| `Get-EpicStateIsolationDirectCommand` | no, the caller uses `@()` | no | the caller sorts | no | no | snapshot |
| `Test-EpicStateIsolationModulePathNode` | no, the filter runs on an array and its count is read | no | result is a Boolean | `-cmatch` equals `[regex]::IsMatch` | no | snapshot |
| `Get-EpicStateIsolationPairFinding` | no, 0 and 1 findings are emitted, more are made unique as before | no, a Mock without a name is left out and never matched a seam | first Mock and Import come from the sorted list | name lookup is invariant and ignores case, as `-eq` | no | snapshot, BC-END-BEFORE-BEGIN |
| `Get-EpicStateIsolationStringConstant`, `...BoundConstant`, `...HelperSeam` | no | no | FindAll order, as before | no | no | snapshot |
| `Get-EpicStateIsolationFinding` | no | no | block order comes from the sort | key is ordinal, so the letter case of a requirement is kept | no | snapshot with a recased requirement |
| `EpicStateIsolation.BlockContext.Helpers.ps1`: `Get-EpicStateIsolationBlockContext` (new) | no, `@()` around the records | no | corrected through the sort | as the Mock lookup above | no | snapshot |
| `EpicStateIsolation.HookReference.Helpers.ps1`: `Get-EpicStateIsolationLoadExpression` | no | corrected (CR-10); `elements[0]`, `Right`, and parameter values are never null or are tested | FindAll order, as before | no | no | snapshot, F-3 |
| `...StringNode`, `...JoinPathCommand`, `...VariableNode` | no, enumerated | no | FindAll order | name compared as `-eq` | no | snapshot |
| `...HookLiteralName`, `...HookLiteral`, `...HookReference` test, `...HookDotSource` | no | no | the first match in list order, lists are sorted | no | no | snapshot |
| `...BindingTable`, `...VariableBinding` | no, a missing key gives nothing | null pairs of an empty hashtable are removed | assignments, then pairs, as before | keys are lower case on both sides | no | snapshot |
| `...HooksRootText`, `...HooksRootBinding` | no | no, null is stored and read as absent | first bound text, as before | no | no | snapshot |
| `...StringRecord`, `...JoinPathRecord`, `...RecordMap`, `Get-EpicStateIsolationHookReference` | no | no, a missing holder is skipped | strings before Join-Path commands, as before | record key is ordinal, as before | `List.AddRange` appends the records, no replacement | snapshot |
| `EpicStateIsolation.SyntaxIndex.Helpers.ps1`: all functions (new) | no, each returns one array object, empty for no node | no | FindAll order, documented | `Command:<name>` is invariant and ignores case | `Where` reads a typed copy and returns the same nodes | snapshot, SIX cases |
| `EpicStateIsolation.Discovery.Helpers.ps1`: reader, library, parse, literal, closure, census, process-spawning, and variable-load functions | no | null text is recorded as absent | breadth first, as before | paths ignore case when marked, as the ordered table did; texts and keys are ordinal | no | snapshot |
| `EpicStateIsolation.Compliance.Helpers.ps1`: form, state, compliance, probe, and report functions | no | no | census order | seams as before | no | snapshot |
| `HookDependencyGraph.Helpers.ps1`: `Get-HookScriptEdge`, `Find-HookScriptEdge`, visitor, `Get-HookGraphCachedReader`, `Test-HookGraphStopPreference` | no, the memo holds an array and emits its items | no | the visitor and FindAll use the same order | memo key is ordinal | no | audit run, 412 scripts twice and 2500 generated texts |
| `HookImportFailureExemptions.Helpers.ps1`: `Get-HookScopedImportFailureHandler` | no | no | as before | the early test uses the same case rule as the later one | no | audit run, 412 scripts and 2500 texts |
| `EpicMergeGateDirectPlanner.Cases.Helpers.ps1` (R20): `Invoke-...Case`, `Get-...RowObservation`, `Get-...GhCallFinding` | no, `[string[]]` copies also for one and no call | no, an evaluation that throws records nothing | call order of the list | row id is ordinal | the clone is intended, so a later row cannot change it | reading, and the suites in the final run |
| `DocsSchema.psm1`: `Test-DocsSchemaSelfReference`, `Update-DocsSchemaRef`, `Get-DocsSchemaSetDigest`, `Get-DocsComposedSchemaSet` | no | null values are skipped as before | key order as before | ordinal digest | the shared result is documented | audit run, 501 sets, each composed twice, and 300 self-reference trees |
| `DocsPythonTokens.psm1`: `Get-DocsPythonToken` | no | no | source order | `-ccontains`, as before | no | audit run, 4011 texts with the token limit and the window move |
| `DiscoveryEncoding.psm1`: `ConvertTo-DiscoveryJsonString`, `ConvertTo-DiscoveryCanonicalFragment` | no, every branch returns one string or throws | null gives `null` | dictionary keys are sorted | ordinal, as before | no | audit run, 6006 values |
| `BlastRadiusConflict.psm1`: `Test-MergeablePath`, `Get-MergeablePathVerdict` | no, count is part of the key | no | pattern order is part of the key | ordinal key | no | audit run, 3000 calls with repeats; blast-radius snapshot |
| `BlastRadiusSpeedFirst.psm1`: `Test-SpeedFirstModuleReadOnly` | no | a null path is resolved as before | path order | `-cnotcontains`, as before | no | blast-radius snapshot, SMR cases |
| `TestCadenceDiagnostic.psm1`: `Get-TestCadenceTagConstant`, `Get-TestCadencePesterTag`, `Get-TestCadenceTaggedLane` | no, 0, 1, and 2 tags give a string array of that length | null children are skipped | tag order does not matter | tags ignore case, as before | no | run with 8 forms. Intended change of the spec: tag-like text in strings, comments, and data is no longer a tag |
| `PoshQC.Lane.psm1`: `Select-PoshQCLaneIncludedTestFile`, `New-PoshQCLaneManifest`, `Test-PoshQCLaneCompleteness` (new) | no, one file gives a list of one; no file throws | no | input order | suffixes ignore case, paths are ordinal as in the shard check | no | run with one, none, and empty input |
| `PoshQC.Testing.psm1`: `Invoke-PoshQCTest`, `PoshQC.psm1`, `PoshQC.psd1` | no | null entries are filtered before the lane selection | enumeration order | as above | no | reading, TLI cases |
| `PreToolUseDispatch.ParityCorpus.Claude.ps1`, `.Codex.ps1`, `stdin-exit-hook.ps1` | comment text only | - | - | - | - | diff |

### Audit run

| Output | Merge base | Branch |
|---|---|---|
| Lines | 35556 | 35556 |
| Errors, compared by message | 542 | 542 |
| SHA-256 | `c1d7714921a15c0d430445b1dd269d951be876a422662922a747fce7a90c365f` | equal |
| Blast-radius snapshot: 1055 lines, 325 edges, 79 tolerated overlaps, 607 detections | `e8e434526f9875be5d7a814c956609848d3fdb5ae5db3a8bceaedca57509c4ff` | equal |

### Observation outside this branch

The form `[Array]::Sort($keys, $items, [System.StringComparer]::Ordinal)` with a `[string[]]` and an `[object[]]` has the same cause: a run with the keys b, a, c gives sorted keys and unchanged items. `origin/main` uses it in `DocsAnalyzerArchitecture.psm1`, `DocsAnalyzerConfigFiles.psm1`, `DocsAnalyzerPythonApi.psm1`, `DocsAnalyzerPythonCli.psm1`, `DocsAnalyzerPythonHttp.psm1`, and `DocsAnalyzerRegistry.psm1`. This branch does not change these files, and the plan does not include them, so they are left and reported to the orchestrator.
