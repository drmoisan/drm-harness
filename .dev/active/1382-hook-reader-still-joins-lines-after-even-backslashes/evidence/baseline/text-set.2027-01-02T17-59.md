Timestamp: 2027-01-02T17-59
Command: python3 -I SCRATCH/exec/textset.py <feature folder> <output> <folder of governed.tsv and literal.tsv>
EXIT_CODE: 0
Output Summary: The fixed comparison text set holds 9810 rows. It is committed before every commit that changes a hook file and is not changed afterward. SHA-256 values are in `text-set-sha256.txt`.

BS is one backslash, LF a line feed, and CRLF a carriage return and a line feed.

## Files

| File | Rows | Columns |
|---|---|---|
| `text-set-named.tsv` | 62 and a header | id, source, gate, runtimes, state, session root, text |
| `text-set-forms.tsv` | 128 and a header | same |
| `corpus-direct.txt` | 5773 | session root, text |
| `corpus-merge.txt` | 2472 | kind, text |
| `corpus-author.txt` | 1375 | text |

The three corpus files are byte-identical copies of the files in `evidence/other/prototype/`. The identifier of a corpus row is the file name and the line number. Session root: first column for the direct corpus, `/synthetic/session` for the other two.

Escapes in a text: two backslashes for BS, `\n` for LF, `\r` for a carriage return, and `\t` for a tab. No file holds a raw carriage return.

The `gate` and `runtimes` columns name the gate that the row is about. Every row is evaluated with every gate of both runtimes that reads a command. The `state` column names the session state of [P0-T3]: `default`, `direct`, or `merge`. The direct corpus uses `direct`, the merge corpus `merge`, and the author corpus `author`, which exists on Claude only.

## Parts

| Part | Source | Rows | Count in the source |
|---|---|---|---|
| Named direct texts, with the `if` block text | `decision-comparison.2027-01-02T08-09.md` of issue 1367, copied from `corpus-named.txt` and its labels | 20 | 20 |
| N1, N3, N4, and the two CRLF texts of Class 2 | `safety-stop-merge-gate.2027-01-01T21-19.md` of issue 1367 | 5 | 3 and 2 |
| Heredoc-delimiter Poetry texts | `safety-stop.2027-01-01T20-15.md` of issue 1367 | 3 | 2 table rows and 1 text in a comment |
| Probes, first review | Appendix B of `policy-audit.2027-01-02T01-37.md` of issue 1367 | 12 | 12 |
| Probes, second review | Appendix B of `policy-audit.2027-01-02T08-57.md` of issue 1367 | 14 | 13 rows; row 12 gives two texts |
| Table of this issue | `spec.md`, Repro & Evidence | 8 | 8 |
| Forms of each governed command | plan, [P0-T2] | 128 | 8 commands, 4 forms, plain and 3 nestings |
| Generated corpora | prototype folder | 9620 | 5773, 2472, and 1375 |

## Choices where a record states no literal text

- Every commit id is 40 times `a`. The unreadable merge of probe 3 of the first review is `git -C $B merge y`.
- Second review, rows 7 to 9: the fast-mode merge is `git -C /int merge --no-ff` with the id. Rows 8 and 9 join their commands with `; `.
- Second review, rows 4 and 10 state merge evidence, so they use the state `merge`. Rows 5 and 11 hold the same texts without evidence and use the state `direct`.
- Second review, row 12: `gh pr merge 12 --merge # ` and then a repeated unit of a single quote, a double quote, BS, and a blank, up to 60000 and up to 90000 characters. Row 13: `gh pr merge 12 --merge; pwsh -EncodedCommand A`.
- In the nested form `sh -c '...'` an inner single quote is written as a quote, BS, and two quotes. The heredoc form is `sh <<'EOF'`, the text, and `EOF`, each on its own line.

## Checks

- Zero texts hold the string `handoff-input`.
- The files hold no private path, no absolute path of a real machine, and no raw carriage return. Paths such as `/int`, `/plain`, `/tmp/x`, and `/synthetic/session` are synthetic.
