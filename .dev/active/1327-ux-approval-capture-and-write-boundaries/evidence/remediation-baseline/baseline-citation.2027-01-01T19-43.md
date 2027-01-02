# Remediation baseline citation (issue #1327, cycle 2, [P0-T2])

Timestamp: 2027-01-01T19-43
Command: read of the lexicographically greatest `evidence/baseline/pester-baseline.*.md`, `evidence/baseline/pytest-baseline.*.md`, and `evidence/qa-gates/coverage-delta.*.md` of the feature folder; no test suite ran
EXIT_CODE: 0
Output Summary: the orchestration Phase 0 baseline artifacts are cited and not re-run. Line coverage of the parser file before this cycle, from the cited coverage record: `.claude/hooks/ux-write-boundary-command.ps1` 195 of 195 lines (100.00%); `.codex/hooks/ux-write-boundary-command.ps1` 195 of 195 lines (100.00%).

## Cited artifacts

| Artifact | Role |
| --- | --- |
| `evidence/baseline/pester-baseline.2027-01-01T10-21.md` | orchestration Phase 0 baseline of the Pester gate |
| `evidence/baseline/pytest-baseline.2027-01-01T10-21.md` | orchestration Phase 0 baseline of the pytest gate |
| `evidence/qa-gates/coverage-delta.2027-01-01T19-04.md` | per-file line coverage of the remediation gate of cycle 1, the last run before this cycle |

## Figures before this cycle

| File | Covered lines | Total lines | Line coverage |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 195 | 195 | 100.00% |
| `.codex/hooks/ux-write-boundary-command.ps1` | 195 | 195 | 100.00% |

The parser file was created on this branch, so the Phase 0 baseline run holds no figure for it. The figures above are those of the remediation gate of cycle 1, and the file is judged against the 85% line threshold. PowerShell has no branch-coverage measurement.
