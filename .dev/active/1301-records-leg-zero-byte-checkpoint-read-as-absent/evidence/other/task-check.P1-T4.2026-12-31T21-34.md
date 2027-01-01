# Task check P1-T4

Timestamp: 2026-12-31T21-34
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1

Changed files: `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1`.
Selection: that test file (rule: the changed test file is its own selection).
Format: mcp__drm-harness__run_poshqc_format over tests/scripts/claude-hooks, ok=true; the diff of the tree was limited to the test file.
Lint: Invoke-ScriptAnalyzer with the repository settings, exit 0, 0 findings.
Type check: not applicable (PowerShell).

Output Summary:
- Absent-path assertion tightened to `($null -eq $missing) | Should -BeTrue`; the test `reads a committed file and returns $null for an absent one through the file-text seam` passed on the unfixed tree.
- Selection totals: 30 tests, 27 passed, 3 failed (the three expected rows).

Note: the rows of P1-T1 to P1-T4 were written before this one shared run, so the four task checks cite the same run.
An earlier lint pass reported two PSReviewUnusedParameter findings on the `$Root` parameter of the two new git stubs; `$null = $Root` was added before this run.
