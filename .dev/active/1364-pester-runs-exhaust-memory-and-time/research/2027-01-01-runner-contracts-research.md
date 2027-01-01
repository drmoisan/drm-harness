# Runner Contracts Research (Issue #1364)

- Issue: #1364
- Branch: `bug/pester-runs-exhaust-memory-and-time-1364`
- Method: static reading only. No test, script, or measurement was run for this document. Timings are quoted from `evidence/baseline/measurements-before.2027-01-01T15-24.md`.
- Items marked **[unverified]** were not confirmed by a file in the repository or by the installed Pester source.

Planned changes, with the letters used below:

- (a) no coverage in scoped runs by default
- (b) more batches than workers, each batch a new process
- (c) a fast JaCoCo writer that replaces Pester's `Get-JaCoCoReportXml` during a run
- (d) memory in the admission decision
- (e) a duration limit and a progress limit
- (f) a message for a selection far larger than needed

## Recommended Approach

1. Add `[switch] $Coverage` to `Invoke-PoshQCParallelTest` and `[switch] $DisableCoverage` to `Invoke-PoshQCTest`. Full runs always collect coverage. A scoped run without `-Coverage` adds `-DisableCoverage` to each shard command.
2. Every scoped run deletes the two merged coverage files before it starts a worker. A run without coverage writes only the merged JUnit report.
3. Put batch scheduling, both limits, and the selection message in the runner. Put the memory check in the launcher's admission step.
4. Define "coverage mode" once, in `### Scoped Pester runs`: for the `pester` suite it means adding `-Coverage`. The contract text that already says "in coverage mode" then needs no change.
5. Leave `Invoke-PoshQCTest` with coverage on by default, and keep the settings file at `Enabled = $true`.

## 1. Coverage Consumers

### Steps that run scoped Pester

| Step | Source | Needs coverage |
|---|---|---|
| Task check | `atomic-plan-contract/SKILL.md` `## Test Cadence (Mandatory)`: "measures no coverage" | No |
| Phase gate | same section: "The phase gate measures no coverage" | No |
| Sync check, regenerate path | same section, phase-gate form; `orchestrate/SKILL.md`, regenerate path | No |
| T4 scoped pass | same skill, `### Runtime Tiers`: "measures no coverage" | No |
| Fail-before proof, consumer-suite check | `test-execution-policy/SKILL.md` `### Scoped Pester runs` | No; no text asks for it |
| **Remediation gate** | same section: "run in coverage mode for each changed language"; `powershell-qa-gate/SKILL.md` line 28; `remediation-handoff-atomic-planner/SKILL.md` | **Yes** |
| **T6 selection run** | `### Runtime Tiers`: "the selection of changed code in coverage mode" | **Yes** |
| **Reviewer re-run** | `feature-review-workflow/SKILL.md` (line 123 in `.agents`, line 126 in `.claude`): re-run over the test selection, "with `-TestPath` for Pester", when a report is absent or stale | **Yes**; this is a third consumer beyond the two already known |

### Code that reads the local merged report

| Reader | Behavior when the report is absent |
|---|---|
| `.claude/hooks/validate-feature-review-coverage.ps1` and `-freshness.ps1`, with Codex twins | Item worktree: blocks with an "absent" reason. Session root: null percentage, so only the audit verdict is checked |
| `Invoke-TestCadence.ps1` (local head result) | Returns `$null` when either the JUnit or the coverage file is absent |
| `Invoke-PoshQCParallelMerge` | Returns 1, "wrote no Coverage output", if any shard lacks a report. Must change for (a) |
| `Invoke-PoshQCTest` (`CopyCoverage`, vendored report) | Skipped when coverage is off. No change needed |

### How a step asks for coverage

- Launcher form: `run-test-suite.sh pester -TestPath <files> -Coverage`.
- `Invoke-PesterSuite.ps1` needs no change. `ConvertTo-PesterSuiteParameter` accepts any declared parameter name, and a key without a value becomes `$true`.
- `-Coverage` must not be followed by a file name. The next word would become its value, and binding a string to a switch fails. Documented order: paths first, `-Coverage` last.
- Admission cost is unaffected. `Get-TestExecutionPesterFileCount` ends the `-TestPath` values at any `-Word`.
- `Get-TestSuiteRunScope` still returns `selection`.
- An older PoshQC copy does not declare `-Coverage`, so the word becomes a `-TestPath` value. `Resolve-PoshQCParallelTestFile` ignores absent paths, and that older runner always collects coverage. The mixed state is therefore harmless.

