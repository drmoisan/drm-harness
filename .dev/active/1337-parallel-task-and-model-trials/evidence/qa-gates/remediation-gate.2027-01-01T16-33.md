# Remediation gate of cycle 1 (P2-T1)

Timestamp: 2027-01-01T16-33
Command: the static stages and stage 6 below, then one `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh <suite> <union>` run for `pester`, `pytest`, and `jest-extension`
EXIT_CODE: 0
Output Summary: every stage passed in one clean pass at commit `6a08396b0186dfae748606464e75cbcf757b6be0`. pester: 3542 passed, 0 failed, 0 skipped; pytest: 466 passed, 0 failed; jest-extension: 34 passed, 0 failed. Line coverage: the hook 100% (82 of 82), `TaskTrialPlan.psm1` 100% (148 of 148).

## Static stages and stage 6

| Language | Step | Command | Exit | Findings |
|---|---|---|---|---|
| PowerShell | Format | `Invoke-PoshQCFormat` | 0 | 0 files rewritten (1186 already formatted) |
| PowerShell | Analyze | `Invoke-PoshQCAnalyze` | 0 | 0 |
| PowerShell | Console leak scan | `Invoke-PoshQCLeakScan` | 0 | 0 failures (1029 files, 82 findings, 80 exempt, 2 allowlisted) |
| PowerShell | Direct format and analysis | `Invoke-Formatter` in check form and `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`, on each of the 19 PowerShell files of the branch | 0 | 0 findings, no format difference |
| Python | Format | `poetry run black --check .` | 0 | 0 (1086 files) |
| Python | Lint | `poetry run ruff check .` | 0 | 0 |
| Python | Type check | `poetry run pyright` | 0 | 0 |
| TypeScript, root | Format | `npm run format:check` | 0 | 0 |
| TypeScript, root | Lint | `npm run lint` | 0 | 0 |
| TypeScript, root | Type check | `npm run typecheck` | 0 | 0 |
| TypeScript, extension | Format | `npx prettier --check` on `src`, `test`, and the configuration files | 0 | 0 |
| TypeScript, extension | Lint | `npm run lint` in `extensions/drm-harness` | 0 | 0 |
| TypeScript, extension | Type check | `npm run typecheck` in `extensions/drm-harness` | 0 | 0 |
| Contract | Codex variants | `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | 0 |
| Contract | Quality tiers | `poetry run python -m scripts.dev_tools.check_quality_tiers` | 0 | 0 |
| Contract | Harness generation | `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

PowerShell has no type checker. The repository format and analyzer runs skip `.claude/` on this host, so the direct checks cover the task trial hook, the gate, and their bundle copies by name. `cmp` reports no difference between the hook and its copy, and none between the orchestrate skill and its copy.

## Unit stage

| Suite | Files | Exit | Passed | Failed | Queue timeouts before the run |
|---|---|---|---|---|---|
| `pester` | 47 | 0 | 3542 | 0 | 4 |
| `pytest` | 24 | 0 | 466 | 0 | 5 |
| `jest-extension` | 2 | 0 | 34 | 0 | 5 |

A queue timeout is exit 75 of the launcher: the machine lock was busy and no test ran. Each was repeated at once, and no test run was repeated. Python and TypeScript have no changed file, so these suites make no coverage claim.

## Coverage of the changed production files

| File | `coverage-delta.2027-01-01T15-29.md` | This gate | Threshold |
|---|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | 100.00% (83 of 83) | 100.00% (82 of 82) | 85% |
| `scripts/dev-tools/TaskTrialPlan.psm1` | 100.00% (144 of 144) | 100.00% (148 of 148) | 85% |

The bundle copy of the hook is byte-identical and is not measured separately.

## Union

The union is the three task-check selections of the cycle. The rule is that of the test cadence: the mirrored test file of each changed file, every test that imports or names it, and, for the skill, the rule recorded in `task-check.P3-T3.2027-01-01T14-09.md`, with the ledger suite whose data file names the skill.

- `pytest`: the 24 files listed in `task-check.P3-T3.2027-01-01T14-09.md`, which include `test_push_down_claude_resource_contracts.py`.
- `jest-extension`: `test/lib/push-down/claude-pack-manifest-completeness.test.ts`, `test/packaging/additive-index-wiring.test.ts`.
- `pester`: the 38 files listed in `task-check.P3-T3.2027-01-01T14-09.md`, and these nine:
  - `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1`
  - `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ReleaseAllowance.Tests.ps1`
  - `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ParallelRecords.Tests.ps1`
  - `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`
  - `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`
  - `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1`
  - `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1`
  - `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1`
  - `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1`
