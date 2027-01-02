# Coverage comparison

Timestamp: 2027-01-01T21-07
Command: comparison of evidence/baseline/pester.2027-01-01T19-48.md with evidence/qa-gates/pester.2027-01-01T21-07.md; changed lines from git diff -U0 1c48c57cf HEAD of the module
EXIT_CODE: 0
Output Summary:
- UxPenpotJournal.psm1: baseline 92.05% (139/151), post-change 92.94% (158/170); at least 85% and no drop
- changed lines: 20 of 20 executable lines added by this item are covered (100%)
- uncovered lines of the module: 12 before and 12 after, all in the journal file I/O functions that this item does not edit
- repo-wide line coverage: baseline 97.23%, post-change 97.26%; no drop
- new failing tests: none; the post-change run has no failure (the baseline had 2)
- branch coverage: not measured for PowerShell
- note: the baseline ran before the integration merge and the final run after it, so the repo-wide figures cover different trees (549 and 553 files)
