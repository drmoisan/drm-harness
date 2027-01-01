Timestamp: 2026-12-31T21-29
Command: env -u VIRTUAL_ENV XDG_STATE_HOME=<W>/artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=json:artifacts/python/coverage.json
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 221
Output Summary:
- Commit under test: 800b485e2; it differs from 42f94d32b only in the feature folder.
- 17147 passed, 0 failed, 6 skipped (17153 items). One attempt.
- Repository coverage: lines 98.00 percent (35416 of 36140), threshold 85; branches 95.50 percent (13122 of 13740), threshold 75. Both met.
- Baseline source: CI (run 52841640722 on e263b616): 17158 passed, lines 98, branches 95.49. No drop is judged here; the CI-to-CI judgment is made at S9.
- The CI count is 11 higher. No Python file differs between e263b616 and 9aec8aca0 or on this branch. The launcher leaves the integration and golden lanes out of a local run, which is the likely reason; the 11 cases were not listed individually.
- For information, one unchanged file reads lower than in CI: scripts/dev_tools/atomic_executor/qc_runner_process.py, lines 61.29 to 58.06.
- No Python file changed on this branch.
