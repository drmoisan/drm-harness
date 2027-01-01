# Task check: P4-T4 (final-QA fix)

Timestamp: 2026-12-31T22-44
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <14 files> -q --no-cov
EXIT_CODE: 0
Output Summary: 239 passed, including `test_parallel_orchestrator_permission_contracts.py`.

## Defect

The P5-T3 full pytest run failed one test, `tests/scripts/dev_tools/test_parallel_orchestrator_permission_contracts.py::test_every_prescribed_command_invocation_has_a_persona_bash_grant`. The new `### Scheduling mode (issue #1294)` subsection of `.claude/skills/parallel-orchestrate/SKILL.md` wrote the code spans `test-precedence -Mode` and `reuse-edges -Mode`. The test reads every code span with a space and a lowercase first token as a prescribed command invocation and requires a `parallel-orchestrator` Bash grant for it; neither span is a command the procedure runs.

The P4-T4 selection missed this test because the test names the skill through a constant in `tests/scripts/dev_tools/parallel_orchestrator_permission_seam_support.py`, not in the test file, so a `git grep` of test files for the skill path did not list it.

## Fix

The sentence now reads "the `-Mode` argument of the helper's `test-precedence` and `reuse-edges` subcommands", which has the same meaning and no command-shaped span. The bundle copy was rewritten by copying the source (`cmp` equal).

## Selection

Every `tests/scripts/dev_tools/test_*.py` file that names `parallel-orchestrate` (13 files) plus `test_parallel_orchestrator_permission_contracts.py`.

Final QA restarts from P5-T1 on this tree.
