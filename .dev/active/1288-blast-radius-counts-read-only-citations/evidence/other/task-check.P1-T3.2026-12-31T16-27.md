# Task check P1-T3

Timestamp: 2026-12-31T16-27
Command: sh SCRATCH/issue-1288-static-sel.sh (Invoke-Formatter check and PSScriptAnalyzer); sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed files: tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1.
- Selection rule: the changed file is itself a test file; it is the selection.
- Format check: exit 0, 0 findings. PSScriptAnalyzer: first pass 1 finding (PSReviewUnusedParameter on the new mock's Path parameter), fixed by using the parameter; second pass exit 0, 0 findings, and the selection was re-run.
- Pester selection: exit 1 (expected), 6 passed, 1 failed.
- Expected failure ([expect-fail]): access-paths derives read paths from a plan write set (Expected 'docs/rule.md', but got $null).
- Passing: access-paths exits 1 with the failure prefix for an unreadable plan path; access-paths returns derived read paths per item (unchanged); the four test-precedence cases.
