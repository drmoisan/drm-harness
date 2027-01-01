# Pass-after regression run (P2-T3)

Timestamp: 2026-12-31T21-59
Command: env XDG_STATE_HOME=W/artifacts/test-state sh W/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath (the 111-file union listed in evidence/qa-gates/phase-gate.P2.*.md)
EXIT_CODE: 0
Output Summary: 3025 passed, 0 failed, 0 skipped with the fix in both DocsFinding.psm1 copies. Each of the 6 tests recorded as failing in fail-before.*.md passes.

| Test that failed before the fix | Result after the fix |
|---|---|
| `appends a warning FINDINGS_LIMIT marker when every dropped finding is warning or info` | Passed |
| `appends a warning FINDINGS_LIMIT marker when only a kept finding is error` | Passed |
| `preserves Test-DocsFindingHasError across the bound: no error` | Passed |
| `yields no error finding when an already bounded warning-only set is bounded again` | Passed |
| `bounds an exit-0 result of 101 warnings with a warning FINDINGS_LIMIT marker` | Passed |
| `accepts the exit-0 envelope of 101 warning findings` | Passed |
