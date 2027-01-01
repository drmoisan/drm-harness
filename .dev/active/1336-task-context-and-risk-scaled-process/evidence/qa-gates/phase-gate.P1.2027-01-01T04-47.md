Timestamp: 2027-01-01T04-47
Command: pwsh -NoProfile -File .claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 run 1 <commit of P1-T3> --suite pytest <18 files> --suite jest-extension <16 files>
EXIT_CODE: 0
Output Summary:
- Commit: 82d3cef0c78a386dc6126ec701337657424d143d. Result file status: passed. `Invoke-PhaseGate.ps1 check`: exit 0.
- Union: the test selections of P1-T1 to P1-T3, which are the 18 pytest files that name a plan-gate module and the 16 Jest files of the plan gates and of jest.config.cjs. Pester: no selected tests, because no PowerShell file changed.
- Static stages before the commit gate, whole repository: Black, Ruff, and Pyright exit 0; Prettier, ESLint, and tsc exit 0 for the root and the extension; Invoke-PoshQCFormat, Invoke-PoshQCAnalyze, and Invoke-PoshQCLeakScan exit 0; 0 findings; no file rewritten.
- Stage 6: tier check, Codex variant check, and harness generation check exit 0.
- Unit stage: pytest 462 passed, 0 failed; jest-extension 374 passed, 0 failed.

| Timing figure | Seconds |
|---|---|
| Gate start to end, 04:43:33 to 04:44:52 UTC | 79 |
| of which suites ran | 4 |
| of which the gate waited in the launcher queue, behind a suite of another item | 74 |
| Seconds that overlapped other work | 23 |
| Seconds in which a task check of Phase 2 also waited for the lock (not counted as overlap) | 56 |
| Inline equivalent (same duration, no overlap) | 79 |

- Two earlier starts gave no result: one call was refused by a hook because it held a command substitution, and one ended with exit 2 because the phase was written `P1` and not `1`.
