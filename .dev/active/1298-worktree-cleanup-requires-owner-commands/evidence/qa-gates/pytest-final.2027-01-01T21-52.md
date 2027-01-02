Timestamp: 2027-01-01T21-52
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term
EXIT_CODE: 0
Pass type: full confirmation
Tier: CURRENT
Restart reason: two test files changed after the first full pass: row R-188 now checks both gate descriptions, and the run closing rows carry the inventory names
Trigger files: tests/scripts/claude-runtime/worktree-cleanup-skill-text-contract.Tests.ps1, tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1
Duration seconds: 131
Output Summary:
- 17694 passed, 0 failed, 7 skipped.
- Line coverage 98.02% (35901 of 36625); threshold 85%. Branch coverage 95.56% (13314 of 13932); threshold 75%.
- The first full pass (143 seconds) gave the same counts and coverage.
- Starts that ended with exit 75 (queue timeout) before any test ran were restarted: one in the first pass, six in the confirmation pass.
