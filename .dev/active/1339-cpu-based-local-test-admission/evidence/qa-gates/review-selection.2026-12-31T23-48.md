# Pester selection at the reviewed head (feature review)

Timestamp: 2026-12-31T23-48
Command: sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <24 test files>
EXIT_CODE: 0
Output Summary: 1861 tests at head f31f36d193e07ce1ccaecd92cac3252a5cebb407: 0 failures, 0 errors, 2 disabled; 4 workers, 147 seconds. Every changed measured PowerShell line is covered.

Reason: the coverage report left by the second sync check came from a selection that does not load the launcher or the hooks, so it could not supply per-file figures for all changed files.

Selection: the test-execution policy, lock, admission, wording, launcher, and hook suites (Claude and Codex), the helper identity and template-lock suites, `HarnessGeneration.RepoGate`, the process-reduction ledger suites, the Python-invocation scan, and the `DocsFinding` and `DocsSchemaContract` suites from main. The run used the default machine lock directory and was admitted on its first attempt. After the run the directory held no run record and no ticket.

| File | Lines covered | % | Changed lines covered |
|---|---|---|---|
| `.claude/hooks/enforce-test-execution-policy.ps1` | 118/132 | 89.39 | 1/1 |
| `.claude/hooks/test-execution-lock-decision.ps1` | 130/130 | 100.0 | 87/87 |
| `.claude/hooks/test-execution-lock.ps1` | 126/127 | 99.21 | 90/90 |
| `.claude/hooks/test-execution-policy.ps1` | 179/179 | 100.0 | 7/7 |
| `.claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1` | 130/138 | 94.2 | 39/39 |
| `.codex/hooks/enforce-test-execution-policy.ps1` | 135/137 | 98.54 | 1/1 |
| `.codex/hooks/test-execution-lock-decision.ps1` | 130/130 | 100.0 | 87/87 |
| `.codex/hooks/test-execution-lock.ps1` | 127/127 | 100.0 | 90/90 |
| `.codex/hooks/test-execution-policy.ps1` | 179/179 | 100.0 | 7/7 |

These are per-file figures of a selection. They are not repository-wide figures. The Claude hook file has 121/132 (91.67 percent) in the full run, because further suites outside this selection cover it.
