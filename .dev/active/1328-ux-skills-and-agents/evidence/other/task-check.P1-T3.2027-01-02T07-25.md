# Task check P1-T3

Timestamp: 2027-01-02T07-25
Command: sh SCRATCH/tsf.sh (Prettier, TSC, ESLint on the changed files); jest-extension launcher suite over write-scopes.test.ts and write-scopes.contract.test.ts; Python suite launcher over test_codex_full_migration_inventory.py
EXIT_CODE: 1
Output Summary: every failure is an intermediate one that the plan names. Prettier, TSC, and ESLint report nothing.

- Jest: 58 passed, 3 failed. `write-scopes.test.ts` passes. The failures are the forward-coverage tests `finds every expanded literal on its agent, Codex, settings and hook surface`, `reports a .dev literal removed from an agent tools list`, and `reports a required-artifact pattern that accepts only one root`, because `.claude/agents/ux-reviewer.md` is rendered in [P1-T7].
- Python: 2 passed, 1 failed: `test_all_repo_agent_skills_are_bundled_and_identical` (until [P1-T7]).
- The harness drift test fails from this task until [P1-T7], because the agent sources are not rendered yet.
