# Executor-noted addition (issue #1331)

Timestamp: 2027-01-01T12-14
Tasks: [P2-T1] (helper), [P2-T3] (fixture rows)
Effect: each item narrows the planned admit condition. No item admits a command that the spec denies, and no denial text, git call, or stage order changes.

## What was found

Order 8 of the spec relies on `Get-EpicMergeGateDirectShapeOperand`. A probe of that function on the unchanged tree showed that it accepts command text in which the executing shell sees other words than the parser does. Each such form could make git merge a commit that no planner record names, or could run another command in the same call.

| Row | Form | Consequence without the addition |
|---|---|---|
| ENA-1 | An unquoted glob, `$NAME`, or `$'...'` in the message value; a non-ASCII space after `-m`; a trailing `&`; a subshell | The message word can expand into, or split into, a further merge head, or a second command runs in the same call |
| ENA-2 | A `-C` path with a `..` segment | The leg resolves `..` lexically and git resolves it through symbolic links, so the command can run in another worktree than the one verified |
| ENA-3 | Two `features[]` entries for one feature folder, of which one is not prepared | The spec text can be read as counting only the passing entries; the record is ambiguous |
| ENA-4 | A `diff-tree` record with a mode that is not a regular file, symbolic link, or submodule | The spec names only the two special modes; an unknown mode would have been treated as a regular file |
| ENA-5 | A recorded value or a pushed ref that differs from the expected text only by an invisible character, such as a soft hyphen | The PowerShell operators `-ceq` and `-ccontains` compare by culture and ignore it, so a pushed ref that the planner never recorded satisfied K5. The spec requires ordinal comparison |

## What was added

- ENA-1, ENA-2: `Get-EpicMergeGateDirectPlannerOperand` also matches the raw command text against one anchored grammar. Every word must be a plain bare word of `A-Z a-z 0-9 _ . / : @ % + = , -`, a single-quoted word, or a double-quoted word without `"`, `$`, a backtick, a backslash, or `!`. The operand of that match must equal the operand of the existing shape function. A `-C` path with a `..` segment is refused. Both failures use the K3 text.
- ENA-3: exactly one `features[]` entry may record the feature folder, and that entry must pass. Otherwise the K6 preparation text applies.
- ENA-4: an unknown mode makes the list unreadable, and the K8 text with `an unreadable change list` applies.
- ENA-5: `Test-EpicMergeGateDirectPlannerText` and `[Array]::IndexOf` compare recorded strings, refs, and paths by code unit. The culture-sensitive operators remain only for values the helper builds itself.
- Two brace-expansion rows and one row without an operand reach order 2 instead, because the leg reads no operand from those texts. They keep the stage T denial and are recorded as `O2-BRACE`, `O2-BRACE-SUFFIX`, and `O2-NO-OPERAND`.

## Tests

The fixture rows carry `ENA-1` to `ENA-5` in their `requirement` field and run in both helper suites: `O2-BRACE`, `O2-BRACE-SUFFIX`, `O2-NO-OPERAND`, `K3-GLOB`, `K3-PARAMETER`, `K3-ANSI-C`, `K3-BACKSLASH`, `K3-NO-BREAK-SPACE`, `K3-BACKGROUND`, `K3-SUBSHELL`, `K3-SECOND-LINE`, `K3-C-DOTDOT`, `K3-C-RELATIVE-DOTDOT`, `K6-AMBIGUOUS-FEATURE`, `K8-MODE-UNKNOWN`, `O5-INVISIBLE`, `K5-REF-INVISIBLE`, `K5-STATUS-INVISIBLE`, `K6-PREFLIGHT-INVISIBLE`, `K6-FOLDER-INVISIBLE`, and `K6-SHA-INVISIBLE`. `ADMIT-MESSAGE`, `ADMIT-MESSAGE-QUOTED`, `ADMIT-FILE`, and `ADMIT-C-RELATIVE` show that the permitted quoting, file, and relative `-C` forms stay admitted.

`K3-BACKSLASH`, `K3-SECOND-LINE`, and the three `O2-` rows were already denied by the existing functions; they are kept as guards.

## Existing behavior that this change leaves as it is

The leg does not apply, before and after this change, when its target does not resolve to an integration worktree from the command text and the session branch is not an integration branch: for example `-C` at a subdirectory of, or a symbolic link to, an integration worktree, a `cd` before the merge, or `--git-dir`. DEC-3 keeps that behavior. It is not part of the planner condition and is listed in the follow-up text of [P4-T6].
