Timestamp: 2027-01-01T22-25
Command: python3 SCRATCH/p0.py (reads evidence/baseline/ci-baseline.pester.2027-01-01T20-10.md; runs no suite)
EXIT_CODE: 0
Output Summary:
- Source: ci-merge-base. Repository line coverage 97.3; 37853 passed, 0 failed.
- Measured copies of the five changed files: 9. The pull request author gate has no Codex copy. Bundle copies are not measured.
- Reused records: `powershell-static.2027-01-01T20-09.md` (static baseline) and `test-cadence-tier.2027-01-01T21-34.md` (tier record).

| Measured copy | Line coverage, percent |
|---|---|
| `.claude/hooks/hook-command-payload.ps1` | 100 |
| `.claude/hooks/enforce-epic-merge-gate-command.ps1` | 100 |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 100 |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | 98.68 |
| `.claude/hooks/enforce-pr-author-skill.ps1` | 91.23 |
| `.codex/hooks/hook-command-payload.ps1` | 100 |
| `.codex/hooks/enforce-epic-merge-gate-command.ps1` | 100 |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 100 |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 99.48 |
