# Preflight fixes (change of the work mode to full-bug)

Timestamp: 2027-01-02T12-54
Plan: .dev/active/1385-ux-boundary-option-span/plan.2027-01-02T07-15.md

The preflight was limited to the regions changed since the first cleared preflight, their neighbours, and the agreement with spec.md. Nine trivial fixes were made in place. No task was added, removed, or reordered, and no acceptance criterion text changed.

- PREFLIGHT-FIX: P1-T2, R-005 | unclear fixture state | The existing test uses scope `production` (four approved gates) for `with a run`; #1386 admits that state. The governed-path rows now use scope `preview` with a preview path. A read-only probe with a scratch model of F8 showed that a production path there gives an exact target, so its code is `UX_BOUNDARY_PRODUCTION_BEFORE_G4`; one `sed` row expects that code.
- PREFLIGHT-FIX: P1-T2 | unclear fixture state | The sibling-worktree test names its scope (`none`) and its path class (production).
- PREFLIGHT-FIX: Execution Rules, stop point | condition without a test | States what the poll tests: a merge commit after the named commit, and the #1386 folder in the tree of the integration branch.
- PREFLIGHT-FIX: P1-T4, P2-T8 | inconsistent file lifetime | The comparison files were to be deleted after the record of P2-T1, while a later reader change repeats the comparison. They are now deleted at the end of P2-T8.
- PREFLIGHT-FIX: P2-T1, sync check | missing test names | Names both ApprovedGates suites, which the plan of #1386 requires for a reader change.
- PREFLIGHT-FIX: P2-T1, Write Set | superseded statement without an owner | The plan of #1386 leaves one help sentence of the reader files to this item. P2-T1 corrects it after the merge and before the final comparison. The four copies of the scan file are added to the Write Set (comment text only).
- PREFLIGHT-FIX: P2-T1, final comparison | ambiguous source | The reader before this item comes from the merge base after the merge.
- PREFLIGHT-FIX: P2-T7 | ambiguous reference | The criterion texts are compared with spec.md at the start of P0-T1, because spec.md is a new file in the diff from the scope base.
- PREFLIGHT-FIX: Size Justification | size guideline | The plan has 259 lines, so the section is added.
