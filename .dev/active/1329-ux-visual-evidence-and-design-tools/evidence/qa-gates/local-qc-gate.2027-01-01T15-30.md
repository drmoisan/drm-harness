# Local QC Gate (S9, fast mode): Issue #1329

Timestamp: 2027-01-01T15-30
Head: 525b60bc96d7e44300231151b6488751ae4d0027
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester; the same launcher with pytest and with jest-extension
EXIT_CODE: 0
Output Summary: the three full suites pass on the reviewed head, with no failed test and no coverage drop.

Pass type: full
Tier: CURRENT
Restart reason: two remediation cycles (F1 to F3, then F4 and F5) changed the Penpot library after the first final QA loop
Trigger files: none

## Full suites

| Suite | Start (UTC) | End (UTC) | Exit | Result | Phase 0 baseline |
| --- | --- | --- | --- | --- | --- |
| pester | 15:16:21 | 15:26:23 | 0 | 37272 tests, 0 failed, 19 skipped; 97.1859% lines (54566/56146) | 36645 passed, 0 failed, 19 skipped; 97.18% lines |
| pytest | 15:25:30 | 15:27:12 | 0 | 17814 passed, 7 skipped | 17814 passed, 7 skipped |
| jest-extension | 15:27:04 | 15:27:19 | 0 | 7795 passed, 1 skipped | 7795 passed, 1 skipped |

Earlier attempts of each suite ended with exit 75, because the machine test-suite lock was busy. They are queue timeouts, not failures.
No Python or TypeScript production file changed on this branch, so the pytest and Jest runs measured no coverage.

## Line coverage of the new files (threshold 85%)

| File | Covered | Percent |
| --- | --- | --- |
| `Invoke-UxEvidenceCapture.ps1` | 34/34 | 100.00 |
| `UxChromeResolution.psm1` | 44/46 | 95.65 |
| `UxEvidenceCapture.psm1` | 148/150 | 98.67 |
| `Invoke-UxPenpotAdapter.ps1` | 102/102 | 100.00 |
| `UxPenpotObservation.psm1` | 120/120 | 100.00 |
| `UxPenpotJournal.psm1` | 139/151 | 92.05 |

## Static and contract stages

Format, lint, type check, leak scan, quality tiers, and generation checks passed in `remediation-gate.F4-F5.2027-01-01T15-05.md`. Commits after that gate change only files in the feature folder.

## Review

`policy-audit.2027-01-01T15-09.md`, `code-review.2027-01-01T15-09.md`, and `feature-audit.2027-01-01T15-09.md` give PASS for this head, with no blocking finding.

## Pending

- Seven acceptance criteria wait for integration CI and stay unchecked.
- The live Penpot check (UX-12) is unverified. The missing prerequisite is `owner_authentication`.
