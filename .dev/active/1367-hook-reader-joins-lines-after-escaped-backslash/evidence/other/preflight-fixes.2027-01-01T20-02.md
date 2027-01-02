Timestamp: 2027-01-01T20-02
Plan: .dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/plan.2027-01-01T14-28.md

- P1-T2 | missing test | Added control `GC-10`, a one-backslash continuation in a double-quoted PowerShell payload at the Poetry gate. The case was evaluated on the current and the reference reader in both runtimes.
- Requirement Test Inventory R-018 | wrong row | The row cited only `PM-23`, a POSIX `bash -c` payload, for a PowerShell payload rule. It now names `GC-10` and `PM-23` and task P1-T2.
- Test rules for the two new files | unclear load target | States that the direct and review rows dot-source `enforce-epic-merge-gate.ps1`, which loads both helper files and the mocked seams.
