# Reference runs of pytest and Jest from issue #1330 (issue #1386)

Timestamp: 2027-01-02T12-59
Command: `git diff --name-only a4441980801bc785a15416338eae73a7bf64952a <scope base> -- . ':(exclude).dev/'`, where the scope base is `git merge-base origin/epic/ux-gated-workflow-integration HEAD`
EXIT_CODE: 0
Output Summary: the comparison lists no path, so the two cited runs are valid references for the scope base and no local baseline run of pytest or Jest is needed.

Sources, both under `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/`, both with the `Head:` commit named in the command:

| Suite | Source | Passed | Failed | Skipped | Duration seconds |
| --- | --- | --- | --- | --- | --- |
| pytest | `final-qc-pytest.2027-01-02T11-54.md` | 18129 | 0 | 7 | 125 |
| jest-extension | `final-qc-jest-extension.2027-01-02T11-54.md` | 7940 | 0 | 1 | 34 |

Scope base: 6d4355ccad512488bfb8745d783ce4eb06350b5b. No Python or TypeScript file changes in this item, so no coverage baseline is needed for these languages. The figures above are citations, not runs of this item.
