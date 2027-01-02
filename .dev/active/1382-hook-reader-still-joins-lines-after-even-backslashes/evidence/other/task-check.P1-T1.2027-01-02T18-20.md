Timestamp: 2027-01-02T18-20
Command: pwsh -NoProfile -File SCRATCH/exec/check-files.ps1 <changed files>; the launcher pester suite with -TestPath tests/scripts/claude-hooks/hook-command-shell-reading.Tests.ps1
EXIT_CODE: 0
Output Summary:
- Changed files: both copies of `hook-command-shell-reading.ps1` (359 lines, equal SHA-256 fd456c0bd524e72b01dfef749b54ce0b1c8ad566b6843d2b2861c2ed64c7adcc) and the new test file (213 lines).
- Format and analyzer: no formatter change, 0 findings, no suppression.
- Selection rule: the mirrored test file of the new helper. No other test file names it yet.
- Pester: 248 passed, 0 failed; every case runs against both copies.
- A first run failed in one case (2 rows): a one-element array as the command was unrolled to a string by an `if` expression. The helper now reads the value without that expression.
- Comparison with the prototype rewriter on the 9810 texts of the set: 3109 texts change, and one result differs. For a comment that ends in a run before CRLF the prototype wrote a second blank between the carriage return and the line feed; the helper keeps CRLF intact. Both forms break.
