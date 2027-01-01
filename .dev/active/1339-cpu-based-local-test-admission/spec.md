# cpu-based-local-test-admission — Spec

- **Issue:** #1339
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31
- **Status:** Ready for planning
- **Version:** 1.0
- **Work Mode:** full-feature
- **Research:** `research/2026-12-31T18-30-cpu-admission-research.md` (`## Recommended Design` adopted, with the changes stated here)

## Overview

The launcher admits a local test run when its declared CPU cost fits a machine-wide budget, instead of allowing one suite per machine. Runs that share output stay mutually exclusive, waiting runs keep their place, and old launchers and installed MCP templates remain fully excluded from new runs.

Names used below:

| Name | Path |
|---|---|
| launcher | `.agents/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1` (source) |
| lock helper | `.claude/hooks/test-execution-lock.ps1` |
| decision helper | `.claude/hooks/test-execution-lock-decision.ps1` |
| policy helper | `.claude/hooks/test-execution-policy.ps1` |
| hook | `.claude/hooks/enforce-test-execution-policy.ps1` and its Codex twin |
| templates | `extensions/drm-harness/resources/templates/run-poshqc-suite.ps1`, `run-poshqc-test.ps1`, and `scripts/dev-tools/run-poshqc-suite.ps1` |

## Behavior

### Decision order

One admission attempt evaluates these rules in order:

1. The gate or the shared lock cannot be opened: wait.
2. A running suite has the same output key, or a live run record is unreadable: wait.
3. The run would delay an overdue earlier ticket (see Ordering): wait.
4. Nothing is running: admit, whatever the cost.
5. Summed cost of running suites plus own cost is less than or equal to the effective budget: admit.
6. Otherwise: wait. After `machineLock.waitMilliseconds`, exit 75.

The effective budget is the smallest budget among the running records and the new run, because each worktree reads its own configuration. Declared cost is the only input; live load is not sampled.

### Output key

The output key is the worktree root plus the suite's `runner`. The root is normalized to a full path without a trailing separator and is compared ignoring case on Windows only.

### Cost of a run

A new pure function in the decision helper returns the cost as an integer percent of the machine's logical CPUs. `Get-TestSuiteRunScope` is not used for cost and does not change.

| Runner | Selection condition | Cost when met |
|---|---|---|
| pester | Every `-TestPath` value is a `*.Tests.ps1` file (ignoring case) with no wildcard character, and there are fewer distinct files than `workers` | `min(full, selection * files)`, because a scoped run starts one shard per file |
| pytest | At least one operand, every operand is a `.py` file or a `::` node, at most four distinct files, and no `--deselect`, `--ignore`, or `--ignore-glob` option in either form | `selection` |
| jest | At least one operand, every operand is a `.test.` or `.spec.` JavaScript or TypeScript file, at most four distinct files, and no `-t`, `-o`, `--onlyChanged`, `--changedSince`, `--findRelatedTests`, `--testPathPattern*`, or `--testNamePattern*` option | `selection` |
| any other | none | not applicable |

- An operand is a word that does not start with `-`. An option value written as a separate word therefore counts as an operand and can only raise the cost.
- When the condition is not met, the cost is `full`.
- `workers` is `max(1, min(8, floor(logical CPUs / 2)))`. A test compares it with `Get-PoshQCParallelWorkerCount`.
- A suite without `cpuPercent.full` costs 100 in every case. A missing `cpuPercent.selection` takes the value of `full`.

### Ordering

- A ticket's identity is a hash of the normalized worktree root, the suite, and the argument words. A retry of the same command finds its ticket and keeps `firstSeenUtc`. A launcher whose ticket is absent uses the time of its own first attempt.
- A ticket is overdue 5 minutes after `firstSeenUtc`. Its reservation is active until 60 seconds after `lastSeenUtc`. It is deleted 30 minutes after `lastSeenUtc`. These are constants in the decision helper, not configuration.
- Tickets are ordered by `firstSeenUtc`, then by hash.
- While an earlier ticket is overdue and its reservation is active, a later run is admitted only when both conditions hold for that ticket:
  - the output keys differ;
  - the ticket's cost, the new run's cost, and the cost of running suites whose `firstSeenUtc` is later than the ticket's fit the effective budget together, where the ticket's own budget is also included in the minimum.
- The reservation also applies when nothing is running.
- A ticket that is not overdue does not restrict other runs.

The bound: once a waiter is overdue and keeps polling, or returns within 60 seconds of an exit 75, only runs that leave room for it can start after it. A waiter that stays away longer can be passed while it is away and regains its reservation when it returns within 30 minutes.

## Inputs / Outputs

### Configuration

New keys in `config/test-execution-policy.json`:

