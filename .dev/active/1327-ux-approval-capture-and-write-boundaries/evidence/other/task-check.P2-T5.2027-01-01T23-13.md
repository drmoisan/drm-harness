# Task check, [P2-T5] rule L and F12 in the scan file (issue #1327, remediation cycle 3)

Timestamp: 2027-01-01T23-13
Command: `python3 SCRATCH/issue-1327-r3-scan-draft.py` (one edit of `.claude/hooks/ux-write-boundary-command-scan.ps1`), `sh SCRATCH/issue-1327-r3-static.sh -List SCRATCH/issue-1327-r3-prod-files.txt`, `sh SCRATCH/issue-1327-r3-copy.sh`, then the launcher: `run-test-suite.sh pester -TestPath <11 files>` and `env -u VIRTUAL_ENV run-test-suite.sh pytest <4 files>` (the launcher and every file named by absolute path in the item worktree)
EXIT_CODE: 1
Output Summary: the Pester selection exits 1 with 22 failing cases, each one a row of P2-T3 or P2-T4 that needs rule X, B, or H of P2-T6 (11 in each targets suite; listed below). Every case of `ux-write-boundary-command-scan.Tests.ps1` passes on both copies (118 cases). `ux-write-boundary.Parity.Tests.ps1`, `cross-tree-helper-identity.Tests.ps1`, `ux-approve-skill-contract.Tests.ps1`, `ux-write-boundary-command.Tests.ps1`, both `enforce-ux-write-boundary.Tests.ps1` files, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `test-name-uniqueness.Tests.ps1` have no failing case. Every case of the two targets suites that passed before the task still passes, and the F12 row `AC-35 denies rm with an escaped space in the file name under a file-name pattern` now passes in both. The pytest selection exits 0 with 47 passed.

## Change

- `ConvertTo-UxWriteBoundaryCommandText` (rules L1 to L7) with its two private helpers `Find-UxWriteBoundaryCommandBacktick` and `Add-UxWriteBoundaryCommandBody`.
- `Get-UxWriteBoundaryCommandHiddenText`, the helper of rule H, placed in the scan file so that the parser file stays below its line bound (the plan allows the helper of the recursion in the sibling file). P2-T6 calls it.
- F12 in `ConvertTo-UxWriteBoundaryCommandUnitToken`: a backslash before a space or a tab is written as U+0002, and each U+0002 in a token is a space.
- The help block states the lexical rules before the uncovered section; the uncovered section and the limit statements are unchanged.

## Results

| Check | Result |
| --- | --- |
| Static, 4 production files named by path | format drift 0, analyzer findings 0 |
| Line count of the scan file | 324 |
| Four copies of the scan file | one SHA-256 value, a3ed7b018f1961e8d15a216c102df3fea8e897ca70826cabedf955db4862762c |
| Four copies of the parser file | one SHA-256 value, unchanged in this task |
| Pester selection, shard totals of this run | 46 passed; 5 passed; 420 passed and 11 failed; 744 passed and 11 failed (1215 passed, 22 failed) |
| pytest selection (two resource contract files, manifest dependency closure, Codex core manifest closure) | 47 passed |

Queue timeouts: one Pester launcher call and four pytest launcher calls returned exit 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`, the machine lock held by a full suite of another worktree) before a suite started; each was repeated unchanged.

## Failing cases (22), all waiting for P2-T6

Each of these names once in `enforce-ux-write-boundary.ps1 (Claude)` and once in `enforce-ux-write-boundary.ps1 (Codex)`:

- AC-35 denies touch in a quoted substitution value on a production path
- AC-35 denies mkdir before cd in a quoted substitution on a production path
- AC-35 denies rm in a quoted argument on a production path
- AC-35 denies tee in a quoted backtick body on a production path
- AC-35 denies a redirection in a nested quoted substitution on a production path
- AC-35 denies touch in an expanded heredoc body on a production path
- AC-35 denies rm after a comment that holds an apostrophe on a production path
- AC-36 denies the descriptor-join operator before a substitution
- AC-36 denies a relative operand after a cd inside a quoted substitution
- AC-36 denies rm on the line after an arithmetic shift
- AC-38 denies Bash with rm in a quoted substitution under the fixture store with no run
