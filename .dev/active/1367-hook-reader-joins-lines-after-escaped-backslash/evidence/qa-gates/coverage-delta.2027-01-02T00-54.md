Timestamp: 2027-01-02T00-54
Command: python3 SCRATCH/cov.py (reads artifacts/pester/powershell-coverage.xml of the run in pester-full and the diff from 245f8a0f1; runs no suite)
EXIT_CODE: 0
Output Summary:
| Measured copy | Baseline (CI, 245f8a0f1) | Post-change (local, 0860857c7) | Changed executable lines covered |
|---|---|---|---|
| `.claude/hooks/hook-command-payload.ps1` | 100 | 100 | 8 of 8 |
| `.claude/hooks/enforce-epic-merge-gate-command.ps1` | 100 | 100 | 34 of 34 |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 100 | 100 | 12 of 12 |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | 98.68 | 100 | 6 of 6 |
| `.claude/hooks/enforce-pr-author-skill.ps1` | 91.23 | 93.15 | 16 of 16 |
| `.codex/hooks/hook-command-payload.ps1` | 100 | 100 | 8 of 8 |
| `.codex/hooks/enforce-epic-merge-gate-command.ps1` | 100 | 100 | 34 of 34 |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 100 | 100 | 12 of 12 |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 99.48 | 99.48 | 1 of 1 |

Each copy is at or above 85 percent, and no changed executable line is uncovered. Bundle copies are not measured; each equals its measured source.
Repository: 97.24 percent locally; the baseline is 97.3 percent in CI.
Drop comparison: pending. The baseline is a CI run, so the comparison is made CI to CI at S9, per file and for the repository. AC-18 stays unchecked until then.
