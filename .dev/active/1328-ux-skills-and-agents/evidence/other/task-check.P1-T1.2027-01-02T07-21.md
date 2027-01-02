# Task check P1-T1

Timestamp: 2027-01-02T07-21
Command: `pwsh -NoProfile -File SCRATCH/std.ps1 ux-orchestrate`; `pwsh -NoProfile -File SCRATCH/block.ps1`; `sh SCRATCH/blockrun.sh`; `pwsh -NoProfile -File SCRATCH/probe3.ps1`; launcher `pytest` over test_scratch_location_contracts.py, test_push_down_issue_824_follow_ups.py, test_codex_full_migration_inventory.py, test_push_down_codex_and_agents_resource_contracts.py with `--no-cov`; launcher `pester -TestPath tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1`
EXIT_CODE: 1
Output Summary: the contract file has no violation. All failures are the intermediate ones that the plan names.

- Worked library block, run on synthetic in-memory fixtures (receipts, records, and state are fixtures): the G1 steps of the written procedure gave a current manifest hash, readiness true, lookup status `Found`, and a valid record check. The block itself reported the G1 decision as valid and found the G2 receipt. After `gate_opened_at` moved past the receipt, the same call gave `Replayed`. The parsed records also worked as input of `Get-UxInvalidatedGates`.
- The same block, unchanged, as one single-quoted `pwsh -NoProfile -Command` argument in a synthetic folder under SCRATCH: exit 0, resumption report printed, lookup status `Missing` (no receipt exists).
- Write boundary on that command text with a synthetic active run: context text, no denial. The text holds no single quote.
- The `ux-state.json` example, with its placeholders filled, passes the `ux-state` validator.
- pytest: 94 passed, 2 failed: `test_all_repo_agent_skills_are_bundled_and_identical` and `test_bundled_codex_and_agents_payload_contains_all_repo_runtime_contracts` (bundle copy comes in [P1-T7]).
- pester: 6 passed, 1 failed: `committed matrix has no violation against the live inventory` (missing entry; until [P1-T8]).
