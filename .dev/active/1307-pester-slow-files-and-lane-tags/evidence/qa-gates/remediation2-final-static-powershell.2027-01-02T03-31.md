Timestamp: 2027-01-02T03-31
Command: SCRATCH/c2/issue-1307-static2.sh final2 py (check-only format, analyze, leak scan)
EXIT_CODE: 0
Output Summary: clean pass at e4543f76a486b2d27b1d2b796656afd119f05a46. 0 files would change, 0 analyzer findings, 0 leak scan failures.

| Step | Result | Exit code |
|---|---|---|
| Format, check-only, every changed PowerShell file | 67 files, 0 would change | 0 |
| PSScriptAnalyzer, repository | 0 findings | 0 |
| Leak scan | 1079 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures | 0 |

`git status --porcelain` is equal before and after. Type checking does not apply to PowerShell.
