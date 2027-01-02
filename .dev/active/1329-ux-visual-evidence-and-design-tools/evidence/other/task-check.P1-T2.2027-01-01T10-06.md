# Task check P1-T2

Timestamp: 2027-01-01T10-03
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/UxEvidenceCapture.Tests.ps1 tests/scripts/claude-lib/ux-evidence/UxEvidenceCapture.Viewport.Tests.ps1 tests/scripts/claude-lib/ux-evidence/UxEvidenceCapture.Process.Tests.ps1 tests/scripts/claude-lib/ux-evidence/UxEvidenceCapture.Contract.Tests.ps1 tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1 tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`
EXIT_CODE: 0
Output Summary: 197 passed, 0 failed, 0 skipped. Informational line coverage of `UxEvidenceCapture.psm1` in this selection: 148 of 150.

Changed files: `.claude/lib/ux-evidence/UxEvidenceCapture.psm1` (484 lines, below 500, so no split assessment is needed); the four `UxEvidenceCapture*.Tests.ps1` suites; `tests/scripts/claude-lib/ux-evidence/UxEvidence.Fixtures.ps1`, a dot-sourced helper with the in-memory files and seam mocks that the suites share.
Selection rule: the four mirrored suites of the changed module, the convention suite that discovers every `.claude/lib` module, and `GUARDS`.

Format and lint of the changed files (Invoke-Formatter and Invoke-ScriptAnalyzer with the repository settings, from a script under SCRATCH): exit 0, 0 files rewritten, 0 findings. Type check: not applicable to PowerShell.

Defects found and corrected by earlier runs of this check:

- 2027-01-01T09-54, exit 1: scale 1.1 was converted with its binary rounding error, so 1440x900 was refused; the scale is now converted through its text. One test helper returned a nested array.
- 2027-01-01T10-00, exit 1: two test rows differed only by letter case, which the name-uniqueness guard rejects; one row was renamed.

Queue timeouts (exit 75, same command repeated): 2027-01-01T09-56, 09-58, 10-01.

Implementation notes:

- `Resolve-UxEvidenceViewport` names its parameter `-ProfileLookup` with the alias `-Profile`, because `$Profile` is an automatic variable. Callers use `-Profile`.
- `Resolve-UxChromePath` returns `Platform` in addition to the path and the locations tried, so the argument list and the resolution use one platform value.
