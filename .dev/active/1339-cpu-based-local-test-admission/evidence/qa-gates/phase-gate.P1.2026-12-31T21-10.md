# Phase gate P1

Timestamp: 2026-12-31T21-10
Command: `env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <SEL-PS files>`
EXIT_CODE: 0
Output Summary: One clean pass. Static stages report no rewrite, finding, leak, or drift. SEL-PS: 2671 tests, 0 failed, 2 skipped. SEL-PY: 97 passed. SEL-JEST: 53 passed.

Tree: the commit of P1-T5.

## Stages

| Stage | Command | Exit code | Result |
|---|---|---|---|
| 1 Format | PoshQC formatter over the repository | 0 | 0 files rewritten |
| 2 Lint | PoshQC analyzer over the repository | 0 | 0 findings |
| 3 Type check | no Python or TypeScript file changed in this phase | - | not applicable |
| 4 Architecture | PowerShell test leak scan | 0 | 992 files, 0 failures |
| 6 Contract | `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |
| 5 Unit, SEL-PS | `env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <SEL-PS files>` | 0 | 2671 tests, 0 failed, 2 skipped, 195.7 s, 4 workers |
| 5 Unit, SEL-PY | `env -u VIRTUAL_ENV XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <SEL-PY files>` | 0 | 97 passed, 1.7 s |
| 5 Unit, SEL-JEST | `env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <SEL-JEST files>` | 0 | 4 suites and 53 tests passed, 4.5 s |

## Unit selection

Rule: the union of the test selections of P1-T1 to P1-T5, which the plan names SEL-PS, SEL-PY, and SEL-JEST. The gate measures no coverage.

- `tests/scripts/claude-hooks/test-execution-admission-cost.Tests.ps1`
- `tests/scripts/claude-hooks/test-execution-admission-decision.Tests.ps1`
- `tests/scripts/claude-hooks/test-execution-admission.Tests.ps1`
- `tests/scripts/claude-hooks/test-execution-command-form.Tests.ps1`
- `tests/scripts/claude-hooks/test-execution-lock-decision.Tests.ps1`
- `tests/scripts/claude-hooks/test-execution-lock.Tests.ps1`
- `tests/scripts/claude-hooks/test-execution-policy.Registration.Tests.ps1`
- `tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1`
- `tests/scripts/claude-hooks/test-execution-policy.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-test-execution-policy.Tests.ps1`
- `tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1`
- `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1`
- `tests/scripts/claude-hooks/validate-feature-review-coverage.RunScope.Tests.ps1`
- `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`
- `tests/scripts/codex-hooks/enforce-test-execution-policy.Tests.ps1`
- `tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/Invoke-PesterSuite.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Admission.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.RunScope.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceCoverage.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1`
- `tests/scripts/powershell/PoshQC/PoshQC.McpTemplateLock.Tests.ps1`
- `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`
- `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`
- `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`
- `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`
- `tests/scripts/dev_tools/atomic_executor/test_qc_runner_expectations.py`
- `extensions/drm-harness/test/lib/push-down/push-down-harness.real-bundle.test.ts`
- `extensions/drm-harness/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts`
- `extensions/drm-harness/test/lib/push-down/claude-pack-manifest-completeness.test.ts`
- `extensions/drm-harness/test/lib/push-down/push-down-shared-layer.test.ts`

## Unmodified test files

`git diff --stat origin/main...HEAD` over `PoshQC.McpTemplateLock.Tests.ps1` and `test-execution-lock.Tests.ps1` is empty (merge base `e263b6165`).
