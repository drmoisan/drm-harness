# Final QC, full Pester gate (P3-T3)

Timestamp: 2027-01-02T04-38
Command: env -u VIRTUAL_ENV poetry -C <worktree> run sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -DurationLimitMinutes 45
EXIT_CODE: 0
Output Summary:
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 374
- JUnit: tests 39161, failures 0, errors 0, disabled 13; passed 39148.
- Repository-wide line coverage: 55272/56840 = 97.24% (544 files). Baseline 55266/56834 = 97.24%: no drop.
- scripts/powershell/PoshQC/PoshQC.psm1 line coverage: 60/67 = 89.55% (at or above 85%). Baseline 54/61 = 88.52%: no drop.
- Missed lines: 20-25 (default seam script blocks) and 155 (outside Install-PoshQCTool; the baseline's line 140 shifted by 15). The baseline missed the same statements.
- Changed statements: every executable changed line of Install-PoshQCTool is hit (entry capture, both catch blocks, the failure throw, the warning, and the restore).
- No new failing test compared with the local baseline (39126 passed, 0 failed).
- Duration is the wall-clock time the parallel run printed (373.87 s). Lanes: integration and golden lanes are excluded, as in the baseline.
