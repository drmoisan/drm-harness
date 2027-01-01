# Task Check - P1-T2

Timestamp: 2026-12-31T15-39
Command: sh SCRATCH/issue-1294-pystatic.sh scripts/dev_tools/_blast_radius_scheduling.py tests/scripts/dev_tools/test_blast_radius_scheduling.py (poetry run black, poetry run ruff check --fix, poetry run pyright); env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <selection> --cov=scripts/dev_tools --cov-branch --cov-report=json:SCRATCH/p1t2-cov.json
EXIT_CODE: 0
Output Summary:
- Static: black exit 0 (2 files unchanged on the final pass; the test file was reformatted on the first pass and the loop restarted), ruff exit 0, pyright exit 0 (0 errors).
- Selection rule: the files the task names (test_blast_radius_scheduling.py extended, and the seven existing files asserting the changed signatures) plus test_blast_radius_speed_first.py, which imports the changed module.
- pytest selection: test_blast_radius_scheduling, scheduling_properties, aggregate, aggregate_properties, historical_runs, access_weights, contract_weight, test_parallel_drift_scheduling, test_blast_radius_speed_first. Result: 287 passed, 1 skipped, 0 failed (exit 0). The skip is the P1-T1 pairwise test for the entry-point-only absent-key fixture; that fixture now runs end to end in test_speed_first_corpus_runs_end_to_end and test_speed_first_without_key_is_strict_with_no_cost_class.
- New tests:
  - AC-3 identity: every scheduling/*.json fixture, the three named historical runs (epic-655-followups, backlog-2026-09-26, followups-2026-09-27; AFTER edges and tolerated overlaps), and every aggregate/*.json case, each with no mode and with explicit safety_first, equal to the pinned output with no cost_class key.
  - The speed-first corpus end to end through schedule_conflict_edges(mode="speed_first"), including the absent-key fixture (strict output, cost 1, benefit 1, no cost_class, equal to safety_first).
  - AC-7: item 1 of the no-aggregate-cap fixture keeps its three tolerated overlaps (summed cost 45 > C1 duration 30) while select_capped_pairs would promote one; no edge is recorded.
  - AC-4: the speed-first run of the AC-4 fixture is one cohort under compute_cohorts.
  - cost_class is carried on the edge record and in PairDecision (hard false); an unknown mode raises ValueError in both entry points.
- Coverage of the selection: _blast_radius_scheduling.py line 100.00% (199/199), branch 100.00% (48/48); _blast_radius_speed_first.py line 100.00% (120/120), branch 100.00% (46/46).
- File size: _blast_radius_scheduling.py 663 before P1-T1, 670 after P1-T1, 768 after this task (at or below the 800 hard limit; above the 700 advisory tier, a non-blocking warning). test_blast_radius_scheduling.py 452 -> 682.
- The seven existing files asserting the changed signatures pass without edits (default mode safety_first, to_dict output unchanged).
