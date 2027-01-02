# Final Pester Suite (P2-T2)

Timestamp: 2027-01-02T14-33
Command: env PATH=<session PATH plus the worktree .venv/bin> sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Output Summary: 39680 tests, 0 failed, 13 skipped. Repository line coverage 97.25 (55384 of 56951 lines).
Pass type: full
Tier: CURRENT
Restart reason: one test needs an executable named python, which was not on PATH in the first pass (see below)
Trigger files: none
Duration seconds: 361

| Scope | Baseline line coverage (CI) | Post-change line coverage (local) | Threshold |
|---|---|---|---|
| Repository | 97.33 | 97.25 | 85 |
| scripts/dev-tools/Invoke-FullRelease.ps1 | 91.35 | 91.35 (95 of 104) | 85 |
| scripts/dev-tools/Invoke-FullReleaseFlow.ps1 | 94.37 | 94.37 (134 of 142) | 85 |

## Changed-Line Coverage

- Invoke-FullRelease.ps1: all 3 changed executable lines are covered: both npm version calls and the entry-point call.
- Invoke-FullReleaseFlow.ps1: 2 of the 3 changed executable lines are covered: the Invoke-FullRelease.ps1 child call and the entry-point call.
- The third line is the existing default value of the script parameter RepoRoot. This change adds only a trailing comma to it. The report lists it as not covered. The file has the same coverage figure as the baseline, so the change adds no uncovered line. The expression runs whenever a suite dot-sources the script without -RepoRoot, but Pester does not record it.

## Baseline Comparison

The baseline is CI merge-base evidence from Windows shards, and this run is local on Linux. The drop comparison is therefore CI against CI at S9. The difference of 0.08 points in the repository figure is not judged here.

## First Pass

- The first full run exited 1 with 1 failure: "binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation" in tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1.
- Cause: the test looks up an application named python or py. This host has only python3 on PATH.
- The branch cannot have caused it: the test file, the hook, and the Python module have no diff from the merge base. Run alone at the same commit, the suite exits 1 without python on PATH and exits 0 with the worktree virtual environment on PATH.
- The second full run above used that environment. No test was skipped, removed, or changed.
