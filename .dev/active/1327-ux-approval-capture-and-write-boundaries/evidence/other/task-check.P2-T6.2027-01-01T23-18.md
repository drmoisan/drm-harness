# Task check, [P2-T6] rules X, B, and H in the parser (issue #1327, remediation cycle 3)

Timestamp: 2027-01-01T23-18
Command: `python3 SCRATCH/issue-1327-r3-source-draft.py` and `python3 SCRATCH/issue-1327-r3-t6.py` (the edits), `sh SCRATCH/issue-1327-r3-static.sh -List SCRATCH/issue-1327-r3-all-files.txt`, `sh SCRATCH/issue-1327-r3-copy.sh`, then the launcher: `run-test-suite.sh pester -TestPath <18 files>` and `env -u VIRTUAL_ENV run-test-suite.sh pytest <4 files>` (the launcher and every file named by absolute path in the item worktree)
EXIT_CODE: 0
Output Summary: the Pester selection exits 0: 3197 tests, 0 failures, 0 errors, 6 skipped (the existing no-envelope rows of `PreToolUseDispatch.Parity.Tests.ps1`), read from the merged JUnit file of the run. No probe row of `ux-write-boundary-command.ProbeTable.Tests.ps1` fails, so the list of failing probe rows is empty. The pytest selection exits 0 with 47 passed. The 22 rows that P2-T5 left failing and every case of P2-T1 now pass.

## Change

- `Get-UxWriteBoundaryCommandTarget` gains `-CommandText` (rule X). With it the function calls `ConvertTo-UxWriteBoundaryCommandText`, reads the returned text with `Read-CommandLineSegment`, and reads each returned body with the same function after the records (rule B), starting with the directory-change state that the enclosing text has at its end. For each record it asks `Get-UxWriteBoundaryCommandHiddenText` for the text that a heredoc without its delimiter line hides and reads that text fail closed (rule H). The private parameters `-AfterDirectoryChange` and `-FailClosed` carry the state of a body read; no file other than the parser file names them. With `-Segment` alone no lexical pass runs.
- A fail-closed read returns each target as an unresolvable record with the same `Operand` and `Command` and the kind `substitution`, and no target.
- The four entry hook files pass `-CommandText $command` in place of the scanner records; each equals its bundle copy.
- `Get-FixtureWriteTarget` of `ux-write-boundary-command.Tests.ps1` passes `-CommandText`, and the sentence of that file's description that said the suite scans each text was reworded to match (the same four lines). The two cases that pass records keep `-Segment`.
- `.NOTES` of the parser file gains the paragraph `Text entry`, and the sentence of `.DESCRIPTION` that said the entry file passes scanner records now says that it passes the command text. The uncovered section and the limit statements are unchanged.

## Results

| Check | Result |
| --- | --- |
| Static, 13 files named by path | format drift 0, analyzer findings 0 |
| Line counts | parser file 487, scan file 324, entry files 307 and 327, `ux-write-boundary-command.Tests.ps1` 493 |
| Four copies of the parser file | one SHA-256 value, bed3974e2ed9316889dfb7537d136298514fefae415811c024a917d5e4e47880 |
| Four copies of the scan file | one SHA-256 value, unchanged in this task |
| Each entry file and its bundle copy | equal SHA-256 values |
| Pester selection (18 files) | 3197 tests, 0 failures, 6 skipped |
| pytest selection (two resource contract files, manifest dependency closure, Codex core manifest closure) | 47 passed |
| Probe table in memory against both repository copies (`sh SCRATCH/issue-1327-r3-table.sh text <file>`) | 2448 rows, 0 differing rows, 0 rows that differ between the copies |

Pester selection: `ux-write-boundary-command.Tests.ps1`, `ux-write-boundary-command.ProbeTable.Tests.ps1`, `ux-write-boundary-command-scan.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1` files, both `enforce-ux-write-boundary.Tests.ps1` files, `ux-write-boundary.Parity.Tests.ps1`, `cross-tree-helper-identity.Tests.ps1`, `ux-approve-skill-contract.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, `hook-dependency-failure.Claude.Tests.ps1`, `hook-dependency-failure.Codex.Tests.ps1`, `hook-dependency-failure.SpecialCases.Tests.ps1`, `PreToolUseDispatch.Parity.Tests.ps1`, `legacy-codex-hook-contracts.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, `test-name-uniqueness.Tests.ps1`.

Queue timeouts: one Pester launcher call returned exit 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`) before a suite started and was repeated unchanged.