### How the review hooks judge an old report today

`Get-FeatureReviewCoverageReportScope` returns `selection` only when the report's write time lies inside the newest record's window. After a scoped run without coverage, the window is new and the older report lies outside it, so the report is graded as `full`:

- An old selection report can wrongly fail the repository floor.
- An old full report passes if it meets the floor and is newer than the last PowerShell commit.
- In the session root no freshness check runs, so the age of a report is never checked.

**Recommendation: remove.** Every scoped run deletes `artifacts/pester/powershell-coverage.xml` and `powershell-coverage.koverage.xml` after the selection resolves and before the first worker starts. This also covers a `-Coverage` run that fails, which today leaves an older report in place.

- An absent report is never a pass in an item worktree: the hook blocks and names the file. No hook change is needed.
- Remaining limit: in the session root, an absent report leaves only the audit verdict. That is existing behavior.
- Consequence: a scoped run after the final full run removes its report. Final-QC figures must be recorded first. After a main sync that brings PowerShell commits, the old report would be stale anyway.
- Full runs keep today's behavior, so PR09's exact removal count holds for this change.

Rejected: keeping the report and adding a coverage field to the run-scope record. It changes a record pinned to exactly six keys, the launcher, and both hook families.

## 2. Files and Copies

### PoshQC

| File under `scripts/powershell/PoshQC/` | Change |
|---|---|
| `PoshQC.Parallel.psm1` (543 lines) | `-Coverage`, batches, limits, message, merge without coverage |
| `PoshQC.Testing.psm1` (567 lines) | `-DisableCoverage`; install and restore the fast writer |
| New module, for example `PoshQC.JaCoCo.psm1` | Fast writer |
| `PoshQC.psm1` | Add the module to the sub-module list |
| `PoshQC.psd1` | Only if a function becomes public |
| `README.md` | Local concurrent and scoped run sections |

- Bundle copies are in `extensions/drm-harness/resources/powershell/PoshQC/`. They are copied by hand and checked by `tests/scripts/dev_tools/test_poshqc_bundled_parity.py`. Add a new module to its `POSHQC_PARITY_PATHS`.
- PoshQC is not in either `core.json` pack manifest.
- Do not change `settings/pester.runsettings.psd1`. RS01, RS02, and RS04 require `Enabled` to be true. The temporary `$false` edit must be reverted before any full run.

### Launcher and helpers

| Files | Copies | Needed for |
|---|---|---|
| `Invoke-TestSuite.ps1` | source `.agents/skills/test-execution-policy/scripts/`; generated `.claude/skills/...`; two bundles | (d) only |
| `Invoke-PesterSuite.ps1` | same four | none |
| `test-execution-policy.ps1`, `test-execution-lock-decision.ps1`, `test-execution-lock.ps1` | `.claude/hooks`, `.codex/hooks`, two bundles | (d) only |
| `config/test-execution-policy.json` | one; not pushed down | (d), if a value differs from the default |

Policy schema: `Test-TestExecutionPolicyDocument` rejects unknown top-level keys only. A new key under `machineLock`, with a default and a range check, is accepted by older copies.

### Skills and agents

| Text | Source to edit | Change |
|---|---|---|
| `test-execution-policy` | `.agents` copy; `.claude` is generated | `### Scoped Pester runs`, and the configuration and lock sections for (d) |
| `powershell-qa-gate` | `.claude` and `.agents` are both edited directly | Line 28: `-TestPath` with `-Coverage` |
| `feature-review-workflow` | `.claude` and `.agents` are both edited directly | The re-run sentence: `-TestPath` with `-Coverage` |
| `atomic-plan-contract`, `execution-environment`, `remediation-handoff-atomic-planner`, agents | none | No change; they say "coverage mode" or need no coverage |

After editing, run `scripts/harness-generation/Invoke-HarnessGeneration.ps1`. It renders the generated `.claude` copies and the `claude-customizations` bundle. Copy the `codex-and-agents-customizations` bundle and the `.codex/hooks` twins by hand.

Pack manifests change only if a new launcher or hook file is added. The recommended approach adds none. User-facing changes are also recorded in `extensions/drm-harness/CHANGELOG.md`.

### Process-reduction ledger

