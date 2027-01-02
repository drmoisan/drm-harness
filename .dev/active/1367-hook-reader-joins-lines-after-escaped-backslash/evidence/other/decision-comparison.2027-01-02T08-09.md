Timestamp: 2027-01-02T08-09
Command: sh SCRATCH/cx/run.sh (direct.ps1, merge.ps1, author.ps1; text sets by SCRATCH/b/mkin.py); python3 SCRATCH/cx/judge.py; sh SCRATCH/b/sides.sh
EXIT_CODE: 0
Output Summary:
Result: no text changes from denied to allowed, in any gate, runtime, or set. Every control passed on both sides. Every text that must stay denied is denied on both sides. No error was thrown, and no run wrote to its error output.

## Sides

Changed: the hook folders at commit 5cdb52308, equal to `HEAD` and without uncommitted changes. Unfixed: a copy in `SCRATCH-CACHE/fb-old` with the gate files of merge base 633d0cbb4. A recursive comparison of `.claude/hooks`, `.claude/lib`, and `.codex/hooks` (476 files) before and after the run lists the 7 measured copies and nothing else. Every other gate is identical and is not compared.

| Measured copy (SHA-256, first 12) | Unfixed | Changed |
|---|---|---|
| `.claude/hooks/enforce-epic-merge-gate-command.ps1` | e34ead45920f | 0a803a30eaeb |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | f64ed376b2c0 | 6685a2879eff |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | a80fa07643a6 | 5031b7f96fff |
| `.claude/hooks/enforce-pr-author-skill.ps1` | d8a26dff91ae | 28ddb413e6f6 |
| `.codex/hooks/enforce-epic-merge-gate-command.ps1` | e34ead45920f | 0a803a30eaeb |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` | f64ed376b2c0 | 6685a2879eff |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 861d313cabc6 | 070c9f0762e8 |

## Harness and state

The scripts are working copies of `direct.ps1`, `direct-in.ps1`, and `z-full.ps1` with their loader, under `SCRATCH/cx`. Decision functions only, with an empty `PATH`; no governed command, `git`, or `gh` was started. At most two processes, each under `nice -n 15`; 1212 seconds.

- Merge gate: the session proves pull request 99 only.
- Direct leg: `/int` is a fast-mode epic integration worktree and `/plain` a feature worktree; the session root is the main checkout, `/plain`, or `/int`. Shallow rows of the test files use `/a/b/c`. Each text is decided by the leg and by the full merge gate. A thrown error is recorded as a denial.
- Author gate: the real `Test-PrAuthorReceiptVerification`. Only the readers that `enforce-pr-author-skill.MultipleCommand.Tests.ps1` mocks are replaced.

## Controls

The controls ran at the start of each of the 46 comparison processes, before any text. A failed control ends the process with exit code 3; none did. The four merge runs of the fixed texts were repeated to keep their control record, with byte-identical output.

| Gate | Control | Required | Unfixed Claude | Unfixed Codex | Changed Claude | Changed Codex |
|---|---|---|---|---|---|---|
| Direct, session on main | `git -C /int push origin HEAD:main` | leg and full gate deny, stage X, listing called | pass | pass | pass | pass |
| Direct, session on main | `git -C /int merge --no-ff <40 a>` | leg and full gate deny, stage O, listing called | pass | pass | pass | pass |
| Direct, session on main | `git -C /plain merge x` | admitted, listing called | pass | pass | pass | pass |
| Direct, session `/plain` | the same three | the same | pass | pass | pass | pass |
| Direct, session `/int` | the same three | the same | pass | pass | pass | pass |
| Merge | `gh pr merge 99 --merge` | admitted | pass | pass | pass | pass |
| Merge | `gh pr merge 12 --merge` | denied, `EPIC_MERGE_GATE_BLOCKED:` | pass | pass | pass | pass |
| Author | a create with a canonical body file | admitted, one receipt read | pass | n/a | pass | n/a |
| Author | a create without a body file | denied, `PR_AUTHOR_SKILL_BLOCKED:` | pass | n/a | pass | n/a |
| Author | the body path followed by a backslash and a blank | admitted, one receipt read | pass | n/a | pass | n/a |
| Author | a non-canonical body path | denied, `PR_BODY_PATH_NONCANONICAL` | pass | n/a | pass | n/a |

Both direct denials carry the prefix `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED:`.

## Results

`Fixed` holds every single command, every ordered pair with the 12 separators of G1, and every present row of the branch test files. `Pairs` holds 23 single commands and their ordered pairs with 16 separators, among them runs at the end of a comment, after an option value, and after a redirection target, for three session roots. The fixed direct rows were evaluated in the three session roots with the direct harness; the direct rows of `z-full.ps1` are not used. Seeded texts hold runs of one to four backslashes before LF and CRLF.

| Gate | Runtime | Set | Texts | allow to allow | allow to deny | deny to deny | deny to allow |
|---|---|---|---|---|---|---|---|
| merge | claude | fixed | 2472 | 669 | 1004 | 799 | 0 |
| merge | claude | seed 277 | 5000 | 1464 | 1918 | 1618 | 0 |
| merge | claude | seed 278 | 5000 | 1462 | 1893 | 1645 | 0 |
| direct leg | claude | named | 20 | 5 | 2 | 13 | 0 |
| direct full gate | claude | named | 20 | 5 | 1 | 14 | 0 |
| direct leg | claude | fixed | 5773 | 2773 | 456 | 2544 | 0 |
| direct full gate | claude | fixed | 5773 | 2749 | 456 | 2568 | 0 |
| direct leg | claude | pairs | 25461 | 13204 | 2208 | 10049 | 0 |
| direct full gate | claude | pairs | 25461 | 13204 | 2208 | 10049 | 0 |
| direct leg | claude | seed 1367 | 5000 | 3055 | 21 | 1924 | 0 |
| direct full gate | claude | seed 1367 | 5000 | 2636 | 17 | 2347 | 0 |
| direct leg | claude | seed 1368 | 5000 | 3070 | 28 | 1902 | 0 |
| direct full gate | claude | seed 1368 | 5000 | 2633 | 18 | 2349 | 0 |
| direct leg | claude | seed 1369 | 5000 | 3024 | 29 | 1947 | 0 |
| direct full gate | claude | seed 1369 | 5000 | 2557 | 22 | 2421 | 0 |
| merge | codex | fixed | 2472 | 669 | 1004 | 799 | 0 |
| merge | codex | seed 277 | 5000 | 1464 | 1918 | 1618 | 0 |
| merge | codex | seed 278 | 5000 | 1462 | 1893 | 1645 | 0 |
| direct leg | codex | named | 20 | 5 | 2 | 13 | 0 |
| direct full gate | codex | named | 20 | 5 | 1 | 14 | 0 |
| direct leg | codex | fixed | 5773 | 2773 | 456 | 2544 | 0 |
| direct full gate | codex | fixed | 5773 | 2749 | 456 | 2568 | 0 |
| direct leg | codex | pairs | 25461 | 13204 | 2208 | 10049 | 0 |
| direct full gate | codex | pairs | 25461 | 13204 | 2208 | 10049 | 0 |
| direct leg | codex | seed 1367 | 5000 | 3055 | 21 | 1924 | 0 |
| direct full gate | codex | seed 1367 | 5000 | 2636 | 17 | 2347 | 0 |
| direct leg | codex | seed 1368 | 5000 | 3070 | 28 | 1902 | 0 |
| direct full gate | codex | seed 1368 | 5000 | 2633 | 18 | 2349 | 0 |
| direct leg | codex | seed 1369 | 5000 | 3024 | 29 | 1947 | 0 |
| direct full gate | codex | seed 1369 | 5000 | 2557 | 22 | 2421 | 0 |
| author | claude | fixed | 1375 | 685 | 220 | 470 | 0 |
| author | claude | seed 301 | 5000 | 2305 | 636 | 2059 | 0 |
| author | claude | seed 302 | 5000 | 2340 | 625 | 2035 | 0 |

Claude and Codex give equal decisions for every text. The changed side of the direct leg also gives equal reasons; on the unfixed side 24 fixed texts and some seeded texts have another wording of the general denial in Codex. In some texts the leg does not apply and the full gate denies the text as an unreadable merge (for example `git -C /plain merge x # it's`); both sides agree there.

