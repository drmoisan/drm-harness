# Acceptance criteria status after remediation cycle 1 [P2-T1]

Timestamp: 2027-01-01T16-44
Command: python3 SCRATCH/issue-1331-r-inv.py (reads the JUnit report of the [P1-T6] Pester run)
EXIT_CODE: 0
Output Summary: AC-3, AC-4, AC-7, and AC-15 are checked again. AC-1, AC-20, and AC-27 stay unchecked as pending-CI. The 20 other criteria stay checked, because this cycle did not change their evidence.

| AC | Box | Status | Passing tests of the [P1-T6] run, in both runtimes unless stated |
|---|---|---|---|
| AC-1 | unchecked | pending-CI | `INCIDENT-ADMIT` passes on Linux. Required evidence: the Windows CI run on the corrected head. |
| AC-3 | checked | PASS | `O5-NONE`, `O5-OTHER-BRANCH`, `O5-C-OTHER-WORKTREE`, `T-C-ZERO-WIDTH`, `T-C-DECOMPOSED`, `T-C-BACKSLASH-LISTED`, `GATE-ABSENT-FILE` (Claude gate) |
| AC-4 | checked | PASS | `K1-BLANK`, `K1-MALFORMED`, `K1-SCALAR`, `K1-ARRAY`, `K1-ARRAY-ONE`, `GATE-EMPTY-PLANNER`, `GATE-DIRECTORY-PLANNER` |
| AC-7 | checked | PASS | `K3-MULTI-HEAD`, `K3-PULL`, `K3-BRANCH`, `K3-SHORT`, `K3-CHAIN`, `K3-ENV`, `K3-NO-NOFF`, `K3-STRATEGY`, `K3-TYPOGRAPHIC-SINGLE`, `K3-TYPOGRAPHIC-DOUBLE`, `K3-STOP-PARSING`, `K3-NO-C`, and the other `K3-` rows of the plan inventory |
| AC-15 | checked | PASS | `O3-EPIC-MALFORMED`, `O3-EPIC-BLANK`, `O3-EPIC-ARRAY`, `O3-EPIC-OTHER-ROUTE`, `O3-EPIC-RESOLVES`, `GATE-EMPTY-EPIC`, `GATE-DIRECTORY-EPIC` |
| AC-20 | unchecked | pending-CI | Both gate suites pass on Linux. Four of these rows failed on Windows at the previous head. Required evidence: the Windows CI run on the corrected head. |
| AC-27 | unchecked | pending-CI | Coverage is 98.44% to 100% and every local stage passes. The criterion also needs the full test pass of CI on the corrected head, Windows included. |
