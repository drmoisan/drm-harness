# Preflight Fixes (Plan Version 0.8)

Timestamp: 2027-01-02T08-59
Plan: .dev/active/1330-ux-engineering-handoff-and-distribution/plan.2026-12-30T20-19.md

No test was run. The plan validator (Python CLI, `plan` subcommand) passed before and after the edits.

## Fix 1

- Location: [P3-T3], inventory row D24
- Defect class: stale count after the merge of #1328
- Change: the bundles now hold a fifth UX hook whose name only the `-ux-` form selects, `enforce-ux-agent-write-scope.ps1`. The text and the row name five hooks.

## Fix 2

- Location: [P5-T1], MS-8 note in `## Open Questions / Notes`
- Defect class: inaccurate statement of the merged tree
- Change: all three UX agents declare `memory: project`, not only `ux-reviewer`. Rule U2 denies a memory write of the reviewer only. For the two other agents the statement is policy. The decision itself is unchanged.

## Fix 3

- Location: [P6-T1]
- Defect class: ambiguous identification of a commit
- Change: the merge subjects of the epic name a commit and no issue number. The text identifies the #1381 merge by its second parent, and the record also names the subject of that parent.

## Fix 4

- Location: [P5-T2]
- Defect class: existing tests without a place in the selection
- Change: three suites of #1327 read the four copies of the brief (`ux-write-boundary.Parity.Tests.ps1`, `ux-approve-skill-contract.Tests.ps1`, and the parity suite of the UX record leg). They, and every other test file that reads a copy of the brief, are part of the acceptance.