| Key | Type | Default | Meaning |
|---|---|---|---|
| `machineLock.cpuBudgetPercent` | integer 0 to 100 | 80 | Summed cost allowed while more than one suite runs. 0 restores one suite at a time. |
| `suites.<name>.cpuPercent.full` | integer 1 to 100 | 100 | Cost of a full run |
| `suites.<name>.cpuPercent.selection` | integer 1 to 100 | value of `full` | pytest and jest: cost of a small selection. pester: cost of one selected test file. |

- An invalid value is reported like every other invalid field: `TEST_EXECUTION_POLICY_BLOCKED:`, exit 2, before any lock file is touched.
- The built-in defaults of the policy helper declare no suite cost, so a destination without configuration runs one suite at a time.
- `machineLock.enabled: false` keeps its meaning: no lock, record, or ticket, and the run is not counted.
- Older validators accept the new nested keys.

### Exit codes and messages

- Exit codes 75 and 2 keep their meaning, and the `TEST_EXECUTION_QUEUE_TIMEOUT:` and `TEST_EXECUTION_POLICY_BLOCKED:` prefixes are unchanged.
- Timeout line: `TEST_EXECUTION_QUEUE_TIMEOUT: the machine test-suite lock had no room for this run; held by <holder>; waited <N> ms; retry later.`
- The worker-token messages of the launcher and the hook no longer say that the lock serializes suites. They keep the prefix, the token, and the refusal.

## Data & State

### Files in the lock directory

`Get-TestExecutionCurrentLockDirectory` returns the per-user default directory and no longer reads `XDG_STATE_HOME`: `LocalApplicationData` on Windows and `$HOME/.local/state` elsewhere, each joined with `drm-copilot/test-execution`. The state describes the machine, so an environment override must not split the budget; on 2026-12-31 worktrees ran with a per-worktree `XDG_STATE_HOME`, and a run that inherits it still joins the shared state. The launcher, the hook, and the templates all use this function, so they agree. `Get-TestExecutionLockDirectory` keeps its parameters. Searches cover this directory only and never its subfolders, which #1334 may use.

| File | Held by | Purpose |
|---|---|---|
| `test-suite.lock` (existing) | Every new run, opened with `FileShare.ReadWrite`, for its whole life | Excludes old launchers and templates, which open it with `FileShare.None` |
| `admission.lock` | One launcher, `FileShare.None`, during one attempt | Makes read, decide, and write one atomic step |
| `run.<guid>.json` | Its launcher, open with `FileShare.Read`, for the run's life | Running cost and liveness |
| `wait.<hash>.json` | Nobody; rewritten at each attempt that holds the gate | Place in the queue |

A run record has the existing holder fields (`pid`, `processStartUtc`, `suite`, `commandLine`, `worktreeRoot`, `acquiredAtUtc`, `policyVersion`) plus `outputKey`, `cpuPercent`, `budgetPercent`, and `firstSeenUtc`. A ticket has the same fields plus `lastSeenUtc`.

### Admission attempt

1. Open `admission.lock`. An `IOException` returns Busy and writes nothing.
2. Open `test-suite.lock` shared. On an `IOException`, write the ticket and return Busy.
3. For each `run.*.json`, try a `FileShare.None` open. Success means the owner is gone: close and delete the file. An `IOException` means it is alive: read it.
4. Read the tickets and delete expired ones.
5. Decide. When admitted: create and hold the run record, delete the own ticket, delete a leftover `test-suite.holder.json`, and keep the shared lock. Otherwise: write the ticket and release the shared lock.
6. Release `admission.lock` in `finally`. If the attempt throws, also release every other handle it opened.

### Launcher sequence

Step 5 passes the admission attempt as the `Probe` of `Invoke-TestExecutionLockWait`. Step 6 runs the suite, writes the run-scope record (moved from step 7, so that the output key covers it), and then releases in `finally`: close the run record, delete it, close the shared lock. Release does not open the gate. A suite that throws still writes no run-scope record, and a run-scope write failure still leaves the exit code unchanged.

### Failure cases

| Condition | Result |
|---|---|
| Launcher killed while running | The OS releases its handles; the next attempt deletes the record |
| Launcher killed inside the gate | The OS releases the gate; an unowned partial record is deleted |
| Live record unreadable or invalid | Counts as cost 100 and matches every output key |
| Ticket unreadable | Deleted; its owner writes a new one |
| Ticket time later than now | Treated as expired |
| `UnauthorizedAccessException` from a record probe (Windows pending delete) | Record treated as alive for that attempt |
| Record delete fails on release | Ignored; the next attempt removes it |
| Any other error that is not an `IOException` | Rethrown |

## API / CLI Surface

The launcher command line does not change.

