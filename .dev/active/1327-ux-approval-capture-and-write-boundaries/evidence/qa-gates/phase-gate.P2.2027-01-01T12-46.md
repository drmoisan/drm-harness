# Phase Gate P2 - Capture Hooks

Timestamp: 2027-01-01T12-46
Command: static stages 1 to 3 and stage 6 through `sh SCRATCH/issue-1327-static-all.sh p2gate` on the working tree of commit fb1997072; unit stage through `sh SCRATCH/issue-1327-gate.sh 2 fb199707266259d89eb755acc65470f052f65666 --suite pester -TestPath <union>` (runs `Invoke-PhaseGate.ps1 run`; concurrent-gate route of issue #1334, waited for), then `Invoke-PhaseGate.ps1 check`
EXIT_CODE: 0
Output Summary: one clean pass; every step exited 0; the gate run result is `passed` for commit fb199707266259d89eb755acc65470f052f65666 and `check` exited 0 (P1 and P2 both passed).

## Unit-stage union (Pester `-TestPath`)

- tests/scripts/claude-hooks/record-ux-approval.Tests.ps1
- tests/scripts/codex-hooks/record-ux-approval.Tests.ps1
- tests/scripts/codex-hooks/authorize-root-epic-invocation.Tests.ps1
- tests/scripts/codex-hooks/development-docs-import-order.Tests.ps1
- tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1
- tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1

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
| 2 Lint (PowerShell) | Invoke-ScriptAnalyzer with the repository settings, every PoshQC-scanned file | 0 | files=1188 findings=0 |
| 2 Leak scan (PowerShell) | Invoke-PoshQCLeakScan | 0 | 1026 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures |
| 4 Architecture boundary | none | n/a | the repository defines no architecture-boundary command |
| 5 Unit (Pester union) | Invoke-PhaseGate.ps1 run, suite pester | 0 | tests=215 failures=0 errors=0 skipped=0; 4 shards exited 0; wall-clock 111 s; 5 attempts (4 queue timeouts, not failures) |
| 6 Contract | poetry run python -m scripts.dev_tools.check_quality_tiers | 0 | quality-tiers: OK |
| 6 Contract | poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check | 0 | no drift |
| 7 Integration | CI only | n/a | pending integration CI |

Gate result record: artifacts/phase-gates/phase-gate.P2.2027-01-01T12-36-16-821.json (status passed, total 497 s, of which 385 s queued).

Line coverage in the gate run (information; the threshold is judged in the final QA loop): .claude/hooks/record-ux-approval.ps1 66/73 = 90.41 percent; .codex/hooks/record-ux-approval.ps1 68/79 = 86.08 percent.

## Scope check (AC-15)

Command: `git diff --name-only <scope base> fb1997072 -- .codex/hooks/authorize-root-epic-invocation.ps1 .codex/hooks/codex-authority-store.ps1 tests/scripts/codex-hooks/authorize-root-epic-invocation.Tests.ps1 .claude/lib/ux-workflow/`, scope base ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9.
EXIT_CODE: 0
Output Summary: empty diff; the two Codex files, the epic hook suite, and the upstream library are unchanged, and the epic hook suite passed in the union.

## Hook refusal during this phase

A chained Bash call for the P2-T3 commit step was refused before anything ran:

`PREIMPLEMENTATION_GATE_BLOCKED: TARGET_WORKTREE_NOT_DERIVABLE: the target worktree of this single-feature call could not be resolved: unresolvable operand (shell variable or substitution): '$S/issue-1327-mkev.sh'. Implementation operations require an identifiable target worktree whose checkpoint is ready.`

Cause: the prose of the evidence note in the command text held a Python test tool name, which the gate's command pattern matches, and the command used a shell variable. The steps were issued again with literal paths and the note worded without the tool name; the operations were unchanged. The P2 gate start held no such word and was accepted by the hook in its direct form. See also deviation.P1-T8-gate-start.
