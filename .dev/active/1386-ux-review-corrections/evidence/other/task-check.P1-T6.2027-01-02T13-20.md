# Task check of [P1-T6] (issue #1386, AC-6)

Timestamp: 2027-01-02T13-20
Command: `issue-1386-static.ps1` on the changed PowerShell files; `Invoke-HarnessGeneration.ps1 -Surface skills`, then `Invoke-HarnessGeneration.ps1 -Check`; `run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1 tests/scripts/claude-runtime/ux-skills-and-agents-contract.Tests.ps1 tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`; `cmp` of the copies
EXIT_CODE: 0
Output Summary: 0 format differences, 0 analyzer findings. The generator reports no drift. 2185 tests passed, 0 failed. All copies are equal.

Results of the unchanged gates for one `.json` file in a folder under the temporary folder; the adapter accepts the file in every row:

| Case | Claude | Codex |
| --- | --- | --- |
| `Write`, no checkpoint | admitted (observation and payload) | admitted |
| `Write`, worktree under the temporary folder, no checkpoint | refused | refused |
| `Write`, worktree under the temporary folder, ready checkpoint | admitted | admitted |
| `Write`, feature branch beside an epic checkpoint, ready checkpoint | admitted | admitted |
| `Write`, epic scope, no single-feature checkpoint | refused, `target-unresolvable` | refused, `target-unresolvable` |
| `Write`, epic scope, ready single-feature checkpoint | refused, `target-unresolvable` | refused, `target-unresolvable` |
| `Write`, epic scope, ready epic checkpoint and a merge in progress | refused, `target-unresolvable` | refused, `target-unresolvable` |
| `apply_patch`, no checkpoint | not applicable | refused |
| `apply_patch`, ready checkpoint | not applicable | admitted |

Every gate and adapter input of these rows is a synthetic fixture in memory. No gate file changed. The adapter diff changes comment text only.

Two earlier runs of this selection failed in the new test file. Each cause was in the test (a seam that returned an unset variable, and mock bodies that read a variable in the scope of the adapter script). No production text or code was changed for them.
