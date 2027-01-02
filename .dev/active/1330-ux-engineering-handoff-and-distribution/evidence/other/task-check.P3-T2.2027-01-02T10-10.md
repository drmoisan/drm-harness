# Task check [P3-T2] (issue #1330)

Timestamp: 2027-01-02T10-10
Command: `poetry run black`, `ruff check`, and `pyright`; `npx prettier`, `npm run lint`, and `npm run typecheck` of the extension; format and `Invoke-ScriptAnalyzer` over the changed Pester file; `Invoke-HarnessGeneration.ps1 -Surface skills`; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh` with the three selections below
EXIT_CODE: 0 for each command
Output Summary: 0 findings in each static step; pytest 3394 passed (5 skipped), Jest 1380 passed (1 skipped), Pester 1066 passed; 0 failed.

| Selection | Result |
| --- | --- |
| `pytest tests/scripts/dev_tools -k "push_down or ux or parity or skill_bundle or codex" --no-cov` | 3394 passed |
| `jest-extension push-down` | 93 suites, 1380 passed |
| `pester -TestPath` with `ux-skills-and-agents-contract.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, the folder `tests/scripts/claude-lib/ux-evidence`, and the standing no-Python guard | 1066 passed |

Changed files: 12 files below `extensions/drm-harness/resources/lib/ux-evidence/` (byte copies), both publishers, the Codex `core.json` (12 entries), `ux-design` in its four copies, two new test files, and three extended test files.

Selection rule: every test that names the publishers, the pair list, a manifest, or a changed skill, widened by keyword. The tests that read the pair list pass unchanged.

The pairs `.codex/lib/ux-evidence` and `.codex/lib/ux-evidence/templates` stand directly before `.codex/lib/ux-approval`.
