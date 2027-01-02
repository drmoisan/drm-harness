# Sync check after the merge of the integration branch (issue #1330)

Timestamp: 2027-01-02T09-10
Head: 12cb815cc4ea7bd85cf765070849dc6dbef35305
Merge commit: 71cd4d59a7c44f4810b75ddc262632a1da59f274 (HEAD adds one documentation-only plan commit)
Form: phase gate (static stages, unit stage over the selection, contract stage), no coverage
Scope: 731 paths changed on either side since the merge base 1a0d1ac81ccc45b9ce4c43a14ea57d051bc81ea7 (726 on the integration branch, 5 on this branch)
EXIT_CODE: 0

| Step | Command | EXIT_CODE | Result |
| --- | --- | --- | --- |
| Python format | `poetry run black --check .` | 0 | 0 files to change |
| Python lint | `poetry run ruff check` | 0 | 0 findings |
| Python types | `poetry run pyright` | 0 | 0 errors |
| Agent variants | `generate_codex_agent_variants --check` | 0 | no drift |
| Tier file | `check_quality_tiers` | 0 | 45 entries, 45 projects |
| TypeScript format | `npx prettier --check` | 0 | 0 files to change |
| TypeScript lint | `npm run lint` | 0 | 0 findings |
| TypeScript types | `npm run typecheck` | 0 | 0 errors |
| PowerShell format | `Invoke-PoshQCFormat` with a non-writing seam, and the tracked files outside its scan | 0 | 1311 and 989 files, 0 to change |
| PowerShell lint | `Invoke-ScriptAnalyzer` with the PoshQC settings | 0 | 0 findings |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 | 0 failures |
| Harness generation | `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |
| Pester selection | launcher `pester -TestPath` with the folders `claude-hooks`, `codex-hooks`, `copilot-hooks`, `codex-scripts`, `claude-runtime`, `claude-lib`, `claude-skills`, `harness`, `harness-generation`, `workflows`, `ci`, `dev-tools`, and `powershell/PoshQC` of `tests/scripts` | 0 | 1074 files; 43822 tests, 0 failed, 13 skipped; 265.12 s |
| pytest selection | launcher `pytest tests/scripts/dev_tools --no-cov` | 0 | 10361 passed, 7 skipped |
| jest-extension selection | launcher `jest-extension test/lib/ test/packaging/ push-down codex-worktree-session test/mcp- new-potential-entry-root` | 0 | 367 suites; 6494 passed, 1 skipped |

Output Summary: Every step passed. Each test selection is a superset of the tests that name a changed path (531 Pester, 72 pytest, and 77 Jest files), widened to whole folders. The standing selection (`enforcement-hooks-no-python-invocation.Tests.ps1` and `test-name-uniqueness.Tests.ps1`) is part of `claude-runtime`.

Failures that the merge brought in: none.

Skipped Pester tests (host conditions): 7 of `Install-PoshQCTool`, 2 Windows-only tests of `new-claude-worktree-session.ps1`, 2 registry tests of `enforce-test-execution-policy`, 1 of the blast-radius regression corpus (#452), and 1 of `BlastRadiusSpeedFirst`.
