# Final QA gate: pytest (issue #1327, [P7-T5])

Timestamp: 2027-01-01T18-01
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest -n auto --cov=scripts.dev_tools --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1327-pytest-final.json`
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: the loop was restarted twice. Pass 1 (commit a48598aa7) ended with 8 failing Pester tests; pass 2 (commit 83db3f1cb) passed but its repo-wide PowerShell line coverage was 0.0052 percentage points below the Phase 0 baseline. Both are recorded in `evidence/other/final-qa-restart.*.md` and `evidence/other/final-qa-restart-2.*.md`. This artifact is the third pass, run from the first step of the loop. No Python file changed between the passes.
Trigger files: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1`, `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1`, the four copies of the execution-environment brief, the four split suites and their four new parts (`enforce-ux-write-boundary` and `record-ux-approval`, Claude and Codex), and `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`.
Duration seconds: 206

Output Summary:

- Commit under test: 85b6a6360. Run started 2027-01-01T17-45 UTC and ended 2027-01-01T17-49 UTC.
- 17816 passed, 7 skipped, 0 failed. The P0-T5 baseline had 17814 passed, 7 skipped, 0 failed; the two added tests are `test_ux_approval_directory_publishes_stored_resources` and `test_ux_approval_resources_match_claude_lib_sources`. No failure beyond the baseline.
- `scripts.dev_tools` line coverage: 18347 of 18965, 96.74% (baseline 18346 of 18964, 96.74%); branch coverage: 6468 of 6964, 92.88% (baseline 6468 of 6964, 92.88%). Thresholds: line at least 85%, branch at least 75%.
- `scripts/dev_tools/push_down_codex_and_agents_customizations.py`: line 111 of 113, 98.23% (baseline 110 of 112, 98.21%); branch 16 of 18, 88.89% (baseline 16 of 18, 88.89%).
- Files whose line or branch percentage is below its baseline figure: none.
- Queue timeouts (launcher exit 75) before this run was admitted: 0; each was retried and is not a failure.
