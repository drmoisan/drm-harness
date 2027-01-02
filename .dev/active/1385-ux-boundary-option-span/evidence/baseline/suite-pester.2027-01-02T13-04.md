# Phase 0 baseline, pester (issue #1385)

Timestamp: 2027-01-02T13-04
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Duration seconds: 450
Output Summary: run in full, not cited. 45501 tests: 45488 passed, 0 failed, 13 skipped. Repo-wide line coverage 97.342% (59216 / 60833). Head 9fb47273f.

Conditions for citing `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/final-qc-pester.2027-01-02T11-54.md`:

- (a) holds: exit code 0, 45488 passed, 0 failed, 13 skipped, 97.34%.
- (b) holds: the difference from its head a4441980801bc785a15416338eae73a7bf64952a lists no path outside `.dev/`.
- (c) fails: neither the record nor the coverage comparison of the same stamp states the line coverage of COMMAND, STRUCTURE, and ENTRY. The suite therefore ran once.

| File | Covered lines | Coverage | Missed lines |
| --- | --- | --- | --- |
| .claude/hooks/ux-write-boundary-command.ps1 | 233 / 233 | 100.00% | none |
| .codex/hooks/ux-write-boundary-command.ps1 | 233 / 233 | 100.00% | none |
| .claude/hooks/ux-write-boundary-command-structure.ps1 | 202 / 202 | 100.00% | none |
| .codex/hooks/ux-write-boundary-command-structure.ps1 | 202 / 202 | 100.00% | none |
| .claude/hooks/enforce-ux-write-boundary.ps1 | 139 / 145 | 95.86% | 257, 259, 347, 364, 365, 366 |
| .codex/hooks/enforce-ux-write-boundary.ps1 | 141 / 150 | 94.00% | 64, 69, 74, 271, 273, 383, 384, 385, 386 |
| .claude/hooks/enforce-ux-agent-write-scope.ps1 | 86 / 86 | 100.00% | none |
| .claude/lib/ux-workflow/UxHandoffDocument.psm1 | 166 / 166 | 100.00% | none |

- No test fails in the baseline.
- The virtual environment of the worktree was completed while this suite ran. No test failed because of it, and the counts equal those of the cited source.
