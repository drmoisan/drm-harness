Timestamp: 2027-01-01T05-02
Plan: .dev/active/1354-parallel-admission-script-loses-json-reader/remediation-plan.2027-01-01T04-55.md

Fixes:

1. R-005 | wrong inventory row | The row named P2-T3 and the merge-base diff, which also holds the cycle-0 production change and so cannot show that this cycle changed no production code. The row now names P1-T4, and the P1-T4 acceptance condition requires `git status --porcelain --untracked-files=all` to list TARGET as modified and no other path outside the feature folder and `.claude/agent-memory/`.
2. P1-T2 | unfixed evidence in an acceptance condition | "the same test count as before the change" now states the count, 19, derived from the It blocks and test cases in TARGET.
