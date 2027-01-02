Timestamp: 2027-01-01T21-51
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <one file at a time> (without coverage), and a SCRATCH stopwatch script
EXIT_CODE: 0
Output Summary: after figures of the four source files of [P3-T1], without coverage, from real runs; all pass.

The before figures are in runtime-local-before. The moved blocks are not part of these figures: they run in the integration lane.

| File | Cases | Testsuite s | `BeforeDiscovery` s | `BeforeAll` s | Process starts | CI run 53187705660 s | Slowest CI evidence-table s |
|---|---|---|---|---|---|---|---|
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 9 | 0.6 | 0.00 | 0.00 | 0 | 126.1 | 194.8 |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1` | 11 | 0.6 | 0.00 | 0.01 | 0 | 0.8 | not an outlier |
| `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` | 32 | 0.7 | 0.00 | 0.01 | 0 | 0.8 | not an outlier |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1` | 4 | 0.5 | 0.00 | 0.01 | 0 | 1.0 | not an outlier |

## Per-`It` seconds

Cases of 0.5 s or more are listed by name; the remaining cases of a file are given as a count and a sum.

### `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1`

- 9 other cases: 0.32 in total, longest 0.12

### `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1`

- 11 other cases: 0.31 in total, longest 0.12

### `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1`

- 32 other cases: 0.41 in total, longest 0.06

### `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1`

- 4 other cases: 0.28 in total, longest 0.15
