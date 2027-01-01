Timestamp: 2027-01-01T22-48
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath (union of the selections of P1-T1 to P1-T4, 21 suites)
EXIT_CODE: 0
Output Summary: 1871 passed, 0 failed, 0 skipped. Task checks before this run: [P1-T2] selection 1110 passed, 0 failed; [P1-T3] selection 1561 passed, 0 failed. All 42 rows that failed in remediation-fail-before pass.

First run of the [P1-T2] selection: 3 failures of 1108, each corrected.
- `Test-RemovalGateJsonObject` accepted a JSON scalar, because `-is [pscustomobject]` also holds for a wrapped scalar. It now tests the base object. Two rows cover this (R-014 scalar, R-039 scalar).
- The second Describe of the new standalone state suite lacked the baseline mocks that the discovery guard requires. They were added with the interception probe row.

Per inventory row:

- R-001 | GATE-ST `denies a standalone worktree that contains a registered worktree` | 2 rows | PASS
- R-002 | GATE-PW `denies a parallel planning worktree that contains a registered worktree` | 2 rows | PASS
- R-003 | SSTATE `refuses IN_USE and names the inner worktree` | 1 rows | PASS
- R-004 | PSTATE `refuses IN_USE and names the inner worktree for a <Kind> record` | 2 rows | PASS
- R-005 | SSTATE `refuses for a <State> inner worktree` | 4 rows | PASS
- R-005 | PSTATE `refuses for a <State> inner worktree` | 4 rows | PASS
- R-006 | SSTATE `allows a target with sibling worktrees only` | 1 rows | PASS
- R-007 | SSTATE `allows a target whose sibling shares its name prefix` | 1 rows | PASS
- R-008 | SPURE `nested root excludes the target for <Form>` | 2 rows | PASS
- R-009 | SPURE `nested root is empty for an empty listing` | 1 rows | PASS
- R-010 | SPURE `evaluates the nested root between IN_USE and LOCKED` | 1 rows | PASS
- R-011 | SSTATE `starts no git on a target with an inner worktree` | 1 rows | PASS
- R-012 | SSTATE `refuses RUN_RECORDED through the real resolver for a truncated <Kind> checkpoint` | 2 rows | PASS
- R-013 | GATE-ST `denies a standalone worktree with a truncated <Kind> checkpoint` | 4 rows | PASS
- R-014 | SSTATE `refuses RUN_RECORDED and names the file for <Text> text` | 5 rows | PASS
- R-015 | SSTATE `refuses RUN_RECORDED when the presence is Unknown` | 1 rows | PASS
- R-016 | SSTATE `refuses for a truncated checkpoint below the second live root` | 1 rows | PASS
- R-017 | SSTATE `allows when every run checkpoint is absent` | 1 rows | PASS
- R-018 | SSTATE `allows with readable run checkpoints that do not record the target` | 1 rows | PASS
- R-019 | SSTATE `refuses when the live-root listing is <Case>` | 3 rows | PASS
- R-020 | SSTATE `decides <Outcome> for a listed root outside the live set with a <Presence> checkpoint` | 3 rows | PASS
- R-021 | SSTATE `keeps the recorded text and skips the state check when a query resolves` | 1 rows | PASS
- R-022 | ADAPT `refuses an unparseable parallel-orchestrator checkpoint of a parallel record` | 1 rows | PASS
- R-023 | PSTATE `refuses IN_USE for a truncated <File>` | 4 rows | PASS
- R-024 | PSTATE `refuses IN_USE for an unreadable target checkpoint` | 1 rows | PASS
- R-025 | PSTATE `refuses for a target checkpoint outside the live set` | 1 rows | PASS
- R-026 | PSTATE `refuses IN_USE for an unreadable <File>` | 5 rows | PASS
- R-027 | PSTATE `allows when every other checkpoint is absent` | 1 rows | PASS
- R-028 | PSTATE `refuses IN_USE for <Case>` | 14 rows | PASS
- R-029 | GATE-PW `denies a parallel planning worktree with a truncated parallel checkpoint` | 2 rows | PASS
- R-030 | GATE-PW `denies a parallel planning worktree with an unreadable target checkpoint` | 2 rows | PASS
- R-031 | PSTATE `refuses for a truncated checkpoint below the second live root` | 1 rows | PASS
- R-032 | PSTATE `allows a target with <Case>` | 2 rows | PASS
- R-033 | PSTATE `keeps the <Code> refusal before the new checks` | 3 rows | PASS
- R-033 | PSTATE `starts no git on the target for a new refusal` | 1 rows | PASS
- R-034 | PSTATE `leaves an epic record unchanged for <Case>` | 5 rows | PASS
- R-035 | GATE-ST `keeps the deny text for an unrecorded target with a truncated run checkpoint` | 2 rows | PASS
- R-036 | SSTATE `presence is <Expected> for <Case>` | 4 rows | PASS
- R-037 | SSTATE `reads text only when the presence is Present` | 1 rows | PASS
- R-039 | SPURE `JSON object test is <Expected> for <Case>` | 9 rows | PASS
- R-040 | SSTATE `live-root seam unwraps the module result` | 1 rows | PASS
- PF-001 | PSTATE `refuses IN_USE for a listed root outside the live set` | 1 rows | PASS
- PF-002 | PSTATE `allows with readable checkpoints that do not record the target` | 1 rows | PASS
- R-038 | `hook-planner-worktree-removal-parallel.Tests.ps1` `U6 is false for an unparseable checkpoint`, unchanged | 1 row | PASS
- R-042 | recorded in the phase gate (pytest contract file and the codex contract suite)
- R-041 and R-043 | NO-TEST rows; the evidence is the self-review and the probe table

Copies: cmp reports the three changed hook files identical to their bundle copies. The four copies of hook-planner-worktree-removal.ps1 have no diff against a442464a8. The epic suite enforce-worktree-removal-gate-planner.Tests.ps1 passes; its only change is the registration of the two seam mocks.
