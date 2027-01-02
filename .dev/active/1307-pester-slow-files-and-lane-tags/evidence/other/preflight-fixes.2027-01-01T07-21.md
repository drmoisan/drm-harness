# Preflight Fixes, Second Preflight (Issue #1307)

Timestamp: 2027-01-01T07-21
Plan: .dev/active/1307-pester-slow-files-and-lane-tags/plan.2027-01-01T01-58.md

Each entry is a trivial defect fixed in place. No task was added, removed, split, or reordered.

- P3-T1 | incomplete evidence coverage | The assertion-identity record now also covers the Discovery suite that P1-T1 restructures; AC-3 requires the record for every moved or restructured case. R-034 states the same scope and names P3-T2.
- P3-T1 | inaccurate statement | The lane-deviation record no longer says that the four new files run only in the lane job. The two files under the hook folders also run in the Linux hook-suite job (spec invariants, R-037).
- P2-T1, P2-T2 | missing test | PF-002 adds rows for the argument forms of DD-1 and for a tag that is not a lane tag. P2-T1 names its four not-a-tag expected failures, because the added row passes before the change.
- P2-T1, P2-T4 | missing inventory row | PF-003 covers the R4 artifact upload, owned by WF08-LANE-JOB-SHAPE.

## Verification of the Round-One Revision

The brief, ledger entry 0016, and contract-test edits of P2-T5 were simulated in memory with `Read-ProcessReductionChainInput` and `Invoke-ProcessReductionChain`.

- Unedited tree: valid. Brief edits without the entry 0016 edit: invalid, two blocks not found.
- All P2-T5 edits: the full chain and every stored-patch subchain are valid, and the three 0016 blocks of the brief key each occur once, in order.
- The recorded paths of all entries and patches include only these write-set files: the four brief copies and `test_execution_environment_brief_contracts.py`.
