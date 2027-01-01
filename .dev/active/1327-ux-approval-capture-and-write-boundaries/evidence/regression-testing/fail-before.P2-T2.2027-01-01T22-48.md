# Fail-before record, [P2-T2] (issue #1327, remediation cycle 3)

Timestamp: 2027-01-01T22-48
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` (the launcher and both files named by absolute path in the item worktree)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: the new suite fails as the task expects. The shard of `ux-write-boundary-command-scan.Tests.ps1` reports 12 passed and 106 failed (6 and 53 per hook copy); the shard of `test-name-uniqueness.Tests.ps1` passed (5 tests). Passing on both copies: the three rows of `returns the tokens of <Form> as before the split`, `returns the tokens of a record without scan text with its fail-closed flag as before the split`, `imports nothing and performs no I/O`, and `reads no environment variable`. Every failing case names `ConvertTo-UxWriteBoundaryCommandText`, the F12 placeholder, or `Get-UxWriteBoundaryCommandHiddenText`, none of which exists before P2-T5. The launcher writes no merged JUnit file for a failing selection; the counts are read from the shard log of this run.

Static checks of the new file (format check and analyzer with the repository settings, named by path): format drift 0, analyzer findings 0, 245 lines.

Note on the suite content: beside the cases of R-007 to R-016 and the two purity cases, the suite holds three cases for `Get-UxWriteBoundaryCommandHiddenText`, the helper of rule H that P2-T5 places in the scan file so that the parser file stays below its line bound, and four rows beyond the inventory labels (`a nested quoted $( ), as its outermost body only`, `a quoted backtick body with an escaped dollar and an escaped backslash`, `a quoted backtick with no second backtick`, `an escaped operator before a substitution`).

## Failing cases by name (106; each name once per hook copy)

- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).blanks a trailing comment and keeps the text length
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).blanks a whole-line comment and keeps the text length
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).blanks a comment that holds an apostrophe and keeps the text length
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).blanks a comment after a semicolon with no space and keeps the text length
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).keeps a hash inside a word that is not a comment
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).keeps the argument count $# that is not a comment
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).keeps the length expansion ${#FIXTURE} that is not a comment
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).keeps a hash after a blank inside ${ } that is not a comment
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).keeps a hash in double quotes that is not a comment
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).keeps a hash in single quotes that is not a comment
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).keeps a hash in a heredoc body that is not a comment
- ux-write-boundary-command-scan.ps1 in .claude/hooks.comments (L1).keeps an escaped hash that is not a comment
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a quoted $( )
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a quoted backtick pair
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a body with a quoted string that holds an apostrophe
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a body with a case pattern
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a body with a comment that holds a closer
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a body with ${ } that holds a closer
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a body with a heredoc that holds a closer
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a body with a subshell
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of two bodies in one string, in source order
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a nested quoted $( ), as its outermost body only
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a $( ) in an expanded heredoc body
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a backtick pair in an expanded heredoc body
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a quoted backtick body with escaped backticks, text without the backslashes
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of an unquoted backtick body with escaped backticks
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns the body of a quoted backtick body with an escaped dollar and an escaped backslash
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns no body for a heredoc with a single-quoted delimiter
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns no body for a heredoc with a backslash in the delimiter
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns no body for single-quoted text
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns no body for an escaped dollar in double quotes
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns no body for an escaped backtick in double quotes
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns no body for an unquoted $( )
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns no body for an unquoted backtick pair with no escaped backtick
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).returns no body for an empty text
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).blanks the interior of a quoted body and keeps line feeds
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).marks the body of a missing closer as not terminated
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).marks the body of the word case without esac as not terminated
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).marks the body of an expanded heredoc body that ends inside a substitution as not terminated
- ux-write-boundary-command-scan.ps1 in .claude/hooks.bodies (L2 to L6).marks the body of a quoted backtick with no second backtick as not terminated
- ux-write-boundary-command-scan.ps1 in .claude/hooks.the descriptor-join operator (L7).replaces the ampersand of a descriptor-join operator before a $( )
- ux-write-boundary-command-scan.ps1 in .claude/hooks.the descriptor-join operator (L7).replaces the ampersand of a descriptor-join operator before a blank and a $( )
- ux-write-boundary-command-scan.ps1 in .claude/hooks.the descriptor-join operator (L7).replaces the ampersand of a descriptor-join operator before a backtick
- ux-write-boundary-command-scan.ps1 in .claude/hooks.the descriptor-join operator (L7).keeps the ampersand of a descriptor-join operator before a word
- ux-write-boundary-command-scan.ps1 in .claude/hooks.the descriptor-join operator (L7).keeps the ampersand of a descriptor duplication
- ux-write-boundary-command-scan.ps1 in .claude/hooks.the descriptor-join operator (L7).keeps the ampersand of a background operator before a substitution
- ux-write-boundary-command-scan.ps1 in .claude/hooks.the descriptor-join operator (L7).keeps the ampersand of an escaped operator before a substitution
- ux-write-boundary-command-scan.ps1 in .claude/hooks.unit tokens (rule T).keeps an operand whole across an escaped space
- ux-write-boundary-command-scan.ps1 in .claude/hooks.unit tokens (rule T).keeps an operand whole across an escaped tab
- ux-write-boundary-command-scan.ps1 in .claude/hooks.hidden heredoc text (rule H).returns the text that a heredoc without its delimiter line hides
- ux-write-boundary-command-scan.ps1 in .claude/hooks.hidden heredoc text (rule H).returns no hidden text for a record that is balanced
- ux-write-boundary-command-scan.ps1 in .claude/hooks.hidden heredoc text (rule H).returns no hidden text for a record with an open quote and no heredoc
- ux-write-boundary-command-scan.ps1 in .claude/hooks.hidden heredoc text (rule H).returns no hidden text for a record without scan text
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).blanks a trailing comment and keeps the text length
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).blanks a whole-line comment and keeps the text length
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).blanks a comment that holds an apostrophe and keeps the text length
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).blanks a comment after a semicolon with no space and keeps the text length
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).keeps a hash inside a word that is not a comment
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).keeps the argument count $# that is not a comment
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).keeps the length expansion ${#FIXTURE} that is not a comment
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).keeps a hash after a blank inside ${ } that is not a comment
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).keeps a hash in double quotes that is not a comment
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).keeps a hash in single quotes that is not a comment
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).keeps a hash in a heredoc body that is not a comment
- ux-write-boundary-command-scan.ps1 in .codex/hooks.comments (L1).keeps an escaped hash that is not a comment
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a quoted $( )
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a quoted backtick pair
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a body with a quoted string that holds an apostrophe
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a body with a case pattern
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a body with a comment that holds a closer
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a body with ${ } that holds a closer
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a body with a heredoc that holds a closer
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a body with a subshell
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of two bodies in one string, in source order
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a nested quoted $( ), as its outermost body only
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a $( ) in an expanded heredoc body
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a backtick pair in an expanded heredoc body
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a quoted backtick body with escaped backticks, text without the backslashes
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of an unquoted backtick body with escaped backticks
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns the body of a quoted backtick body with an escaped dollar and an escaped backslash
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns no body for a heredoc with a single-quoted delimiter
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns no body for a heredoc with a backslash in the delimiter
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns no body for single-quoted text
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns no body for an escaped dollar in double quotes
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns no body for an escaped backtick in double quotes
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns no body for an unquoted $( )
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns no body for an unquoted backtick pair with no escaped backtick
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).returns no body for an empty text
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).blanks the interior of a quoted body and keeps line feeds
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).marks the body of a missing closer as not terminated
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).marks the body of the word case without esac as not terminated
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).marks the body of an expanded heredoc body that ends inside a substitution as not terminated
- ux-write-boundary-command-scan.ps1 in .codex/hooks.bodies (L2 to L6).marks the body of a quoted backtick with no second backtick as not terminated
- ux-write-boundary-command-scan.ps1 in .codex/hooks.the descriptor-join operator (L7).replaces the ampersand of a descriptor-join operator before a $( )
- ux-write-boundary-command-scan.ps1 in .codex/hooks.the descriptor-join operator (L7).replaces the ampersand of a descriptor-join operator before a blank and a $( )
- ux-write-boundary-command-scan.ps1 in .codex/hooks.the descriptor-join operator (L7).replaces the ampersand of a descriptor-join operator before a backtick
- ux-write-boundary-command-scan.ps1 in .codex/hooks.the descriptor-join operator (L7).keeps the ampersand of a descriptor-join operator before a word
- ux-write-boundary-command-scan.ps1 in .codex/hooks.the descriptor-join operator (L7).keeps the ampersand of a descriptor duplication
- ux-write-boundary-command-scan.ps1 in .codex/hooks.the descriptor-join operator (L7).keeps the ampersand of a background operator before a substitution
- ux-write-boundary-command-scan.ps1 in .codex/hooks.the descriptor-join operator (L7).keeps the ampersand of an escaped operator before a substitution
- ux-write-boundary-command-scan.ps1 in .codex/hooks.unit tokens (rule T).keeps an operand whole across an escaped space
- ux-write-boundary-command-scan.ps1 in .codex/hooks.unit tokens (rule T).keeps an operand whole across an escaped tab
- ux-write-boundary-command-scan.ps1 in .codex/hooks.hidden heredoc text (rule H).returns the text that a heredoc without its delimiter line hides
- ux-write-boundary-command-scan.ps1 in .codex/hooks.hidden heredoc text (rule H).returns no hidden text for a record that is balanced
- ux-write-boundary-command-scan.ps1 in .codex/hooks.hidden heredoc text (rule H).returns no hidden text for a record with an open quote and no heredoc
- ux-write-boundary-command-scan.ps1 in .codex/hooks.hidden heredoc text (rule H).returns no hidden text for a record without scan text
