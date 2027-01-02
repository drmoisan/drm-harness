> **Correction, 2027-01-02 (UTC).** The result "No correct denial lost" does not hold for the direct merge leg. These sets were not run through the full direct leg, so the statement has no basis for it. A later comparison that reaches the leg shows that the corrected reader loses a denial of it: see `evidence/other/safety-stop-direct.2027-01-02T03-12.md`. The reader measured here is not delivered: `hook-command-payload.ps1` equals main. The comparison of the delivered gate rules, with controls for the direct leg, is `evidence/other/decision-comparison.2027-01-02T08-09.md`.

Timestamp: 2027-01-01T20-23
Command: pwsh -NoProfile -NonInteractive -File SCRATCH/issue-1367-wrap.ps1 (wrapper set); SCRATCH/issue-1367-probe-fuzz.ps1, SCRATCH/issue-1367-probe-hd.ps1, SCRATCH/issue-1367-probe-dn.ps1 (seeded sets), each run on the unfixed reader and on scratch copies of three candidate readers. Decision functions only; no governed command was run.
EXIT_CODE: 0
Output Summary: The plan's reference form and a narrower variant both lose correct denials in heredoc texts. A variant that keeps today's join for every text holding `<<` lost no correct denial in any measured set.

`BS` is one backslash and `LF` a line feed.

## Candidates

| Candidate | Text holding `<<` | Result |
|---|---|---|
| Reference form of the plan | Parity rule (R1) | Loses correct denials: see `safety-stop.2027-01-01T20-15.md` |
| Delimiter exception | R1, except that a run directly after the delimiter word is joined as today | Loses correct denials |
| Heredoc as today | Today's join, unchanged | No correct denial lost |

## Why the delimiter exception is not enough

A body line that ends in an even run is joined to the terminator today, so the record is `Unbalanced`, and most gates deny an unbalanced record that holds a governed phrase. With R1 the heredoc reads as terminated. When the operator is attached to the last word of the command (`gh issue create` directly followed by `<<-"EOF"`), the gate then reads the word as `create<<-"EOF"` and no longer recognizes the command, although the shell runs it. The same applies to the effect that the spec recorded as accepted.

## Results for "heredoc as today"

| Set | Texts | Newly recognized | No longer recognized |
|---|---|---|---|
| General, seeds 1 to 3 | 75000 | 428 | 12 |
| Heredoc-weighted, seeds 11 and 12 | 40000 | 1176 | 0 |
| Comments, quotes, groups, and redirections, seeds 21 to 23 | 75000 | 1924 | 16 |
| 34 wrapper forms with a quoted payload, 9 gate cases, both runtimes | 3672 | not counted | 6 |

The seeded sets ran on the Claude copies. The 34 texts no longer recognized were read one by one. In none of them does the named command run:

- a PowerShell payload in single quotes with a run before the break: PowerShell passes the backslash on as an argument and ends the command at the break (`poetry`, `pytest`);
- three backslashes before the break inside the command, which leave a backslash at the start of the next word, so the subcommand is a different word;
- an even run directly after the last word of the command, which leaves a backslash at its end, or `#` or `{}` attached to it, so the subcommand is a different word;
- the governed words inside one quoted word that no shell runs, or in a redirection target;
- the governed words in a comment.

For these texts no other gate has to govern the command, because the command does not run.
