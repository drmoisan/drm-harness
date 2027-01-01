# Task Check, Phase 2 (P2-T1 to P2-T3)

Timestamp: 2027-01-01T02-57
Command: the commands of the tables below, on the merged tree before the merge commit
EXIT_CODE: 0
Output Summary: every static check exits 0 with no finding; 204 pytest, 135 Jest, and 1182 Pester tests passed, and 0 failed.

- Lockfiles: no lockfile changed, so no installation ran.

| Static check | Exit code | Findings |
|---|---|---|
| `poetry run black --check .` | 0 | 0 (1081 files unchanged) |
| `poetry run ruff check` | 0 | 0 |
| `poetry run pyright` | 0 | 0 |
| `npx prettier --check`, in `extensions/drm-harness` | 0 | 0 |
| `npm run lint`, in `extensions/drm-harness` | 0 | 0 |
| `npm run typecheck`, in `extensions/drm-harness` | 0 | 0 |
| `Invoke-PoshQCFormat`, `Invoke-PoshQCAnalyze`, `Invoke-PoshQCLeakScan` | 0 | 0 |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |
| `generate_codex_agent_variants --check` | 0 | no drift |

| Launcher suite | Selection | Exit code | Passed | Failed | Skipped |
|---|---|---|---|---|---|
| `pytest` | `test_plan_gate_inventory.py`, `test_plan_gate_inventory_parity.py`, `test_plan_gate_document_docs.py`, `test_plan_gate_scratch_docs.py`, `test_single_pass_preflight_contracts.py` | 0 | 204 | 0 | 0 |
| `jest-extension` | `plan-gate-inventory.test.ts`, `plan-gate-inventory-parity.test.ts` | 0 | 135 | 0 | 0 |
| `pester -TestPath` | `planning-contract-wording`, `ci-baseline-gate-wording`, `test-cadence-wording`, `less-evidence-contract`, `parallel-gate-wording`, `runtime-tier-wording`, `ProcessReductionLedger.Index` | 0 | 1182 | 0 | 0 |

- Selection rule: the suites that P2-T3 names, plus the other wording suites that read the contract files. The ledger chain suite runs in P3-T2, after the patch is regenerated.
- Queue timeouts: none.
