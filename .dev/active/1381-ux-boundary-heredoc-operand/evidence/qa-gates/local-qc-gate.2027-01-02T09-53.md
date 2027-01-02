# Local QC gate (fast-mode epic child, child_ci integration_only)

Timestamp: 2027-01-02T09-53
Command: final QA loop of remediation-plan.2027-01-02T09-05.md (PowerShell static stages and one full pester suite run in coverage mode through the test-execution launcher); this file is written from those artifacts and runs no command itself
EXIT_CODE: 0
Head: 548369db222d43486b0832cf141863098d7c507f
Output Summary: Every stage of the final QA loop exited 0. Pester 44671 tests, 44658 passed, 0 failed, 13 skipped, line coverage 97.32 percent against 97.31 percent in the Phase 0 baseline. Both changed hook files are at 100 percent in both hook trees. Remediation gate: Pester 4385, pytest 51 and Jest 6 passed, 0 failed.

## Tree that the runs measured

The full Pester run measured commit 7e5d48b661695346b3dd4523755fcfae61eb54a5. The reviewed head is 548369db222d43486b0832cf141863098d7c507f. The diff between the two lists only four files under the feature folder (QA evidence and the checked plan), so the code and test tree is the same. The tree holds the integration branch at 4e067b323f3284ad7cd7f720ebba74cb9d900e29.

No Python or TypeScript file differs from the integration branch. No full pytest or Jest run was made for this child; after the merge of #1328, the sync selection ran 82 pytest files (2501 passed) and 201 Jest files (4351 passed) with 0 failures.

## Source artifacts

- evidence/qa-gates/final-qc-static-powershell.2027-01-02T09-38.md
- evidence/qa-gates/pester.2027-01-02T09-46.md
- evidence/qa-gates/remediation-gate.R2.2027-01-02T09-38.md
- evidence/other/integration-sync.R1.2027-01-02T08-46.md
- policy-audit.2027-01-02T09-52.md (verdict PASS)

## Pending

CI of the integration pull request, with the integration and golden lanes, is pending and not recorded as passed. No acceptance criterion of this child depends on it.
