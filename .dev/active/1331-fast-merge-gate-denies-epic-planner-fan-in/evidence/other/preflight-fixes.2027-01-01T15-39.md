# Preflight fixes (remediation cycle 1)

Timestamp: 2027-01-01T15-39
Plan: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/remediation-plan.2027-01-01T15-25.md`
Result: PREFLIGHT: ALL CLEAR. The plan validator exits 0 before and after the fixes. No task was added, removed, or reordered.

- [P1-T4], [P1-T6] | selection | The selection named only the two gate suites. It now names every `enforce-epic-merge-gate*.Tests.ps1` suite, because these suites load the gates and the 85% line coverage of the gates is read from this run.
- [P1-T2] | missing selection | The task named none. It now names both gate suites and the isolation suites that read every gate suite.
- D2, [P1-T1] | missing test | A probe showed that PowerShell 7 also drops a quoted `--%` before it starts a native program. Rows and inventory row PF-001 were added.
- D2, [P1-T1] | missing test | Git output is decoded as UTF-8, so a path with undecodable bytes is listed with U+FFFD and differs from the path that a command with U+FFFD names. Row and PF-002 were added.
- D3, [P1-T2], [P1-T4] | missing test | A directory at a checkpoint path read as an absent checkpoint. Rows and PF-003 were added, and the existence check no longer asks for a file.
- Inventory | missing row | PF-004 names the tests of the 500-line limit.
- [P2-T2] | scope wording | The plan file itself changes when its tasks are checked; it is now named in the exception.
