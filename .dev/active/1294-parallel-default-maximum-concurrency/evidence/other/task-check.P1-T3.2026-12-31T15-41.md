# Task Check - P1-T3

Timestamp: 2026-12-31T15-41
Command: sh SCRATCH/issue-1294-pystatic.sh tests/scripts/dev_tools/test_blast_radius_speed_first_properties.py (poetry run black, poetry run ruff check --fix, poetry run pyright); env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_blast_radius_speed_first_properties.py
EXIT_CODE: 0
Output Summary:
- Static: black exit 0 (unchanged on the final pass), ruff exit 0, pyright exit 0 (0 errors). Earlier passes reformatted the file, auto-fixed one B009, and reported four pyright errors that were fixed; the loop was restarted each time.
- Selection rule: the new file the task creates.
- Result: 49 passed, 0 failed (exit 0), 0.63 s.
- Properties (AC-9), each parametrized over 8 base seeds x 25 generated item sets of 2 to 6 items at tolerance_percent 100: every edge has cost > benefit (and every tolerated overlap cost <= benefit); every edge and tolerated overlap carries integer cost and benefit and a cost_class in (read_only, mergeable, remediation); every edge records hard false and decide_pair(..., mode="speed_first") returns hard false for every tolerated pair; every edge is a detected conflict; the result is unchanged by reversing or rotating the input; decide_pair is symmetric when the two items and their data are swapped.
- A generator test asserts determinism (same seed, same sets), that the corpus reaches all three classes, and that both edges and tolerated overlaps occur, so no property is vacuous.
- Seed on failure: every assertion message carries `seed=<n>` of the failing generated set (and the pair for the symmetry property), and the base seed is the test parameter id.
- First run: 49 failed with ZeroDivisionError in the generator (subset of an empty pool); the generator was guarded and the rerun passed. The failure was in the test generator, not in production code.
- DEVIATION (non-blocking): the task names hypothesis, which is not installed in this repository (poetry.lock lists it only as an optional extra of other packages), and the spec allows no dependency change. The properties use a seeded 64-bit linear congruential generator instead, with the seed reported on failure. Recorded for the final report.
- File size: 280 lines.
