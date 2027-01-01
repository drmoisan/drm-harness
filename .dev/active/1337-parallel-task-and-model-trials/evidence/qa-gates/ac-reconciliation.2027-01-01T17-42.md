# Acceptance criteria reconciliation after remediation cycle 2

Timestamp: 2027-01-01T17-42
Command: `python3 SCRATCH/issue-1337-c2rec.py`, which looks up the named test of each row in the merged report of the second remediation gate at commit `61a6c585d3de07b6621d9d741e1ef69bb87b5b00` and carries the other rows over from the earlier record
EXIT_CODE: 0
Output Summary: AC-1 to AC-13, AC-15, and the first five user-story criteria are met and checked. AC-10, which the second review had reopened, is checked again. AC-14 and the last user-story criterion are pending the pull request.

This record replaces `ac-reconciliation.2027-01-01T16-33.md` and `ac-reconciliation.2027-01-01T17-21.md` for readers and is complete. The earlier files stay unchanged. Rows R-201 to R-210 and PF-201 are the inventory of the second remediation plan.

## Criteria

| Criterion | Result | Inventory rows with the passing tests |
|---|---|---|
| AC-1 | met | R-001, R-002, R-041, R-077, R-078 |
| AC-2 | met | R-052, R-061 |
| AC-3 | met | R-011, R-012, R-013, R-014, R-015, R-016, R-017, R-019, R-020 |
| AC-4 | met | R-018 |
| AC-5 | met | R-030, R-031, R-032, R-033, R-043 |
| AC-6 | met | R-062, R-063, R-079, R-080, R-082, R-086, R-107, R-108, R-109, R-110, R-111 |
| AC-7 | met | R-022, R-023 |
| AC-8 | met | R-024, R-026, R-027, R-028 |
| AC-9 | met | R-048, PF-008, R-207, R-208 |
| AC-10 | met | R-049, R-050, R-051, R-053, R-083, R-084, R-101, R-102, R-103, R-104, R-105, R-106, R-201, R-202, R-203, R-204, R-205, R-206, PF-201, R-210 |
| AC-11 | met | R-035, R-036, R-037, R-038, R-039 |
| AC-12 | met | R-067, R-068, R-069 |
| AC-13 | met | R-057, R-058, R-060, R-065, R-209 |
| AC-14 | pending the pull request | R-070: the pull request body is read before the merge |
| AC-15 | met | R-073, R-075, R-076, R-085, PF-005 |
| User story 1 | met | AC-1 and AC-2: R-001, R-052, R-061 |
| User story 2 | met | AC-3: R-015, R-016, R-017 |
| User story 3 | met | AC-5 and AC-6: R-030, R-062, R-063, R-080, R-086, R-107, R-111 |
| User story 4 | met | AC-7: R-022, R-023 |
| User story 5 | met | AC-11: R-035, R-036, R-037, R-038 |
| User story 6 | pending the pull request | R-070 |

## Inventory

Each result names its source:

- "final run": `final-tests.2027-01-01T15-29.md`, at commit `7eac7398a550b9ffc7103367ff4c74567bf67bf5`.
- "first gate": `remediation-gate.2027-01-01T16-33.md`, at commit `6a08396b0186dfae748606464e75cbcf757b6be0`.
- "second gate": `remediation-gate.2027-01-01T17-42.md`, which ran the suite again after the correction of F3 and of the self-review finding.