**Kept with their signatures and exclusive defaults**, because installed templates or the hook call them by name: `Get-TestExecutionPolicy`, `Get-TestExecutionExcludedLane`, `Get-TestExecutionCurrentLockDirectory`, `Invoke-TestExecutionLockWait`, `Open-TestExecutionLock`, `Read-TestExecutionHolderText`, `Get-TestExecutionProcessStartTime`, `Get-TestExecutionQueueTimeoutMessage`, `New-TestExecutionHolderRecord`, `Write-TestExecutionHolderRecord`, `Remove-TestExecutionHolderRecord`, `ConvertFrom-TestExecutionHolderText`, `Get-TestExecutionLockHolderDescription`. An optional parameter with a default may be added. `Open-TestExecutionLock` must not become shared by default.

**Holder description.** `Read-TestExecutionHolderText` returns the text of `test-suite.holder.json` or, when it is absent, of the first readable `run.*.json`. A missing directory yields no text. When a run waits only for an overdue ticket, the description is the existing "an unidentified process".

**Hook.** Decision logic is unchanged: it probes with a momentary exclusive open and denies the two MCP Pester tools when the lock is busy. The templates take the exclusive lock, so this is exactly when they could not be admitted. Launcher commands stay allowed.

## Cost Measurement Method

The configured values are data derived by this rule and recorded, with the raw samples or a reference to them, in `evidence/other/cost-measurements.<timestamp>.md` of this feature folder.

1. Sample `/proc` every 5 seconds during a real launcher run and sum CPU use over its process tree.
2. CPU percent is the highest one-minute mean, as a percent of logical CPUs. For a run shorter than one minute, use the mean of the whole run. Sustained load is used because peaks of separate runs rarely coincide. A run that competed for CPU can only understate its cost, so every window is a lower bound, and the highest value over all windows and runs of one suite and scope is used. A suite or scope whose every window was contended (the whole machine at least 95 percent busy while another launcher suite ran) declares no value.
3. Memory percent is the highest summed PSS of the process tree, as a percent of physical memory.
4. The declared cost is the larger of the two, rounded up to a multiple of 5. This is how memory is limited; there is no separate memory budget.
5. A pytest or jest `selection` value comes from a run of four files, the largest selection it applies to. A pester `selection` value comes from one-file runs.
6. A suite without a recorded measurement declares no cost and so costs 100. A scope without one declares no `selection` value and so costs the value of `full`.
7. The evidence also records the mean non-suite load as a percent of logical CPUs. The configured budget must not exceed 100 minus that load, rounded to the nearest multiple of 5.

Evidence files contain no absolute worktree path.

## Constraints & Risks

- **Unchanged:** worker counts, test selection, coverage arguments, lane exclusions, the results of `Get-TestSuiteRunScope`, the wait limit, and the poll interval.
- **Rollout:** an old launcher or template that uses the default state directory and a new run never overlap, in either order. An old launcher started with a different `XDG_STATE_HOME` is invisible to new runs, as it is to other old launchers today; this ends when its command drops the override or its branch takes this change. An old launcher leaves no ticket, so overlapping new runs can delay it without a bound until its branch takes this change. It may also report "an unidentified process" as the holder.
- **Known limitation, Windows:** file-sharing behavior follows the documented rules but was not probed. Linux behavior is recorded as evidence.
- **Known limitation, declared cost:** the budget limits declared cost, not actual CPU use. Load outside the launcher is covered only by the unallocated share of the machine.
- **Known limitation, surviving children:** if a launcher is killed and its suite survives, the budget is released while the suite still runs. This gap exists today.
- **Known limitation, MCP templates:** a template run writes no ticket and ignores reservations, so it can start ahead of an overdue waiter when the lock is free.
- **Transient Busy:** a hook probe and an admission attempt can briefly see each other as busy. The launcher polls again; an MCP call can be retried.

## Implementation Strategy

No production file is added and no pack manifest changes.

| File | Change |
|---|---|
| decision helper | Admission decision, cost function, ticket rules, timing constants, timeout text |
| lock helper | Shared open, admission attempt, run records, tickets, release, holder-text fallback |
| policy helper | Defaults and validation of the new keys |
| hook (Claude and Codex) | Worker-token message only |
| launcher | Steps 5 to 7 and the worker-token message |
| `config/test-execution-policy.json` | Budget and measured costs |
| `test-execution-policy/SKILL.md`, `execution-environment/SKILL.md` | Text listed below |

All branching belongs in the decision helper as pure functions. Each I/O default in the lock helper performs one operation behind a seam.

### Sources and copies

| Source | Copies | How they are updated |
|---|---|---|
| `.agents/skills/test-execution-policy/` and `.agents/skills/execution-environment/` | `.claude/skills/<name>/` and its bundle copy | `scripts/harness-generation/Invoke-HarnessGeneration.ps1`. `config/harness-parity-matrix.json` marks both Claude skills as generated from `.agents`, and `HarnessSkillMirror.psm1` renders every file of the folder, including `scripts/`, except `references/standard.md` and `agents/openai.yaml`. |
| The same `.agents` folders | `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/` | The skill mirror does not write this copy; update it separately and keep it identical |
| Three helpers in `.claude/hooks/` | `.codex/hooks/` and both bundle trees | Copied byte-identical; `cross-tree-helper-identity.Tests.ps1` checks the `.claude` and `.codex` pair |
| Each hook file | Its own bundle copy | The Codex hook is a separate text: apply the message edit to it, do not overwrite it |

