# Final QC Test - bats (P5-T5)

Timestamp: 2026-12-31T23-12
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh bats --coverage (launcher bats suite: bash scripts/bash/shell-qc.sh test --coverage, kcov), with XDG_STATE_HOME=<worktree>/artifacts/test-state (OD-5)
EXIT_CODE: 0
Output Summary:

- Pass type: full
- Tier: CURRENT
- Restart reason: the first final-QA pass failed one pytest case (P5-T3), fixed in `.claude/skills/parallel-orchestrate/SKILL.md` (task-check.P4-T4.2026-12-31T22-44); final QA restarted from P5-T1. The first-pass bats run on the pre-fix tree also passed (1..816, 0 not ok).
- Trigger files: `.claude/skills/parallel-orchestrate/SKILL.md` and its bundle copy
- Duration seconds: 367
- Result: 816 tests (1..816), 816 ok, 0 not ok
- Repo-wide bash line coverage (kcov cov.xml): 95.50% (3543/3710); the 85% minimum passed ("Bash coverage 95.5% meets the minimum line coverage of 85%."); Phase 0 baseline 95.5% (3529/3696)

## Changed bash files (kcov line coverage)

| File | Line coverage | Phase 0 baseline |
|---|---|---|
| .claude/lib/bash/parallel-manifest-validate.sh | 100.00% (130/130) | 100.00% (122/122) |
| .claude/lib/bash/parallel-manifest-pairs.sh | 100.00% (74/74) | 100.00% (68/68) |
| .claude/lib/bash/validate-parallel-manifest.sh (entry point, for reference) | 89.13% (41/46) | 89.13% (41/46) |

- BW01 warnings from tests/shell/test_shell_qc_commands.bats (exit-127 stubs) are bats warnings on tests that passed, not failures.
- kcov has no branch metric; only the line threshold applies.
- The cov.xml copy is kept as SCRATCH/issue-1294-final2-kcov.xml for the P5-T6 comparison.
