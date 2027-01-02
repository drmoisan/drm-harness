# phase-gate.P1 (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T05-24
Command: static stages: SCRATCH/issue-1327-r3-gate-static.sh (the steps of the table); unit stage: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the eight files of the selection>
EXIT_CODE: 1
Output Summary: Phase 1 gate. Static stages: every step exit 0 with 0 findings and no generation drift. Unit stage: launcher exit 1, the expected result of a phase with [expect-fail] tasks; 1306 cases passed and 564 failed, and the failing cases are exactly those of the three fail-before artifacts. The run was the second pass after one restart.

Gate head before this commit: 8488867bafb28b018d8ae683ad1d020e478b7354

## Selection (unit stage)

`tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`, `ux-write-boundary-command-scan.Tests.ps1`, `ux-write-boundary-command.ProbeTable.Tests.ps1`, `ux-write-boundary-command.PlainForms.Tests.ps1`, `enforce-ux-write-boundary.Targets.Tests.ps1`, `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`, `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`, and `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`. The gate ran inline, because it carries expected failures.

## Static stages (repository-wide, one pass, every step exit 0)

| Step | Exit | Findings |
| --- | --- | --- |
| `poetry run black --check .` | 0 | 0 |
| `poetry run ruff check` | 0 | 0 |
| `poetry run pyright` | 0 | 0 errors |
| `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | 0 |
| `poetry run python -m scripts.dev_tools.check_quality_tiers` | 0 | 0 |
| `npx prettier --check` (extension) | 0 | 0 |
| `npm run lint` (extension) | 0 | 0 |
| `npm run typecheck` (extension) | 0 | 0 |
| `Invoke-PoshQCFormat` in check mode | 0 | 0 drift |
| `Invoke-ScriptAnalyzer` with the repository settings, 1284 files | 0 | 0 |
| `Invoke-PoshQCLeakScan` | 0 | 0 failures |
| `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

## Unit stage

- Shard totals of the run: 46 passed and 0 failed; 5 passed and 0 failed; 625 passed and 228 failed; 630 passed and 336 failed. Total 1306 passed and 564 failed.
- The 564 failing cases are exactly the cases named in `fail-before.P1-T1`, `fail-before.P1-T2`, and `fail-before.P1-T3` (456, 54, and 54); the sorted name lists of the gate run and of the three task checks are equal. No other case fails.
- `test-name-uniqueness.Tests.ps1`: 5 passed, 0 failed. `enforcement-hooks-no-python-invocation.Tests.ps1`: 46 passed, 0 failed.

## Restart

The first pass of the gate failed one case outside the fail-before lists: `test-name-uniqueness ... reports zero folded adapter-ID collisions`, because `ux-write-boundary-command.ProbeTable.Tests.ps1` of P1-T1 held two cases with the name `returns the stated result for <Form>`. The three changed stated rows were put back into the one case, with the key `Only` for the command of their records. The static stages and the unit stage were then run again from the first step; the figures above are from that second pass.
