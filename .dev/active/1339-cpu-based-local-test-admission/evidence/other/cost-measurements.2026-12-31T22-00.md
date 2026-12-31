# Cost measurements (P2-T3)

Timestamp: 2026-12-31T22-00
Command: python3 -I SCRATCH/issue-1339-evidence.py SCRATCH/samples-p2t3.jsonl (rules of SCRATCH/issue-1339-cost.py)
EXIT_CODE: 0
Output Summary: Costs: `pester` full 65; `pester` selection 15; `pytest` full 55; `jest-extension` full 90; `jest` full 80; `bats` full 10. Not declared: `pytest` selection, `jest-extension` selection, `jest` selection, `bats` selection. Mean non-suite CPU load 22.3 percent gives a budget of 80. A one-file pester selection beside a full pester run costs 65 + 15 = 80 and fits.

## Machine and samples

- Logical CPUs: 8. Physical memory: 23.44 GB.
- Samples: 7841 rows at 2460 sample times, 2026-12-31T18:09:40Z to 2026-12-31T21:59:56Z, taken every 5 seconds from `/proc`. The file was copied when the last selection run of this task had ended, and all values come from that copy.
- The runs come from this worktree and from other worktrees of the same machine.

## Values

CPU percent is the highest eligible one-minute mean, or the mean of a shorter run. Memory percent is the highest summed PSS of the process tree. The value is the larger percent, rounded up to a multiple of 5. A run needs at least two samples with a started suite process.

| Suite | Scope | Runs seen | Runs with an eligible window | Selected run | Cores | CPU percent | Highest PSS (GB) | Memory percent | Value |
|---|---|---|---|---|---|---|---|---|---|
| `pester` | full | 19 | 11 | worktree 1332, 18:17:18Z | 4.84 | 60.5 | 10.82 | 46.2 | 65 |
| `pester` | selection | 55 | 24 | worktree 1335, 18:26:06Z | 1.10 | 13.8 | 1.64 | 7.0 | 15 |
| `pytest` | full | 5 | 3 | worktree 1335, 20:04:22Z | 4.19 | 52.3 | 2.05 | 8.7 | 55 |
| `pytest` | selection | 5 | 0 | - | - | - | - | - | not declared |
| `jest-extension` | full | 16 | 4 | worktree 1334, 18:27:31Z | 6.83 | 85.3 | 5.55 | 23.7 | 90 |
| `jest-extension` | selection | 3 | 0 | - | - | - | - | - | not declared |
| `jest` | full | 9 | 1 | worktree 1340, 18:29:22Z | 6.23 | 77.9 | 5.24 | 22.4 | 80 |
| `jest` | selection | 0 | 0 | - | - | - | - | - | not declared |
| `bats` | full | 5 | 4 | worktree 1294, 20:12:37Z | 0.58 | 7.3 | 0.13 | 0.6 | 10 |
| `bats` | selection | 0 | 0 | - | - | - | - | - | not declared |

A window is skipped when the machine was at least 95 percent busy while another launcher suite ran.

Notes on single values:

- `pytest` selection: all five SEL-PY runs of this feature, including the one extra run of this task (exit 0, 97 passed, 2 seconds), have only one 5-second sample with a started suite process. The extra run was not contended. One sample covers part of an interval in which the run was also idle, so it would understate the cost. No value is declared.
- `jest-extension` selection: all three SEL-JEST runs, including the one extra run of this task (exit 0, 53 passed, 7 seconds), have one such sample, each while the machine was at least 95 percent busy. No value is declared.
- `jest` selection and `bats` selection: no run of that form was sampled, or the form does not exist. No value is declared.
- Before each extra run the memory check was run, and a moment without another launcher suite was waited for within a limit of 8 minutes. The rule looked at contention only, not at measured values.
- `bats`: the sampler reads processes that exist at the sample time, so the CPU time of children that start and end within one interval is not attributed to the suite. While bats ran and the machine was not saturated, non-suite load was 0.3 cores (4 percent of the machine) above the other sample times. That share is part of the mean non-suite load, which lowers the budget. The same limit applies to short-lived children of the other suites.
- An undeclared `selection` costs the value of `full`: 55 for `pytest` and 90 for `jest-extension`. Such a selection therefore waits while a full pester run is in progress.
- `pytest` full: the skip rule is meant to remove windows that understate a cost, but it also removed the highest pytest window. That window has a mean of 5.98 cores (74.8 percent) while another suite ran, which is more than the eligible maximum of 52.3 percent. The method was applied as written, so the value is 55. The real cost of the first minute of a pytest run is about 75 percent, so 55 understates it. For the other suites no skipped window exceeds the eligible maximum.

## Selected runs

### `pester`, full

- Selected run: words `(none)`; 103 samples; window of 12 samples starting at sample 2; mean 4.84 cores.
- Highest PSS of the selected run: 10.82 GB. Highest PSS of all runs of this scope: 10.82 GB.
- Skipped windows in the selected run: 0 of 92. Skipped windows over all runs of this scope: 1765 of 2075. Highest mean of a skipped window: 3.96 cores (49.5 percent), not used.
- CPU cores per 5-second sample: 0.06, 4.47, 5.02, 4.08, 4.36, 5.41, 5.79, 5.75, 5.10, 4.81, 4.39, 4.65, 4.23, 2.97, 2.57, 2.33, 2.37, 2.85, 2.46, 3.03, 4.30, 4.31, 4.39, 4.72, 4.28, 4.62, 4.45, 4.22, 4.29, 4.34, 4.23, 4.17, 4.17, 4.09, 4.10, 4.14, 4.12, 4.09, 4.11, 4.15, 4.11, 4.11, 4.04, 4.46, 4.31, 4.39, 4.27, 4.14, 4.31, 4.14, 4.19, 4.25, 4.35, 4.34, 4.43, 4.27, 4.15, 4.07, 4.23, 4.28, 4.49, 3.49, 3.47, 3.20, 3.70, 4.41, 4.32, 4.21, 4.09, 4.16, 4.08, 4.52, 4.41, 3.40, 3.31, 4.50, 4.24, 2.36, 2.74, 3.30, 3.96, 4.40, 4.22, 4.60, 4.10, 4.21, 3.14, 3.15, 2.65, 3.21, 3.20, 3.06, 3.03, 3.02, 3.02, 2.05, 1.00, 1.01, 1.04, 1.02, 1.02, 1.01, 1.01.

