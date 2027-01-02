Timestamp: 2027-01-01T20-15
Command: format and analyze the new hook and SPURE; `run-test-suite.sh pester -TestPath <SPURE and two process-reduction ledger suites>`; `run-test-suite.sh pytest <resource contracts, dependency closure, and pack manifest completeness>`
EXIT_CODE: 0
Output Summary:
- Format: 0 rewritten. Analyze: 0 findings.
- Pester: 168 passed, 0 failed. Pytest: 34 passed.
- The first run failed one row: a checkpoint whose root is a JSON array with one object was read as an object and reached NOT_MERGED instead of CHECKPOINT_INVALID. The parser now rejects an array at the root, in `pr_gate`, and in `pr_merge`, and two rows cover the nested arrays.
- The object-id predicate keeps the green-CI result for a trailing line feed (parity), and the decision rejects such a value by its length; a NOT_MERGED row covers it.
