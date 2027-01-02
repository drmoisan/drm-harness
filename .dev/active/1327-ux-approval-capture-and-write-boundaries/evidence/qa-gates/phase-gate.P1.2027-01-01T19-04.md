# Remediation gate, cycle 1 (issue #1327, [P1-T7])

Timestamp: 2027-01-01T19-04
Command: static stages 1 to 3 and stage 6 through `sh SCRATCH/issue-1327-r1-gate-static.sh`, then the unit stage inline on the working tree of commit 52834a996: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union>` (coverage mode; the launcher named by its absolute path in the item worktree, `.venv/bin` appended to `PATH`) and `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <two files>`
EXIT_CODE: 0
Output Summary: one clean pass. Every static step exited 0 with no file rewritten, both generation checks report no drift, and the unit stage has zero failing tests: `artifacts/pester/pester-junit.xml` reports 1709 tests, 1703 passed, 0 failures, 0 errors, 6 skipped (existing rows of `PreToolUseDispatch.Parity.Tests.ps1`); the Python union reports 23 passed. Line coverage of the changed production file, from `artifacts/pester/powershell-coverage.xml` of this run: `.claude/hooks/ux-write-boundary-command.ps1` 195 of 195 lines (100.00%); `.codex/hooks/ux-write-boundary-command.ps1` 195 of 195 lines (100.00%). The gate ran inline through the launcher; no phase-gate script and no wrapper script started a suite. No queue timeout occurred. No expect-fail case remains: every case named in the four fail-before records passes. The CI-only lane file `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` was not run locally (pending integration CI).

## Stage results

| Stage | Command | Exit code | Result |
| --- | --- | --- | --- |
| 1 Format (Python) | poetry run black --check . | 0 | 1090 files would be left unchanged |
| 2 Lint (Python) | poetry run ruff check | 0 | 0 findings |
| 3 Type check (Python) | poetry run pyright | 0 | 0 errors, 0 warnings |
| 1 Format (TypeScript) | npx prettier --check (extensions/drm-harness) | 0 | no drift |
| 2 Lint (TypeScript) | npm run lint | 0 | 0 findings |
| 3 Type check (TypeScript) | npm run typecheck | 0 | 0 errors |
| 1 Format (PowerShell) | Invoke-PoshQCFormat with a non-writing WriteFile seam | 0 | 0 files need formatting |
| 2 Lint (PowerShell) | Invoke-ScriptAnalyzer with the repository settings, every PoshQC-scanned file | 0 | files=1206 findings=0 |
| 2 Leak scan (PowerShell) | Invoke-PoshQCLeakScan | 0 | 1042 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures |
| 4 Architecture boundary | none | n/a | the repository defines no architecture-boundary command |
| 5 Unit (Pester union, 12 files, coverage mode) | launcher pester suite, inline | 0 | 1709 tests, 1703 passed, 0 failed, 6 skipped; 4 workers; wall-clock 247 s; started 2027-01-01T18-59 UTC, ended 2027-01-01T19-03 UTC |
| 5 Unit (Python union, 2 files) | launcher pytest suite | 0 | 23 passed |
| 5 Unit (Jest) | none | n/a | no selected tests |
| 6 Contract | poetry run python -m scripts.dev_tools.check_quality_tiers | 0 | OK |
| 6 Contract | poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check | 0 | no drift |
| 6 Contract | Invoke-HarnessGeneration.ps1 -Check | 0 | harness-generation: no drift |
| 7 Integration | CI only | n/a | pending integration CI |

## Unit-stage union and the rule that produced it

Rule: the union of the task-check selections of P1-T1 to P1-T6 (the mirrored suite of the changed file and every suite that dot-sources or names the file or its copies), plus the repository scans that read every test file or hook file (name uniqueness, no Python invocation, the gate-suite discovery guard, the dispatcher parity suite), as the plan lists them.

| Pester file (`-TestPath`) | Tests | Failed | Skipped |
| --- | --- | --- | --- |
| tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1 | 220 | 0 | 0 |
| tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 | 71 | 0 | 0 |
| tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 | 72 | 0 | 0 |
| tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 | 47 | 0 | 0 |
| tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1 | 45 | 0 | 0 |
| tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1 | 89 | 0 | 0 |
| tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1 | 101 | 0 | 6 |
| tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1 | 44 | 0 | 0 |
| tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1 | 259 | 0 | 0 |
| tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 | 46 | 0 | 0 |
| tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1 | 5 | 0 | 0 |
| tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 | 710 | 0 | 0 |

Python: tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py and tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py.

The six skipped rows are the existing rows named has parity envelopes for a hook with a no-envelope reason (three Claude registry hooks and three Codex registry hooks); this cycle does not touch them.

## Scope check

The files changed by this cycle outside the feature folder are the parser file and its three byte copies (one SHA-256 for the four files) and the three suites of the plan's write set. No file under `.claude/lib/ux-workflow` or its mirrors changed.
