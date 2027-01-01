Timestamp: 2027-01-01T22-23
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <one file at a time> (without coverage), and a SCRATCH stopwatch script
EXIT_CODE: 0
Output Summary: after figures of the five shared-scan guards and both direct-planner twins, without coverage, from real runs; all pass. The DD-6 decision of each file is below.

## DD-6 decisions

The rule takes the slowest CI figure, the local after seconds, and the local before seconds. The value computed from them is used for the decision only and is not recorded.

| File | Slowest CI s | Local before s | Local after s | At or above 60 s by the rule |
|---|---|---|---|---|
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 255.2 | 26.4 | 7.3 | YES |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 217.5 | 27.9 | 9.1 | YES |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 167.3 | 17.8 | 1.7 | no |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | 65.0 | 9.4 | 5.9 | no |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 75.6 | 9.1 | 2.6 | no |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 38.2 | 16.1 | 8.6 | no |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 83.8 | 17.5 | 8.8 | no |

## Further pass and residuals

After the planned shared computations, `hook-imported-modules-no-stdout` measured 9.5 s and `hook-dependency-guard-completeness` 10.8 s, both at or above the limit by the rule. The one further pass, inside the same files, made these changes:

- One syntax-tree walk with a visitor replaces two predicate walks per script in `Find-HookScriptEdge`. The cold edge scan of the repository root fell from about 4.5 s to 2.6 s.
- `Test-HookGraphStopPreference` uses one search instead of splitting the text for every edge.
- Each root is scanned through a reader that reads a path once, and the stdout findings of a text that both roots hold are computed once.

The scanned sets and results stayed byte-identical (shared-scan-identity). The table above holds the figures after this pass. The last measurement ran while other suites loaded the host (load average about 5; the earlier ones about 3).

| Residual file | Attribution |
|---|---|
| `hook-imported-modules-no-stdout.Tests.ps1` | One parse and edge scan of each of 277 distinct script texts, and one stdout scan of each of 225 targets; every remaining computation runs once. |
| `hook-dependency-guard-completeness.Tests.ps1` | The same edge scan, and 816 cases. |

Both decisions use the slowest CI figure of the evidence tables. In the baseline CI run 53187705660 the two files took 255.0 s and 113.2 s. The PR-head run decides AC-17; until then AC-17 stays unchecked. The limit is not changed.

## After figures

| File | Cases | Testsuite s | `BeforeDiscovery` s | `BeforeAll` s | Process starts | CI run 53187705660 s | Slowest CI evidence-table s |
|---|---|---|---|---|---|---|---|
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 25 | 7.3 | 0.00 | 0.00 | 0 | 255.0 | 255.2 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 816 | 9.1 | 0.07 | 0.00 | 0 | 113.2 | 217.5 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 10 | 1.7 | 0.00 | 0.00 | 0 | 62.0 | 167.3 |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | 46 | 5.9 | 0.00 | 0.01 | 0 | 17.9 | 65.0 |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 8 | 2.6 | 0.00 | 0.03 | 0 | 75.6 | 74.6 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 308 | 8.6 | 0.02 | 0.15 | 0 | 38.2 | not an outlier |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 308 | 8.8 | 0.02 | 0.12 | 0 | 83.8 | not an outlier |

## Per-`It` seconds

Cases of 0.5 s or more are listed by name; the remaining cases of a file are given as a count and a sum.

### `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1`

- 6.15: hook-imported modules write nothing to the success or warning stream (issue #792).N1: repository reports no success- or warning-stream write in any module or helper imported by a registered hook
- 0.70: hook-imported modules write nothing to the success or warning stream (issue #792).N1: mirror reports no success- or warning-stream write in any module or helper imported by a registered hook
- 23 other cases: 0.19 in total, longest 0.04

### `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`

- 816 other cases: 8.75 in total, longest 0.25

### `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1`

- 0.82: named import-failure handler exemptions guard (issue #786).G1: repository finds every named handler exemption at its handler site
- 0.58: named import-failure handler exemptions guard (issue #786).G1: mirror finds every named handler exemption at its handler site
- 8 other cases: 0.06 in total, longest 0.02

### `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`

- 46 other cases: 0.44 in total, longest 0.07

### `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1`

- 2.35: enforcement hooks supply the checkpoint path explicitly.every production call to Invoke-OrchestratorStatePreflight supplies CheckpointPath explicitly
- 7 other cases: 0.07 in total, longest 0.04

### `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`

- 308 other cases: 8.12 in total, longest 0.21

### `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`

- 308 other cases: 8.28 in total, longest 0.22
