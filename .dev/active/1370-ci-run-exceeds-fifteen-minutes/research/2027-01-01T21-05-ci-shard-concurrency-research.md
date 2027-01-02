# Research: run each CI Pester shard with several worker processes (#1370)

- Base: origin/main 245f8a0f1. Method: reading only. No test, command, or CI run was executed for this note.
- "Unverified" marks what the CI probe must show. Diagnosis and measurements are in `issue.md` and are not repeated.

## Recommendation

The design is confirmed with the corrections below. Keep six matrix jobs. In each job call
`Invoke-PoshQCParallelTest` for the outer shard of that job. The Linux hook-suite job calls the same runner with
`-TestPath`. The margin to 15 minutes is thin until the slowest test file (#1307) is shorter.

## 1. Outer-shard parameters

Files: `PoshQC.Parallel.psm1` (`Invoke-PoshQCParallelTest`) and `PoshQC.ParallelCoverage.psm1`
(`Initialize-PoshQCParallelCoverage`, which today hard-codes shard 1 of 1 and captures the manifest in memory).

1. Add `-ShardIndex`, `-ShardCount` and `-ShardFileListPath`. Require index and count together; reject them with `-TestPath`.
2. Pass index and count to `Initialize-PoshQCParallelCoverage` (defaults 1 and 1, which test CP01 pins).
3. Return `TestFile = manifest.selected` in place of `manifest.all`, and the manifest JSON. For shard 1 of 1 both lists are
   equal. The fake manifests in CP02 and CP07 hold only `all` and need `selected` added.
4. Write that JSON unchanged to `-ShardFileListPath` before the children start. Keys stay
   `shardIndex, shardCount, all, selected`. `all` comes from the same unfiltered enumeration as today, so the equality over
   six jobs holds as it does now. Resolve a relative path against `-Root`.
5. Assign the selection to `$scopedFile` after the coverage preparation. If it is assigned before, the scoped branch runs:
   it resolves `-TestPath`, prints the more-than-200-files notice, and deletes old `powershell-coverage*.xml`. A CI
   workspace is clean, so no deletion is needed.
6. `$fileCount` already comes from `$prepared.TestFile`, so batch count and worker limit follow the selection.

Without the new parameters the child arguments must stay as they are; `PoshQC.ParallelRunner.Tests.ps1` (PR01 onward) pins them.

**Command length.** `Get-PoshQCParallelShardArgument` writes every scoped file into `-ScanFolders @('a', 'b')`. One sixth of
about 1,005 files is about 168; at about 80 characters each that is about 13,400 of the 32,767 permitted on Windows. The
limit is reached at about 410 files. Shards are balanced by time and not by count, so one shard can hold many more than
168. Correction: for an outer shard, let the child read the list from the manifest instead:
`-ScanFolders @((Get-Content -Raw -LiteralPath '<manifest>' | ConvertFrom-Json).selected)`. This needs `-ShardFileListPath`
to be mandatory with the outer parameters. Keep the explicit list for `-TestPath`; the Linux limit is about 131,072
characters per argument, and the two hook folders hold 452 files.

## 2. Worker count

- Pass `-WorkerCount` explicitly; the default on 4 logical processors is 2.
- Batch arithmetic for 168 files (about 50 per batch, a multiple of the workers): 2 workers give 4 batches, 3 give 6, 4 give 4.
- Start the probe with 4 and compare with 3. Use 3 if the slowest file grows enough to cancel the gain.
- The heaviest file goes to outer shard 1 and inner batch 1, so it starts first. It is the lower bound for its job.
- Estimate for that job if it is the last to start: 4.7 (start) + 0.7 (setup) + preparation + 5.5 to 6.6 (file), before CPU
  contention. That is about 12 to 13 minutes with little preparation time. Preparation time on Windows is unverified. Merge (2.0) and gate (0.3) follow.
- Shard 1 is likely to start before the last matrix entry, which helps; job start order is not guaranteed.

## 3. Outputs and consumers

| Consumer | Result by reading |
|---|---|
| Completeness step | Holds: same `all`, disjoint `selected`. The merged JUnit keeps every child suite and sums `tests`. |
| Coverage merge (`PoshQC.CoverageMerge.psm1`) | Holds: needs identical package, file and line sets; all jobs report the full population. |
| Per-file coverage and koverage | The runner writes root-relative, forward-slash package names, the same in all six jobs, so later conversion changes nothing. A root-level file gets package `.`; equality with today's form is unverified. |
| `Invoke-TestCadence.ps1`, `config/test-cadence.json` | No change while job names and artifact names stay. |
| `-DisableKoverageCopy` | Not a runner option. The extra koverage file is created in the job and is not uploaded. |

LINE figures should be exact. Compare INSTRUCTION, METHOD and CLASS counters by probe only if a consumer reads them; none was found.

## 4. Failure behavior

- The runner returns an object and never exits, so the step must end with `exit $result.ExitCode`. Without it a failed shard is green.
- When a child fails, no merged file is written. Smallest useful form: for each `$result.Shards` entry with `ExitCode -ne 0`
  (a stopped child has `$null`), print `shard.log` and `shard.log.err`, then exit.
- Upload child folders as a separate artifact, for example `poshqc-shard-logs-<n>`, under `if: ${{ !success() }}`.
  Do not add them to `poshqc-test-results-shard-<n>`: the completeness step searches with `-Recurse` for `shard-files.json`
  and `pester-junit.xml` and would count tests twice. The new name must not match the merge job's download pattern.
- A job timeout ends as cancelled, so `if: failure()` alone does not run. The runner's own limit should fire first.
- Proposed limits: job `timeout-minutes: 15`, `-DurationLimitMinutes 12`, `-ProgressLimitMinutes` at its default of 10. The
  default duration limit of 20 is too long. A progress limit below the slowest file (333 to 395 s, silent) would stop good runs.
  A runner four times slower then fails with a clear message. Calibrate after the probe.

## 5. Windows and test collisions

Correct by reading: CRLF in hits files is split; hits keys come from the same point strings; the child command has no double
quotes; redirection is used with `-NoNewWindow`. The runner has not been run on Windows, so the whole path is unverified,
including stopping a child tree and the memory check (`GetGCMemoryInfo` values can be stale in an idle parent).

Test files that start real processes or exercise locks are collision candidates. None is proven to collide:

- `claude-hooks`: test-execution lock and admission suites, `PreToolUseDispatch.Parity`.
- `codex-hooks`: lock and admission suites, `codex-pretooluse-integration`, `codex-pretooluse-transport`,
  `codex-bundle-hook-probe`, `codex-validate-pr-author-output`, `epic-execution-gates`, `legacy-codex-hook-contracts`.
- Others: `Resolve-CodexRouting.Parity`, `Measure-HookProcessCost`, `PoshQC.Comprehensive`,
  `Invoke-ParallelAdmission.Integration`, `Invoke-PhaseGate.DefaultSeams`.

They already ran concurrently in local Linux runs of #1364. Time limits inside tests under CPU load are the more likely
cause of a new failure. Put a colliding file right in the test; do not exclude it.

## 6. Linux hook-suite job

Call the runner with `-TestPath tests/scripts/claude-hooks, tests/scripts/codex-hooks`, no `-Coverage`, `-WorkerCount 4` (12 batches).

Changes in behavior:

- Tests run inside the PoshQC module session state, as the Windows shards do, and no longer in a plain Pester session.
- `Should.ErrorAction = 'Stop'` from `pester.runsettings.psd1` applies, so a test stops at its first failed assertion.
- Output is `artifacts/pester/pester-junit.xml`. Copy it to `pester-junit-linux-hooks.xml` to keep the artifact content.
- The test count should be equal; compare it by probe.

Changes in `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1`:

| Test | New assertion |
|---|---|
| Linux `Run.Path` list | The `-TestPath` list equals exactly the two folders, in one call |
| Linux fails on a failed test, no coverage | Contains `Invoke-PoshQCParallelTest` and `exit $result.ExitCode`; no `-Coverage`; no `Invoke-PoshQCTest` |
| Linux JUnit path | The Linux file name is produced and uploaded under its own artifact name |
| Shard job runs `Invoke-PoshQCTest -Root` | `Invoke-PoshQCParallelTest -Root`, index, count and manifest path, explicit worker count, exit-code line |
| New | Duration limit is below `timeout-minutes`; log artifact name does not match the merge download pattern |

## 7. Weights

- `config/poshqc-shard-weights.json` has 817 entries; unlisted files take the median. Refresh it in this change.
- No code is needed. Run the existing `ConvertTo-PoshQCShardWeight` once for each of several recent runs (six JUnit files
  each), take the median per file in a scratch script, and write the same JSON format.
- Use runs made before this change or only runs made after it; worker contention changes file times.
- Weight tests use injected text; `Select-PythonTestShard.Tests.ps1` SH07 only needs the file to exist. Add the median step to the PoshQC README.

## 8. timeout-minutes

No job in `ci.yml` or in a workflow it calls has a limit, so each has the 360-minute default. Jobs with `runs-on`:

- `ci.yml`: `changes`, `full-run-marker`, `ci-required-gate`.
- `_poshqc.yml`: `poshqc-static`, `poshqc-shard`, `poshqc`, `poshqc-linux-hooks`.
- `_quality-checks.yml`: `quality-checks7`, `python-static-313`, `python-coverage-shard`, `python-coverage-combine`.
- `_harness-self-test.yml`: `select`, `verify`.
- One job each: `_build-check`, `_docs-validation`, `_drm-harness-extension-tests`, `_npm-audit-gate`,
  `_product-rename-guard`, `_root-typescript-tests`, `_security-scan`, `_shell-coverage`.
- `harness-dotnet`, `harness-powershell`, `harness-python`, `harness-typescript` (also shipped to destinations).

Pins: `HarnessSelfTestWorkflow.Tests.ps1` rows W06 and W15 require exact ordered job keys for `select` and `verify`, and W24
requires them for the calling job in `ci.yml`. `timeout-minutes` is not valid on a job that uses `uses:`, so set it only in
called workflows. `test_quality_checks_workflow_contracts.py` contains no check of `runs-on` or of timeouts.

Recommendation: 15 minutes for every `ci.yml` and `_*.yml` job above, with W06 and W15 updated. Leave `harness-*.yml` unchanged
here: a limit there changes behavior in destination repositories. Record this exception in the spec, or the criterion
"every job has a limit" will not be met.

## 9. Files that change together

1. `scripts/powershell/PoshQC/`: `PoshQC.Parallel.psm1`, `PoshQC.ParallelCoverage.psm1`, `README.md`, and the byte-equal copies
   under `extensions/drm-harness/resources/powershell/PoshQC/` (pinned by `test_poshqc_bundled_parity.py`).
2. `.github/workflows/`: `_poshqc.yml`, the workflows that get limits, `README.md`.
3. `config/poshqc-shard-weights.json`.
4. `execution-environment/SKILL.md`, four identical copies: `.claude`, `.agents`, and both bundles. Update the CI shape text and
   the line `Pester: parallel validation uses separate Pester 6 processes`. `test_execution_environment_brief_contracts.py` pins phrases.
5. Tests: `PoshQC.ParallelCoverage`, `PoshQC.ParallelRunner` or `PoshQC.ParallelScoped`, `PoshQcWorkflow`, `HarnessSelfTestWorkflow`.

`PoshQC.Testing.psm1` and `config/test-cadence.json` need no edit. No gate is removed, so a process-reduction ledger entry
appears not to be needed (unverified).

Overlap: #1307 touches `_poshqc.yml`, its workflow test, the workflows README and the brief; the runner already accepts
`-ExcludeTestFileSuffix`. #1368 touches the PoshQC tool install and possibly the install steps of `_poshqc.yml`. Merge #1370 first.

## Testing implications

Use the injected seams of the existing suites; no files and no processes. Cases: outer shard selects `selected`; the manifest is
written before the first start; one parameter without its partner is rejected; outer parameters with `-TestPath` are
rejected; no coverage deletion for an outer shard; unchanged arguments without the new parameters; the child command reads the manifest.

Probe on the branch, in this order: one run with 4 workers, then one with 3 if needed. Compare with a recent main run: total
tests, LINE covered and missed, per-file coverage, Linux test count, time per shard, preparation time, slowest file.

## Rejected alternatives

- More matrix shards: 38 jobs already exceed the concurrent-job allowance, so added jobs wait.
- Inner sharding by a second call of `Invoke-PoshQCTest` in the workflow: repeats the runner's merge and limit logic in YAML.
- Full file lists on the command line for outer shards: near the Windows limit when a shard holds many short files.
- Excluding slow or colliding files from CI: weakens the gate.

## Pre-Mortem

- Review checklists: a reviewer can report a job without a limit; the spec must name the `harness-*.yml` exception. The edited workflow assertions must stay as strict as the old ones.
- Coverage: a changed package form or an unmerged child can move the figure; compare LINE counters and the per-file file with a main run before merge. New lines need tests through the seams.
- Mirror parity: the PoshQC bundle copies and the four brief copies must change in the same commit, or parity tests fail.
- File size: `PoshQC.Parallel.psm1` has 633 lines, so about 65 added lines reach the 700-line advisory; keep added logic in `PoshQC.ParallelCoverage.psm1` where it fits.
- Test isolation: concurrent files can share lock paths, output folders or time limits; the candidates are in section 5, and a failure seen only with workers needs a test repair, not an exclusion.
- CI-only behavior: Windows execution, memory checks, exit-code propagation, artifact patterns and the timing target can be shown only by the probe; include one run with a deliberately failing test on the branch and remove it afterwards.
- Evidence: store the probe run links, timings and count comparisons under the feature's `evidence/` folders; the 15-minute claim needs a measured run, and one fast run does not show the slow-runner case.
