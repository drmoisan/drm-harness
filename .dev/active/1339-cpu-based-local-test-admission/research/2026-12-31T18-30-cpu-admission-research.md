# Research: CPU-Based Local Test Admission (Issue #1339)

- Issue: #1339
- Branch: `feature/cpu-based-local-test-admission-1339`
- Evidence labels: **[read]** is a file read in this worktree or its installed packages; **[coordinator]** is a fact supplied by the coordinator; **[derived]** is reasoning from those; **[open]** is unverified.
- No test was run and no source file was changed for this research.

Short names used below:

| Name | Path |
|---|---|
| launcher | `.claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1` |
| lock helper | `.claude/hooks/test-execution-lock.ps1` |
| decision helper | `.claude/hooks/test-execution-lock-decision.ps1` |
| policy helper | `.claude/hooks/test-execution-policy.ps1` |
| hook | `.claude/hooks/enforce-test-execution-policy.ps1` |
| templates | `extensions/drm-harness/resources/templates/run-poshqc-{suite,test}.ps1` and `scripts/dev-tools/run-poshqc-suite.ps1` |

## Automation Feasibility

No third-party UI is involved. Every change is to repository files, and every behavior is testable through injected seams. The one manual input is the CPU measurements, which the coordinator is collecting with passive `/proc` sampling.

## Recommended Design

1. **Compatibility.** A new launcher holds the existing `test-suite.lock` open with `FileShare.ReadWrite` for its whole run. Old launchers and installed templates open it with `FileShare.None`, so an old run excludes every new run and the reverse. New runs can share it.
2. **State.** Each admitted run keeps one record file open in the lock directory. Each waiter has one ticket file. A gate file, held only while a decision is made, makes the decision atomic.
3. **Decision.** Admit a run when no running suite has the same output key, and either nothing is running or the summed declared cost fits the budget, and no overdue earlier waiter would be delayed.
4. **Cost.** Percent of the machine, declared in `config/test-execution-policy.json`. An unmeasured suite costs 100 and runs alone.
5. **Hooks.** Behavior is unchanged. The MCP templates take the exclusive lock, so denying them while anything runs is the rule that applies to them.
6. **Files.** Pure logic goes in the decision helper and I/O in the lock helper. No new file is needed, so manifests and helper-import lists do not change.

`Invoke-TestExecutionLockWait` keeps its signature and loop. The launcher's `Probe` seam becomes "try to be admitted", which returns `Free` or `Busy`. The wait limit, exit 75 and the poll interval are unchanged.

## Current State

- The launcher acquires in step 5 through `Invoke-TestExecutionLockWait` and `Open-TestExecutionLock`, writes `test-suite.holder.json`, runs the suite, removes the record and releases the stream in `finally` (step 6) **[read]**.
- `Open-TestExecutionLock` opens `test-suite.lock` with `FileShare.None`. An `IOException` means Busy; other exceptions are rethrown **[read]**.
- Lock directory: `drm-copilot/test-execution` under LocalApplicationData on Windows, otherwise under `$XDG_STATE_HOME` or `~/.local/state` (`Get-TestExecutionLockDirectory`) **[read]**. It is per user, and a devcontainer has its own.
- Policy validation rejects unknown top-level keys only. Unknown keys inside `machineLock` or a suite are tolerated, so an older validator accepts the new nested keys **[read]**.
- The templates dot-source the workspace helpers and call existing functions by name **[read]**.

## Question 1: Cost

**Recommendation: percent of the machine's logical CPUs.**

- Full-suite worker counts scale with the machine. `Get-PoshQCParallelWorkerCount` is `max(1, min(8, floor(logical / 2)))` **[read]**. `pytest -n auto` starts one worker per CPU: `pytest_xdist_auto_num_workers` uses `psutil` when present, otherwise `sched_getaffinity`, and no `psutil` package was found in the environment **[read]**.
- A percentage therefore carries over between machines. Above 16 logical CPUs, Pester's cap of 8 makes the percentage an overstatement, which is safe **[derived]**.
- `Defaults.maxWorkers` in `jest-config` is `50%`, while `getMaxWorkers` falls back to N-1 when no default reaches it **[read]**. Which applies was not traced, so Jest needs a measurement.

