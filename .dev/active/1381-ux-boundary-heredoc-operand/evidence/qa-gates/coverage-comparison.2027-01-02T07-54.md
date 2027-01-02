# Coverage comparison (issue #1381)

Timestamp: 2027-01-02T07-54
Command: comparison of the merged line-coverage and JUnit reports of the baseline run and of the final run
EXIT_CODE: 0
Output Summary: No drop. Repo-wide line coverage is 97.311 percent before and 97.314 percent after. STRUCT and CMD stay at 100.00 percent in both trees, and each added executable line is covered. There is no new failing test.

Baseline: evidence/baseline/pester.2027-01-02T07-22.md. Post-change: evidence/qa-gates/pester.2027-01-02T07-54.md.

| Measure | Baseline | Post-change | Result |
| --- | --- | --- | --- |
| Repo-wide line coverage | 58586 / 60205, 97.311% | 58646 / 60265, 97.314% | no drop |
| .claude/hooks/ux-write-boundary-command-structure.ps1 | 175 / 175, 100.00% | 202 / 202, 100.00% | no drop |
| .codex/hooks/ux-write-boundary-command-structure.ps1 | 175 / 175, 100.00% | 202 / 202, 100.00% | no drop |
| .claude/hooks/ux-write-boundary-command.ps1 | 233 / 233, 100.00% | 236 / 236, 100.00% | no drop |
| .codex/hooks/ux-write-boundary-command.ps1 | 233 / 233, 100.00% | 236 / 236, 100.00% | no drop |
| Tests | 43838, 0 failed, 13 skipped | 44040, 0 failed, 13 skipped | no new failure; 202 cases added, 0 removed |

- Changed-line coverage: 100 percent. The final report lists no missed line in the four measured files, so every executable line added by P1-T4 to P1-T7 is covered.
- Threshold: 85 percent line coverage. PowerShell has no branch gate. The bundle copies are resources with the same hash and are not measured.
