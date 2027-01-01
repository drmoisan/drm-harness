Timestamp: 2026-12-31T19-03
Command: the commands of the table below
EXIT_CODE: 0
Output Summary:

| Stage | Command | Exit code | Result |
|---|---|---|---|
| 1 Format | `poetry run black --check .` | 0 | 1075 files unchanged |
| 1 Format | `npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"` | 0 | no finding |
| 1 Format | `Invoke-PoshQCFormat -Root .` | 0 | no file rewritten |
| 2 Lint | `poetry run ruff check` | 0 | no finding |
| 2 Lint | `npm run lint` | 0 | no finding |
| 2 Lint | `Invoke-PoshQCAnalyze -Root .` | 0 | no finding |
| 2 Lint | `Invoke-PoshQCLeakScan -Root .` | 0 | 0 failures |
| 3 Type check | `poetry run pyright` | 0 | 0 errors |
| 3 Type check | `npm run typecheck` | 0 | 0 errors |
| 4 Architecture | none | n/a | the repository defines no architecture-boundary tool |
| 5 Unit tests | launcher `pytest` over `test_plan_gate_inventory.py` and `test_plan_gate_inventory_parity.py` | 0 | 131 passed |
| 5 Unit tests | launcher `jest-extension --runTestsByPath` over `plan-gate-inventory.test.ts` and `plan-gate-inventory-parity.test.ts` | 0 | 2 suites, 129 passed |
| 6 Contract | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |
| 6 Contract | `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | no drift |

- One clean pass; no step changed a file.
- The unit selection ran while the PowerShell analyzer was still running. No file changed between the steps.
