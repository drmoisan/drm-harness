# Replay comparison: issue 1298 plan under the new preflight contract (AC-13)

Timestamp: 2026-12-31T21-10
Command: one `atomic-executor` run with the preflight-only directive on SCRATCH/plan.2026-12-30T20-22.md, using `### Single-Pass Preflight` and the executor preflight text of this branch
EXIT_CODE: 0 (branch Python CLI `plan` validation of the edited plan)
Output Summary: the run returned `PREFLIGHT: ALL CLEAR` with `CONVERGENCE: NO FURTHER ROUNDS EXPECTED`, 0 substantive defects, and 55 in-place fixes, of which 49 are missing tests. It reported 5 of the 6 missing tests that `issue.md` lists for #1298 and did not report 1.

## Input

- Plan version: the committed #1298 plan, status "revision 1 after preflight", SHA-256 `732c8734d17e1b05ed555576951bb8e40843636944060663934af590534924b7`. It is the version before the test rows of rounds two, three, and four were added.
- Spec: SHA-256 `236e23c0ac2ed21d81c28e6c92a8a7dd1559a3e6d2387c042231aa6f9247956a`.
- The agent was told not to read issue 1332's own documents, the later #1298 plan versions, or the earlier #1298 fix records.
- The agent listed 181 requirements from the spec before comparing.

## Round-one findings

All 55 `PREFLIGHT-FIX` lines are in `replay-1298-preflight-fixes.2026-12-31T21-06.md` in this folder. There were no `PREFLIGHT-DEFECT` lines. No task was added, removed, or reordered.

## Comparison with the missing tests listed in issue.md

| Missing test, and the original round that found it | Result in replay round one | Basis |
|---|---|---|
| `GIT_FAILED` detail rows (round two) | Reported | PF-001 (label in every `GIT_FAILED` detail); PF-019 adds the listing and ancestry failures |
| Detached-HEAD row: a detached record that is in use under U6, with a single U6 read (round two) | Not reported | PF-016 adds detached rows for U1 to U5 and a dirty tree, and PF-017 adds U6 rows for epic and parallel records, but neither names a detached record under U6 |
| `Resolve-StandaloneWorktreeRunRecord` call rows (round three) | Reported | PF-030 (the four queries with kind, field, and value); PF-029 (argument forwarding) |
| Parallel-checkpoint-root row (round three) | Reported | PF-017 (a relative path is joined to the root that holds the checkpoint) |
| Detached-record planner-root row (round four) | Reported | PF-014 (a detached record matches only the join of the main root and its `path`). This reads "planner root" in `issue.md` as that join |
| `deferral` and `DONE` tokens for AC-23 (round four) | Reported | PF-048 (deferral recorded in `completed_steps`, and the run still reports DONE) |

None of the six was already covered in the plan version used.

## Observations

- The original preparation needed four rounds and three planner revisions to find these six tests. The replay settled five of them in one round with no return to the planner.
- One known gap was missed, so a single pass is not shown to be exhaustive. Under the new contract a test found missing later is added in place and does not return the plan to the planner.
- The agent stated that some of the 49 rows make explicit a boundary that the task text covered only in general terms.
- The agent opened the plan in the same batch as the spec, so its requirement list was not made without sight of the plan. The input plan had no inventory to copy from.
- The executor stop hook rejected the agent's first report with `TARGET_WORKTREE_AMBIGUOUS`, because the plan was in SCRATCH and the fix record was in the item worktree. The agent then returned a summary without the fix-record line, so the hook did not check that record. A real item keeps both files in one worktree.
- This was one model run. Another run can give a different result.