| Row | Plan and task | Test | File | Result | Source |
|---|---|---|---|---|---|
| R-001 | plan P1-T2 | `refuses an absent or false flag with TRIAL_OFF` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-002 | plan P1-T2 | `refuses every non-boolean flag with TRIAL_FLAG_INVALID` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-003 | plan P1-T2 | `refuses each unsupported run fact` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-004 | plan P1-T2 | `refuses a remediation step and a different plan` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-005 | plan P1-T1 | `reads tasks and ignores fenced text` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-006 | plan P1-T1 | `marks a missing or malformed Context block` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-007 | plan P1-T1 | `builds the write set with bundle copies` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-008 | plan P1-T1 | `separates reads from writes` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-009 | plan P1-T1 | `leaves feature-folder paths out of the write set` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-010 | plan P1-T1 | `formats a slice with the preamble and the verbatim task` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-011 | plan P1-T2 | `refuses a group that does not have two tasks` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-012 | plan P1-T2 | `refuses a missing or excluded tag` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-013 | plan P1-T2 | `refuses each ineligible task position` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-014 | plan P1-T2 | `refuses a malformed Context block or a missing branch with TRIAL_INPUT_INVALID` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-015 | plan P1-T2 | `refuses overlapping write sets` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-016 | plan P1-T2 | `refuses a declared dependency in either direction` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-017 | plan P1-T2 | `refuses each shared output class` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-018 | plan P1-T2 | `applies the production file limit at three and four` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-019 | plan P1-T2 | `accepts two independent tasks` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-020 | plan P1-T2 | `reports the first failing condition` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-021 | plan P1-T3 | `applies routine eligibility and the group exception` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed | first gate |
| R-022 | plan P1-T3 | `refuses invalid task signals` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed | first gate |
| R-023 | plan P1-T3 | `refuses each catalog floor signal` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed | first gate |
| R-024 | plan P1-T3 | `refuses a task that is not routine` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed | first gate |
| R-025 | plan P1-T3 | `refuses a routine task with a shared output` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed | first gate |
| R-026 | plan P1-T3 | `accepts a documentation task` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed | first gate |
| R-027 | plan P1-T3 | `accepts a bundle copy with the repository configuration` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed | first gate |
| R-028 | plan P1-T3 | `refuses a model that is not faster` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed | first gate |
| R-029 | plan P1-T3 | `refuses when the S5 receipt is missing` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed | first gate |
| R-030 | plan P2-T1 | `merges the successful branch when the other executor failed` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed | final run |
| R-031 | plan P2-T1 | `falls back for a dirty worktree and an empty branch` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed | final run |
| R-032 | plan P2-T1 | `falls back for an undeclared write and exempts evidence` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed | final run |
| R-033 | plan P2-T1 | `lists merges in plan order` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed | final run |
| R-034 | plan P2-T1 | `rejects an invalid record` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed | final run |
| R-035 | plan P2-T2 | `renders the six sections for each trial` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed | first gate |
| R-036 | plan P2-T2 | `shows missing figures as not recorded` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed | first gate |
| R-037 | plan P2-T2 | `reports queue time separately and keeps zero` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed | first gate |
| R-038 | plan P2-T2 | `reports conflicts, fallbacks, and rework` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed | first gate |
| R-039 | plan P2-T2 | `reads S5 time from stage timing` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed | first gate |
| R-040 | plan P2-T2 | `states the comparison limits` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed | first gate |
| R-041 | plan P2-T3 | `exits 3 and writes nothing when refused` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| R-042 | plan P2-T3 | `writes slices and returns the accepted result` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| R-043 | plan P2-T3 | `settles with read-only git calls` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| R-044 | plan P2-T3 | `exits 1 when a process fails` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| R-045 | plan P2-T3 | `reports to standard output and exits 1 on unreadable input` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| R-046 | plan P2-T3 | `exits 2 for invalid arguments` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| R-047 | plan P2-T3 | `refuses unreadable input with TRIAL_INPUT_INVALID` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| R-048 | plan P3-T1 | `allows each call type in a listed trial worktree` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-049 | plan P3-T1 | `denies when the trial worktree holds a checkpoint` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-050 | plan P3-T1 | `denies each ineligible item condition` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-051 | plan P3-T1 | `denies an ambiguous item` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-052 | plan P3-T1 | `keeps the decision and deny text without an active trial` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-053 | plan P3-T1 | `keeps the deny text after a reader error` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-054 | plan P3-T1 | `declines early without listing worktrees` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-055 | plan P3-T1 | `ignores prunable worktrees and the target itself` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-056 | plan P3-T1 | `places the leg and suffix after parallel records` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-057 | plan P3-T1 | `matches the bundle copies and the manifest` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-058 | plan P3-T1 | `test_push_down_claude_pack_manifest_completeness.py` | `tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py` | passed | final run |
| R-058 | plan P3-T1 | `test_push_down_pack_manifest_dependency_closure.py` | `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py` | passed | second gate |
| R-059 | plan P3-T1 | `hook-dependency-guard-completeness.Tests.ps1` | `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | passed | second gate |
| R-060 | plan P3-T2 | `test_brief_copies_are_byte_identical` | `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` | passed | first gate |
| R-061 | plan P3-T3 | `limits the section to runs with the key` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed | first gate |
| R-062 | plan P3-T3 | `states the merge failure fallback` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed | first gate |
| R-063 | plan P3-T3 | `gives no destructive command` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed | first gate |
| R-064 | plan P3-T3 | `states the delegation content` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed | first gate |
| R-065 | plan P3-T3 | `keeps the section short and mirrored` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed | first gate |
| R-066 | plan P3-T3 | `states the record and report steps` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed | first gate |
| R-067 | plan P3-T4 | `test_python_validation_ignores_task_trials` | `tests/scripts/dev_tools/test_task_trials_checkpoint_key.py` | passed | final run |
| R-068 | plan P3-T4 | `OST-PLAIN-IGNORES-TASK-TRIALS` | `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateTaskTrials.Tests.ps1` | passed | final run |
| R-069 | plan P3-T4 | `ignores task_trials in plain mode and under requireComplete` | `extensions/drm-harness/test/lib/validate/orchestrator-state-task-trials.test.ts` | passed | final run |
| R-070 | plan P4-T4 | no test: PR-dependent; verified by reading the pull request body before the merge |  | n/a | n/a |
| R-071 | plan P2-T2 | no test: the harness supplies them at run time; R-036 covers their absence |  | n/a | n/a |
| R-073 | plan P1-T1 | `formats a normal slice across phases with its own preamble` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-074 | plan P1-T1 | `returns the next steps for each result` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-075 | plan P1-T2 | `accepts a normal slice list` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-076 | plan P1-T2 | `refuses each invalid slice list` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-077 | plan P1-T2 | `refuses a slice without an enabled trial or supported run` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed | first gate |
| R-078 | plan P2-T3 | `writes a normal slice or exits 3 without writing` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| R-079 | plan P2-T1 | `decides merged tasks from Git facts` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed | final run |
| R-080 | plan P2-T1 | `resumes with fallbacks for every unmerged task` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed | final run |
| R-081 | plan P2-T1 | `selects the last open group` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed | final run |
| R-082 | plan P2-T3 | `reports a merge in progress and a missing branch on resume` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| R-083 | plan P3-T1 | `denies a command with a second segment in each order` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-084 | plan P3-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-085 | plan P3-T3 | `states the order of normal tasks and trials` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed | first gate |
| R-086 | plan P3-T3 | `states the recovery after an interruption` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed | first gate |
| PF-001 | plan P2-T3 | `lists changed paths without rename detection` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| PF-002 | plan P2-T3 | `loads the real modules together` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| PF-003 | plan P1-T1 | `includes folders and root-level files named in the text` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| PF-005 | plan P1-T1 | `names the master plan rules in both preambles` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| PF-006 | plan P2-T3 | `exits 3 when the record cannot be used` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| PF-007 | plan P2-T3 | `looks up a missing branch quietly and stops there` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| PF-008 | plan P3-T1 | `allows a commit message with angle brackets and a message file` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| PF-004 | plan P3-T1 | `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | passed | second gate |
| R-101 | remediation 1 P1-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-102 | remediation 1 P1-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-103 | remediation 1 P1-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-104 | remediation 1 P1-T1 | `allows a commit message with angle brackets and a message file` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-105 | remediation 1 P1-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-105 | remediation 1 P1-T1 | `allows each call type in a listed trial worktree` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-106 | remediation 1 P1-T1 | `matches the bundle copies and the manifest` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-107 | remediation 1 P1-T2 | `returns the next steps for each result` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-108 | remediation 1 P1-T2 | `returns the next steps for each result` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-109 | remediation 1 P1-T2 | `returns the next steps for each result` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed | first gate |
| R-110 | remediation 1 P1-T2 | `writes slices and returns the accepted result` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed | first gate |
| R-111 | remediation 1 P1-T3 | `states the order of normal tasks and trials` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed | first gate |
| R-112 | remediation 1 P1-T3 | `keeps the section short and mirrored` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed | first gate |
| R-201 | remediation 2 P1-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-202 | remediation 2 P1-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-203 | remediation 2 P1-T1 | `declines each character outside the allowlist` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-204 | remediation 2 P1-T1 | `declines each character outside the allowlist` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-205 | remediation 2 P1-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-206 | remediation 2 P1-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-206 | remediation 2 P1-T1 | `denies a command with a second segment in each order` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-207 | remediation 2 P1-T1 | `allows a commit message with angle brackets and a message file` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-208 | remediation 2 P1-T1 | `allows each call type in a listed trial worktree` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-208 | remediation 2 P1-T1 | `accepts the four forms with quoted text and a drive path` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-209 | remediation 2 P1-T1 | `matches the bundle copies and the manifest` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| PF-201 | remediation 2 P1-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed | second gate |
| R-210 | remediation 2 P1-T2 | no test: the feature spec has no contract suite; P1-T2 records the read of the section against the file header | `evidence/other/task-check.remediation2-P1-T2.2027-01-01T17-06.md` | read, no contradiction | task check |
