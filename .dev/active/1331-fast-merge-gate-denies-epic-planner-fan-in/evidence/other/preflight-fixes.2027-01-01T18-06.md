# Preflight fixes of the third remediation plan

Timestamp: 2027-01-01T18-06
Plan: .dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/remediation-plan.2027-01-01T17-52.md

1. [P2-T1], stage of probe P2. With its second worktree listed, two entries have the same normalized root, so order 3 of `spec.md` gives stage T, as in the record of the first remediation cycle. Without that worktree, order 8 gives K3. The text named only K3. Both forms are probed.
2. D2 and [P1-T1], row PF-001. A near match that is written with a trailing slash, a backslash, or a dot segment was not counted. The comparison now uses the path normalization of the leg first.
3. [P1-T1], row PF-002. A second `planner_worktrees` entry for the matched branch in the form `refs/heads/<branch>`, `refs/remotes/origin/<branch>`, or `origin/<branch>` was not counted.
4. D5 and [P1-T1], row PF-003. A second `features` entry that records the matched branch in `branch_name` was not counted.

Items 2 to 4 only add denials, and the existing tasks own their rows. No task was added, removed, or reordered. The plan validator passes on the edited file.

Check of legitimate values: a finished planner checkpoint of a real epic in this repository records five children. Each `branch_name` equals the branch of its `planner_worktrees` entry, all branches and folders are unique, and every text is ASCII. None of the new rules refuses such a record.
