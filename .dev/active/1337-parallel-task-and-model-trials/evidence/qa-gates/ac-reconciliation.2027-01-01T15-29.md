# Acceptance criteria reconciliation

Timestamp: 2027-01-01T15-29
Command: `python3 SCRATCH/acrec.py`, which looks up the named test of every `TEST:` row in the reports of the final test run at commit `7eac7398a550b9ffc7103367ff4c74567bf67bf5`
EXIT_CODE: 0
Output Summary: AC-1 to AC-13, AC-15, and the first five user-story criteria are met and checked. AC-14 and the last user-story criterion are pending the pull request. The named test of every `TEST:` row ran and passed.

## Criteria

| Criterion | Result | Inventory rows with the passing tests |
|---|---|---|
| AC-1 | met | R-001, R-002, R-041, R-077, R-078 |
| AC-2 | met | R-052, R-061 |
| AC-3 | met | R-011, R-012, R-013, R-014, R-015, R-016, R-017, R-019, R-020 |
| AC-4 | met | R-018 |
| AC-5 | met | R-030, R-031, R-032, R-033, R-043 |
| AC-6 | met | R-062, R-063, R-079, R-080, R-082, R-086 |
| AC-7 | met | R-022, R-023 |
| AC-8 | met | R-024, R-026, R-027, R-028 |
| AC-9 | met | R-048, PF-008 |
| AC-10 | met | R-049, R-050, R-051, R-053, R-083, R-084 |
| AC-11 | met | R-035, R-036, R-037, R-038, R-039 |
| AC-12 | met | R-067, R-068, R-069 |
| AC-13 | met | R-057, R-058, R-060, R-065 |
| AC-14 | pending the pull request | R-070: the pull request body is read before the merge |
| AC-15 | met | R-073, R-075, R-076, R-085, PF-005 |
| User story 1 | met | AC-1 and AC-2: R-001, R-052, R-061 |
| User story 2 | met | AC-3: R-015, R-016, R-017 |
| User story 3 | met | AC-5 and AC-6: R-030, R-062, R-063, R-080, R-086 |
| User story 4 | met | AC-7: R-022, R-023 |
| User story 5 | met | AC-11: R-035, R-036, R-037, R-038 |
| User story 6 | pending the pull request | R-070 |

The other checklists of `spec.md` are checked as well, except "Every acceptance criterion is checked", which waits for AC-14. Their evidence is the final static and test artifacts, the phase gate of Phase 3, the branch diff, which changes no settings file, and rows R-015 to R-017, R-030, R-001, and R-002.

## Inventory

Pester results are read from the merged JUnit report. The pytest and Jest tests are found in the named file, and their suites had no failing test.

