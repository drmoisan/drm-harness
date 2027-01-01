# Task check P2-T1

Timestamp: 2026-12-31T21-42
Command: `env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <SEL-PS and SEL-WORDING files>`
EXIT_CODE: 0
Output Summary: Format and analyzer clean. SEL-PS and SEL-WORDING: 4522 tests, 0 failed, 2 skipped. SEL-PY and SEL-PY-BRIEF: 141 passed. SEL-JEST and SEL-JEST-BRIEF: 76 passed. origin/main was merged and npm ci exited 0 in both folders before the task.

## Changed files

- `.agents/skills/test-execution-policy/SKILL.md`
- `.claude/skills/test-execution-policy/SKILL.md`
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/SKILL.md`
- `.agents/skills/execution-environment/SKILL.md`
- `.claude/skills/execution-environment/SKILL.md`
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`
- `.agents/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1`
- `.claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1`
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1`
- `.claude/hooks/test-execution-lock-decision.ps1`
- `.codex/hooks/test-execution-lock-decision.ps1`
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/test-execution-lock-decision.ps1`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/test-execution-lock-decision.ps1`
- `.claude/hooks/test-execution-lock.ps1`
- `.codex/hooks/test-execution-lock.ps1`
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/test-execution-lock.ps1`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/test-execution-lock.ps1`
- `.claude/hooks/enforce-test-execution-policy.ps1`
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-test-execution-policy.ps1`
- `.codex/hooks/enforce-test-execution-policy.ps1`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-test-execution-policy.ps1`
- `tests/scripts/claude-runtime/test-execution-admission-wording.Tests.ps1`
- `tests/scripts/claude-hooks/test-execution-lock-decision.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-test-execution-policy.Tests.ps1`
- `tests/scripts/codex-hooks/enforce-test-execution-policy.Tests.ps1`
- `.dev/engineering/process-reductions/patches/0014-targeted-test-cadence.patch`

## Selection and rule

SEL-PS, SEL-WORDING, SEL-PY, SEL-PY-BRIEF, SEL-JEST, and SEL-JEST-BRIEF, as the plan names them: the mirrored tests of the changed files and every test file that reads the changed text. Added, because they load the ledger: `ProcessReductionChain`, `ProcessReductionLedger`, `ProcessReductionLedger.Index`, and `ProcessReductionLedger.Replay` in `tests/scripts/dev-tools/`.

## Commands

| Step | Command | Exit code | Result |
|---|---|---|---|
| Merge | `git merge --no-ff origin/main` | 0 | merge commit `905a04aa0`, no conflict |
| Dependencies | `npm ci` in the root | 0 | 0 vulnerabilities |
| Dependencies | `npm ci` in `extensions/drm-harness` | 0 | 0 vulnerabilities |
| Format and lint | `Invoke-Formatter` and `Invoke-ScriptAnalyzer` with `pssa.settings.psd1` over the changed PowerShell files (one file per group of identical copies) | 0 | 0 findings; the first pass rewrote the indentation of one line in the new wording test, the next pass rewrote nothing |
| Generator | `Invoke-HarnessGeneration.ps1`, then the bundle copies | 0 | all copies identical |
| Type check | not applicable to PowerShell | - | - |
| Unit, SEL-PS and SEL-WORDING | `env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <SEL-PS and SEL-WORDING files>` | 0 | 4522 tests, 0 failed, 2 skipped, 4 workers |
| Unit, SEL-PY and SEL-PY-BRIEF | `env -u VIRTUAL_ENV XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <SEL-PY and SEL-PY-BRIEF files>` | 0 | 141 passed, 1.6 s |
| Unit, SEL-JEST and SEL-JEST-BRIEF | `env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <SEL-JEST and SEL-JEST-BRIEF files>` | 0 | 7 suites and 76 tests passed, 2.5 s |

## Notes

- Every TEXT and HOOK case of the inventory passes.
- Earlier attempts: one start ended with launcher exit 75, because a launcher without this change held the lock exclusively in another worktree. The next run had 14 failures. Twelve were a defect of the new wording test: an unescaped `$` in a double-quoted pattern; the `$` is now escaped and the assertions are unchanged. Two were `PRC-LEDGER-CHAIN-HOLDS` and `PRC-LEDGER-SUBCHAIN-HOLDS`.
- Ledger: the plan states that no stored patch holds text that this feature changes. That is not correct for `0014-targeted-test-cadence.patch`: P1-T5 changed lines inside its recorded regions of the launcher copies, `Invoke-TestSuite.Tests.ps1`, and `Invoke-TestSuite.RunScope.Tests.ps1`. As `## Revert Order` of the ledger README requires, the six affected patch sections were regenerated so that they carry the edits of this feature in both images. No reduction and no ledger entry was added.
- P1-T6 did not show this, because the ledger test is part of SEL-WORDING only.
