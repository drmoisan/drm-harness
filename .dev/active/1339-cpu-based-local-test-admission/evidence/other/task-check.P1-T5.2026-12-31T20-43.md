# Task check P1-T5

Timestamp: 2026-12-31T20-43
Command: `env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <SEL-PS files>`
EXIT_CODE: 0
Output Summary: Format and analyzer clean. SEL-PS: 2671 tests, 0 failed, 2 skipped. SEL-PY: 97 passed. SEL-JEST: 53 passed. Launcher: 378 lines, 94.2 percent line coverage (baseline 93.89).

## Changed files

- `.agents/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1`
- `.claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1`
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1`
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Admission.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.RunScope.Tests.ps1`

## Selection and rule

SEL-PS, SEL-PY, and SEL-JEST, as the plan names them: the mirrored tests of the changed launcher, every test file that loads or names it, and the contract tests that read the skill and bundle copies.

## Commands

| Step | Command | Exit code | Result |
|---|---|---|---|
| Format and lint | `Invoke-Formatter` and `Invoke-ScriptAnalyzer` with `pssa.settings.psd1` over the changed PowerShell files (one file per group of identical copies) | 0 | 0 files rewritten, 0 findings |
| Generator | `Invoke-HarnessGeneration.ps1`, then the `.agents` bundle copy | 0 | 4 of 4 copies identical, compared before the first launcher run |
| Type check | not applicable to PowerShell | - | - |
| Unit, SEL-PS | `env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <SEL-PS files>` | 0 | 2671 tests, 0 failed, 2 skipped, 241.3 s, 4 workers |
| Unit, SEL-PY | `env -u VIRTUAL_ENV XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <SEL-PY files>` | 0 | 97 passed, 1.4 s |
| Unit, SEL-JEST | `env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <SEL-JEST files>` | 0 | 4 suites and 53 tests passed, 5.2 s |

## Notes

- Every LAUNCH case of the inventory passes. The `RSCOPE-LAUNCH-*` assertions are unchanged; only their fixture changed.
- The SEL-PS run was the first real run of the new launcher: while it ran, the lock directory held `admission.lock`, `test-suite.lock`, and one `run.<guid>.json`; after it, the run record was gone.
