Timestamp: 2027-01-01T22-54
Command: sh SCRATCH/issue-1367-files.sh <changed files>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the 204 files listed in the P1-T7 task check>; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <5 files>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed files: `enforce-epic-merge-gate-direct.ps1` in the four directories (one hash 8dafe5fa3232, 693 lines), and the row texts of `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`.
- New function `Get-EpicMergeGateDirectTargetKey`, and the repeated evaluation in `Get-EpicMergeGateDirectMergeDecision`.
- Format and analyzer: no formatter change, 0 findings.
- Selection rule: the list in the P1-T7 task check.
- First Pester selection run: exit 1, 14563 passed, 30 failed: PA-01 18, PA-03 4, and 8 DM-01 rows with the text `git -C /plain pull; git -C /int pull`. Both direct decision tables pass with their recorded call counts, and the #1331 tests pass unchanged.
- Cause of the 8 rows: a test defect. Stage A admits `git -C /int pull` on its own, so the text has no second command that is denied alone, which the spec requires for G3. The DM-01 pull rows now end in `git -C /int pull origin feature/y`, which is denied alone. The earlier text is now a DM-02 row, because it must stay admitted.
- Run of the corrected file with the committed direct leg, without G3: exit 1, 30 passed, 20 failed, all on assertions, all DM-01. Recorded in `evidence/regression-testing/fail-before-direct-rows.*.md`.
- Run of the corrected file with G3: exit 0, 50 passed.
- The four files were restored to one hash after the run without G3.
- Remaining expected failures of the selection: PA-01 18 and PA-03 4. The full selection runs again on this tree in P1-T10.
- pytest selection: exit 0, 45 passed.