**No new entry appears to be needed.** The contract already says that the affected steps measure no coverage, so no required evidence is removed, provided the three coverage steps ask for it. The final decision belongs to the owner or reviewer.

Existing records must still be updated. `.dev/engineering/process-reductions/README.md` `## Revert Order` requires an edit inside a recorded region to update that record in the same commit, with the `reduction: NNNN` token in the subject.

- `patches/0014-targeted-test-cadence.patch` records the `### Scoped Pester runs` paragraph, the QA-gate line, and hunks of `Invoke-TestSuite.ps1`. Changing either text means regenerating the hunk so that both images carry the edit, for every copy in the patch.
- The review re-run sentence is in files that 0001, 0006, 0009, 0014, and 0018 record. Check each region.
- For (d), put the launcher's new seam next to `GetProcessorCount`, not after `WriteRunScope`. The latter is 0014 hunk context.
- `ProcessReductionChain.Ledger.Tests.ps1` fails when a block or hunk no longer applies. A block's `Current` must occur exactly once.

If a reviewer does require an entry, the next free number is 0021. It needs the sections Summary, Reason and Evidence, Files Changed, Prior Text or Stored Patch, Revert Steps with six labels, and Revert Signals, plus an index row.

## 3. Tests That Pin Today's Behavior

### Affected

| Test | Pins | (a) | (b) | (c) | (d) | (e) |
|---|---|---|---|---|---|---|
| `PoshQC.ParallelRunner.Tests.ps1` PR01 | shard text ends `-DisableKoverageCopy`; 2 starts for 2 workers | no, if full runs add no word | yes, if batches differ from workers | no | no | wait seam |
| PR02 to PR06 | merged files, completeness, no merge on failure | no (full runs) | only if batch count differs | no | no | wait seam |
| PR07 | starts equal `WorkerCount` | no | **yes** | no | no | wait seam |
| PR08 | exact summary line; clock queue holds exactly two values | no | only if batch count differs | no | no | **yes, if the limit reads `Clock`** |
| PR09 | default seams; fake process has only `Id`, `ExitCode`, `WaitForExit()`; exact file-operation counts | no | **yes** | no | no | **yes** |
| `PoshQC.ParallelScoped.Tests.ps1` PS01, PS02 | shard text | no, if the word is added only on request | no | no | no | no |
| PS03, PS04, PS07, PS08 | start counts; a full run never calls `ResolveTestFile` | **yes**, where a scoped case expects merged coverage | **yes**, by batch rule | no | no | wait seam |
| `PoshQC.TestingSeamDefaults.Tests.ps1` default `InvokePester` | runs the seam's source text with a stub `Invoke-Pester` and a minimal config | no | no | **yes**: the override must tolerate this | no | no |
| `test-execution-admission.Tests.ps1` ADM-RUN-FIELDS, ADM-TICKET-FIELDS | exact ordered record keys | no | no | no | **yes, if a field is added** | no |
| `Invoke-TestSuite.Tests.ps1` run-record case | exact record keys | no | no | no | **yes, if a field is added** | no |
| `test-execution-admission.Tests.ps1` ADM-SEAM-COMPLETE | exact file-seam names | no | no | no | yes, if memory joins that table | no |
| `test-execution-admission.Tests.ps1` COMPAT-SIGNATURES | parameter lists | no | no | no | check before changing a signature | no |

"Wait seam" means that the test keeps its assertion but must inject the new polling seam.

### Expected to stay green

- `test-execution-admission-decision.Tests.ps1`, including DEC-EXHAUSTIVE: unaffected if the memory input is optional and "unknown" keeps today's result.
- `test-execution-admission-cost.Tests.ps1` COST-WORKERS-MATCH-POSHQC: unaffected by (b) only while `Get-PoshQCParallelWorkerCount` is unchanged. Batches must not change the worker formula.
- `test-execution-policy.RepoConfig.Tests.ps1`: pins the budget of 80 and the declared CPU costs. A memory key outside `cpuPercent` does not affect it. New CPU values would.
- `Invoke-TestSuite.RunScope.Tests.ps1`: exact six-key record. Unaffected because no field is added.
- `Invoke-TestSuite.Admission.Tests.ps1`: exact event order. A memory read must not add a table event. These cases need an injected memory seam, or host memory would decide the result.
- `validate-feature-review-coverage.RunScope.Tests.ps1`: unaffected, because the hooks do not change.
- `PoshQC.CoverageMerge.Tests.ps1`: (c) is safe if the report text is unchanged. `Merge-PoshQCCoverageReport` needs identical package, file, and line sets and drops class and method data.
- `PoshQC.Shard.Tests.ps1`, `PoshQC.TestingShard.Tests.ps1`: batches can reuse the shard functions. TS05 requires an empty shard to throw.
- `PoshQC.TestingCoveragePruning.Tests.ps1`: pins the existing path that disables coverage. `-DisableCoverage` can follow it.
- Exit codes: a limit stop that returns 1 leaves the exit-code tests read here unchanged.

