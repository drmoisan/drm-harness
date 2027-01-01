# Task Check, Phase 1 (P1-T1 to P1-T6)

Timestamp: 2027-01-01T02-48
Command: the commands of the tables below, on the merged tree before the merge commit
EXIT_CODE: 0
Output Summary: every static check exits 0 with no finding; 164 pytest, 135 Jest, and 1187 Pester tests passed, and 0 failed.

- Merge: `git merge --no-ff --no-commit` of the `origin/main` commit that the inputs file names. The only conflicted path was `.dev/engineering/process-reductions/README.md`. Both rows were kept: 0018 from `main`, then 0019 from this branch.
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
| `git apply -R --check` of patch 0019 | 0 | 64 paths, equal to `## Files Changed`; 6 created |

| Launcher suite | Selection | Exit code | Passed | Failed |
|---|---|---|---|---|
| `pytest` | `test_plan_gate_inventory.py`, `test_plan_gate_inventory_parity.py`, `test_plan_gate_document_docs.py`, `test_plan_gate_scratch_docs.py`, `test_single_pass_preflight_contracts.py` | 0 | 164 | 0 |
| `jest-extension` | `plan-gate-inventory.test.ts`, `plan-gate-inventory-parity.test.ts` | 0 | 135 | 0 |
| `pester -TestPath` | `planning-contract-wording`, `ci-baseline-gate-wording`, `ProcessReductionChain.Ledger`, `ProcessReductionLedger.Index`, `test-cadence-wording`, `less-evidence-contract`, `parallel-gate-wording`, `runtime-tier-wording` | 0 | 1187 | 0 |

- Selection rule: the suites that P1-T6 names, plus the other wording suites that read the contract files edited in P1-T4.
- Queue timeouts, not failures: `pytest` exited 75 twice and `jest-extension` once, because other runs used the CPU budget. Each was run again and passed.
