# Fail-before regression run (P1-T6)

Timestamp: 2026-12-31T21-31
Command: env XDG_STATE_HOME=W/artifacts/test-state sh W/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1 tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 86 passed, 6 failed, 0 skipped on the unfixed production tree. `accepts the exit-0 envelope of 101 warning findings` failed with `Expected 0, because the envelope must satisfy its schema; returned findings: DOCS_SCHEMA_VALUE_NOT_ALLOWED at /findings/100/severity, but got 1.`

## Failing tests (exactly the set expected by P1-T1 to P1-T5)

| Task | File | Test | Failure |
|---|---|---|---|
| P1-T1 | DocsFinding.Tests.ps1 | `appends a warning FINDINGS_LIMIT marker when every dropped finding is warning or info` | expected severity `warning`, was `error` |
| P1-T1 | DocsFinding.Tests.ps1 | `appends a warning FINDINGS_LIMIT marker when only a kept finding is error` | expected severity `warning`, was `error` |
| P1-T2 | DocsFinding.Tests.ps1 | `preserves Test-DocsFindingHasError across the bound: no error` | expected `$false`, was `$true` |
| P1-T3 | DocsFinding.Tests.ps1 | `yields no error finding when an already bounded warning-only set is bounded again` | expected 0 error findings, was 1 |
| P1-T4 | DocsFinding.Tests.ps1 | `bounds an exit-0 result of 101 warnings with a warning FINDINGS_LIMIT marker` | expected severity `warning`, was `error` |
| P1-T5 | DocsSchemaContract.Tests.ps1 | `accepts the exit-0 envelope of 101 warning findings` | `DOCS_SCHEMA_VALUE_NOT_ALLOWED` at `/findings/100/severity` |

Every other test in the selection passed. `.claude/lib/docs/DocsFinding.psm1` and its bundle copy were unmodified (SHA-256 5bf50091e70146b4b7d727e4fb4be555beb230403bf9e6f0fb99f0d136b6b001 for both).
