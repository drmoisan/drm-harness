Timestamp: 2027-01-01T19-46
Command: issue-1367-probe.py under SCRATCH: each Claude hook script run once per case with a Bash PreToolUse envelope on stdin, in scratch clones of the base commit that hold the current reader (`old`), a parity-only reader (`para`), and the proposed reader (`new`)
EXIT_CODE: 0
Output Summary: 1 fault class admits governed commands at 8 gates; the proposed reader denies all of them and loosens no correct denial in 211 cases.

`BS` is one backslash and `LF` a line feed. Every clone is checkpoint-free. The promotion, merge, and other governed commands were only evaluated by the hooks; none was run.

## Commands admitted today that the gate denies alone

Form: `echo a BS BS LF <governed command>`. The shell runs the second line.

| Gate | Governed second line | Today | Parity rule | Proposed |
|---|---|---|---|---|
| enforce-pr-author-skill | gh pr create without a body file | allow | deny | deny |
| enforce-orchestration-preimplementation-gate | git -C /tmp/x commit -m x | allow | deny | deny |
| enforce-epic-merge-gate | gh pr merge 12 --merge | allow | deny | deny |
| enforce-epic-worktree-removal-gate | git worktree removal of /tmp/x | allow | deny | deny |
| enforce-parallel-worktree-removal-gate | git worktree removal of /tmp/x | allow | deny | deny |
| enforce-worktree-poetry-venv | poetry install with an outside VIRTUAL_ENV | allow | deny | deny |
| enforce-test-execution-policy | pytest tests | allow | deny | deny |
| enforce-promotion-mcp-only | gh -R o/r issue creation (option before the subcommand) | allow | deny | deny |

- The same results hold for CRLF and after a comment that ends in two backslashes (measured for all but the pr-author and test-execution gates), for four backslashes (measured on the preimplementation gate), and inside `sh -c '...'` (measured for all but the pr-author gate).
- Adjacent spellings were already denied, because these gates also match the unjoined text with an expression: `git commit`, `gh issue create`, and the preimplementation leg for pytest.
- `pwsh -NoProfile -Command 'Set-Location C:BS LF poetry install'` and the same text with `pytest tests` are allowed today. The parity rule alone does not change the poetry result; the single-quote rule denies both.

## Gates without a wrong result

- validate-bash and enforce-pr-author-command-allowlist (run as agent `pr-author`): denied every probed form today.
- enforce-docs-complete-gate: no decision, because no clone has a documentation profile; read statically.
- enforce-parallel-abandon-gate: not probed, because the live gate refused the probe text; read statically.

## Commands denied today that the proposed reader allows

Only one shape: a quoted-delimiter heredoc whose last body line ends in two backslashes, followed by a command that the gate in question does not govern. Today the delimiter line is joined to the body, the heredoc reads as unterminated, and six gates deny a command that holds none of their governed words. The gate that governs the following command still denies it. These denials were not correct.

Every probed continuation of a governed command (one backslash, unquoted, double-quoted, in `sh -c`, `env`, `eval`, `xargs`, nested wrappers, substitutions, after heredocs and comments with an apostrophe, and with an unclosed quote) keeps its decision.

## Shell reading (dash and bash, one to four backslashes)

| Context | LF | CRLF |
|---|---|---|
| Unquoted | odd joins, even ends the command | always ends the command |
| Comment | always ends the comment | always ends the comment |
| Heredoc body, quoted delimiter | never joins | never joins |
| Heredoc body, unquoted delimiter | odd joins, even does not | never joins |

## Fuzz comparison of the three readers

60000 seeded texts: the proposed reader is idempotent, equals the parity rule for text without a single quote, and equals the current reader for text without a backslash before a line break (0 violations each).

## Direct merge and review binding (function level, both runtimes, measured after the research)

| Function | Text | Current reader | Proposed reader |
|---|---|---|---|
| `Get-EpicMergeGateDirectGitWord` | `echo a BS BS LF git -C /tmp/x merge child` | 0 merge commands | 1 merge command |
| `Get-EpicMergeGateReviewBoundPrNumber` | `gh pr merge --merge --body xBS BS LF 42`, no blank before the run | binds 42 | binds nothing |
