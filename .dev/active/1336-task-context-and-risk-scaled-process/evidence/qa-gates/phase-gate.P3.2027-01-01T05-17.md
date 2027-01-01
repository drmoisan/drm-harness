Timestamp: 2027-01-01T05-17
Command: pwsh -NoProfile -File .claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 run 3 <commit of P3-T3> --suite pytest <4 push-down files> --suite pester -TestPath <30 files>
EXIT_CODE: 0
Output Summary:
- Commit: 66794f4c0a19bbee2672217850e1e1ada2e7acd4. Result file status: passed. `Invoke-PhaseGate.ps1 check`: exit 0.
- Union: the test selections of P3-T1 to P3-T3, as listed in their task checks.
- Static stages before the commit gate, whole repository: Black, Ruff, and Pyright exit 0; Prettier, ESLint, and tsc exit 0 for the root and the extension; Invoke-PoshQCFormat, Invoke-PoshQCAnalyze, and Invoke-PoshQCLeakScan exit 0; 0 findings; no file rewritten.
- Stage 6: tier check, Codex variant check, and harness generation check exit 0.
- Unit stage: pytest 43 passed, 0 failed; pester exit 0 on all four shards.

| Timing figure | Seconds |
|---|---|
| Gate start to end, 05:10:30 to 05:16:26 UTC | 356 |
| of which suites ran | 164 |
| of which the gate waited in the launcher queue (pytest used three attempts) | 192 |
| Seconds that overlapped other work: the edits, tests, and instruction text of P4-T1 and the text drafts of P4-T2 to P4-T6 | 356 |
| Seconds in which a task check of P4-T1 also waited for the lock: one pytest attempt and two Pester attempts; every reported holder was a run of another worktree | about 227 |
| Inline equivalent (same duration, no overlap) | 356 |

The instruction text was written while those task checks waited, so the overlap is counted in full.
