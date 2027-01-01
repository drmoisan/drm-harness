# Probes of the real gates [P2-T1]

Timestamp: 2027-01-01T18-30
Command: python3 SCRATCH/issue-1331-c-live.py
EXIT_CODE: 0
Output Summary: 40 probes in two runtimes; every result is the expected one. Both runtimes admit the valid merge, plain and quoted, and git completed it (exit 0, second parent is the operand). Both runtimes deny every other probe at the stage that `spec.md` names.

Setup: a bare origin, a main checkout, a prepared and pushed child, and integration worktrees in a scratch repository below SCRATCH, which was deleted afterwards. The gates ran from copies of the corrected tree and of the reviewed head `1a57241f4caf22e0ebabfb6c069dce4fe60c7b4d`. At the reviewed head both runtimes gave the same result.

| Probe | Reviewed head, both runtimes | Claude, corrected | Codex, corrected |
|---|---|---|---|
| valid merge | admit | admit | admit |
| valid merge, quoted path and message | admit | admit | admit |
| P1, zero-width character in `-C` | deny T (target) | deny T (target) | deny T (target) |
| P2, backslash in `-C` | deny K3 (shape) | deny K3 (shape) | deny K3 (shape) |
| P2, second worktree listed | deny T (target) | deny T (target) | deny T (target) |
| P3, typographic single quotes | deny K3 (shape) | deny K3 (shape) | deny K3 (shape) |
| P4, typographic double quotes | deny K3 (shape) | deny K3 (shape) | deny K3 (shape) |
| P5, `--%` | deny K3 (shape) | deny K3 (shape) | deny K3 (shape) |
| P6, zero-length epic checkpoint | deny T (target) | deny T (target) | deny T (target) |
| P7, zero-length planner checkpoint | deny K1 (planner checkpoint) | deny K1 (planner checkpoint) | deny K1 (planner checkpoint) |
| Z1, invisible `next_step` key first | admit | deny K2 (planning state) | deny K2 (planning state) |
| Z2, only an invisible `head_sha` key | admit | deny K6 (feature) | deny K6 (feature) |
| Z3, invisible `integration_branch` key first | admit | deny T (target) | deny T (target) |
| Z4, epic checkpoint with an invisible key first | admit | deny T (target) | deny T (target) |
| A3, epic checkpoint without a branch | admit | deny T (target) | deny T (target) |
| A3, second planner with an array as branch | admit | deny K1 (planner checkpoint) | deny K1 (planner checkpoint) |
| near match in an epic checkpoint | admit | deny T (target) | deny T (target) |
| near match in a second planner | admit | deny K1 (planner checkpoint) | deny K1 (planner checkpoint) |
| near match with a trailing slash in a second planner | admit | deny K1 (planner checkpoint) | deny K1 (planner checkpoint) |
| A4, repeated `next_step` | admit | deny K1 (planner checkpoint) | deny K1 (planner checkpoint) |
| A4, repeated name in an epic checkpoint | admit | deny T (target) | deny T (target) |
| A5, terminal value in lower case | admit | deny K2 (planning state) | deny K2 (planning state) |
| A5, terminal value with a trailing space | admit | deny K2 (planning state) | deny K2 (planning state) |
| null element in `planner_worktrees` | admit | deny K5 (pushed head) | deny K5 (pushed head) |
| null element in `features` | admit | deny K6 (feature) | deny K6 (feature) |
| second entry for the branch | admit | deny K5 (pushed head) | deny K5 (pushed head) |
| second entry for the branch in qualified form | admit | deny K5 (pushed head) | deny K5 (pushed head) |
| near-duplicate folder | admit | deny K6 (feature) | deny K6 (feature) |
| conflicting `branch_name` | admit | deny K6 (feature) | deny K6 (feature) |
| branch recorded for another feature | admit | deny K6 (feature) | deny K6 (feature) |
| terminal `next_step` with further text | admit | deny K2 (planning state) | deny K2 (planning state) |
| annotated branch in an epic checkpoint | admit | deny T (target) | deny T (target) |
| annotated branch in a second planner | admit | deny K1 (planner checkpoint) | deny K1 (planner checkpoint) |
| annotated branch in a second worktree entry | admit | deny K5 (pushed head) | deny K5 (pushed head) |
| array as `branch_name` of another feature | admit | deny K6 (feature) | deny K6 (feature) |
| valid merge with other children recorded | admit | admit | admit |
| L1, folder registered with a backslash | deny K4 (checked-out branch) | deny K4 (checked-out branch) | deny K4 (checked-out branch) |
| locked worktree, intact | admit | admit | admit |
| L3, locked worktree without `.git` | deny K4 (checked-out branch) | deny K4 (checked-out branch) | deny K4 (checked-out branch) |
| L5, folder replaced by a link | deny K4 (checked-out branch) | deny K4 (checked-out branch) | deny K4 (checked-out branch) |

K7 is not probed here, because git does not produce such output. Its rows are the evidence.
