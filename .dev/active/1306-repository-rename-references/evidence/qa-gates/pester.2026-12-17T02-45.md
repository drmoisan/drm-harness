# Final QC: pester full run

Timestamp: 2026-12-17T02-45
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one Invoke-PoshQCParallelTest run, 4 workers, wall-clock 499.97 s)
EXIT_CODE: 1
Output Summary: one test fails, and it is a host-tool failure unrelated to this change (see the deviation below); every other test passes. Totals summed from the per-shard JUnit files: 34452 tests, 34433 passed, 1 failed, 18 skipped. Because the run exited 1, the launcher wrote no merged JUnit or coverage file; figures are read from the per-shard files and merged per line (a line is covered when any shard covers it). Repo-wide line coverage of the 520-file population: 97.06% (52010 of 53586 lines). The baseline failure (FileSizePolicy repository gate, caused by the gitignored packages/mcp-server/resources directory of the old host) does not occur on this host because the directory is absent, so that test passes.
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 501

Host: Linux, PowerShell 7.7.1, Pester 6.2.0, PSScriptAnalyzer 1.25.0, Python 3.13.5 reachable only as python3 (no python or py on PATH), Poetry 2.5.1; actionlint not installed. The Phase 0 baseline was taken on another host.

## Failing test (not in the baseline)

- tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1: "enforce-parallel-drift-gate-helpers.ps1.cross-runtime binding of the unresolved-drift derivation.binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation". Error: "Expected a value, because the cross-runtime binding needs a Python interpreter, but got $null or empty." The test resolves its interpreter with Get-Command python or py (Application); this host has neither, only python3.

## Cause evidence (no assumption)

1. Get-Command python and Get-Command py each return 0 matches on this host.
2. The same test file run at the merge base (069a0eb4e6f0b88b85d57c823c11820ec1449d60, temporary detached worktree under SCRATCH, same host): exit 1, same failure. This change does not touch the file, the hook, or any Python file.
3. The same file run on the branch tree with a process-local PATH entry (a directory under SCRATCH holding a python link to the project .venv interpreter; no machine configuration changed, no system tool installed, no test edited): exit 0, 26 tests, 0 failures. That run also covers two lines of enforce-parallel-drift-gate-helpers.ps1 that the failed run missed; this accounts for the one-line difference in repo-wide covered lines (52010 against 52011 at baseline).

The failure is therefore caused by a missing python executable name on this host. It is reported to the orchestrator with the exact error above; the host was not changed.

## Skipped tests

18 skipped tests in five unchanged files (BlastRadius.Regression452, new-claude-worktree-session, PoshQC.Comprehensive, PreToolUseDispatch.Parity, test-execution-policy.Registration). The same five files run at the merge base on this host give 204 tests, 18 skipped, 0 failed, so the skips are host properties (platform and tool conditions in the tests), not effects of this change. The baseline artifact recorded 0 skipped on its host.

## Comparison with the Phase 0 baseline (pester.2026-12-11T18-57)

| Measure | Baseline | Final | Result |
|---|---|---|---|
| Tests | 34451 (34450 passed, 1 failed, 0 skipped) | 34452 (34433 passed, 1 failed, 18 skipped) | +1 test; failures differ by host (above) |
| Failing tests | FileSizePolicy.RepoGate (host state) | enforce-parallel-drift-gate-helpers cross-runtime binding (host tool) | both host-caused; neither touched by this change |
| Repo-wide line coverage | 97.06% (52011/53586) | 97.06% (52010/53586) | no drop in percent; one line explained above |
| Invoke-ProductRename.ps1 | 96.82% (152/157) | 96.82% (152/157) | same |
| Invoke-ProductRenameGuard.ps1 | 98.44% (63/64) | 98.44% (63/64) | same |
| ProductRename.Mapping.psm1 | 100.00% (221/221) | 100.00% (221/221) | same |
| ProductRename.Report.psm1 | 99.22% (128/129) | 99.22% (128/129) | same |
| ProductRename.Surface.psm1 | 100.00% (286/286) | 100.00% (286/286) | same |

All product-rename scripts stay at or above 85% line coverage with no drop.