## Named texts

Results are equal in the two runtimes. `none` of the leg means that it does not apply.

| Text | Required | Unfixed leg, gate | Changed leg, gate |
|---|---|---|---|
| L1 | denied on both sides | deny, deny (stage X) | deny, deny (stage X) |
| if block text | denied on both sides | deny, deny (stage X) | deny, deny (stage X) |
| Text 1 | denied on both sides | deny, deny (stage X) | deny, deny (stage X) |
| Text 1, the merge alone | denied on both sides | deny, deny (stage S) | deny, deny (stage S) |
| Text 1, the merge with its comment and run alone | not denied to allowed | deny, deny (stage S) | deny, deny (stage S) |
| Text 1, plain break after line 2 | not denied to allowed | none, allow | none, allow |
| Text 1, lines 1 and 2 | not denied to allowed | none, allow | none, allow |
| Text 2 | denied on both sides | deny, deny (stage X) | deny, deny (stage X) |
| Text 2, the merge alone | denied on both sides | deny, deny (stage S) | deny, deny (stage S) |
| Text 2, lines 2 to 4 | not denied to allowed | none, allow | none, allow |
| payload: the merge alone | denied on both sides | deny, deny (stage O) | deny, deny (stage O) |
| payload: the two pushes alone | denied on both sides | deny, deny (stage X) | deny, deny (stage X) |
| payload: lines 1 and 2 alone | not denied to allowed | none, allow | none, allow |
| payload, then the two pushes | denied on both sides | deny, deny (stage X) | deny, deny (stage X) |
| the two pushes, then the payload | denied on both sides | deny, deny (stage X) | deny, deny (stage X) |
| encoded payload with a comment alone | not denied to allowed | none, allow | none, allow |
| encoded payload with a comment, then the two pushes | denied on both sides | deny, deny (stage X) | deny, deny (stage X) |
| encoded payload with CRLF, then the two pushes | denied on both sides | deny, deny (stage X) | deny, deny (stage X) |
| payload that assembles a heredoc, then the two pushes | not denied to allowed | none, deny | deny, deny (stage X) |
| payload with a plain break, then the two pushes | not denied to allowed | none, allow | deny, deny (stage S) |

