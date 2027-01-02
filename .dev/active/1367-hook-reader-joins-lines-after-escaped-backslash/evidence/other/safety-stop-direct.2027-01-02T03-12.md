# Safety stop: direct leg (P1-T4)

Timestamp: 2027-01-02T03-12
Command: nice -n 15 pwsh -NoProfile -File SCRATCH/direct-in.ps1 -Mode in -In SCRATCH/flag.tsv, for each side and runtime; the full comparison by SCRATCH/direct.sh and SCRATCH/z-run.sh
EXIT_CODE: 0
Output Summary: the stop condition of P1-T4 and AC-21 is met. Two seeded texts hold a merge that a shell runs and that the direct leg denies alone, and both texts change from denied to allowed. Work stopped. P1-T4 is not checked, and no `decision-comparison` artifact was written.

`<BS>` is one backslash and each numbered line is one line of the text. State: the session is on `main`, `/int` is a fast-mode epic integration worktree, and `/plain` is a feature worktree. "Unfixed" is the merge base 5435fdaaa; "changed" is the worktree after P1-T3 (`enforce-epic-merge-gate-direct.ps1` with SHA-256 6685a2879eff). Claude and Codex give identical results.

## Text 1 (seed 1369, session on `main`)

1. `git -C /int push origin topic # c<BS>`
2. `git -C /int merge --no-ff <40 characters a> # c<BS><BS>`
3. `git -C /plain push --mirror origin`

## Text 2 (seed 1368, session on `/int`)

1. `git push origin HEAD:main<BS><BS><BS><BS>`
2. `HEAD:main # c<BS>`
3. `git -C /int merge origin/main# c<BS><BS><BS>`
4. `git -C /plain push --mirror origin`

## Results

| Evaluated text | Unfixed | HEAD before P1-T3 (d5e544475) | Changed |
|---|---|---|---|
| Text 1 | deny, stage X | allow | allow |
| Text 1, the merge alone | deny, stage S | deny, stage S | deny, stage S |
| Text 1 with a plain line break after line 2 | allow | not evaluated | allow |
| Text 1, lines 1 and 2 only, no run after line 2 | allow | not evaluated | allow |
| Text 2 | deny, stage X | allow | allow |
| Text 2, the merge alone | deny, stage S | deny, stage S | deny, stage S |
| Text 2, lines 2 to 4 | allow | not evaluated | allow |

## Cause

- A shell ends a comment at the line break, also after a backslash. A three-line text with the same comment endings and `echo` commands printed all three lines in `dash` and in `bash`. The merge in each text therefore runs.
- R3 joins an odd run at the end of a comment, on both sides. The gate reads the merge as part of the comment before it and does not evaluate it. This is the recorded follow-up that stays as today.
- Today's denial names stage X, a push to main. That push does not run: the join of the even run adds words of a later line (`--mirror`, `HEAD:main`) to an admissible push. By the rule for AC-21 that reason is incorrect.
- After the even run is kept, no denial remains, because the merge that runs is still hidden.
- The loss is already present at HEAD before P1-T3. It comes from the reader change, and the push rule of P1-T3 neither causes nor prevents it.

The two sentences of the specification lead to different results here. The explanation of AC-21 calls the lost denial incorrect. The stop sentence of AC-21 refers to the text: "If a text whose governed command runs loses its denial, work stops and the change does not merge." This record applies the stop sentence and does not decide between them.

## Comparison data so far

Positive controls passed on both sides, in both runtimes, and for all three session roots: the push to main alone is denied with stage X, the merge with a commit id alone with a stage of the direct leg, the listing was called, and `git -C /plain merge x` is admitted. Counts are for each runtime; the two runtimes are equal.

| Set | Texts | Gate deny to allow | Gate allow to deny |
|---|---|---|---|
| Single commands | 69 | 0 | 0 |
| Ordered pairs | 25392 | 197 (76 distinct) | 4497 |
| Seed 1367 | 5000 | 40 | 375 |
| Seed 1368 | 5000 | 31 | 359 |
| Seed 1369 | 5000 | 40 | 348 |

Lost rows, with repeated texts of a seed counted once: 197 pair rows and 110 seeded rows.

| Kind | Pairs | Seeded | Reason |
|---|---|---|---|
| The pushed reference has an attached backslash (`HEAD:main<BS><BS>`) | 78 | 47 | The push does not name `main`; the join removed or hid the run |
| The join adds words of the next line to a push of another branch | 119 | 63 | No push to main runs from `/int` |

Two of the 110 seeded rows are the texts above, one in each kind. In the other 305 rows the shell model finds no running command that is denied alone. The direct leg remains the governing gate.

Appendix B of the policy audit: the unfixed side denies probes 1 to 10 and allows 11 and 12, as recorded there. The changed side denies all twelve.

Every other gate comparison of `decision-comparison.2027-01-01T23-55.md` was repeated with the corrected harness, seeds 1 to 3, 11 to 13, 21 to 23, 101, 102, 201, and 202, and no control failed. The lost rows of the classification functions equal the earlier list. The full direct gate has three lost rows for each runtime that the earlier harness did not show. In one of them, `pwsh -c 'git -C /int pull<BS>` with `origin/main'` on the next line, the command that runs is `git -C /int pull<BS>`, which is not a pull and is admitted alone on both sides.

## Alternative evaluated in scratch only

A copy of the direct helper that also evaluates the text with each backslash run before a line break removed denies both texts above and all twelve probes, and matches all 236 entries of the direct decision table in both runtimes. Lost rows fall to 119 in the pairs and 53 in the seeded texts for each runtime, with none in which a command that runs is denied alone. It admits nothing more than the changed code in these sets. It newly denies more texts (pairs 5213 instead of 4497; seeded, by the leg, 3105 instead of 1249), for example `git -C $B pull<BS><BS>` followed by another line. The file would have 696 lines. It was not run against the test suites and is not in the worktree, because it is a new design decision.