| Row | Task | Test | File | Result |
|---|---|---|---|---|
| R-001 | P1-T2 | `refuses an absent or false flag with TRIAL_OFF` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-002 | P1-T2 | `refuses every non-boolean flag with TRIAL_FLAG_INVALID` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-003 | P1-T2 | `refuses each unsupported run fact` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-004 | P1-T2 | `refuses a remediation step and a different plan` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-005 | P1-T1 | `reads tasks and ignores fenced text` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed |
| R-006 | P1-T1 | `marks a missing or malformed Context block` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed |
| R-007 | P1-T1 | `builds the write set with bundle copies` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed |
| R-008 | P1-T1 | `separates reads from writes` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed |
| R-009 | P1-T1 | `leaves feature-folder paths out of the write set` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed |
| R-010 | P1-T1 | `formats a slice with the preamble and the verbatim task` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed |
| R-011 | P1-T2 | `refuses a group that does not have two tasks` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-012 | P1-T2 | `refuses a missing or excluded tag` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-013 | P1-T2 | `refuses each ineligible task position` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-014 | P1-T2 | `refuses a malformed Context block or a missing branch with TRIAL_INPUT_INVALID` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-015 | P1-T2 | `refuses overlapping write sets` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-016 | P1-T2 | `refuses a declared dependency in either direction` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-017 | P1-T2 | `refuses each shared output class` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-018 | P1-T2 | `applies the production file limit at three and four` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-019 | P1-T2 | `accepts two independent tasks` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-020 | P1-T2 | `reports the first failing condition` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-021 | P1-T3 | `applies routine eligibility and the group exception` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed |
| R-022 | P1-T3 | `refuses invalid task signals` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed |
| R-023 | P1-T3 | `refuses each catalog floor signal` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed |
| R-024 | P1-T3 | `refuses a task that is not routine` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed |
| R-025 | P1-T3 | `refuses a routine task with a shared output` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed |
| R-026 | P1-T3 | `accepts a documentation task` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed |
| R-027 | P1-T3 | `accepts a bundle copy with the repository configuration` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed |
| R-028 | P1-T3 | `refuses a model that is not faster` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed |
| R-029 | P1-T3 | `refuses when the S5 receipt is missing` | `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | passed |
| R-030 | P2-T1 | `merges the successful branch when the other executor failed` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed |
| R-031 | P2-T1 | `falls back for a dirty worktree and an empty branch` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed |
| R-032 | P2-T1 | `falls back for an undeclared write and exempts evidence` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed |
| R-033 | P2-T1 | `lists merges in plan order` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed |
| R-034 | P2-T1 | `rejects an invalid record` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed |
| R-035 | P2-T2 | `renders the six sections for each trial` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed |
| R-036 | P2-T2 | `shows missing figures as not recorded` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed |
| R-037 | P2-T2 | `reports queue time separately and keeps zero` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed |
| R-038 | P2-T2 | `reports conflicts, fallbacks, and rework` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed |
| R-039 | P2-T2 | `reads S5 time from stage timing` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed |
| R-040 | P2-T2 | `states the comparison limits` | `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | passed |
| R-041 | P2-T3 | `exits 3 and writes nothing when refused` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| R-042 | P2-T3 | `writes slices and returns the accepted result` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| R-043 | P2-T3 | `settles with read-only git calls` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| R-044 | P2-T3 | `exits 1 when a process fails` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| R-045 | P2-T3 | `reports to standard output and exits 1 on unreadable input` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| R-046 | P2-T3 | `exits 2 for invalid arguments` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| R-047 | P2-T3 | `refuses unreadable input with TRIAL_INPUT_INVALID` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| R-048 | P3-T1 | `allows each call type in a listed trial worktree` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-049 | P3-T1 | `denies when the trial worktree holds a checkpoint` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-050 | P3-T1 | `denies each ineligible item condition` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-051 | P3-T1 | `denies an ambiguous item` | `tests/scripts/claude-hooks/enforce-epic-merge-gate.ItemResolution.Tests.ps1` | passed |
| R-052 | P3-T1 | `keeps the decision and deny text without an active trial` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-053 | P3-T1 | `keeps the deny text after a reader error` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-054 | P3-T1 | `declines early without listing worktrees` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-055 | P3-T1 | `ignores prunable worktrees and the target itself` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-056 | P3-T1 | `places the leg and suffix after parallel records` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-057 | P3-T1 | `matches the bundle copies and the manifest` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-058 | P3-T1 | `test_push_down_claude_pack_manifest_completeness.py` | `tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py` | passed |
| R-058 | P3-T1 | `test_push_down_pack_manifest_dependency_closure.py` | `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py` | passed |
| R-059 | P3-T1 | `hook-dependency-guard-completeness.Tests.ps1` | `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | passed |
| R-060 | P3-T2 | `test_brief_copies_are_byte_identical` | `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` | passed |
| R-061 | P3-T3 | `limits the section to runs with the key` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed |
| R-062 | P3-T3 | `states the merge failure fallback` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed |
| R-063 | P3-T3 | `gives no destructive command` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed |
| R-064 | P3-T3 | `states the delegation content` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed |
| R-065 | P3-T3 | `keeps the section short and mirrored` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed |
| R-066 | P3-T3 | `states the record and report steps` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed |
| R-067 | P3-T4 | `test_python_validation_ignores_task_trials` | `tests/scripts/dev_tools/test_task_trials_checkpoint_key.py` | passed |
| R-068 | P3-T4 | `OST-PLAIN-IGNORES-TASK-TRIALS` | `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateTaskTrials.Tests.ps1` | passed |
| R-069 | P3-T4 | `ignores task_trials in plain mode and under requireComplete` | `extensions/drm-harness/test/lib/validate/orchestrator-state-task-trials.test.ts` | passed |
| R-070 | P4-T4 | no test: PR-dependent; verified by reading the pull request body before the merge |  | n/a |
| R-071 | P2-T2 | no test: the harness supplies them at run time; R-036 covers their absence |  | n/a |
| R-073 | P1-T1 | `formats a normal slice across phases with its own preamble` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed |
| R-074 | P1-T1 | `returns the next steps for each result` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed |
| R-075 | P1-T2 | `accepts a normal slice list` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-076 | P1-T2 | `refuses each invalid slice list` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-077 | P1-T2 | `refuses a slice without an enabled trial or supported run` | `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | passed |
| R-078 | P2-T3 | `writes a normal slice or exits 3 without writing` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| R-079 | P2-T1 | `decides merged tasks from Git facts` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed |
| R-080 | P2-T1 | `resumes with fallbacks for every unmerged task` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed |
| R-081 | P2-T1 | `selects the last open group` | `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | passed |
| R-082 | P2-T3 | `reports a merge in progress and a missing branch on resume` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| R-083 | P3-T1 | `denies a command with a second segment in each order` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-084 | P3-T1 | `denies each command outside the accepted forms` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| R-085 | P3-T3 | `states the order of normal tasks and trials` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed |
| R-086 | P3-T3 | `states the recovery after an interruption` | `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | passed |
| PF-001 | P2-T3 | `lists changed paths without rename detection` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| PF-002 | P2-T3 | `loads the real modules together` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| PF-003 | P1-T1 | `includes folders and root-level files named in the text` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed |
| PF-005 | P1-T1 | `names the master plan rules in both preambles` | `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | passed |
| PF-006 | P2-T3 | `exits 3 when the record cannot be used` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| PF-007 | P2-T3 | `looks up a missing branch quietly and stops there` | `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | passed |
| PF-008 | P3-T1 | `allows a commit message with angle brackets and a message file` | `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | passed |
| PF-004 | P3-T1 | `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | passed |
