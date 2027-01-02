# Task check [P2-T2] (issue #1330)

Timestamp: 2027-01-02T10-03
Command: `Invoke-HarnessGeneration.ps1 -Surface skills`, then `-Check`; format and `Invoke-ScriptAnalyzer` over the two changed test files; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh` with `pester -TestPath tests/scripts/claude-runtime tests/scripts/harness tests/scripts/harness-generation`, with `pytest tests/scripts/dev_tools --no-cov` (`VIRTUAL_ENV` unset), and with `jest-extension push-down`
EXIT_CODE: 0 for each command
Output Summary: `-Check` reports no drift; 0 format or analyzer findings; Pester 5747 passed, pytest 10361 passed (7 skipped), Jest 1376 passed (1 skipped); 0 failed.

Changed files: `config/harness-parity-matrix.json` (two entries), the Claude `core.json`, the Codex `core.json` and `shared.json`, the generated copies of `ux-implementation-handoff` and `ux-orchestrate`, the source and the Codex bundle copy of `ux-orchestrate`, and the two contract tests.

Selection rule: the tests that the acceptance names, widened to their folders. They include both RepoGate suites, the three completeness tests, `test_push_down_claude_resource_contracts.py`, `test_skill_bundle_contract_repo.py`, and both contract tests. No RepoGate reported a missing `copilot:skill:` entry, so none was added.

Superseded text: `### Handoff Request` of `ux-orchestrate` now names the handoff skill. No other statement about the handoff in the UX skills and agents became false.

One Pester call was made with comma-separated paths, found no test file, and was repeated with separate paths.
