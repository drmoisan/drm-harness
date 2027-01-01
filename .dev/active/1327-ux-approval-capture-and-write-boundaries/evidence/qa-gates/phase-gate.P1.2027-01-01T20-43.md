# Remediation gate, cycle 2 (issue #1327, [P1-T7])

Timestamp: 2027-01-01T20-43
Command: static stages 1 to 3 and stage 6 through `sh SCRATCH/issue-1327-r2-gate-static.sh`, then the unit stage inline on the working tree of commit 569e0b95d: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union> -Coverage` (the launcher named by its absolute path in the item worktree, `.venv/bin` appended to `PATH`) and `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <two files>`
EXIT_CODE: 0
Output Summary: one clean pass on the head that contains the integration sync (merge commit a92222af0, integration tip 1c48c57cf). Every static step exited 0 with no file rewritten, both generation checks report no drift, and the unit stage has zero failing tests: `artifacts/pester/pester-junit.xml` reports 1872 tests, 1866 passed, 0 failures, 0 errors, 6 skipped (existing rows of `PreToolUseDispatch.Parity.Tests.ps1`); the Python union reports 23 passed. Line coverage of the changed production file, from `artifacts/pester/powershell-coverage.xml` of this run: `.claude/hooks/ux-write-boundary-command.ps1` 226 of 226 lines (100.00%); `.codex/hooks/ux-write-boundary-command.ps1` 226 of 226 lines (100.00%). The gate ran inline through the launcher; no phase-gate script and no wrapper script started a suite. No expect-fail case remains: every case named in the three fail-before records of this cycle passes, and so do the four rows added after the extra probes (`evidence/other/extra-probes.2027-01-01T20-15.md`). The CI-only lane file `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` was not run locally (pending integration CI).

Queue timeouts: the Pester command returned exit 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`, 90 seconds each) five times between 20-20 and 20-29 UTC while suites of other worktrees held the machine lock; the sixth attempt was admitted. The Python command returned exit 75 five times between 20-33 and 20-43 UTC; the sixth attempt was admitted. Each retry was the same command. No suite started in a timed-out attempt.

## Stage results

| Stage | Command | Exit code | Result |
| --- | --- | --- | --- |
| 1 Format (Python) | poetry run black --check . | 0 | 1095 files would be left unchanged |
| 2 Lint (Python) | poetry run ruff check | 0 | 0 findings |
| 3 Type check (Python) | poetry run pyright | 0 | 0 errors, 0 warnings |
| 1 Format (TypeScript) | npx prettier --check (extensions/drm-harness) | 0 | no drift |
| 2 Lint (TypeScript) | npm run lint | 0 | 0 findings |
| 3 Type check (TypeScript) | npm run typecheck | 0 | 0 errors |
| 1 Format (PowerShell) | Invoke-PoshQCFormat with a non-writing WriteFile seam | 0 | 0 files need formatting |
| 2 Lint (PowerShell) | Invoke-ScriptAnalyzer with the repository settings, every PoshQC-scanned file | 0 | files=1264 findings=0 |
| 2 Leak scan (PowerShell) | Invoke-PoshQCLeakScan | 0 | 1092 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures |
| 4 Architecture boundary | none | n/a | the repository defines no architecture-boundary command |
| 5 Unit (Pester union, 12 files, coverage mode) | launcher pester suite, inline | 0 | 1872 tests, 1866 passed, 0 failed, 6 skipped; 4 workers; wall-clock 207 s; started 2027-01-01T20-29 UTC, ended 2027-01-01T20-33 UTC |
| 5 Unit (Python union, 2 files) | launcher pytest suite | 0 | 23 passed |
| 5 Unit (Jest) | none | n/a | no selected tests |
| 6 Contract | poetry run python -m scripts.dev_tools.check_quality_tiers | 0 | OK |
| 6 Contract | poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check | 0 | no drift |
| 6 Contract | Invoke-HarnessGeneration.ps1 -Check | 0 | harness-generation: no drift |
| 7 Integration | CI only | n/a | pending integration CI |

The static stages ran from 2027-01-01T20-16 to 2027-01-01T20-19 UTC on the same commit; no file changed between the static stages and the unit stage.

## Unit-stage union and the rule that produced it

Rule: the union of the task-check selections of P1-T1 to P1-T6 (the mirrored suite of the changed file and every suite that dot-sources or names the file or its copies), plus the repository scans that read every test file or hook file (name uniqueness, no Python invocation, the gate-suite discovery guard, the dispatcher parity suite), as the plan lists them.

| Pester file (`-TestPath`) | Tests | Failed | Skipped |
| --- | --- | --- | --- |
| tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1 | 282 | 0 | 0 |
| tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 | 109 | 0 | 0 |
| tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 | 110 | 0 | 0 |
| tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 | 47 | 0 | 0 |
| tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1 | 45 | 0 | 0 |
| tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1 | 89 | 0 | 0 |
| tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1 | 101 | 0 | 6 |
| tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1 | 44 | 0 | 0 |
| tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1 | 259 | 0 | 0 |
| tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 | 46 | 0 | 0 |
| tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1 | 5 | 0 | 0 |
| tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 | 735 | 0 | 0 |

Python: tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py and tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py.

The six skipped rows are the existing rows named has parity envelopes for a hook with a no-envelope reason (three Claude registry hooks and three Codex registry hooks); this cycle does not touch them.

## Scope check

The files changed by this cycle outside the feature folder are the parser file and its three byte copies (one SHA-256 for the four files, 479 lines) and the three suites of the plan's write set (492, 406, and 438 lines). The integration sync added the files of the integration branch and resolved two additive conflicts (`evidence/other/integration-sync.2027-01-01T20-08.md`). No file under `.claude/lib/ux-workflow` or its mirrors was changed by a commit of this cycle.
