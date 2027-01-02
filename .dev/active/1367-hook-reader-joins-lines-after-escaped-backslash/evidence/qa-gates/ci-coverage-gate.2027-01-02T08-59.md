Timestamp: 2027-01-02T08-49
Command: Invoke-TestCadence.ps1 compare -HeadRunId 53273203759 -Suite pester -BaselineEvidence .dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/baseline/ci-baseline.pester.2027-01-02T06-46.md -Format evidence
EXIT_CODE: 0
Output Summary:
- pester: status pass; reason 
- CI run 53273203759 on head b6cb41d20: success, 679 s from creation to completion; 39627 PowerShell tests, 0 failed, 13 skipped
- repository line coverage: 97.33 (baseline 97.32)
- .claude/hooks/enforce-epic-merge-gate-command.ps1: 100 (baseline 100)
- .claude/hooks/enforce-epic-merge-gate-direct.ps1: 100 (baseline 100)
- .claude/hooks/enforce-epic-merge-gate.ps1: 100 (baseline 98.68)
- .claude/hooks/enforce-pr-author-skill.ps1: 93.15 (baseline 91.23)
- .codex/hooks/enforce-epic-merge-gate-command.ps1: 100 (baseline 100)
- .codex/hooks/enforce-epic-merge-gate-direct.ps1: 100 (baseline 100)
- .codex/hooks/enforce-epic-merge-gate.ps1: 99.48 (baseline 99.48)
- the uncovered lines of these files are outside the changed hunks
Duration seconds: 334 (longest coverage shard of the run)
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53273203759,"suites":[{"suite":"pester","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}
