# Final QC: full pytest run, remediation cycle 1 (issue #1386)

Timestamp: 2027-01-02T14-45
Head: 32fc29bd21a14e857334c73527b510d04be50983
Command: `env -u VIRTUAL_ENV sh run-test-suite.sh pytest` (the suite adds `-n auto`)
EXIT_CODE: 0
Run finished: 2027-01-02T14-44
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 46
Output Summary: 18129 passed, 0 failed, 7 skipped.

Reason for the run: no file of this language changes, but the suite is in reach of the changed files. `test_bundled_claude_payload_contains_all_repo_runtime_contracts` and `test_bundled_codex_and_agents_payload_contains_all_repo_runtime_contracts` compare the entry files with their bundle copies. No test of this suite reads the user guide.

Coverage mode was not used, because no Python file changes; the figures of the reused baseline stay the evidence. Count difference to [P0-T1]: none.
