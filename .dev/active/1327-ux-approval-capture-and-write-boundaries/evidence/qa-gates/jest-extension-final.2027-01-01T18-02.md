# Final QA gate: extension Jest (issue #1327, [P7-T6])

Timestamp: 2027-01-01T18-01
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageDirectory=SCRATCH/jcov-final`
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: the loop was restarted twice. Pass 1 (commit a48598aa7) ended with 8 failing Pester tests; pass 2 (commit 83db3f1cb) passed but its repo-wide PowerShell line coverage was 0.0052 percentage points below the Phase 0 baseline. Both are recorded in `evidence/other/final-qa-restart.*.md` and `evidence/other/final-qa-restart-2.*.md`. This artifact is the third pass, run from the first step of the loop. No TypeScript file changed between the passes.
Trigger files: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1`, `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1`, the four copies of the execution-environment brief, the four split suites and their four new parts (`enforce-ux-write-boundary` and `record-ux-approval`, Claude and Codex), and `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`.
Duration seconds: 33

Output Summary:

- Commit under test: 85b6a6360. Run started 2027-01-01T17-49 UTC and ended 2027-01-01T17-49 UTC.
- Test suites: 462 passed, 462 total. Tests: 1 skipped, 7796 passed, 7797 total. The P0-T6 baseline had 462 suites and 7795 passed, 1 skipped; the added test is `publishes the ux-approval library modules (issue #1327)`. No failure beyond the baseline.
- Line coverage: 80531 of 82362, 97.78% (baseline 80530 of 82361, 97.78%); branch coverage: 13049 of 13680, 95.39% (baseline 13049 of 13680, 95.39%). Thresholds: line at least 85%, branch at least 75%.
- `src/lib/push-down/codex-agents-customizations.ts`: line 414 of 420, 98.57% (baseline 413 of 419, 98.57%); branch 71 of 74, 95.95% (baseline 71 of 74, 95.95%).
- Files whose line or branch percentage is below its baseline figure: none.
- Queue timeouts (launcher exit 75) before this run was admitted: 0; each was retried and is not a failure.
