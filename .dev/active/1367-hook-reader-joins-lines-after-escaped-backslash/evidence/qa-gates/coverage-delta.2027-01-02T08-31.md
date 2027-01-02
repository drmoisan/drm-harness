Timestamp: 2027-01-02T08-31
Command: python3 SCRATCH/b/cov.py (reads artifacts/pester/powershell-coverage.xml of the run in pester-full and the diff from 633d0cbb4)
EXIT_CODE: 0
Output Summary:
| Measured copy | Baseline (CI, 633d0cbb4) | Post-change (local, 305c6702a) | Changed executable lines covered |
|---|---|---|---|
| `.claude/hooks/enforce-epic-merge-gate-command.ps1` | 100 | 100.00 | 34 of 34 |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 100 | 100.00 | 14 of 14 |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | 98.68 | 100.00 | 6 of 6 |
| `.claude/hooks/enforce-pr-author-skill.ps1` | 91.23 | 93.15 | 16 of 16 |
| `.codex/hooks/enforce-epic-merge-gate-command.ps1` | 100 | 100.00 | 34 of 34 |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 100 | 100.00 | 14 of 14 |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 99.48 | 99.48 | 1 of 1 |

Each copy has at least 85 percent line coverage, and no changed executable line is uncovered. Pester does not measure branch coverage. Bundle copies are not measured; each equals its measured source. `hook-command-payload.ps1` has no change.

CI to CI comparison of AC-18: pending. The baseline is a CI run, so the comparison is made at S9, per file and for the repository. AC-18 stays unchecked.
