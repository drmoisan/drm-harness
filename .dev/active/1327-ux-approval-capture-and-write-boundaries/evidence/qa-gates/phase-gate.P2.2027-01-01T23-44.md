# Remediation gate, phase 2 of cycle 3 (issue #1327, [P2-T9])

Timestamp: 2027-01-01T23-44
Command: static stages 1 to 3 and stage 6 through `sh SCRATCH/issue-1327-r3-gate-static.sh r3p2` on the working tree of commit 761d3d1fb69e58aa9005baaae6e2cbb5fd2b6b26 (clean tree), then the unit stage inline through the launcher: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union, 56 files> -Coverage` (`.venv/bin` of the worktree appended to `PATH`), `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <union, 9 files>`, and `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <union, 4 files>` (the launcher and every file named by absolute path in the item worktree)
EXIT_CODE: 0
Output Summary: one clean pass. Every static step exited 0 and rewrote no file; both generation checks report no drift. Pester, read from `artifacts/pester/pester-junit.xml` of the run: 5562 tests, 0 failures, 0 errors, 6 skipped (the existing no-envelope rows of `PreToolUseDispatch.Parity.Tests.ps1`). pytest: 122 passed. Jest: 4 suites, 29 tests passed. No `[expect-fail]` case of P2-T1 to P2-T4 is left failing. The tree was clean after the run.

## Stage results

| Stage | Command | Exit code | Result |
| --- | --- | --- | --- |
| 1 Format (Python) | poetry run black --check . | 0 | 1095 files would be left unchanged |
| 2 Lint (Python) | poetry run ruff check | 0 | All checks passed, 0 findings |
| 3 Type check (Python) | poetry run pyright | 0 | 0 errors, 0 warnings |
| 1 Format (TypeScript) | npx prettier --check (extensions/drm-harness) | 0 | no drift |
| 2 Lint (TypeScript) | npm run lint | 0 | 0 findings |
| 3 Type check (TypeScript) | npm run typecheck | 0 | 0 errors |
| 1 Format (PowerShell) | Invoke-PoshQCFormat with a non-writing WriteFile seam | 0 | 0 files need formatting |
| 2 Lint (PowerShell) | Invoke-ScriptAnalyzer with the repository settings, every PoshQC-scanned file | 0 | files=1267 findings=0 |
| 1, 2 (PowerShell, files below dot folders) | format check and analyzer, each file named by path (`SCRATCH/issue-1327-r3-all-files.txt`) | 0 | 13 files, 0 drift, 0 findings |
| 2 Leak scan (PowerShell) | Invoke-PoshQCLeakScan | 0 | 1095 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures |
| 4 Architecture boundary | none | n/a | the repository defines no architecture-boundary command |
| 5 Unit (Pester union, coverage mode) | run-test-suite.sh pester -TestPath <56 files> -Coverage | 0 | 5562 tests, 0 failures, 6 skipped; 156.55 s |
| 5 Unit (pytest union) | run-test-suite.sh pytest <9 files> | 0 | 122 passed |
| 5 Unit (Jest union) | run-test-suite.sh jest-extension <4 files> | 0 | 29 passed |
| 6 Contract | poetry run python -m scripts.dev_tools.check_quality_tiers | 0 | OK |
| 6 Contract | poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check | 0 | no drift |
| 6 Contract | Invoke-HarnessGeneration.ps1 -Check | 0 | harness-generation: no drift |
| 7 Integration | CI only | n/a | pending integration CI |

## Named suites and cases

| Suite or group | Cases | Failures |
| --- | --- | --- |
| `enforcement-hooks-no-python-invocation.Tests.ps1` | 46 | 0 |
| `test-name-uniqueness.Tests.ps1` | 5 | 0 |
| `ux-write-boundary-command.ProbeTable.Tests.ps1` (both copies) | 562 | 0 |
| `ux-write-boundary-command-scan.Tests.ps1` (both copies) | 134 | 0 |

The cases that P2-T1 to P2-T4 recorded as failing are in these groups and in the two targets suites, and all pass.

## Line coverage of the changed production files, from `artifacts/pester/powershell-coverage.xml` of this run

| File | Covered / total | Line coverage |
| --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 223 / 223 | 100.00% |
| `.codex/hooks/ux-write-boundary-command.ps1` | 223 / 223 | 100.00% |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` | 148 / 148 | 100.00% |
| `.codex/hooks/ux-write-boundary-command-scan.ps1` | 148 / 148 | 100.00% |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 117 / 123 | 95.12% |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 119 / 128 | 92.97% |

The repo-wide figure of a selection run (9002 / 59345) is not a gate figure; the confirmation pass measures the repository.

## Unit-stage union

The union of `phase-gate.P1.2027-01-01T22-36.md` (54 Pester files as run there, 9 pytest files, 4 Jest files) plus `tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1` and `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1`. The P1 record states 56 Pester files in its table; the gate result file of that run lists 54, and 54 is the correct count for P1. This gate ran 56.

## Queue timeouts

Three Pester launcher calls returned exit 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`, the machine lock held by suites of other worktrees) before a suite started. Each was repeated unchanged; the fourth call ran.
