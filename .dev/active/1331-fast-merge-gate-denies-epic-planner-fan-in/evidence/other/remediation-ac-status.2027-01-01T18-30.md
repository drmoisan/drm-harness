# Acceptance criteria status after the third remediation cycle [P2-T2]

Timestamp: 2027-01-01T18-30
Command: python3 SCRATCH/issue-1331-c-ev3.py ac (reads the JUnit report of the [P1-T4] Pester run)
EXIT_CODE: 0
Output Summary: AC-3, AC-6, AC-11, and AC-15 are checked again. AC-1, AC-20, and AC-27 stay unchecked as pending-CI. The 20 other criteria stay checked, because their tests pass unchanged.

| AC | Box | Status | Passing tests of the [P1-T4] run, in both runtimes unless stated |
|---|---|---|---|
| AC-1 | unchecked | pending-CI | `INCIDENT-ADMIT` passes on Linux. Required evidence: the Windows CI run on the final head. |
| AC-3 | checked | PASS | `O5-NONE`, `O5-OTHER-BRANCH`, `O5-C-OTHER-WORKTREE`, `O5-KEY-INVISIBLE`, `GATE-ABSENT-FILE` (Claude gate) |
| AC-6 | checked | PASS | `K2-READY`, `K2-NON-EPIC`, `K2-MISSING`, `K2-NULL`, `K2-NUMBER`, `K2-KEY-ZERO-WIDTH`, `K2-KEY-SOFT-HYPHEN`, `K2-READY-CASE`, `K2-READY-SPACE`, `K2-READY-SUFFIX` |
| AC-11 | checked | PASS | `K6-SHA-MISSING`, `K6-SHA-NULL`, `K6-SHA-NUMBER`, `K6-SHA-OTHER`, `K6-SHA-KEY-INVISIBLE` |
| AC-15 | checked | PASS | `O3-EPIC-MALFORMED`, `O3-EPIC-BLANK`, `O3-EPIC-ARRAY`, `O3-EPIC-TWO`, `O3-EPIC-RESOLVES`, `T-EPIC-KEY-INVISIBLE`, `T-EPIC-REPEAT`, `T-EPIC-BRANCH-MISSING` |
| AC-20 | unchecked | pending-CI | Both gate suites pass on Linux. Required evidence: the Windows CI run on the final head. |
| AC-27 | unchecked | pending-CI | Coverage of the helper is 100% in both runtimes and every local stage passes. The criterion also needs the full test pass of CI on the final head. |

The probes of `../qa-gates/ambiguous-state-verification.2027-01-01T18-30.md` confirm the same criteria with the real gates: Z3 (AC-3), Z1 (AC-6), Z2 (AC-11), and Z4 (AC-15).
