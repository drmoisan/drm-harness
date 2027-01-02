Timestamp: 2027-01-02T08-09
Command: git diff HEAD --numstat -- FEATURE/evidence; search of FEATURE/evidence for comparison, lost, loses, denial, direct
EXIT_CODE: 0
Output Summary:
Each of these files starts with a dated correction note, and the diff to `HEAD` holds added lines only (2 added, 0 removed in each):

- `other/decision-comparison.2027-01-01T23-55.md`
- `other/multi-merge-and-crlf-measurement.2027-01-01T21-56.md`
- `qa-gates/self-review.2027-01-02T00-55.md`
- `other/reader-variant-measurement.2027-01-01T20-23.md`: found by the search. Its result "No correct denial lost" names no limit, and its scripts do not read the direct leg.

The other hits need no note: both first safety stop records report the comparison as incomplete, `gate-measurement` lists single function values, `safety-stop-direct`, `safety-stop-payload-condition`, and `preflight-limit` report the losses of the leg, and `follow-up-issue-text` states that the early comparison did not reach it.
