# Final QA: pytest contract selection (P3-T3)

Timestamp: 2026-12-31T20-47
Command: env XDG_STATE_HOME=<worktree>/artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <98 files>
EXIT_CODE: 0
Output Summary: 2341 passed, 0 failed, 1 skipped. No coverage was measured.

Pass type: selection
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 16

Selection: 98 files. It holds the 16 files of the plan's pytest contract selection, which gave 299 passed at baseline and ran here without a failure, and 82 files added because `origin/main` was merged. Rule for the addition: every `test_*.py` file under `tests/` that names a path main changed since the merge base. The search tokens were `atomic-plan-contract`, `parallel-planner`, `parallel-orchestration.md`, `parallel-add`, `parallel-plan/`, `BlastRadiusAccess`, `blast-radius`, `plan.yyyy`, `feature-templates`, `package.json`, `package-lock`, and `dev/templates`. The addition makes this run the sync check of the merge.

The skip is in an added file, `test_blast_radius_regression_452.py`. The test skips itself with a recorded reason that names issue 722. This change does not touch that file.

Five waits for free memory preceded the run (20-32 to 20-43). They are not failures.
