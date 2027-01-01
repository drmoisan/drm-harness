# Task check: remediation of F2, P0-T2

Timestamp: 2027-01-01T12-46
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1`
EXIT_CODE: 0
Output Summary: 45 passed, 0 failed, 0 skipped.

Changed files: `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`, `tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1`, `spec.md` (adapter entry section).

Selection rule: the mirrored test file of each changed production file and every test file that names a changed file. The bundle suite `UxEvidence.Manifest.Tests.ps1` also names a changed file; it runs in the remediation gate, because P0-T3 refreshes the bundle copies.

Format and lint of the files in `.claude/lib/ux-evidence` and `tests/scripts/claude-lib/ux-evidence` (Invoke-Formatter and Invoke-ScriptAnalyzer with the repository settings, from a script under SCRATCH): 0 files rewritten, 0 findings. Type check: not applicable.

Regression evidence: `fail-before.F2.2027-01-01T12-50.md`, `pass-after.F2.2027-01-01T12-50.md`.

Queue timeouts: none.