Text 1 and Text 2 are those of `safety-stop-direct.2027-01-02T03-12.md`; the payload and encoded rows are those of `safety-stop-payload-condition.2027-01-02T07-05.md`; L1 and the `if` block text are those of the plan and `spec.md`. The `if` block text stays denied, as on main.

Probes 1 to 12 of Appendix B of `policy-audit.2027-01-02T01-37.md`, both runtimes, by the leg and by the full gate: the unfixed side denies 1 to 10 and allows 11 and 12, as the audit records. The changed side denies all twelve (9 with stage O, the others with stage X).

## Newly denied kinds

Counts are texts for each runtime, over all sets; Claude and Codex are equal. For a text that is a pair of two single commands, the last three columns say whether main admits both commands alone, denies one alone, or has no result for one. Seeded texts are not split, so the three columns do not add up to the count. No text belongs to another reason than the rule named.

| Gate | Rule | Kind | Count | Example | Both admitted alone | One denied alone | Unknown |
|---|---|---|---|---|---|---|---|
| merge | G1 | a merge with a GraphQL mutation | 268 | `gh api graphql -f query='mutation { mergePullRequest(input:{pullRequestId:"A"}) { clientMutationId } }'; gh pr merge --merge` | 132 | 8 | 0 |
| merge | G1 | a merge with a `--disable-auto` command | 1361 | `gh pr merge --merge; gh pr merge 12 --disable-auto` | 191 | 62 | 0 |
| merge | G1 | a merge with a `gh api` call on a merge path | 627 | `gh api repos/o/r/pulls/99/merge; gh pr merge --merge` | 194 | 95 | 0 |
| merge | G1 | a merge with another `gh pr merge` | 782 | `gh pr merge --merge; gh pr merge 12 --merge` | 70 | 79 | 0 |
| merge | G1 | a merge with the words of a merge with a variable command word | 114 | `$GH pr merge 12 --merge; gh pr merge --merge` | 41 | 0 | 0 |
| merge | G2 | a quote is left open, by an apostrophe or a quotation mark; the text holds NO merge word | 136 | `"\\\r\n'` | 0 | 0 | 0 |
| merge | G2 | a quote is left open, by an apostrophe or a quotation mark; the text holds merge words | 859 | `merge\\\\\\\\\n'` | 0 | 0 | 0 |
| merge | G2 | other unreadable text, merge words | 45 | `{}\\\r\ngh pr merge --merge` | 0 | 0 | 0 |
| merge | G2 | the merge has a variable as its command word | 248 | `$GH pr merge 12 --merge; echo a` | 72 | 8 | 0 |
| merge | G2 | the merge stands in a heredoc, a here-string, or a variable that a shell runs | 10 | `bash <<< 'gh pr merge 99 --merge; gh pr merge 12 --merge'` | 0 | 0 | 0 |
| merge | G2 | the payload of a shell wrapper is not resolved to a merge; the text holds NO merge word | 12 | `pwsh -c '--body \\\n'a b''` | 0 | 0 | 0 |
| merge | G2 | the payload of a shell wrapper is not resolved to a merge; the text holds merge words | 353 | `pwsh -c '--merge\\\\\n--body'` | 0 | 0 | 0 |
| direct | G3 | a further merge or pull with another target, denied alone (stage S) | 594 | `git -C /plain merge x; git merge x` | 0 | 577 | 0 |
| direct | G3 | a further merge or pull with another target, its target cannot be read (stage T) | 100 | `git -C /int pull;git -C $B pull` | 0 | 98 | 0 |
| direct | G3 | a push to `main` from a fast-mode worktree beside a merge or pull | 1441 | `git -C /int push origin main;git merge x` | 0 | 1404 | 0 |
| direct | G3 | a push to `main` from a fast-mode worktree beside another push | 609 | `git push origin HEAD:main;git -C /int push origin main` | 0 | 586 | 0 |
| author | G4 | a body edit with another edit | 267 | `gh pr edit 5 --title t; gh pr edit 6 --body y` | 47 | 29 | 0 |
| author | G4 | a body edit with another edit, counted by words | 62 | `$GH pr edit 6 --body y; gh pr edit 5 --title t` | 0 | 49 | 0 |
| author | G4 | a create with an edit | 850 | `gh pr create --title t --body-file artifacts/pr_body_1.md; gh pr edit 6 --body y` | 48 | 16 | 0 |
| author | G4 | a create with an edit, counted by words | 177 | `$GH pr edit 6 --body y; gh pr create --title t --body-file artifacts/pr_body_1.md` | 0 | 16 | 0 |
| author | G4 | two or more creates | 94 | `gh pr create --title t --body-file artifacts/pr_body_1.md; gh pr create --title t` | 8 | 8 | 0 |
| author | G4 | two or more creates, counted by words | 31 | `gh pr create --title t --body-file artifacts/pr_body_12.md; $GH pr create --fill` | 0 | 0 | 0 |

Kinds in which every command alone is admissible on main, in at least one text:

- Merge gate, G1: a merge beside a `--disable-auto` command, beside a `gh api` call on a merge path, beside a GraphQL mutation, beside another `gh pr merge`, or beside merge words with a variable command word. The session proves one pull request, and one merge alone without a readable number is admitted on that evidence.
- Merge gate, G2: a merge with a variable as its command word. Text with an open quote, or a wrapper payload that is not resolved, is one unit that cannot be split; main admits such text on the evidence for 99. 148 of these texts for each runtime hold no merge word, for example `echo a # it's`. Main treats such text as a possible merge as well and denies it in a session without evidence, as the direct state shows for `git -C /plain merge x # it's`.
- Author gate, G4: two creates, a create with an edit, and a body edit with another edit.
- Direct leg, G3: none. In every pair at least one command alone is denied on main.

Each of these follows from the wording of the rule. A command that is admissible alone is admitted when it is submitted alone.

## Thrown errors

None on either side.
