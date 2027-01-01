Timestamp: 2027-01-01T09-02
Command: static stages (Black, Ruff, Pyright; Prettier, ESLint, tsc for the root and the extension; Invoke-PoshQCFormat, Invoke-PoshQCAnalyze, Invoke-PoshQCLeakScan) and the tier, Codex variant, and harness generation checks; then the launcher suites pester, pytest, and jest-extension over the union below
EXIT_CODE: 0
Output Summary:
- Remediation gate of cycle 1, run inline on commit 827f12e1e with a clean working tree. No stage rewrote a file.
- Format, lint, type check: every step exit 0; 0 findings (Black 1085 files unchanged, Pyright 0 errors, PSScriptAnalyzer no findings).
- Architecture-boundary stage: the repository defines no such command.
- Leak scan: 1013 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures.
- Contract checks: tier classification exit 0 (41 entries), Codex variant check exit 0, harness generation check exit 0 (no drift).
- Pester (coverage mode): exit 0; 452 passed, 0 failed (4 shards: 44, 5, 213, 190).
- pytest: exit 0; 162 passed, 0 failed.
- Jest (jest-extension): exit 0; 13 suites and 394 tests passed, 0 failed.
- Coverage: no production code file changed in this cycle, so no per-file coverage figure applies and the orchestration's final-gate figures stand. The percentages printed by the Pester selection cover the selection only and are not gate figures.
- The Prettier findings on the three orchestration-routing.json copies in the remediation baseline are outside the scope of the repository format check and are unchanged by this cycle.

Union rule: the tests that read a repository copy of a changed file, as P1-T5 lists them.

- Pester (13 files): risk-scaled-route-contract, docs-authoring-roles.Registration, ProcessReductionChain.Ledger, ProcessReductionLedger, ProcessReductionLedger.Index, HarnessGeneration.RepoGate, PushDownPrivacy.RepoGate, ModelRouting.Parity, CodexDeployment.GeneratedFamilies.Parity, CodexDiscoveryRouting, enforce-model-routing-receipt, OrchestratorStateRoutingMatrix, legacy-codex-hook-contracts.
- pytest (11 files): test_orchestration_routing_config_parity, test_push_down_claude_resource_contracts, test_push_down_claude_pack_manifest_completeness, test_push_down_claude_customizations, test_push_down_claude_config_carriage, test_push_down_codex_and_agents_resource_contracts, test_codex_model_policy_config_parity, test_codex_topology_policy_config_parity, test_codex_discovery_routing, test_compute_complexity_floor, test_resolve_delegation_model.
- Jest (13 files): the validate and push-down files that P1-T5 lists.

| Timing figure | Value |
|---|---|
| Gate start to end (UTC) | 08:50:20 to 09:00:59 |
| Gate duration | 639 s |
| Static stages and contract checks, 08:50:20 to 08:51:55 | 95 s |
| Unit stage, 08:52:03 to 09:00:59 | 536 s |
| Launcher queue timeouts (exit 75) | 3: pester 08:52:03 and 08:53:40, pytest 08:58:34; 270 s of queue wait |
| Queue wait inside the successful pester run (195 s elapsed, 105 s suite wall clock) | about 90 s |
| Total queue wait | about 360 s |
| Successful runs | pester 08:55:17 to 08:58:32; pytest 09:00:13 to 09:00:51; jest-extension 09:00:56 to 09:00:59 |

Each queue timeout was caused by a suite of another worktree holding the machine test-suite lock; each run was repeated.
