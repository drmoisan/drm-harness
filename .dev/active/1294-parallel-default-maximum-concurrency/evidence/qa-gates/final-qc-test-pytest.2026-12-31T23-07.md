# Final QC Test - pytest (P5-T3)

Timestamp: 2026-12-31T23-07
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1294-final2-pytest-cov.json (launcher pytest suite: poetry run pytest -n auto, 8/8 xdist workers), with XDG_STATE_HOME=<worktree>/artifacts/test-state (OD-5)
EXIT_CODE: 0
Output Summary:

- Pass type: full
- Tier: CURRENT
- Restart reason: the first final-QA pass (launcher exit 1) failed `tests/scripts/dev_tools/test_parallel_orchestrator_permission_contracts.py::test_every_prescribed_command_invocation_has_a_persona_bash_grant` (1 failed, 17359 passed, 7 skipped), because the new `### Scheduling mode` subsection of `.claude/skills/parallel-orchestrate/SKILL.md` carried the code spans `test-precedence -Mode` and `reuse-edges -Mode`; fixed in task-check.P4-T4.2026-12-31T22-44, and final QA restarted from P5-T1. At tier CURRENT the restart is a full pass.
- Trigger files: `.claude/skills/parallel-orchestrate/SKILL.md` and its bundle copy
- Duration seconds: 218 (pytest 215.51 s)
- Result: 17360 passed, 0 failed, 7 skipped
- Repo-wide (coverage source from pyproject [tool.coverage.run]): line 98.01% (35657/36381), branch 95.53% (13214/13832); Phase 0 baseline line 97.80% (35467/36263), branch 95.20% (13124/13786)

## Per-file coverage (changed production files)

| File | Line | Branch | Missing lines |
|---|---|---|---|
| scripts/dev_tools/_blast_radius_scheduling.py | 100.00% (199/199) | 100.00% (48/48) | none |
| scripts/dev_tools/_blast_radius_speed_first.py (new) | 100.00% (120/120) | 100.00% (46/46) | none |
| scripts/dev_tools/_parallel_drift_scheduling.py | 100.00% (67/67) | 100.00% (26/26) | none |
| scripts/dev_tools/_parallel_state_records.py | 100.00% (193/193) | 100.00% (96/96) | none |
| scripts/dev_tools/_parallel_state_scheduling_fields.py (new) | 100.00% (56/56) | 100.00% (24/24) | none |
| scripts/dev_tools/parallel_drift_detection.py | 100.00% (82/82) | 100.00% (26/26) | none |
| scripts/dev_tools/parallel_drift_detection_cli.py | 100.00% (75/75) | 100.00% (10/10) | none |
| scripts/dev_tools/parallel_manifest_contract.py | 100.00% (181/181) | 100.00% (88/88) | none |

- The JSON report is kept as SCRATCH/issue-1294-final2-pytest-cov.json for the P5-T6 comparison.
