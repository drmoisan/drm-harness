# Final QC Test - Pester (P5-T2)

Timestamp: 2026-12-31T23-03
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (launcher pester suite: one Invoke-PoshQCParallelTest run with coverage, integration and golden lanes excluded), with the worktree .venv/bin first on PATH as in the Phase 0 baseline, and XDG_STATE_HOME=<worktree>/artifacts/test-state (OD-5), through SCRATCH/issue-1294-run-suite-venv.sh
EXIT_CODE: 0
Output Summary:

- Pass type: full
- Tier: CURRENT
- Restart reason: the first final-QA pass failed one pytest case (P5-T3), fixed in `.claude/skills/parallel-orchestrate/SKILL.md` (task-check.P4-T4.2026-12-31T22-44); at tier CURRENT the restart is a full pass. The first-pass Pester artifact (final-qc-test-pester.2026-12-31T22-31) had the same counts and coverage.
- Trigger files: `.claude/skills/parallel-orchestrate/SKILL.md` and its bundle copy
- Duration seconds: 689 (Invoke-PoshQCParallelTest wall-clock 688.61 s, workers=4)
- JUnit (artifacts/pester/pester-junit.xml): tests 34708, failures 0, errors 0, disabled 23, skipped 19
- Repo-wide line coverage (artifacts/pester/powershell-coverage.xml, JaCoCo LINE): 97.09% (52371/53942); Phase 0 baseline 97.07% (52015/53586)

## Per-file line coverage (changed production files)

| File | Line coverage |
|---|---|
| .claude/lib/blast-radius/BlastRadiusScheduling.psm1 | 100.00% (160/160) |
| .claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1 (new) | 100.00% (97/97) |
| .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 | 96.79% (271/280) |
| .claude/lib/parallel-admission/ParallelAdmissionPrecedence.psm1 | 100.00% (184/184) |
| .claude/lib/parallel-admission/ParallelAdmissionPrecedenceGate.psm1 | 100.00% (82/82) |
| .claude/lib/parallel-admission/ParallelSchedulingInput.psm1 (new) | 100.00% (112/112) |
| .claude/lib/parallel-drift/ParallelDrift.psm1 | 100.00% (141/141) |

- Pester measures no branch coverage; only the line threshold applies.
- The JUnit and coverage files are kept under SCRATCH/final2-pester/ for the P5-T6 comparison.
