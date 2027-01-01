# Task check: P1-T2, F5

Timestamp: 2027-01-01T14-02
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1 tests/scripts/claude-lib/ux-evidence/UxPenpotRunbook.Tests.ps1 tests/scripts/claude-lib/ux-evidence/UxEvidence.Manifest.Tests.ps1`
EXIT_CODE: 0
Output Summary: 108 passed, 0 failed, 0 skipped.

Changed files: `Invoke-UxPenpotAdapter.ps1` with its bundle copy, `Invoke-UxPenpotAdapter.Tests.ps1`, and the section for `Invoke-UxPenpotAdapter.ps1` of `spec.md`.

Selection rule: the mirrored test file of each changed production file and every test file that names a changed file. The `## Acceptance Criteria` section of `spec.md` is unchanged. A first run of the two new cases stopped on a variable name that the suite already uses in `BeforeEach`; the case key was renamed, and both runs recorded here use the corrected cases.

Format and lint of the files in `.claude/lib/ux-evidence` and `tests/scripts/claude-lib/ux-evidence` (Invoke-Formatter and Invoke-ScriptAnalyzer with the repository settings, from a script under SCRATCH): 0 files rewritten, 0 findings. Type check: not applicable.

Regression evidence: `fail-before.F5.2027-01-01T14-04.md`, `pass-after.F5.2027-01-01T14-04.md`.

Queue timeouts (exit 75, same command repeated, other worktrees held the lock): 2027-01-01T13-57, 2027-01-01T13-59, 2027-01-01T14-00.