### `pester`, selection

- Selected run: words `-TestPath tests/scripts/dev-tools/ReviewFinding.Tests.ps1`; 16 samples; window of 12 samples starting at sample 1; mean 1.10 cores.
- Highest PSS of the selected run: 1.4 GB. Highest PSS of all runs of this scope: 1.64 GB.
- Skipped windows in the selected run: 0 of 5. Skipped windows over all runs of this scope: 469 of 625. Highest mean of a skipped window: 1.03 cores (12.9 percent), not used.
- CPU cores per 5-second sample: 1.22, 1.19, 1.03, 1.54, 1.11, 1.00, 1.04, 1.01, 1.02, 1.01, 0.98, 1.06, 1.01, 1.02, 1.01, 1.07.

### `pytest`, full

- Selected run: words `--cov --cov-branch --cov-report=term --cov-report=json:<path>`; 39 samples; window of 12 samples starting at sample 9; mean 4.19 cores.
- Highest PSS of the selected run: 2.01 GB. Highest PSS of all runs of this scope: 2.05 GB.
- Skipped windows in the selected run: 14 of 28. Skipped windows over all runs of this scope: 135 of 163. Highest mean of a skipped window: 5.98 cores (74.8 percent), not used.
- CPU cores per 5-second sample: 1.54, 6.20, 5.81, 4.92, 6.45, 5.58, 6.40, 5.71, 6.27, 6.18, 6.26, 6.40, 5.61, 3.92, 4.01, 2.72, 1.91, 2.11, 2.07, 2.78, 2.91, 2.99, 2.48, 1.72, 1.71, 1.85, 1.73, 1.81, 1.92, 1.02, 0.79, 0.93, 0.75, 0.90, 1.06, 0.66, 0.66, 1.18, 0.17.

### `jest-extension`, full

- Selected run: words `--coverage --coverageReporters=text-summary --coverageReporters=json-summary --coverageReporters=lcov`; 6 samples; window of 6 samples starting at sample 1; mean 6.83 cores.
- Highest PSS of the selected run: 4.73 GB. Highest PSS of all runs of this scope: 5.55 GB.
- Skipped windows in the selected run: 0 of 1. Skipped windows over all runs of this scope: 9 of 13. Highest mean of a skipped window: 4.53 cores (56.6 percent), not used.
- CPU cores per 5-second sample: 5.94, 6.78, 6.92, 7.05, 7.04, 7.23.

### `jest`, full

- Selected run: words `--coverage`; 8 samples; window of 8 samples starting at sample 1; mean 6.23 cores.
- Highest PSS of the selected run: 5.24 GB. Highest PSS of all runs of this scope: 5.24 GB.
- Skipped windows in the selected run: 0 of 1. Skipped windows over all runs of this scope: 5 of 6. Highest mean of a skipped window: 2.51 cores (31.4 percent), not used.
- CPU cores per 5-second sample: 0.36, 7.13, 7.54, 6.91, 6.76, 7.11, 7.03, 7.00.

### `bats`, full

- Selected run: words `(none)`; 40 samples; window of 12 samples starting at sample 9; mean 0.58 cores.
- Highest PSS of the selected run: 0.11 GB. Highest PSS of all runs of this scope: 0.13 GB.
- Skipped windows in the selected run: 2 of 29. Skipped windows over all runs of this scope: 154 of 218. Highest mean of a skipped window: 0.43 cores (5.4 percent), not used.
- CPU cores per 5-second sample: 0.10, 0.01, 0.02, 0.06, 0.02, 0.00, 0.00, 0.49, 0.60, 0.57, 0.55, 0.55, 0.58, 0.61, 0.59, 0.59, 0.58, 0.58, 0.60, 0.60, 0.01, 0.03, 0.01, 0.02, 0.01, 0.01, 0.02, 0.01, 0.33, 0.65, 0.45, 0.01, 0.01, 0.01, 0.02, 0.02, 0.00, 0.01, 0.00, 0.01.

## Budget

- Mean non-suite CPU load: 22.27 percent of the logical CPUs over 2460 sample times.
- 100 minus that load is 77.73. The nearest multiple of 5 is **80**.
- The mean is close to a rounding boundary: a mean above 22.5 percent would give 75.

Non-suite memory, recorded as information and not used by the rule (physical memory minus available memory minus the summed PSS of the running suites):

| Mean | 90th percentile | Highest | Budget from the mean |
|---|---|---|---|
| 20.7 percent | 25.6 percent | 30.8 percent | 80 (from 79.26) |

The memory figures use the 1533 sample times that carry available memory. The budget from memory is not lower than the configured budget.

## One-file pester selection beside a full pester run

65 + 15 = 80. The budget is 80. The selection fits, with no room to spare. No sample or value was chosen to reach this result.
