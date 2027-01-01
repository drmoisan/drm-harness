# `cpu-based-local-test-admission` — User Story

- Issue: #1339
- Owner: drmoisan
- Status: Ready for planning
- Last Updated: 2026-12-31
- Rules, parameters, and failure cases: `spec.md`

## Story Statement

- As the repository owner, I want local test runs admitted by CPU cost, so that several agents can test at the same time without overloading the machine.
- As an agent that runs a small test selection, I want it to start while a large suite is running, so that I do not have to retry after a queue timeout.
- As an agent that runs a full suite, I want to keep my place while I wait, so that smaller runs do not delay me indefinitely.

## Problem / Why

The launcher allows one suite per machine, whatever it costs. The owner stated on 2026-12-31 that the limit exists to prevent excessive CPU usage. On that day a full Pester suite used about half of an 8-CPU machine while five other test runs waited, some of them small selections. A waiting run gives up after 90 seconds with exit 75, so agents write retry loops.

## Personas & Scenarios

**Personas**

- **Repository owner:** runs several orchestrations on one workstation that is also in interactive use, and needs it to stay responsive.
- **Testing agent:** runs selections after each task and full suites at the baseline and in final QA, within a limited tool-call time.

**Scenarios**

1. **Selection beside a full suite.** A full Pester suite runs in worktree A. An agent in worktree B starts a one-file Pester selection. Its cost fits the budget, so it starts at once.
2. **Two large suites.** An agent starts a second suite whose cost does not fit. It waits and exits 75 if no room appears. The agent runs the same command again and keeps its original place.
3. **Waiting full suite.** A full suite has waited for more than 5 minutes while selections keep arriving. From then on, only selections that leave room for it may start.
4. **Same worktree and runner.** Two Pester runs start in one worktree. The second waits even when the budget would allow it, because both write the same reports.
5. **Killed run.** A launcher is killed. The next run that tries to start frees its share of the budget.
6. **Return to one suite.** The owner sets `machineLock.cpuBudgetPercent` to 0, and suites run one at a time again.

## Acceptance Criteria

The identifiers and text match `spec.md`, which also holds the criteria for configuration errors, evidence, and delivery.

- [x] AC-1: A small selection runs while a full Pester suite is running in another worktree, or with another runner, when the budget allows it.
- [x] AC-2: Two runs whose combined declared cost exceeds the effective budget never overlap, including when two launchers attempt admission at the same time; a combined cost equal to the budget is admitted.
- [x] AC-3: A run whose cost exceeds the whole budget is admitted when nothing else runs and no overdue earlier waiter holds a reservation.
- [x] AC-4: A run that has waited 5 minutes and is still polling, or returns within 60 seconds of an exit 75, is not delayed by any later run; a later run that leaves room for it may still start.
- [x] AC-5: Two runs with the same worktree root and runner never overlap, and the run-scope record is written before the run is released.
- [x] AC-6: The budget held by a launcher that crashed or was killed, while running or during admission, is released at the next admission attempt without manual cleanup.
- [x] AC-7: Worker counts, test selection, coverage arguments, lane exclusions, the meaning of exit codes 75 and 2, and the results of `Get-TestSuiteRunScope` are unchanged.
- [x] AC-8: Every CPU cost in `config/test-execution-policy.json` equals the value that the Cost Measurement Method gives for a measurement recorded in this feature's `evidence/other/`; a suite or scope without a recorded measurement declares no value and costs 100, or the value of `full` for a selection.
- [x] AC-10: The hook denies an MCP Pester run exactly when that run could not be admitted, which is whenever any suite is running, and names a running suite from its run record.
- [x] AC-11: An old launcher or MCP template that uses the default state directory and a new launcher run never overlap, whichever starts first; new launchers with different `XDG_STATE_HOME` values share one state directory; and `PoshQC.McpTemplateLock.Tests.ps1` passes unchanged.
- [x] AC-12: `machineLock.cpuBudgetPercent: 0` allows one suite at a time, and a run started with 0 stays alone even when a later launcher has a higher budget.

## Non-Goals

- Limiting actual CPU use, sampling live load, or adding a separate memory budget.
- Changing the MCP templates, the `.vscode` tasks that run tests without the launcher, or the phase-gate work of #1334.
- Changing how many workers a suite uses or which tests it runs.
- Verifying lock behavior on Windows; this is recorded as a known limitation.