### Wording tests

- `test-execution-admission-wording.Tests.ps1`: exact configuration rows, the timeout line, and lock-section phrases.
- `test-cadence-wording.Tests.ps1`: the tokens "coverage mode", "remediation gate", and "phase gate measures no coverage", plus the scoped-run sentence.
- `runtime-tier-wording.json`: the T6 sentence.
- `parallel-gate-wording.Tests.ps1`: required and forbidden text of the QA gates.
- `test_execution_environment_brief_contracts.py` and `test_single_pass_preflight_contracts.py`: runner names.

Keep these tokens and add `-Coverage` beside them. No test that pins (f) was found.

The Codex hook tests under `tests/scripts/codex-hooks/` were searched, not read in full. Run them after any `.codex/hooks` change.

## 4. CI, MCP, Tasks, and Destinations

| Caller | Call | Must stay compatible |
|---|---|---|
| `.github/workflows/_poshqc.yml` shards | `Invoke-PoshQCTest` with shard, coverage path, and `-DisableKoverageCopy` | Coverage on by default; report format; shard manifest |
| `_poshqc.yml` aggregation | completeness, count, and merge functions | Signatures and identical line sets across shards |
| `_poshqc.yml` Linux hook job | `Invoke-Pester` directly | Not affected |
| `.github/workflows/harness-powershell.yml` | `Invoke-PoshQCTest` from a pinned ref, or Pester directly | Parameters and default coverage |
| `extensions/drm-harness/resources/templates/run-poshqc-test.ps1` (MCP) | `Invoke-PoshQCTest` in one process from the bundle | Parameters; exclusive lock through `Open-TestExecutionLock` |
| `.vscode/tasks.json`, `scripts/dev-tools/run-pester.ps1` | `Invoke-PoshQCTest -Root` | Default behavior |
| `scripts/dev_tools/fix_all_branches.py` | launcher `pester` suite, full run | Exit codes and coverage output |

- No workflow calls `Invoke-PoshQCParallelTest` or the launcher. (a), (b), (d), (e), and (f) do not reach CI. **(c) does**, on Windows and in destinations.
- MCP runs bypass the runner, so they get neither limit. They hold the lock exclusively.
- README states support for Windows PowerShell 5.1. The fast writer must therefore avoid PowerShell 7 syntax, because `Invoke-PoshQCTest` loads it.

### The fast writer

Verified in Pester 6.2.0 (`Pester.psm1`):

- The coverage plugin's `End` step calls `Get-JaCoCoReportXml` with `CommandCoverage`, `TotalMilliseconds`, `CoverageReport`, and `ReportRoot`, and casts the result to `[xml]`.
- The caller runs in the Pester module, so the replacement must be set in that module's scope and restored in `finally`.
- It returns an empty string when no command was analyzed.
- The report name is `"Pester ($now)"`, and the function never sets `$now`. Writing the same text from strict-mode code needs a literal.
- Start and dump times come from the system clock, so a comparison must fix or ignore them.

Design rules:

- Install it only when the Pester module is loaded, the function exists, and its parameters match. Otherwise keep Pester's function. This protects the supported range 6.2.0 to 6.99.99.
- The replacement must not depend on functions in PoshQC's scope. Tests re-import PoshQC during a run, and the report is written after all tests.
- **A parity test cannot simply call Pester's function.** In a PoshQC-hosted run with coverage, that function is already the replacement, so the test would compare it with itself. Read the original from the `Pester.psm1` syntax tree, or compare with fixed expected text.

## 5. Overlap with #1307

Based on its plan `plan.2027-01-01T01-58.md`; its edits are not in this worktree.

