# plain-form-bash-parse (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T05-33
Command: sh SCRATCH/r4/bashparse/run.sh (bash -n on each generated text, and declare -f of a function that is never called, with an empty environment and an empty working folder)
EXIT_CODE: 0
Output Summary: Bash comparison, parsing only. GNU bash 5.2.37. 58 texts: 48 plain wrappers, 7 inert slots, and 3 live slots. Bash agrees with the plain forms on every text. PLAIN_FORM_DIFFERENCES: 0. No item was removed.

Head: 7fb8dd37e86268f0e69f2eeebafaaf45db847b67

BASH_VERSION: GNU bash, version 5.2.37(1)-release (x86_64-pc-linux-gnu)
TEXTS_CHECKED: 58 (48 plain wrappers, 7 inert slots, 3 live slots); 109 `bash -n` reads and 48 printed definitions
PLAIN_FORM_DIFFERENCES: 0

## Method

- The script generates each text from `Get-UxBoundaryProbePlainWrapper` of `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1`, which it dot-sources (functions only). The marker words `MARKCMD MARKPATH` stand for the command and the path. No probe target stands in any text.
- Bash is started with an empty environment, an empty `PATH`, no profile, and an empty folder under `SCRATCH` as the working directory. The folder held 0 entries after the run.
- `bash -n` reads a text and executes nothing. The printed definition is `declare -f` of a function whose body is the text; the file holds the definition and no call, so no command of a text runs.
- The second marker, `MARKCMD & ; MARKPATH`, is a syntax error wherever Bash reads it as command text, and is ordinary text wherever Bash does not.

## Plain wrappers (48)

| Check | Expected | Result |
| --- | --- | --- |
| `bash -n` of the text with the marker words | exit 0 | 48 of 48 exit 0 |
| `bash -n` of the text with the syntax-error marker in the command slot | exit 2 | 48 of 48 exit 2, each with the message `syntax error near unexpected token` for `;` |
| printed definition of the never-called function | exit 0 and the marker as a command | 48 of 48 exit 0 and hold the marker |

Place of the marker in the 48 printed definitions: at the start of a line of the definition (30, of which one is followed by `&`, one by a pipe, and one by a descriptor redirection); directly after an operator or reserved word (`&&`, `||`, a pipe, `&`, `!`, `(`: 9, one of them after a `[[ ]]` test); inside `$(` (6); after a prefix that the reader passes over (`env NAME=value`, `sudo -u user`, an assignment word: 3). In every one the marker is a command word of Bash, or the word after a prefix word that runs it.

## Inert slots (7): the syntax-error marker does not fail `bash -n`

| Slot | Item | Exit |
| --- | --- | --- |
| comment | 4 | 0 |
| single-quoted span | 5 | 0 |
| double-quoted span | 6 | 0 |
| heredoc body, bare delimiter | 10 | 0 |
| heredoc body, single-quoted delimiter | 10 | 0 |
| heredoc body, tab-stripped | 10 | 0 |
| message heredoc whose body holds `)`, `"`, `'`, a backtick, and the word `case` | 11 | 0 |

## Live slots (3): the syntax-error marker fails `bash -n`

| Slot | Item | Marker words | Syntax-error marker |
| --- | --- | --- | --- |
| between `(` and `)` | 9 | exit 0 | exit 2 |
| between `$(` and `)` | 9 | exit 0 | exit 2 |
| directly after the message heredoc of item 11 with the same body | 11 | exit 0 | exit 2 |

The third row shows that Bash 5.2 ends the quoted span of item 11 where the reader ends it: the text after the span is command text.

## Removed items

None. No deviation file was written.

## What the comparison does not cover

- It compares parsing only. It does not show what a command does when it runs, and it runs none.
- It covers the 48 plain wrappers and the ten slots above, not every text that the plain forms admit. The generated rows of the unit suites cover the reader over 2592 plain rows; this comparison covers Bash over one text per wrapper.
- It does not cover the forms outside the plain forms. Those are read fail closed and need no agreement with Bash on their structure.
- It covers the host Bash (5.2) only. Item 11 assumes the recursive parse of Bash 4.4 or later; an older Bash was not available and was not checked.
- Alias expansion, shell options that change parsing (`extglob`, `posix`), and a non-Bash shell are not covered.
- A prefix word (`env`, `sudo`, an assignment word) is a command or an assignment to Bash; that the word after it runs is the reading of the reader, not a result of `bash -n`.
