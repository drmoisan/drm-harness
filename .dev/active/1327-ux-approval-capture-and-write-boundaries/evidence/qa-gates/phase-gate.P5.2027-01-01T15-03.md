# Phase Gate P5 - Skill, Matrix, and Generation

Timestamp: 2027-01-01T15-03
Command: static stages 1 to 3 and stage 6 through `sh SCRATCH/issue-1327-static-all.sh p5gate`, then the unit stage inline through the launcher: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union>`, both on the working tree of commit ef24ecad8
EXIT_CODE: 1 (unit stage, by design; every static step exited 0)
Output Summary: expect-fail phase. The unit stage passes under the expect-fail rule: 295 tests passed and 42 failed, and the 42 failures are exactly the named `[expect-fail]` rows of P5-T3 (the same list as in task-check.P5-T3, compared by name with no difference). Every other test passed. The gate ran inline and not through `Invoke-PhaseGate.ps1 run`, because a gate with expected failures is not eligible for the concurrent route; no phase-gate result file was written for P5, and `Invoke-PhaseGate.ps1 check` still reports P1 to P4 as passed.

## Unit-stage union (Pester `-TestPath`)

- tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1
- tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1
- tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1
- tests/scripts/harness-generation/HarnessSkillMirror.Tests.ps1
- tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1
- tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1

## Stage results

| Stage | Command | Exit code | Result |
|---|---|---|---|
| 1 Format (Python) | poetry run black --check . | 0 | 1090 files unchanged |
| 2 Lint (Python) | poetry run ruff check | 0 | 0 findings |
| 3 Type check (Python) | poetry run pyright | 0 | 0 errors |
| 1 Format (TypeScript) | npx prettier --check (extensions/drm-harness) | 0 | no drift |
| 2 Lint (TypeScript) | npm run lint | 0 | 0 findings |
| 3 Type check (TypeScript) | npm run typecheck | 0 | 0 errors |
| 1 Format (PowerShell) | Invoke-PoshQCFormat with a non-writing WriteFile seam | 0 | 0 files need formatting |
| 2 Lint (PowerShell) | Invoke-ScriptAnalyzer with the repository settings, every PoshQC-scanned file | 0 | files=1195 findings=0 |
| 2 Leak scan (PowerShell) | Invoke-PoshQCLeakScan | 0 | 1033 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures |
| 4 Architecture boundary | none | n/a | the repository defines no architecture-boundary command |
| 5 Unit (Pester union) | launcher pester suite, inline | 1 | 295 passed, 42 failed (all expected); 4 shards; wall-clock 112 s; 5 queue timeouts before the run (not failures) |
| 6 Contract | poetry run python -m scripts.dev_tools.check_quality_tiers | 0 | quality-tiers: OK |
| 6 Contract | poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check | 0 | no drift |
| 6 Contract | Invoke-HarnessGeneration.ps1 -Check (run in P5-T2) | 0 | harness-generation: no drift |
| 7 Integration | CI only | n/a | pending integration CI |

## Expected failures, confirmed failing (42)

Each row is in the Context `pending locations` of ux-approve-skill-contract.Tests.ps1 and carries the Pester tag `expect-fail`. The rows for the Codex bundle skill copy pass after P6-T1; the rows for the four brief copies pass after P6-T17.

- AC-42 carries disable-model-invocation true in the Codex bundle skill copy
- AC-43 states that only the coordinator records an approval in the Codex bundle skill copy
- AC-43 states that otherwise no receipt was recorded in the Codex bundle skill copy
- AC-43 states when a receipt was recorded in the Codex bundle skill copy
- AC-50 states that a direct store write is not prevented in the brief source
- AC-50 states that a direct store write is not prevented in the Claude brief copy
- AC-50 states that a direct store write is not prevented in the Claude bundle brief copy
- AC-50 states that a direct store write is not prevented in the Codex bundle brief copy
- AC-50 states that a direct store write is not prevented in the Codex bundle skill copy
- AC-50 states that it is not cryptographic authentication in the brief source
- AC-50 states that it is not cryptographic authentication in the Claude brief copy
- AC-50 states that it is not cryptographic authentication in the Claude bundle brief copy
- AC-50 states that it is not cryptographic authentication in the Codex bundle brief copy
- AC-50 states that it is not cryptographic authentication in the Codex bundle skill copy
- AC-50 states that the controls are policy-level in the brief source
- AC-50 states that the controls are policy-level in the Claude brief copy
- AC-50 states that the controls are policy-level in the Claude bundle brief copy
- AC-50 states that the controls are policy-level in the Codex bundle brief copy
- AC-50 states that the controls are policy-level in the Codex bundle skill copy
- AC-50 states that the receipt prevents fabrication by assertion in the brief source
- AC-50 states that the receipt prevents fabrication by assertion in the Claude brief copy
- AC-50 states that the receipt prevents fabrication by assertion in the Claude bundle brief copy
- AC-50 states that the receipt prevents fabrication by assertion in the Codex bundle brief copy
- AC-50 states that the receipt prevents fabrication by assertion in the Codex bundle skill copy
- AC-51 keeps the uncovered section apart from the covered tools in the Codex bundle skill copy
- AC-51 lists a human edit in the Codex bundle skill copy
- AC-51 lists Copilot in the Codex bundle skill copy
- AC-51 lists find -exec in the Codex bundle skill copy
- AC-51 lists formatters with a write option in the Codex bundle skill copy
- AC-51 lists git checkout and git apply in the Codex bundle skill copy
- AC-51 lists globs outside modelled commands in the Codex bundle skill copy
- AC-51 lists interpreters with inline programs in the Codex bundle skill copy
- AC-51 lists MCP tools in the Codex bundle skill copy
- AC-51 lists package scripts in the Codex bundle skill copy
- AC-51 lists script files in the Codex bundle skill copy
- AC-51 lists subprocesses in the Codex bundle skill copy
- AC-51 lists substitutions in the Codex bundle skill copy
- AC-51 lists variables in the Codex bundle skill copy
- AC-51 lists xargs in the Codex bundle skill copy
- AC-51 states the carry contract in the Codex bundle skill copy
- AC-52 states that editing ux-state.json alone can open a boundary in the Codex bundle skill copy
- AC-52 states that receipt-backed gate state is not implemented in the Codex bundle skill copy
