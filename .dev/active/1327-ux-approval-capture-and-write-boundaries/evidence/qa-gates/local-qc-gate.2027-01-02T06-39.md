# Local QC gate (fast-mode epic child, child_ci integration_only)

Timestamp: 2027-01-02T06-39
Command: final QA loop of remediation-plan.2027-01-02T03-04.md (static stages per language, then the pester, pytest, and jest-extension suites through the test-execution launcher, each in coverage mode); this file is written from those artifacts and runs no command itself
EXIT_CODE: 0
Head: 1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09
Output Summary: Every stage of the final QA loop exited 0. Pester 43379 tests, 43360 passed, 0 failed, 19 skipped, line coverage 97.30 percent. Pytest 17962 passed, 0 failed, 7 skipped, line 96.77 percent, branch 92.94 percent. Jest (extension) 7920 passed, 0 failed, 1 skipped, line 97.79 percent, branch 95.41 percent. No per-file or repo-wide coverage drop against the baseline.

## Tree that the runs measured

The final QA loop ran on commit 1fa1f566587b823bc54120cccf0f1e0c6c8d7802. The reviewed and pushed head is 1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09. The diff between the two commits lists only files under the feature folder (QA evidence and the checked plan), so the code and test tree of the reviewed head equals the tree that the runs measured. The fifth review (policy-audit.2027-01-02T06-32.md) confirmed this with a name-only diff.

## Source artifacts

- evidence/qa-gates/final-qc-static-powershell.2027-01-02T05-57.md
- evidence/qa-gates/final-qc-static-python.2027-01-02T05-57.md
- evidence/qa-gates/final-qc-static-typescript.2027-01-02T05-57.md
- evidence/qa-gates/pester-final.2027-01-02T06-09.md
- evidence/qa-gates/pytest-final.2027-01-02T06-12.md
- evidence/qa-gates/jest-extension-final.2027-01-02T06-12.md
- evidence/qa-gates/final-qc-comparison.2027-01-02T06-13.md

## Pending

Integration and golden lanes and the criteria AC-59 to AC-62 and the hook-suite user-story criterion are verified by integration CI and are recorded as pending, not as passed.
