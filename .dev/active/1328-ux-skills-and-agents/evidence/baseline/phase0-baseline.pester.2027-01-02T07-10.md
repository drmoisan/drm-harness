# Phase 0 baseline: pester (#1328)

Timestamp: 2027-01-02T06-57
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (one full `Invoke-PoshQCParallelTest` in coverage mode; the launcher named by its absolute path in the item worktree; `.venv/bin` of the worktree appended to `PATH`)
EXIT_CODE: 0
Output Summary: 43838 tests: 43825 passed, 0 failed, 0 errors, 13 skipped. Repo-wide line coverage 97.31 percent (58586 of 60205). `.claude/lib/codex-routing/CodexDeployment.psm1` line coverage 100.00 percent (68 of 68).

Head: 3f7ae43372aa0bdf828dfde2b0c746ccdf7ee579
Baseline source: local run. The child records `child_ci: integration_only`, so its `Phase 0 baseline` is a local run (`## Phase 0 Requirements` of `atomic-plan-contract`).
Pass type: full
Tier: CURRENT
Duration seconds: 430
Queue timeouts (launcher exit 75): 0
Failing tests: none, so no cause or disposition is recorded.
Scope: this is the first full run on the tree that combines #1327 with #1370, #1307, #1368, and #1378.

## Completeness

Git tracks 1090 Pester test files below the scan folders. 8 belong to the integration or golden lanes and run in CI only; the other 1082 each have a result in the JUnit report. None is missing, and no lane file is a UX suite.

## Coverage

| File | Covered / total | Line coverage |
| --- | --- | --- |
| Repository | 58586 / 60205 | 97.31% |
| `.claude/lib/codex-routing/CodexDeployment.psm1` | 68 / 68 | 100.00% |

PowerShell has no branch measurement. The Python and TypeScript files of the plan are measured in the `pytest` and `jest-extension` baselines.

## Skipped tests

Each of the 13 skips is declared in its test file; none is in a UX suite.

| Test file | Count | Declared reason |
| --- | --- | --- |
| `PoshQC.Comprehensive.Tests.ps1` (`Install-PoshQCTool`) | 7 | unconditional `-Skip`: the package commands cannot be mocked reliably |
| `new-claude-worktree-session.Tests.ps1` | 2 | Windows only |
| `test-execution-policy.Registration.Tests.ps1` | 2 | the case applies to the Codex registry only |
| `BlastRadius.Regression452.Tests.ps1` | 1 | the tolerance layer of #722 is absent |
| `BlastRadiusSpeedFirst.Tests.ps1` | 1 | the absent-key fixture is decided by the entry point |

The working tree was clean after the run.
