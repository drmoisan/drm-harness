# Final QA loop: second pass result and coverage correction (issue #1327)

Timestamp: 2027-01-01T17-43
Command: `sh SCRATCH/issue-1327-final.sh` on commit 83db3f1cb (second pass), then the task check `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the three suites below>`
EXIT_CODE: 0
Output Summary: The second pass exited 0 on every stage (Pester 38216 tests, 0 failed, 19 skipped; Python 17816 passed, 7 skipped; extension 7796 passed, 1 skipped). Its repo-wide PowerShell line coverage was 55219 of 56823 (97.1772%), which is 0.0052 percentage points below the Phase 0 baseline of 53978 of 55543 (97.1824%); both round to 97.18%. P7-T7 requires no repo-wide drop, so tests were added for four uncovered logic lines of the new files and the loop was restarted. The second pass is not used as final evidence.

## Lines that had no test

| File | Line | Statement | Test added |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` and `.codex/hooks/ux-write-boundary-command.ps1` | 258 | the unresolvable record for a redirection whose operand is not in the segment | `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`: `marks a redirection as unresolvable when its operand is <Form>`, four rows, run against both twin copies |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 234 | a target equal to the worktree root | `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`: row `rm of the fixture worktree root` of `AC-35 <Outcome> <Command> on a <PathKind> path` |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 245 | the same statement | `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`: the same row |

No production file changed. Every command text and path in the added rows is a synthetic fixture.

## Task check

- Static check of the three suite files: formatted 0, analyzer findings 0, exit 0.
- Launcher `pester` selection of the three suites: 223 tests, 223 passed, 0 failed, exit 0 after 3 queue timeouts (launcher exit 75, lock held by a run of another worktree; each was retried and is not a failure).
- Coverage file of that run: `ux-write-boundary-command.ps1` 138 of 138 in both copies; line 234 of the Claude entry and line 245 of the Codex entry have a hit count above 0.

The remaining uncovered lines of the new hook files are the default file, directory, and profile seams, the module import lines of the Codex entries, and the process tail of each entry (reading standard input, writing the result, and `exit`), which a unit test does not reach without a file or a child process. They stay in the coverage denominator.