| File | #1307 | #1364 | Avoidance |
|---|---|---|---|
| `PoshQC.Testing.psm1` and bundle | lane parameters and sharding | one switch and one call | Place the switch beside `-DisableKoverageCopy`; keep logic in the new module |
| `PoshQC.psm1`, `PoshQC.psd1`, bundles | adds `PoshQC.Lane.psm1` | adds one module | List entries; keep both |
| `test_poshqc_bundled_parity.py` | adds a path | adds a path | Keep both |
| `README.md` and bundle | lane text | scoped and parallel text | Different sections |
| `execution-environment`, `_poshqc.yml`, `config/poshqc-shard-weights.json`, 0016 | possible edits | none | #1364 does not touch them |

- #1307 does not list `PoshQC.Parallel.psm1`, the launcher, the lock helpers, the policy file, or `test-execution-policy/SKILL.md`. Most of #1364 is there.
- `PoshQC.Testing.psm1` has 567 lines, and both items add to it. The later merge must check the combined size.
- The second item to merge re-copies the bundles after resolving conflicts.

## 6. Batches, Limits, and Memory

### Batches (b)

- Reuse the shard functions with `ShardCount` equal to the batch count, while `WorkerCount` stays the number of running processes.
- `Select-PoshQCShardTestFile` throws on an empty shard, so batches must not exceed files. Scoped runs know the file count. Full runs do not, and PS07 pins that they do not call `ResolveTestFile`. Full runs therefore need a separate counting step that caps the batch count.
- Weights sort the longest files first when files are divided. That balances the batches but does not order them.
- With coverage on, every extra batch repeats the coverage setup and report. From the baseline phases, with the fast writer, that is about 31 s per process (13.6 + 2.0 + 4.5 + 6.6 + 4.5). The batch count for full runs must come from measurement.
- Without coverage, the added cost is process start and import. **[unverified]**
- `-ShardCount` in the shard text, log folders, and `Shards` in the result would follow batches. `WorkerCount` in the result and summary should keep its meaning.

### Duration and progress limits (e)

**They belong in the runner.** Only the runner holds the worker processes, the batch list, and the logs. The launcher waits for one child without a limit and sees no progress.

- On a limit: stop starting batches, call `Kill($true)` on each running worker, log one line with the limit, elapsed time, and unfinished batches, write no merged report, and return `ExitCode` 1.
- The launcher then writes its run-scope record and releases the lease in its existing `finally`.
- Do not use 75 (queue timeout) or 2 (policy refusal). `Invoke-PhaseGate.ps1` repeats a run on 75.
- `Invoke-PhaseGateProcess` already uses a 60-minute limit with `Kill($true)`, so the pattern exists. The runner limit must be shorter for its message to appear.
- Progress signal: growth of any `shard.log`, or a finished batch. At `Normal` verbosity Pester writes a line per finished file.
- The progress limit must exceed the longest single file plus the silent coverage phase, which was 61 to 72 s before (c).
- Use a new polling seam with its own monotonic time source. Do not read `Clock`, which PR08 limits to two reads. The fake processes in PR and PS tests then need that seam injected.

If only the launcher is killed, its lock is released while the runner and workers may continue. The runner limit then still applies, because it runs in the runner's own process.

### Memory (d)

**It belongs in the launcher's admission step**, through a new launcher seam next to `GetProcessorCount`.

| Platform | Source without a new dependency | Status |
|---|---|---|
| Linux | `MemAvailable` in `/proc/meminfo` | Not run here; a container may show host values **[unverified]** |
| Windows | CIM `Win32_OperatingSystem.FreePhysicalMemory` | **[unverified]** |
| macOS | `vm_stat`, which starts a process | **[unverified]** |
| All | `[GC]::GetGCMemoryInfo()`: total available minus memory load | Values date from the last collection **[unverified]** |

Recommendation:

- Read `/proc/meminfo` on Linux and use the GC value elsewhere. Neither starts a process, which respects the header of `test-execution-lock.ps1`.
- An unreadable value means "unknown" and keeps today's CPU-only decision.
- Add the rule after the budget rule: beside another run, wait when available memory minus this run's declared need is below a reserve. Return a new reason so that the timeout line can name memory.
- Keep the empty-machine rule. Otherwise a machine with low memory would exit 75 repeatedly. Print a warning instead.
- Add no record field. A run admitted moments earlier may not have used its memory yet, but two full Pester runs already exceed the CPU budget (65 + 65 against 80), and (a) is expected to make scoped runs smaller.
- The text "Live CPU load is not read" stays true. Add one sentence for memory.