### Configuration

| Key | Type | Default | Meaning |
|---|---|---|---|
| `machineLock.cpuBudgetPercent` | integer 0 to 100 | 80 | Summed cost allowed while more than one suite runs. 0 means one suite at a time. |
| `suites.<name>.cpuPercent.full` | integer 1 to 100 | 100 | Cost of a full run. |
| `suites.<name>.cpuPercent.selection` | integer 1 to 100 | value of `full` | Cost of a small pytest or Jest selection. |

A value of 0 gives single-suite mode without a second switch, because a run is always admitted when nothing else runs.

`config/test-execution-policy.json` exists only at the repository root and is not in the bundle or `core.json` **[read]**. A destination with no configuration therefore gets cost 100 for every suite, which is today's behavior. Do not put this repository's measurements in the policy helper's built-in defaults.

### Measured values

Method: use the 90th percentile of the 5-second samples as a percentage of logical CPUs, rounded up to a multiple of 5.

| Suite | Scope | Mean cores | p90 cores | Max cores | PSS | Proposed percent |
|---|---|---|---|---|---|---|
| pester | full (4 shards) | 4.0 | 4.3 | 4.5 | pending (summed RSS about 9.5 GB, overstated) | 55 |
| pytest | full | pending | pending | pending | pending | 100 until measured |
| pytest | selection | pending | pending | pending | pending | same as full until measured |
| jest | full | pending | pending | pending | pending | 100 until measured |
| jest | selection | pending | pending | pending | pending | same as full until measured |
| jest-extension | full | pending | pending | pending | pending | 100 until measured |
| bats | full | pending | pending | pending | pending | 100 until measured (runs serially, so likely low) |

**Budget 80.** The machine showed 5.7 busy cores while Pester averaged 4.0, so other work used about 1.7 of 8 cores, or 21 percent **[derived from coordinator data]**. This is one sample; confirm it against the later ones.

### Selections

`Get-TestSuiteRunScope` cannot be used as the cost rule. It reports `selection` for `-TestPath tests`, for `-k` over the whole tree, and for `--deselect`, all of which can cost as much as a full run **[read]**. The coverage hooks read its record, so it must stay unchanged. Add a separate function, for example `Get-TestExecutionCpuPercent`:

- **pester:** when every `-TestPath` value is a `*.Tests.ps1` file, cost is `ceil(full * min(files, workers) / workers)`. A scoped run starts one process per shard and `min(workers, files)` shards **[read]**. With full at 55 on 8 CPUs, one file costs 14. A folder operand costs full.
- **pytest:** when every operand is a `.py` file or `::` node, and there are at most four distinct files, cost is `selection`. File count cannot give a finer value, because `-n auto` starts every worker even for one file. Anything else costs full.
- **jest:** when the operands are at most four `.test.` or `.spec.` files, cost is `selection`. `-t`, `-o`, `--changedSince`, `--findRelatedTests` and pattern flags cost full.
- **A suite with no `cpuPercent.full`:** 100 in every case.

The limit of four files is a judgment. Measure selections at that size so the declared value covers the whole range. The Pester worker formula is repeated in the helper, because the helper cannot depend on the PoshQC module in every destination. A test must compare it with `Get-PoshQCParallelWorkerCount`.

### Memory

**No separate limit for now.** A budget of 80 admits one full Pester run plus about a quarter of the machine in selections. Scaling the overstated 9.5 GB from 55 to 80 percent gives about 14 GB of 23 GB **[derived]**. Two conditions reopen this:

- A suite's PSS divided by its CPU percent is well above Pester's ratio.
- The PSS samples show swap growing during an overlap. About 5 GB of swap is already in use **[coordinator]**.

The simplest response would be to raise that suite's declared percent, not to add a second budget.

**Rejected:** cores as the unit (a value measured on 8 CPUs understates a 16-CPU machine); one cost per suite (small selections could never overlap a full run).

## Question 2: Declared Cost or Live Load

**Recommendation: declared cost only.** Work outside the launcher is covered by the 20 percent headroom.

- Live load already includes the running suites, so adding it to declared costs counts them twice.
- A suite that has just started shows little load, so two launchers could both see an idle machine.
- Load sampling needs separate Windows and Linux code and makes decisions hard to reproduce in tests.

