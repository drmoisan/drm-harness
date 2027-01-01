Timestamp: 2027-01-01T20-56
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 (without coverage), and a SCRATCH stopwatch script for the discovery and setup seconds
EXIT_CODE: 0
Output Summary: 931 passed, 0 failed. The testsuite time fell from 82.2 s to 62.2 s on this host without coverage. By the DD-6 rule the file is not shown to be below 60 s on the CI host, so a residual is recorded and AC-17 and AC-23 stay unchecked.

All figures are without coverage, from real runs on one shared host. They are usable as ratios only.

| Measure | Before | After |
|---|---|---|
| Testsuite seconds | 82.2 | 62.2 |
| `BeforeDiscovery` seconds | 20.18 | 0.05 |
| `BeforeAll` seconds | 20.09 | 26.72 |
| Process starts | 0 | 0 |
| Cases | 716 | 931 |

The case count rises because the discovery phase no longer selects the suites with a probe seam: an `AC-6` row now exists for every discovered suite. The `BeforeAll` time rises because the parses that the discovery phase made are now made there, once.

## DD-6 decision

- Slowest CI figure of the file in the evidence tables: 654.9 s (CI run 53187705660: 333.5 s).
- Local after 62.2 s, local before 82.2 s.
- The value computed from these three inputs is above the 60 s limit, so one further pass inside the same files was required.

Further pass: two more memos were prototyped in SCRATCH, one for the requirement list and one for the library-directory list. Neither changed the measured time beyond the run-to-run variation, so neither was added. No other repeated computation was found inside the files of the task.

## Residual and attribution

1. `Get-EpicStateIsolationVariableBinding` in `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1` walks the full syntax tree of a suite two times for every variable of every load expression. It is called by the variable-load report in `BeforeAll`, and was measured at about 17.5 s of the 26.72 s. The file is outside this plan's Write Set and is not changed.
2. The first parse and analysis of each suite's loaded sources takes about 9.6 s. Each text is parsed once.
3. The remaining time is the cost of 931 rows.

Follow-up required: one index of bindings per suite syntax tree in `EpicStateIsolation.HookReference.Helpers.ps1`. Until then AC-17 and AC-23 stay unchecked. The limit is not changed.

## Selection

The eight guard suites passed: 1060 cases, 0 failed, 0 skipped (Discovery 931, HookReference 44, base 25, Branches 22, Memo 10, Predicate 10, Probe 10, BlockContext 8).

## After measurements

| File | Cases | Testsuite s | `BeforeDiscovery` s | `BeforeAll` s | Process starts | CI run 53187705660 s | Slowest CI evidence-table s |
|---|---|---|---|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 931 | 62.2 | 0.05 | 26.72 | 0 | 333.5 | 654.9 |

## Per-`It` seconds

Cases of 0.5 s or more are listed by name; the remaining cases of a file are given as a count and a sum.

### `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`

- 1.89: discovery guard (both hook surfaces).AC-5 process-spawning report codex-hooks
- 1.05: discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-absolute-paths.Tests.ps1 complies with the baseline isolation form for every closure seam
- 0.65: discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/CleanupWorktreeManifestGateMatrix.Tests.ps1 complies with the baseline isolation form for every closure seam
- 0.64: discovery guard (both hook surfaces).AC-5 process-spawning report claude-hooks
- 927 other cases: 16.39 in total, longest 0.48