`references/standard.md` exists only under `.agents` and its bundle copy. Its statements on the lock and on exit 75 remain true, so it is not edited.

### Instruction text

Replace text that becomes false; do not extend it, and do not edit text that stays true.

- `test-execution-policy/SKILL.md`: the introduction ("at most one suite runs on a machine at a time"), the configuration table, `Disable switches`, `## Machine Test-Suite Lock` (including the `XDG_STATE_HOME` statement), and the sentence of `## Hook` that says the second launcher waits and exits 75.
- `execution-environment/SKILL.md`: "one suite at a time per machine under the machine test-suite lock".
- Comment-based help in the changed scripts that describes the single exclusive lock.

Exit 75 still means "machine test-suite lock busy", so agents and other skills need no edit. Keep the words `machine test-suite lock`, which wording tests require.

### Tests

- All tests use injected seams: no temporary file, process, real wait, or access to the real lock directory. An in-memory file table models share modes and raises `IOException` on conflict; removing a simulated process's handles models a kill.
- Extend the existing suites for the three helpers, the repository configuration, the launcher, and the run scope. Change the hook suites only where they assert the replaced message.
- `PoshQC.McpTemplateLock.Tests.ps1` passes unchanged and guards the template contract.
- Concurrency cases run a second simulated launcher from inside a seam of the first, giving fixed interleavings.

## Out of Scope

- MCP template changes and the `.vscode` tasks that run tests without the launcher.
- Phase-gate work of #1334. Both items edit the two skill files; whichever merges second reconciles the text and regenerates.
- A separate memory budget, live load sampling, and a Windows lock probe.

## Acceptance Criteria

- [x] AC-1: A small selection runs while a full Pester suite is running in another worktree, or with another runner, when the budget allows it.
- [x] AC-2: Two runs whose combined declared cost exceeds the effective budget never overlap, including when two launchers attempt admission at the same time; a combined cost equal to the budget is admitted.
- [x] AC-3: A run whose cost exceeds the whole budget is admitted when nothing else runs and no overdue earlier waiter holds a reservation.
- [x] AC-4: A run that has waited 5 minutes and is still polling, or returns within 60 seconds of an exit 75, is not delayed by any later run; a later run that leaves room for it may still start.
- [x] AC-5: Two runs with the same worktree root and runner never overlap, and the run-scope record is written before the run is released.
- [x] AC-6: The budget held by a launcher that crashed or was killed, while running or during admission, is released at the next admission attempt without manual cleanup.
- [x] AC-7: Worker counts, test selection, coverage arguments, lane exclusions, the meaning of exit codes 75 and 2, and the results of `Get-TestSuiteRunScope` are unchanged.
- [x] AC-8: Every CPU cost in `config/test-execution-policy.json` equals the value that the Cost Measurement Method gives for a measurement recorded in this feature's `evidence/other/`; a suite or scope without a recorded measurement declares no value and costs 100, or the value of `full` for a selection.
- [x] AC-9: The configured budget satisfies the non-suite load rule of the Cost Measurement Method, using the load recorded in the same evidence.
- [x] AC-10: The hook denies an MCP Pester run exactly when that run could not be admitted, which is whenever any suite is running, and names a running suite from its run record.
- [x] AC-11: An old launcher or MCP template that uses the default state directory and a new launcher run never overlap, whichever starts first; new launchers with different `XDG_STATE_HOME` values share one state directory; and `PoshQC.McpTemplateLock.Tests.ps1` passes unchanged.
- [x] AC-12: `machineLock.cpuBudgetPercent: 0` allows one suite at a time, and a run started with 0 stays alone even when a later launcher has a higher budget.
- [x] AC-13: An out-of-range or non-integer value of a new configuration key stops the launcher with exit 2 and a `TEST_EXECUTION_POLICY_BLOCKED:` line that names the field, before any lock file is touched.
- [x] AC-14: A recorded Linux probe with real files shows that shared opens coexist, that shared and exclusive opens exclude each other in both directions, and that a killed holder's lock is released.
- [x] AC-15: No instruction or message in the changed files states that only one suite can run per machine or that the lock serializes suites; `Invoke-HarnessGeneration.ps1 -Check` reports no drift, and the helper, hook, and skill bundle copies match their sources.
- [x] AC-16: Each changed PowerShell file has line coverage of at least 85 percent, with no regression on changed lines, and the full toolchain passes.
