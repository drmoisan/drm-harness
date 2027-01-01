# Final QC Test - Jest extension (P5-T4)

Timestamp: 2026-12-31T23-07
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary (launcher jest-extension suite: node run-jest.cjs in extensions/drm-harness), with XDG_STATE_HOME=<worktree>/artifacts/test-state (OD-5)
EXIT_CODE: 0
Output Summary:

- Pass type: full
- Tier: CURRENT
- Restart reason: the first final-QA pass failed one pytest case (P5-T3), fixed in `.claude/skills/parallel-orchestrate/SKILL.md` (task-check.P4-T4.2026-12-31T22-44); final QA restarted from P5-T1. The first-pass Jest run on the pre-fix tree also exited 0.
- Trigger files: `.claude/skills/parallel-orchestrate/SKILL.md` and its bundle copy
- Duration seconds: 56 (Jest 54.35 s)
- Result: Test Suites 451 passed of 451; Tests 7428 passed, 1 skipped, 0 failed (7429 total)
- coverageThreshold: passed (launcher exit 0; no threshold message in the output)
- Repo-wide (extension): lines 97.74% (79436/81271), branches 95.28% (12760/13392), statements 97.74%, functions 93.56%; Phase 0 baseline lines 97.73% (79193/81028), branches 95.26% (12722/13355)

## Per-file coverage (changed production files)

| File | Lines | Branches |
|---|---|---|
| src/lib/validate/parallel-state-records.ts | 100% (677/677) | 100% (143/143) |
| src/lib/validate/parallel-state-scheduling-fields.ts (new) | 100% (224/224) | 100% (35/35) |

- The json-summary report is kept as SCRATCH/issue-1294-final2-jest-summary.json for the P5-T6 comparison.
