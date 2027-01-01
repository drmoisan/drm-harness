# Executor-noted additions of the third remediation cycle

Timestamp: 2027-01-01T18-13

The design check before execution and the self-review looked for further inputs that the branch newly admits although the recorded state is ambiguous. Each addition only adds a denial, lies inside [P1-T1] and [P1-T2], and has rows that failed before the correction in both runtimes.

1. Near matches written with a trailing slash, a backslash, or a dot segment: `T-EPIC-BRANCH-SLASH`, `T-EPIC-BRANCH-BACKSLASH`, `K1-TWO-SLASH`, and `K6-FOLDER-DOT-BESIDE` (PF-001).
2. A second `planner_worktrees` entry that records the matched branch after a ref prefix: `K5-SAME-BRANCH-QUALIFIED` (PF-002).
3. A second `features` entry whose `branch_name` is the matched branch: `K6-BRANCH-SHARED` (PF-003).

Found by the self-review, with results in `../regression-testing/self-review-rows-fail-before.2027-01-01T18-30.md` and `self-review-rows-pass-after.2027-01-01T18-30.md`:

4. A `next_step` that starts with a terminal value and continues with other text, or that separates its words in another way: `K2-READY-SUFFIX`, `K2-READY-SEPARATOR`, and `K2-NON-EPIC-SUFFIX`. The value records that planning has ended, so K2 applies. Free text that names the value later stays admitted (`ADMIT-NEXT-STEP-NAMES-READY`).
5. An `integration_branch` with a character that git refuses in a branch name, for example the target followed by a note: `T-EPIC-BRANCH-ANNOTATED`, `T-EPIC-BRANCH-REVISION`, and `K1-SECOND-BRANCH-ANNOTATED`. Such a value does not show that it names another branch.
6. The same defect in the `branch` of a second `planner_worktrees` entry: `K5-BRANCH-ANNOTATED-BESIDE`.
7. A `branch_name` of another feature that is neither null nor a string: `K6-BRANCH-ARRAY-BESIDE`.

No legitimate record is refused: the validator fixes both terminal values, and git itself refuses these characters in a branch name. The finished planner checkpoint of a real epic in the repository was read for comparison; none of its recorded branches, folders, and names conflicts with the new rules.
