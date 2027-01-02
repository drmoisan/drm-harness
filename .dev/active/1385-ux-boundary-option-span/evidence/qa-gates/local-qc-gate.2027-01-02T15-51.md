# Local QC gate (fast-mode epic child, child_ci integration_only)

Timestamp: 2027-01-02T15-51
Command: final QA loop of plan.2027-01-02T07-15.md (static stages and one full run in coverage mode of pester, pytest, and jest-extension through the test-execution launcher); this file is written from those records and runs no command itself
EXIT_CODE: 0
Head: 407c81284600eb4a54760160598e4a6413caf0e2
Output Summary: Every stage of the final QA loop exited 0 in one pass. Pester 46360 passed, 0 failed, 13 skipped, lines 97.347 percent (baseline 97.342). pytest 18129 passed, 0 failed, 7 skipped, lines 98.04 percent, branches 95.60 percent. Jest extension 7940 passed, 0 failed, 1 skipped, lines 97.79 percent, branches 95.41 percent.

## Tree that the runs measured

The suites ran on commits that hold the integration branch at 3b19e131cdf37286d28b017483b6023838aff5cf, sibling #1386 included. The commits between the static run and the reviewed head add records, the checked plan, and the checked criteria under the feature folder only.

## Source records

- evidence/qa-gates/final-qc-static-powershell.2027-01-02T15-17.md
- evidence/qa-gates/final-qc-static-python.2027-01-02T15-17.md
- evidence/qa-gates/final-qc-static-typescript.2027-01-02T15-17.md
- evidence/qa-gates/final-qc-pester.2027-01-02T15-28.md
- evidence/qa-gates/final-qc-pytest.2027-01-02T15-28.md
- evidence/qa-gates/final-qc-jest-extension.2027-01-02T15-29.md
- evidence/qa-gates/coverage-comparison.2027-01-02T15-29.md
- policy-audit.2027-01-02T15-48.md (verdict PASS)

## Pending

CI of the integration pull request #1384 at a head that holds this branch is pending and is not recorded as passed. The run that AC-9 names is complete and green.
