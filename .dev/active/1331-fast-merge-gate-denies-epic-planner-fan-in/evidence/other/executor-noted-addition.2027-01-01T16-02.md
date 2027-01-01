# Executor-noted addition (remediation cycle 1)

Timestamp: 2027-01-01T16-02
Tasks: [P1-T1] to [P1-T4]
Effect: each item only narrows what the planner route admits. No denial text, git call, or stage order is added.

## Inputs that were also admitted outside the condition

| Row | Input | Why it was admitted | Correction |
|---|---|---|---|
| `K3-STOP-PARSING-QUOTED`, `K3-STOP-PARSING-DOUBLE` | `-m '--%' <sha>` and `-m "--%" <sha>` | The inputs file names only the bare form. A probe with PowerShell 7 and a program that prints its arguments showed that the quoted token is dropped too, in the standard and the legacy argument mode. Git then reads the verified operand as the message and merges the upstream branch | A quoted word `--%` is refused with the K3 text |
| `K3-C-REPLACEMENT` | A `-C` value with U+FFFD that equals a listed root | Git output is decoded as UTF-8, so a listed path with undecodable bytes shows U+FFFD. The text in the command names a different folder | U+FFFD is refused in a quoted word, and bare words are ASCII only |
| `GATE-DIRECTORY-PLANNER`, `GATE-DIRECTORY-EPIC` | A directory at the path of a checkpoint file | The readers asked only for a file, so the path read as absent | The readers return an empty string when anything exists at the path and there is no content |

Each row failed before the correction in both runtimes, as the newest `remediation-fail-before` file shows.

## Checked and already denied

- A folder without read permission on the way to a checkpoint raises an error in `Test-Path`, and the helper turns it into a denial.
- A symbolic link without a target at a checkpoint path raises an error when it is read.

## Not closed, because the fix is outside the permitted files

The leg passes only normalized worktree entries to the helper. On a POSIX system, a registered worktree whose folder name itself contains a backslash, a line break, or a final carriage return is therefore listed under another path. If nothing else is registered at that other path, the helper cannot see the difference, and git runs in the other folder. This has the same effect as residual risk 6: the verified branch is not the merged branch. It needs an unusual worktree that someone registered on purpose. A correction would change the listing parser of the leg or add a git call; this cycle permits neither.

The grammar covers POSIX shells and PowerShell. `cmd.exe`, which does not treat single quotes as quotes, is not covered by the specification.