Rejected: declared memory totals only, as for CPU. They ignore other programs on the machine, and the reported run was slowed next to other work.

### Large selection message (f)

- Put it in the runner after `ResolveTestFile`. It is one log line with the file count, given before any worker starts.
- The runner cannot know which files the change needs, so the trigger must be a count or the use of a folder. **The threshold needs a coordinator decision**, based on measured typical selections.
- The message appears after the queue wait. The launcher could warn earlier, but it does not expand folders: `Get-TestExecutionPesterFileCount` returns 0 for a folder, which counts as a full run.

## Behavior Semantics

| Run | Coverage | Merged JUnit | Merged coverage files |
|---|---|---|---|
| Full | yes | written on success | written on success; older files stay on failure, as today |
| Scoped | no | written on success | deleted before start; not written |
| Scoped with `-Coverage` | yes | written on success | deleted before start; written on success |
| Scoped, no file found | none | unchanged | unchanged; exit 1, as today |
| Stopped by a limit | none | not written | as for its run type; exit 1 |

`-Coverage` on a full run is accepted and changes nothing.

## Requirements Mapping

| Issue item | Design | Main files |
|---|---|---|
| Scoped runs collect no coverage unless asked | `-Coverage`, `-DisableCoverage`, removal before start | `PoshQC.Parallel.psm1`, `PoshQC.Testing.psm1`, three skills |
| Bounded worker memory | Batches in new processes | `PoshQC.Parallel.psm1` |
| Memory in admission | Optional memory input and a seam | launcher, three helpers |
| Duration limit and progress check | Polling in the runner | `PoshQC.Parallel.psm1` |
| Broad sync check is reported | One log line | `PoshQC.Parallel.psm1` |
| Full run no slower | Fast writer, measured batch count | new module, `PoshQC.Testing.psm1` |
| Same tests and coverage | Completeness check, unchanged report text | existing merge functions |

(d) carries most of the mirrored edits. If the work is split, (a), (b), (c), (e), and (f) can land before it.

## Testing Implications

- Runner: inject process, polling, time, and text seams. Cover both limits, kill of every live worker, no start after a stop, next-free-worker order, and fewer files than batches.
- Coverage switch: full run text unchanged, scoped text with and without the switch, removal before the first start, and merge without coverage.
- Writer: fixed expected text for hit and missed commands, several folders, script-level code, an empty population, and restore after an exception.
- Memory: parse supplied text. Cover unknown values, the boundary, and the empty machine.
- Use no temporary files and no real waiting, as the unit-test policy requires.
- Before and after evidence: compare the merged test count and the line summary of a full run.

## Automation Feasibility

Not applicable: no third-party user interface is involved, and every change can be checked by local commands and CI.

## Pre-Mortem

- Review checklists: a reviewer may treat less coverage as an unrecorded process reduction. The plan must cite the contract lines that already measure no coverage and show `-Coverage` in all three steps that need it.
- Coverage: the fast writer runs after the tests and after tracing stops, so a real run does not cover it. The plan must give it direct unit tests, and the new module stays in the coverage population.
- Mirror parity: PoshQC bundles, `.codex/hooks` twins, and the Codex bundle are copied by hand, and a new module can be missing from the parity list. The plan must name each copy and run the parity test and the generator check.
- File size: `PoshQC.Parallel.psm1` has 543 lines and `PoshQC.Testing.psm1` 567, and #1307 also adds to the latter. The plan must place scheduling or the writer in a new module and recheck the size after a merge.
- Test isolation: tests inside a PoshQC-hosted run see the replaced Pester function, and memory tests could read the host. The plan must read the original function from source or use fixed text, and inject the memory seam in every launcher test.
- CI-only behavior: CI calls `Invoke-PoshQCTest` directly on Windows shards, so the writer first meets Windows paths there. The plan must cover both path separators and compare the merged CI line summary with the base run.
- Evidence: a scoped run now deletes the local coverage report, so a late scoped run could remove final-QC figures. The plan must record those figures first and restore `Enabled = $true` before any measurement counted as final.

## Open Points for the Coordinator

1. The batch count for full runs, the two limits, the memory reserve and per-run need, and the (f) threshold all need measurements.
2. Phase gates run in a separate clone. Confirm where a remediation gate with `-Coverage` must leave its report. **[unverified]**
3. Confirm the Windows and macOS memory values on those platforms, or accept "unknown" there.
4. Confirm that no ledger entry is wanted for (a).
