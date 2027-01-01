# Phase 0 Baseline - bats (P0-T5)

Timestamp: 2026-12-31T15-32
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh bats --coverage (launcher bats suite: bash scripts/bash/shell-qc.sh test --coverage, kcov)
EXIT_CODE: 0
Output Summary:
- Pass type: full; Tier: CURRENT; 815 tests (1..815), 0 not ok
- Repo-wide bash line coverage (kcov cov.xml): 95.5% (3529/3696); the 85% minimum passed
- .claude/lib/bash/parallel-manifest-validate.sh: 100.00% (122/122)
- .claude/lib/bash/parallel-manifest-pairs.sh: 100.00% (68/68)
- .claude/lib/bash/validate-parallel-manifest.sh (entry point, for reference): 89.13% (41/46)
- BW01 warnings from tests/shell/test_shell_qc_commands.bats (exit-127 stubs) are bats warnings on tests that passed, not failures.
- kcov has no branch metric; only the line threshold applies.
- The cov.xml copy is kept as SCRATCH/baseline-kcov.xml for the P5-T6 comparison.
