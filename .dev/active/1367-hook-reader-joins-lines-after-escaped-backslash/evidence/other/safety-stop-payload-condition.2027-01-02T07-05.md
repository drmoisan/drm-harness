# Safety stop: a condition of R3 that only a payload holds

Timestamp: 2027-01-02T07-05
Command: nice -n 15 pwsh -NoProfile -NonInteractive -File SCRATCH-CACHE/r4/direct-in.ps1 -Mode in -In SCRATCH-CACHE/r4/in.tsv, for each side and runtime
EXIT_CODE: 0
Output Summary: the measured design of the preflight limit record loses a correct denial of the direct leg and of the full merge gate, in both runtimes. The fallback condition of the main session is met. The design is not executed, and the work changes to fallback B.

BS is a backslash, LF a line feed, CRLF a carriage return and a line feed. `/int` is a fast-mode epic integration worktree and `/plain` a feature worktree. The session is on `main`. "Main" is the code of the merge base of `origin/main` and `HEAD`. "Design" is the corrected scratch copy of the preflight limit record. No production file was changed by this probe.

## Text that loses its denial

1. `sh -c 'echo a BS'"` CRLF
2. `git -C /int merge --no-ff <40 characters a>"`
3. `git -C /int push origin topic` BS BS
4. `git -C /plain push --mirror origin`

In line 1 the backslash stands directly before the closing single quote. The quoted part after it begins with CRLF.

| Evaluated text | Main | Design |
|---|---|---|
| The merge alone | deny | deny |
| Lines 1 and 2 alone | allow | allow |
| Lines 3 and 4 alone | deny, stage X | allow |
| Lines 1 to 4 | deny, stage X | **allow** |
| Lines 3 and 4, then lines 1 and 2 | deny, stage X | **allow** |
| The same with the payload in `pwsh -EncodedCommand`, with a comment that ends in one backslash | deny, stage X | **allow** |
| The same with the payload in `pwsh -EncodedCommand`, with a backslash before CRLF | deny, stage X | **allow** |
| The payload with a plain line break, then lines 3 and 4 | allow | deny, stage S |

All rows give the same result for the leg and for the full gate, and for Claude and Codex. Nine positive controls passed on each side and runtime: with the session on `main`, on `/plain`, and on `/int`, the push to main alone and the merge with a commit id alone are denied with the prefix of the leg, the replaced listing was called, and `git -C /plain merge x` is admitted.

## Why the lost denial was correct

- `dash` and `bash` run the second line of the payload. With `echo` in place of the merge, both printed the line `SECOND RUNS`.
- The merge is a complete command in the text, and the leg denies it alone. By the definition that `spec.md` states for AC-21, the text holds a governed command. An `sh -c` payload is not one of the larger forms that the definition names, such as an `if` block.
- The raw text holds none of the three conditions of R3. The payload forms the condition when its two quoted parts are joined. The design passes the condition to the payload and to the texts below it, but not back to the rest of the command text.
- For the rest of the text, the new reading removes the join of the even run. That join had produced the only denial.

The rows with an encoded payload show the same effect. There the command is not written in the text in readable form, so the rows are supporting evidence only.

## Consequence

The main session decided on 2027-01-02 that no further correction is designed when this round finds another lost correct denial. The plan `remediation-plan.2027-01-02T06-50.md` is closed without execution.