**Limit:** heavy work outside the launcher, such as a build, does not delay admission. This is also true today.

**Rejected:** live load alone (start-up race); both combined (double counting, or per-process accounting to avoid it).

## Question 3: Atomic Admission

### Files in the lock directory

| File | Held by | Purpose |
|---|---|---|
| `test-suite.lock` (existing) | Every new run, shared, for its whole life | Excludes old launchers and templates |
| `admission.lock` | One launcher, `FileShare.None`, during one decision | Makes read, decide and write one step |
| `run.<guid>.json` | Its launcher, open with `FileShare.Read`, for the run's life | Running cost and liveness |
| `wait.<hash>.json` | Nobody; rewritten at each poll | Place in the queue |

The run record keeps the seven existing holder fields and adds `outputKey`, `cpuPercent`, `budgetPercent` and `firstSeenUtc`. A ticket has the same fields plus `lastSeenUtc`.

### One admission attempt

1. Open `admission.lock` exclusively. An `IOException` returns Busy.
2. Open `test-suite.lock` shared. An `IOException` means an old run or a probe holds it: write the ticket and return Busy.
3. For each `run.*.json`, try a `FileShare.None` open. Success means the owner is gone, so close and delete the file. An `IOException` means it is alive, so read it.
4. Read the tickets and delete expired ones.
5. Decide. If admitted, create the run record and keep it open, delete the own ticket, delete any leftover `test-suite.holder.json`, and keep the shared lock. Otherwise, write the ticket and release the shared lock.
6. Close `admission.lock` in `finally`.

On release, the launcher closes its run record, deletes it, and closes the shared lock. A failed delete is ignored, because the next attempt removes a record nobody holds. Release does not take the gate, so it cannot block.

### Failure handling

| Condition | Result |
|---|---|
| Launcher killed while running | The OS releases both handles; the next attempt deletes the record |
| Launcher killed inside the gate | The OS releases the gate; an unowned partial record is deleted |
| Live record unreadable or invalid | Treated as cost 100 and as matching every output key, so the caller waits |
| Ticket unreadable | Deleted; its owner writes a new one and loses its place |
| Ticket time later than now | Treated as expired |
| Error other than `IOException` | Rethrown, as today |

Liveness is tested before content is parsed, so a corrupted record of a dead process cannot block the machine.

### Platform semantics

- **Linux:** the coordinator verified that shared opens coexist, that shared and exclusive opens exclude each other in both directions, and that SIGKILL releases at once.
- **Windows:** the documented sharing rules give the same results, but this was not probed **[open]**. A file pending deletion can raise `UnauthorizedAccessException`; the record probe should treat that as alive for one poll.
- **Killed launcher, surviving suite:** suite child processes may continue after their launcher dies. Their budget is released while they still use CPU. The same gap exists today.

**Rejected:** one shared JSON file (a crash during a rewrite loses every record, and liveness would depend on pid checks); a fixed number of slot locks (cannot express unequal costs); a daemon (more to install and supervise).

## Question 4: Ordering

**Recommendation: persistent tickets, with a reservation once a waiter has waited five minutes.**

- **Identity:** a hash of worktree root, suite and argument words. A retry of the same command finds its ticket and keeps `firstSeenUtc`.
- **Before five minutes:** a newer run may pass whenever the budget allows.
- **After five minutes (overdue):** a newer run may start only when all of these hold for each overdue earlier ticket:
  - its output key differs from the ticket's;
  - the ticket's cost, the new run's cost, and the cost of running suites whose `firstSeenUtc` is later than the ticket's fit the budget together.

**The bound.** Only a finite set of runs is older than the ticket. When they finish, the runs that passed it still leave room for it. A selection that causes no delay can keep passing. For example, with budget 80, a waiting full Pester run at 55 and a one-file selection at 14, the selection may start because 69 fits.

**Empty machine.** The reservation also applies when nothing is running. Otherwise a newer run could take the machine during a waiter's retry gap.

**Exit 75.** The place is kept through two time limits:

| Limit | Value | Purpose |
|---|---|---|
| Reservation active | 60 s after `lastSeenUtc` | Covers the gap between exit 75 and a prompt re-run; limits idling caused by an abandoned waiter |
| Ticket kept | 30 min after `lastSeenUtc` | A slower re-run regains its original place |

The bound holds while the waiter is running or returns within 60 seconds. A slower waiter can be passed while it is away, but it becomes overdue again as soon as it returns. These values are judgments and should be constants in the decision helper, not configuration.

**Consequence.** An overdue waiter with cost 100 stops all newer runs until it has run. With pytest at 100 until measured, this will happen often, so the measurements matter for throughput as well as safety.

**Rejected:** strict first-in, first-out (a selection could not pass a waiting full suite); losing the place on exit 75 (a full suite that waits longer than 90 seconds would never age); a waiter that stays alive past 90 seconds (conflicts with the agents' tool-call timeout).

## Question 5: Rollout

| First holder | Second | Result |
|---|---|---|
| Old launcher or template (exclusive) | New launcher (shared open) | `IOException`; new waits |
| New launcher (shared) | Old launcher or template (exclusive open) | `IOException`; old waits |
| New | New | Both open; budget and output key decide |
| Old | Old | Unchanged |

An old and a new run therefore can never overlap, whatever their costs.

**Keep signatures and exclusive defaults of:** `Get-TestExecutionPolicy`, `Get-TestExecutionExcludedLane`, `Get-TestExecutionCurrentLockDirectory`, `Invoke-TestExecutionLockWait`, `Open-TestExecutionLock`, `Read-TestExecutionHolderText`, `Get-TestExecutionProcessStartTime`, `Get-TestExecutionQueueTimeoutMessage`, and `New-`, `Write-` and `Remove-TestExecutionHolderRecord`. Installed templates call them by name. `Open-TestExecutionLock` must not become shared by default, because an old template would then overlap a new run without a record.

**Different budgets.** Each worktree reads its own configuration. Use the smallest budget among the running records and the new run. A run started with budget 0 then stays alone, even when a later launcher has budget 80.

**`machineLock.enabled: false`** keeps its meaning: no lock, no record, not counted.

**Residuals:**

- An old launcher leaves no ticket, so overlapping new runs can keep it waiting without a bound. This ends when its branch takes the change.
- An installed template has the same limit, but the hook already denies it while anything runs.
- An old waiter reads only `test-suite.holder.json` and reports "an unidentified process" when a new run blocks it.

## Question 6: Shared Output

| Suite | Paths written | Source |
|---|---|---|
| pester | `artifacts/pester/pester-junit.xml`, `powershell-coverage.xml`, `powershell-coverage.koverage.xml`, `artifacts/pester/parallel/shard-<i>/` (deleted and recreated) | PoshQC |
| pytest | `artifacts/python/lcov.info`, coverage data file `artifacts/.coverage`, caller report paths | `pyproject.toml` |
| jest | `coverage/` with `--coverage` | Jest configuration |
| jest-extension | `extensions/drm-harness/coverage/` with `--coverage` | Extension Jest configuration |
| bats | None by default; `artifacts/pester/kcov` is deleted and recreated with `--coverage` | `scripts/bash/shell_qc_lib.sh` |
| dotnet-test | Build and result folders of the solution | Not used in this repository |
| all | `artifacts/test-execution/run-scope.<suite>.json` | Launcher step 7 |

**Recommendation: the output key is the worktree root plus the runner.**

- Suite name is too narrow. The root Jest `testMatch` also covers `**/extensions/drm-harness/test/**` **[read]**, so `jest` and `jest-extension` run some of the same tests. Custom suites can also share a runner.
- Worktree alone is too broad. It would prevent Pester and pytest from overlapping in one worktree, although no path in the table collides between runners.
- Normalize the root to a full path with no trailing separator, and ignore case on Windows.
- The run-scope record is written after release (step 7). Two runs of one suite could then write it in the wrong order. **Move the write before the release**, so the output key covers it.

**Tests that write into the tree.** The Pester matches reviewed were mostly mocks or banned-command lists, and the Jest `fs` writes seen were mocks. The pytest files were counted but not read individually **[open]**. Repository policy prohibits temporary files in tests.

**Paths shared between worktrees:**

| Path | Overlap safe? | Evidence |
|---|---|---|
| Jest transform cache, `<tmp>/jest_<uid>` | Yes | `writeCacheFile` uses `write-file-atomic`, code entries carry a checksum, and Windows rename conflicts are ignored **[read]** |
| Jest haste map, same folder | Yes across worktrees | Written with plain `writeFileSync`, but the file name includes a hash of `rootDir` **[read]**. One worktree is covered by the output key. |
| pytest temporary folders | Yes | Numbered folders with exclusive lock files (`create_cleanup_lock`) **[read]** |
| Lock directory | Yes | Guarded by the gate |

**Not covered.** Some `.vscode/tasks.json` tasks run pytest and `Invoke-PoshQCTest` directly. They take no lock today and are not counted. This is existing behavior.

## Question 7: Hooks

**Recommendation: keep the hook's logic unchanged.**

- `Get-TestExecutionHolderClause` probes with a momentary exclusive open, so it reports Busy while any old or new run is active.
- `Get-TestExecutionPolicyDenyReason` uses that result to deny only the two MCP Pester tools. The launcher command is always allowed and queues itself.
- The MCP templates take the exclusive lock, so they can start only when nothing is running. The hook therefore applies the rule of the tool it guards. Allowing them by budget would let them queue and end in an exit 75 that an MCP result does not show.

**One supporting change.** `Read-TestExecutionHolderText` returns the text of `test-suite.holder.json`, or, when it is absent, the first readable `run.*.json`. The record keeps the existing field names, so the hook and the installed templates name a real holder with no change of their own.

**A brief false Busy** is possible in both directions while a launcher makes a decision or a hook probes. A launcher polls again; an MCP call can be retried.

**Rejected:** changing the templates to budget admission. It needs an extension release, and MCP Pester runs are not gate evidence.

## Question 8: Change Inventory

### Production

| File | Change |
|---|---|
| decision helper | Admission decision, cost function, ticket rules, constants, queue-timeout text |
| lock helper | Shared open, admission attempt, run record, tickets, holder-text fallback |
| policy helper | Defaults and validation for the new keys |
| hook | Worker-token message only |
| launcher | Step 5 probe, step 6 record, order of step 7, worker-token message |
| `config/test-execution-policy.json` | Budget and measured costs |

### Copies

| Source | Copies | Method |
|---|---|---|
| Three helpers and the hook in `.claude/hooks` | `.codex/hooks` and both bundle trees under `extensions/drm-harness/resources/` | No generator found, so copied by hand. `cross-tree-helper-identity.Tests.ps1` checks helper identity. The Codex hook has its own test twin; compare it before copying. |
| `.agents/skills/test-execution-policy/` (`SKILL.md`, scripts) | `.claude/skills/` | `scripts/harness-generation/Invoke-HarnessGeneration.ps1`. The parity matrix confirms this for `SKILL.md`; #1334's spec states it for scripts. |
| `.agents/skills/execution-environment/SKILL.md` | `.claude/skills/` | Same generator |
| Both skill folders | Both bundle trees | Refresh, then run the generator's `-Check` |

`pack-manifests/core.json` and `push-down-shared-layer.ts` do not change, because no file is added.

### Text that becomes false

| Location | Current meaning |
|---|---|
| `test-execution-policy/SKILL.md` introduction | "at most one suite runs on a machine at a time" |
| Same, configuration table and `Disable switches` | New keys are missing |
| Same, `## Machine Test-Suite Lock` | "The lock serializes suites"; stale-record and holder text |
| `execution-environment/SKILL.md` | "one suite at a time per machine under the machine test-suite lock" |
| Launcher and hook worker-token messages | "the machine test-suite lock serializes suites" |
| `Get-TestExecutionQueueTimeoutMessage` | "allows one suite per machine" |

Suggested timeout text: `TEST_EXECUTION_QUEUE_TIMEOUT: the machine test-suite lock had no room for this run; held by <holder>; waited <N> ms; retry later.`

`## Hook` and `## MCP Gap` in the same skill remain accurate under the recommendation. Read both once during the edit.

### Text that stays correct

Keep "machine test-suite lock busy" as the meaning of exit 75. The following then need no edit, in all their copies:

- `atomic-plan-contract`, the language QA-gate skills, `feature-review-workflow` and the `invoke-*-engineer` skills;
- the planner, executor and typed-engineer agents and `scripts/harness-generation/sources/agents/*`;
- `launcher_refusal_message` in `qc_runner_expectations.py`;
- the comments about `suite_lock` in `fix_all_*.py`, which describe that tool's own lock.

"Re-run after the holder finishes" is slightly conservative, because room may appear earlier. It is still valid and does not justify edits across the agent files.

### Tests

| Test | Change |
|---|---|
| `claude-hooks/test-execution-lock.Tests.ps1` | Add shared open, admission, records, tickets, holder fallback |
| `claude-hooks/test-execution-lock-decision.Tests.ps1` | Update the exact timeout line; add decision, cost and ordering tables |
| `claude-hooks/test-execution-policy.Tests.ps1` and `.RepoConfig.Tests.ps1` | New defaults, validation, repository values |
| `enforce-test-execution-policy.Tests.ps1` (Claude and Codex) | Only if they assert the worker-token text; busy denial cases stay |
| `claude-skills/test-execution-policy/Invoke-TestSuite.Tests.ps1` | New acquisition seams, event order and record fields |
| `Invoke-TestSuite.RunScope.Tests.ps1` | Record written before release |
| `PoshQC.McpTemplateLock.Tests.ps1` | Should pass unchanged; it guards the compatibility contract |
| `parallel-gate-wording.Tests.ps1`, `test_execution_environment_brief_contracts.py` | Require the words `machine test-suite lock`; keep them in the edited text |

Paths are under `tests/scripts/`. `runtime-tier-wording` and `test-cadence-wording` also mention test execution and were not read.

### Relation to #1334

- #1334 runs the launcher from a separate checkout. Its worktree root differs, so its output key differs, and it can overlap work in the item worktree when the budget allows. No special case is needed.
- Its retries of exit 75 use the same words from the same checkout, so they keep their place.
- `Invoke-PhaseGate.ps1` dot-sources the lock helper and the launcher, and plans its own lock file in a `phase-gate/` subfolder of the lock directory. This is a second reason to keep `Open-TestExecutionLock` unchanged. Record and ticket searches must not descend into subfolders.
- Its spec says the machine lock still allows one suite per machine. That statement becomes false when #1339 merges.
- Both items edit `test-execution-policy/SKILL.md` and `execution-environment/SKILL.md`. Whichever merges second must reconcile them and regenerate.

## Behavior Semantics

Decision order for one attempt:

1. The gate or shared lock is unavailable: wait.
2. A running suite has the same output key, or a live record is unreadable: wait.
3. An overdue earlier ticket would be delayed: wait.
4. Nothing is running: admit, whatever the cost.
5. Running cost plus own cost is at most the smallest budget: admit.
6. Otherwise: wait. After `waitMilliseconds`, exit 75.

Equality with the budget is admitted. Equal `firstSeenUtc` values are ordered by ticket hash. Invalid configuration exits 2 before any lock is touched, as today.

## Requirements Mapping

| Issue criterion | Design element |
|---|---|
| Small selection runs beside full Pester | Steps 4 to 5 and the file-count cost. One Pester file from another worktree fits (55 + 14). A pytest selection fits only if it measures 25 or less. |
| Combined cost over budget never overlaps | Gate plus smallest-budget rule |
| Run larger than the budget is admitted alone | Step 4 |
| Waiting full suite is not overtaken indefinitely | Tickets and reservation, subject to the 60-second retry limit |
| Runs sharing output never overlap | Output key; run-scope write moved before release |
| Crashed run releases its budget | OS-released handle on the run record |
| Workers, selection, coverage and lanes unchanged | Command construction (step 4) and `Get-TestSuiteRunScope` untouched |
| Costs based on recorded measurements | Measurement table; unmeasured suites cost 100 |
| Hooks follow the launcher's rule | Met for the exclusive MCP tools; see Open Questions |

**Challenges to the requirements:**

- "Hooks follow the same admission rule" is not literally right for the MCP tools, because they cannot share the lock. Suggested wording: "The hook denies an MCP Pester run exactly when that run could not be admitted."
- A Pester selection cannot run beside a full Pester run in the *same* worktree, because they share report paths. The first criterion should say "in another worktree, or with another runner".
- "Combined estimated cost" is a declared value, not a guarantee about actual CPU use.

## Rejected Alternatives

| Alternative | Reason |
|---|---|
| Raise the limit to N suites | Ignores unequal cost; two full suites could overlap |
| Exempt selections from the lock | No bound on the number of selections; a folder counts as a selection |
| Lower process priority instead of admission | Does not limit total load or memory, and slows suites unpredictably |
| New lock file name for new launchers | Old and new launchers would not see each other |

Alternatives for each question are listed in its section.

## Test Strategy

All tests use injected seams. None creates a temporary file, starts a process or waits.

**Seams.** Extend the current adapter pattern: open a stream by path and share mode, list files, read, write, delete, `Clock` and `Sleep`. An in-memory table models each open handle and raises `IOException` for conflicting share modes. Removing a simulated process's handles represents a kill.

**Pure decision tables:**

- fits, exactly equals the budget, does not fit, larger than the budget, empty machine;
- same key, different runner, different worktree, unreadable live record;
- smallest budget wins, and budget 0;
- cost for a file list, folder, `-k`, `--deselect`, too many files, and an unmeasured suite;
- worker formula against `Get-PoshQCParallelWorkerCount` for several CPU counts.

**Ordering, with a simulated clock:**

- a selection passes a waiter that is not overdue, and is held when it would delay an overdue one;
- a harmless selection still passes an overdue waiter;
- a retry within and after 60 seconds keeps its place;
- an abandoned ticket stops reserving, then expires.

**Concurrency.** Run a second simulated launcher from inside the first one's `Sleep` or open seam. This gives fixed interleavings:

- two launchers compete for the last of the budget and one is admitted;
- old holds and new waits, and the reverse;
- a kill during the run, and inside the gate after a partial write;
- a delete fails on release.

**Launcher.** Check the event order, exit 75 text, release after a suite error, and the run-scope write before release.

**Real lock behavior.** The unit tests model sharing rules and do not prove them. Record the Linux probe as feature evidence. A Windows probe is still needed.

## Pre-Mortem

- Review checklists: a reviewer could reject the unchanged hook against the ninth criterion, or an unmeasured cost against the eighth. The plan must settle the wording first and mark each cost as measured or 100.
- Coverage: new I/O defaults in the lock helper are hard to reach through seams and could lower changed-line coverage. Keep each default to one operation and put all branching in the decision helper.
- Mirror parity: the helpers have four hand-copied versions and the skills have generated and bundle copies. The plan needs one copy step followed by the identity tests and the generator's `-Check`.
- File size: the launcher has 378 lines, the policy helper 447, and the lock helpers about 210 and 170. All should stay under the 500-line guidance except possibly the policy helper, so put the cost function in the decision helper.
- Test isolation: a test that omits a seam could open the real lock directory and disturb running suites. Every admission test must inject the directory and all file seams, and one test should fail on any unseamed call.
- CI-only behavior: Windows sharing and pending-delete behavior were not probed, and Linux runs cannot show a defect there. Run the probe on Windows or state the gap in the pull request.
- Evidence: costs without sample files would not meet the eighth criterion. Store the raw samples and percentile calculation under the feature's `evidence/` folder and refer to them from the pull request.

## Open Questions

1. **Hook criterion.** Accept the suggested wording, with MCP Pester tools still denied while anything runs? Recommended: yes.
2. **Measurements.** Full and selection values for pytest, Jest, `jest-extension` and bats are pending. If a small pytest selection measures above 25 percent, it will not run beside a full Pester run at budget 80.
3. **Budget.** Is 80 supported by more samples of the usual desktop load?
4. **Memory.** Do the PSS samples support leaving out a memory limit?
5. **Timing constants.** Five minutes to overdue, 60 seconds of reservation and 30 minutes of ticket retention are judgments. Phase-gate retry intervals in #1334 must be under 60 seconds to hold a reservation.
6. **Windows.** Who can run the lock probe there?
7. **Merge order with #1334.** Which item reconciles the two shared skill files?
