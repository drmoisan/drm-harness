# Task check remediation-P1-T3

Timestamp: 2027-01-01T16-20
Command: one `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh <suite> <selection>` run for `pytest`, `jest-extension`, and `pester`
EXIT_CODE: 0
Output Summary: pytest: 466 passed, 0 failed; jest-extension: 34 passed, 0 failed; pester: 2532 passed, 0 failed. Each suite first ended with one queue timeout, and `jest-extension` with a second one. These were repeated at once and are not failures.

Changed files: `.claude/skills/orchestrate/SKILL.md`, its bundle copy, and `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1`.

- `states the order of normal tasks and trials` has new assertions for both corrected sentences, and it rejects the two earlier unlimited sentences. It passes.
- `keeps the section short and mirrored` passes. Two existing lines changed and no line was added. `cmp` reports no difference between the copies.
- Every other test of the contract suite passes without an edit.
- The analyzer and the formatter were run directly on the changed test file: 0 findings and no format difference.

## Selection

The rule is that of `task-check.P3-T3.2027-01-01T14-09.md`: every test that names the orchestrate skill, the tests that import a support module naming it, and the contract suite. One suite is added: `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`, whose data file names the skill.

- `pytest`: the 24 files listed in that task check.
- `jest-extension`: the 2 files listed in that task check.
- `pester`: the 38 files listed in that task check, and `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`.
