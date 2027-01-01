# Phase 0 Baseline - Pester (P0-T2)

Timestamp: 2026-12-31T15-23
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (launcher pester suite: one Invoke-PoshQCParallelTest run, integration and golden lanes excluded), with the worktree .venv/bin first on PATH
EXIT_CODE: 0
Output Summary:
- Pass type: full; Tier: CURRENT; workers=4; wall-clock 520.08 s
- JUnit (artifacts/pester/pester-junit.xml): tests 34456, failures 0, errors 0, disabled 22, skipped 18, passed 34416
- Repo-wide line coverage (artifacts/pester/powershell-coverage.xml): 97.07% (52015/53586)
- .claude/lib/blast-radius/BlastRadiusScheduling.psm1: 100.00% (136/136)
- .claude/lib/parallel-drift/ParallelDrift.psm1: 100.00% (128/128)
- .claude/lib/parallel-admission/ParallelAdmissionPrecedence.psm1: 100.00% (179/179)
- .claude/lib/parallel-admission/ParallelAdmissionPrecedenceGate.psm1: 100.00% (42/42)
- .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1: 96.51% (249/258)

Notes:
- First run (same command, default PATH) exited 1: one failure, tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1 "binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation", because no `python` executable is on the host PATH (Get-Command python returned nothing). The failure is environmental; no merged artifact was written. The recorded run above places the worktree .venv/bin first on PATH so that `python` resolves, and every final-QA Pester run uses the same PATH.
- The recorded run started after the P1-T1 source edit that only admits the optional conflict_tolerance.speed_first member in config_conflict_tolerance; no existing behavior changed by it.
- Baseline JUnit and coverage copies are kept under SCRATCH/baseline-pester/ for the P5-T6 comparison.
