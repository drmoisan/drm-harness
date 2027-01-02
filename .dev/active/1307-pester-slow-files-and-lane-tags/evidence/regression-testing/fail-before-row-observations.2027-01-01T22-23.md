Timestamp: 2027-01-01T22-23
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Observation.Tests.ps1 (before the helper edit)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 11 cases, 11 failed, including OBS-SECOND-READ. The observation functions and the observation store do not exist before the edit.

The run preceded every [P3-T2] edit. Two unused-variable findings of the analyzer were then corrected in this test file by giving the two row ids script scope; no assertion changed.

```text
exit=1
Shards 1 exited non-zero; see their logs. No merged artifact was written.
Invoke-PoshQCParallelTest: workers=1; wall-clock=1.69s; exit code=1
11 11 0.695 claude-hooks/EpicMergeGateDirectPlanner.Observation.Tests.ps1
  FAIL direct-planner row observations (issue #1307).OBS-RECORDED records the git calls, the expected git calls, and the gh call count of an evaluation | CommandNotFoundException: The term 'Get-EpicMergeGateDirectPlannerRowObservation' is not recognized as a name of a cmdlet, function, script file, or executable program.
Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
  FAIL direct-planner row observations (issue #1307).OBS-SECOND-READ does not evaluate a row again | CommandNotFoundException: The term 'Get-EpicMergeGateDirectPlannerRowObservation' is not recognized as a name of a cmdlet, function, script file, or executable program.
Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
  FAIL direct-planner row observations (issue #1307).OBS-MISSING evaluates a row that has no observation | CommandNotFoundException: The term 'Get-EpicMergeGateDirectPlannerRowObservation' is not recognized as a name of a cmdlet, function, script file, or executable program.
Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
  FAIL direct-planner row observations (issue #1307).OBS-THROW records nothing for an evaluation that throws | CommandNotFoundException: The term 'Get-EpicMergeGateDirectPlannerRowObservation' is not recognized as a name of a cmdlet, function, script file, or executable program.
Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
  FAIL direct-planner row observations (issue #1307).OBS-KEY-CASE keeps a case variant of a row id distinct | RuntimeException: Cannot index into a null array.
  FAIL direct-planner row observations (issue #1307).OBS-RELOAD-EMPTY starts with no observation after the helper is loaded | CommandNotFoundException: The term 'Get-EpicMergeGateDirectPlannerRowObservation' is not recognized as a name of a cmdlet, function, script file, or executable program.
Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
  FAIL direct-planner row observations (issue #1307).OBS-GH-COUNT counts each gh call before it throws and restarts for the next evaluation | CommandNotFoundException: The term 'Get-EpicMergeGateDirectPlannerRowObservation' is not recognized as a name of a cmdlet, function, script file, or executable program.
Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
  FAIL direct-planner row observations (issue #1307).OBS-GH-REPORT reports a row that called gh and no other row | CommandNotFoundException: The term 'Get-EpicMergeGateDirectPlannerGhCallFinding' is not recognized as a name of a cmdlet, function, script file, or executable program.
Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
  FAIL direct-planner row observations (issue #1307).OBS-READ-ONLY keeps the stored observation when a returned one is changed | CommandNotFoundException: The term 'Get-EpicMergeGateDirectPlannerRowObservation' is not recognized as a name of a cmdlet, function, script file, or executable program.
Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
  FAIL direct-planner row observations (issue #1307).OBS-OTHER-ROW keeps an observation when another row is evaluated | CommandNotFoundException: The term 'Get-EpicMergeGateDirectPlannerRowObservation' is not recognized as a name of a cmdlet, function, script file, or executable program.
Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
  FAIL direct-planner row observations (issue #1307).OBS-CLEANUP removes every function that the helper defines, apart from the clean-up function | Expected 'Get-EpicMergeGateDirectPlannerRowObservation' to be found in collection @('Import-EpicMergeGateDirectPlannerTable', 'Get-EpicMergeGateDirectPlannerTableDefect', 'Edit-EpicM
total 11 failed 11 skipped 0
```
