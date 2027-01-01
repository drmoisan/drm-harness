# Phase Gate P1 - Receipt Library

Timestamp: 2027-01-01T11-53
Command: static stages 1 to 3 and stage 6 through `sh SCRATCH/issue-1327-static-all.sh p1gate` on the working tree of commit 5fdc46424; unit stage through `pwsh -NoProfile -File .claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 run 1 5fdc46424d4b77c271a5602add0fcb4b2d7403e9 --suite pester -TestPath <union> --suite pytest <file>` (concurrent gate, issue #1334), then `Invoke-PhaseGate.ps1 check`
EXIT_CODE: 0
Output Summary: one clean pass; every step exited 0; the gate run result is `passed` for commit 5fdc46424d4b77c271a5602add0fcb4b2d7403e9 and `check` exited 0.

## Unit-stage union

Pester (`-TestPath`):

- tests/scripts/claude-lib/ux-approval (the four suite files)
- tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1
- tests/scripts/claude-lib/ux-workflow
- tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1
- tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1

Pytest: tests/scripts/dev_tools/test_quality_tiers_contract_classification.py

## Stage results

| Stage | Command | Exit code | Result |
|---|---|---|---|
| 1 Format (Python) | poetry run black --check . | 0 | 1090 files unchanged |
| 2 Lint (Python) | poetry run ruff check | 0 | 0 findings |
| 3 Type check (Python) | poetry run pyright | 0 | 0 errors, 0 warnings |
| 1 Format (TypeScript) | npx prettier --check (extensions/drm-harness) | 0 | no drift |
| 2 Lint (TypeScript) | npm run lint | 0 | 0 findings |
| 3 Type check (TypeScript) | npm run typecheck | 0 | 0 errors |
| 1 Format (PowerShell) | Invoke-PoshQCFormat with a non-writing WriteFile seam | 0 | 0 files need formatting |
| 2 Lint (PowerShell) | Invoke-ScriptAnalyzer with the repository settings, every PoshQC-scanned file | 0 | files=1186 findings=0 |
| 2 Leak scan (PowerShell) | Invoke-PoshQCLeakScan | 0 | 1024 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures (baseline: 0 failures) |
| 4 Architecture boundary | none | n/a | the repository defines no architecture-boundary command (no such script in extensions/drm-harness/package.json) |
| 5 Unit (Pester union) | Invoke-PhaseGate.ps1 run, suite pester | 0 | 4 shards exited 0; wall-clock 108 s; 2 attempts (1 queue timeout, not a failure) |
| 5 Unit (pytest) | Invoke-PhaseGate.ps1 run, suite pytest | 0 | 16 passed; 6 attempts (5 queue timeouts, not failures) |
| 6 Contract | poetry run python -m scripts.dev_tools.check_quality_tiers | 0 | quality-tiers: OK (43 entries, 43 discovered projects) |
| 6 Contract | poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check | 0 | no drift |
| 7 Integration | CI only | n/a | pending integration CI |

Gate result record: artifacts/phase-gates/phase-gate.P1.2027-01-01T11-39-15-888.json (status passed, total 694 s, of which 585 s queued).

## Scope check (AC-58 library part, AC-76)

Command: `git diff --name-only <scope base> 5fdc46424 -- .claude/lib/ux-workflow/`, scope base ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9 (merge base of origin/epic/ux-gated-workflow-integration and HEAD).
EXIT_CODE: 0
Output Summary: empty diff; no file under .claude/lib/ux-workflow/ differs from the scope base.

## Note

The first direct start of the gate run was refused by a PreToolUse hook; see deviation.P1-T8-gate-start.
