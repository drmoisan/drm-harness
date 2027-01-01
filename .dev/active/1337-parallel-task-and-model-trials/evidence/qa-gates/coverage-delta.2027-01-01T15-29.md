# Coverage comparison

Timestamp: 2027-01-01T15-29
Command: `python3 SCRATCH/finev.py`, which reads the coverage reports of the final runs at commit `7eac7398a550b9ffc7103367ff4c74567bf67bf5`
EXIT_CODE: 0
Output Summary: every threshold is met, each new PowerShell file is above 85 percent, and the Jest figures did not drop.

| Suite | Metric | Baseline | After the change | Threshold |
|---|---|---|---|---|
| `pester` | lines | 97.16% (53580 of 55145) | 97.20% (54290 of 55855) | 85% |
| `pytest` | lines | 98.02% (35901 of 36625) | 98.02% (35901 of 36625) | 85% |
| `pytest` | branches | 95.56% (13314 of 13932) | 95.56% (13314 of 13932) | 75% |
| `jest` | lines | 98.57% (87952 of 89227) | 98.57% (87952 of 89227) | 85% |
| `jest` | branches | 94.99% (13849 of 14579) | 94.99% (13849 of 14579) | 75% |
| `jest-extension` | lines | 97.77% (80354 of 82185) | 97.77% (80354 of 82185) | 85% |
| `jest-extension` | branches | 95.35% (12969 of 13602) | 95.35% (12969 of 13602) | 75% |

The baselines of `pester` and `pytest` are single local runs, because no CI baseline exists for the merge base (`CI_BASELINE_UNAVAILABLE`). They are shown for information. The comparison of these two suites with the CI baseline is left to S9, which compares CI with CI. The Pester coverage has no branch figure, because Pester does not measure branches.

## New and changed production files

| File | Baseline | After the change |
|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | new file | 100.00% (83 of 83) |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 96.74% (178 of 184) | 96.77% (180 of 186) |
| `scripts/dev-tools/Invoke-TaskTrial.ps1` | new file | 100.00% (147 of 147) |
| `scripts/dev-tools/TaskTrial.psm1` | new file | 100.00% (175 of 175) |
| `scripts/dev-tools/TaskTrialPlan.psm1` | new file | 100.00% (144 of 144) |
| `scripts/dev-tools/TaskTrialRecord.psm1` | new file | 100.00% (159 of 159) |

New production code: 100.00% (708 of 708) of the lines of the five new files. The bundle copies are byte-identical and are not measured separately. No Python or TypeScript production file changed.
