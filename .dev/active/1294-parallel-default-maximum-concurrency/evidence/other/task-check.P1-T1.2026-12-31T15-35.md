# Task Check - P1-T1

Timestamp: 2026-12-31T15-35
Command: sh SCRATCH/issue-1294-pystatic.sh <four P1-T1 Python files> (poetry run black, poetry run ruff check --fix, poetry run pyright); env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <selection> --cov=scripts/dev_tools --cov-branch --cov-report=json:SCRATCH/p1t1-cov.json; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>
EXIT_CODE: 0
Output Summary:
- Static: black exit 0 (unchanged), ruff exit 0 (All checks passed), pyright exit 0 (0 errors).
- Selection rule: every test file that imports `_blast_radius_scheduling` or `_blast_radius_speed_first` (pytest) and every Pester file that calls `Get-ConfigConflictTolerance` through the scheduling module and shares the P1-T1 reader contract (Pester).
- pytest selection (12 files): test_blast_radius_speed_first, access_weights, aggregate_properties, aggregate, combination, combination_threshold, config_tolerance_keys, contract_weight, historical_runs, scheduling_properties, scheduling, test_parallel_issue_combination_contracts. Result: 312 passed, 1 skipped, 0 failed (exit 0).
  - The skip is `speed-first-ac7-absent-key` (entry_point_only): the strict no-key output is produced by the `schedule_conflict_edges` dispatch that P1-T2 adds, and P1-T2 runs that fixture end to end.
- Coverage of the selection: scripts/dev_tools/_blast_radius_speed_first.py line 100.00% (120/120), branch 100.00% (46/46); scripts/dev_tools/_blast_radius_scheduling.py line 100.00% (174/174), branch 100.00% (40/40).
- Pester selection (BlastRadiusCombination.Tests.ps1, BlastRadiusScheduling.ContractWeight.Tests.ps1, BlastRadiusScheduling.Tests.ps1): 108 tests, 0 failures, 0 errors (exit 0), workers=3; it confirms the PowerShell reader is unaffected before P1-T4.
- Acceptance items: each class row (path pair, surface, module, contract), class-once pricing, first-reason edge, tie tolerated, tolerance 0 strict, estimate present and absent (absent band reads default_band), each reader error naming the key (verified through both speed_first_config and config_conflict_tolerance), and fixtures (a) remediation-minutes order 40/50/60, (b) config defaults 15/60/() with speed_first absent (AC-10), (c) shared-module read_only cost 0, (d) first match wins (read_only over mergeable): all pass.
- File sizes (logical lines): _blast_radius_speed_first.py 380; _blast_radius_scheduling.py 670 (663 before); test_blast_radius_speed_first.py 377; blast_radius_speed_first_test_support.py 152.
- Unchanged existing tests: the nine config_conflict_tolerance callers named in the task pass without edits; another unknown member (`speed_second`) is still rejected.
- Out-of-scope observation (not fixed): the Phase 0 bats run left executable-bit mode changes (100644 -> 100755) on 14 files (tests/fixtures stub binaries and .claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_scan_helper.sh). They are not staged in any task commit.
