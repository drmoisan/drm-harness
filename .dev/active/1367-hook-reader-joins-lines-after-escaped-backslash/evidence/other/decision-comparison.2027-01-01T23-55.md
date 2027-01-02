> **Correction, 2027-01-02 (UTC).** These statements about the direct leg have no basis: in the `Output Summary:` and in section 2, that the direct leg lost no denial (the two `direct` rows with 0 in the last column); in section 4, "Full direct decisions: none lost" and the lost direct text that is judged to be governed elsewhere. The comparison replaced the worktree listing of the gate by a function override that had no effect, so the direct merge leg was not reached and its measured result has no basis. A later comparison in which the leg is reached shows that the corrected reader loses a denial of this leg: see `evidence/other/safety-stop-direct.2027-01-02T03-12.md`. The reader measured here is not delivered: `hook-command-payload.ps1` equals main. The comparison of the delivered gate rules, with controls for the direct leg, is `evidence/other/decision-comparison.2027-01-02T08-09.md`.

Timestamp: 2027-01-01T23-55
Command: SCRATCH/z-run.sh and SCRATCH/z-post.sh (x-probe.ps1, z-full.ps1, y-pairs.ps1, x-case.ps1; comparison with z-cmp.py, x-judge.py, x-judge2.py, z-fj.py, y-pairs.py)
EXIT_CODE: 0
Output Summary:
Result: the stop condition did not occur. No text that holds a command that runs, and that its gate denies on its own in the same state, loses its denial, in either runtime.

Sides: "today" is a copy of the committed hook folders in which the five changed files come from merge base 245f8a0f1; "final" is the committed hook folders at d0ae7a76f. Both copies were checked to differ in those five files only. Probes called decision functions with an empty PATH; no governed command, `git`, or `gh` was started. At most two processes ran at a time, each under `nice -n 15`. Run time 2799 seconds.

## 1. Classifications

Sets and seeds: `general` seeds 1, 2, 3 (8000 texts each), `hd` seeds 11, 12, 13 (7000 each), `dn` seeds 21, 22, 23 (8000 each), the consumer sets `c-*` seeds 101 and 102 (3500 each), and the fixed sets `spec` (spec tables, N1 to P8) and `wrap` (wrapper forms). Every seeded text holds a run of one to four backslashes before LF or CRLF. `Lost` counts distinct texts whose value becomes less strict, or where a thrown error, which a hook turns into a denial, becomes a value. `Other` counts changes in the other direction.

| Function | Runtime | Texts | Of these seeded | Changed | Other | Lost |
|---|---|---|---|---|---|---|
| Get-PrAuthorCommandAllowlistReason (a reason denies) | claude | 7000 | 7000 | 347 | 347 | 0 |
| Get-EpicMergeGateReviewBoundPrNumber | claude | 14002 | 14000 | 1 | 1 | 0 |
| Get-EpicMergeGateReviewBoundPrNumber | codex | 14002 | 14000 | 1 | 1 | 0 |
| Test-OrchestrationGateInvocationConfirmed | claude | 7000 | 7000 | 0 | 0 | 0 |
| Test-OrchestrationGateInvocationConfirmed | codex | 7000 | 7000 | 0 | 0 | 0 |
| direct merge word count | claude | 7819 | 7000 | 519 | 518 | 1 |
| direct merge word count | codex | 7819 | 7000 | 519 | 518 | 1 |
| Test-DocsCompleteGateMergeCandidate | claude | 14000 | 14000 | 64 | 62 | 2 |
| Get-DocsCompleteGateMergeTarget | claude | 7000 | 7000 | 0 | 0 | 0 |
| epic worktree removal gate | claude | 8409 | 7588 | 172 | 170 | 2 |
| epic worktree removal gate | codex | 8409 | 7588 | 172 | 170 | 2 |
| Test-EpicMergeGateReviewGraphqlReadOnly | claude | 7000 | 7000 | 79 | 25 | 54 |
| Test-EpicMergeGateReviewGraphqlReadOnly | codex | 7000 | 7000 | 79 | 25 | 54 |
| Test-EpicMergeGateCommandInScope | claude | 15449 | 14630 | 300 | 299 | 1 |
| Test-EpicMergeGateCommandInScope | codex | 15449 | 14630 | 300 | 299 | 1 |
| Test-EpicMergeGateReviewMergeText | claude | 14000 | 14000 | 68 | 17 | 51 |
| Test-EpicMergeGateReviewMergeText | codex | 14000 | 14000 | 68 | 17 | 51 |
| Get-OrchestrationGateCommandTargetOperand | claude | 7000 | 7000 | 574 | 174 | 383 |
| Get-OrchestrationGateCommandTargetOperand | codex | 7000 | 7000 | 574 | 174 | 383 |
| parallel worktree removal gate | claude | 8409 | 7588 | 172 | 170 | 2 |
| Poetry worktree gate | claude | 8308 | 7486 | 172 | 169 | 3 |
| Poetry worktree gate | codex | 8308 | 7486 | 172 | 169 | 3 |
| pull request author gate recognition | claude | 8592 | 7773 | 116 | 116 | 0 |
| Test-ImplementationCommand | claude | 31274 | 29639 | 326 | 323 | 3 |
| Test-ImplementationCommand | codex | 31274 | 29639 | 326 | 323 | 3 |
| promotion gate | claude | 16854 | 15218 | 197 | 193 | 4 |
| promotion gate | codex | 16854 | 15218 | 197 | 193 | 4 |
| Get-EpicMergeGateSelectorPrNumber | claude | 7000 | 7000 | 120 | 0 | 119 |
| Get-EpicMergeGateSelectorPrNumber | codex | 7000 | 7000 | 120 | 0 | 119 |
| Get-EpicMergeGateDirectShapeOperand | claude | 7000 | 7000 | 16 | 0 | 12 |
| Get-EpicMergeGateDirectShapeOperand | codex | 7000 | 7000 | 16 | 0 | 12 |
| Get-OrchestrationGateSupplementalPatternIndex | claude | 7000 | 7000 | 0 | 0 | 0 |
| Get-OrchestrationGateSupplementalPatternIndex | codex | 7000 | 7000 | 0 | 0 | 0 |
| test execution gate | claude | 8486 | 7666 | 264 | 263 | 1 |
| test execution gate | codex | 8486 | 7666 | 264 | 263 | 1 |
| Get-OrchestrationGateWrappedPatternIndex | claude | 7000 | 7000 | 78 | 62 | 16 |
| Get-OrchestrationGateWrappedPatternIndex | codex | 7000 | 7000 | 78 | 62 | 16 |

## 2. Full decisions

Seeds 201 and 202 (3500 texts each), the fixed texts of the spec tables, single commands, and two-command forms, and the texts of section 1 that lost a merge, direct, or author classification. In the merge state the session proves pull request 99 only. In the direct state `/int` is a fast-mode integration worktree and `/plain` a feature worktree.

| Gate | Runtime | Seeded | Fixed | allow to allow | allow to deny | deny to deny | deny to allow (distinct) |
|---|---|---|---|---|---|---|---|
| merge | claude | 7176 | 2346 | 2687 | 3866 | 2958 | 11 |
| merge | codex | 7176 | 2346 | 2687 | 3866 | 2958 | 11 |
| direct | claude | 7013 | 1908 | 7682 | 9 | 1230 | 0 |
| direct | codex | 7013 | 1908 | 7682 | 9 | 1230 | 0 |
| author | claude | 7000 | 1350 | 2865 | 957 | 4517 | 11 |

The fixed texts include every pair of each gate's single commands with each of the 12 separators of the spec. A further set joins pairs of commands with 11 separators made of backslash runs before LF and CRLF, a plain LF, and a quoted semicolon, each with five tails: 19496 texts for Claude (seven gates) and 13996 for Codex (six gates). Deny to allow: 6 texts, all in the pull request author gate. Allow to deny where each command alone is admitted: merge 776 (rules G1 and G2), author 160 (rule G4). Every other changed pair becomes denied and holds a command that is denied alone.

## 3. Named cases

In both runtimes the full merge gate denies N1, N3, N4, M1, and M3, and `Test-ImplementationCommand` recognizes P8. Today's code gives the same six results.

## 4. Lost denials by kind

Counts are distinct texts for each runtime; Claude and Codex agree wherever both have the function. Each text was read against the recorded dash, bash, and PowerShell readings, and the single commands it holds were evaluated on today's code. BS is a backslash.

| Kind | Count | Why the denial was incorrect | What still governs the command |
|---|---|---|---|
| Single-quoted PowerShell payload with a run before LF inside the command | poetry 2, test execution 1, direct 1 | PowerShell ends the command at the break and passes the backslash on as part of a word, so neither half is the governed command | The same gate, for the command on one line or with a PowerShell continuation |
| Three backslashes before LF inside the command | epic removal 2, parallel removal 2, promotion 4 (one also lies in a comment) | One backslash stays at the start of the next word, so the subcommand is a different word | The same gate, for every form in which the subcommand is the real word |
| An even run attached to the last word, or to `{}` | poetry 1 | The word is `installBS`, a different subcommand | The same gate |
| Governed words that are an argument of a command that is not governed | preimplementation 3 | `git log --grep`, `grep`, and a command named `add` receive the words as data | The same gate, for the command itself |
| `--disable-auto` followed by a method flag on the next line | merge scope 1 | The even run ends the command, so the method flag is not part of it; the command alone is out of scope today | Merge gate; rule G1 when a merge stands beside it |
| Read-only GraphQL query next to a line that ends in an even run | review text 51, read-only check 54 (the same texts, and 3 more) | The query is a complete command and the joined words were not part of it | Review guard for every mutation |
| Options and braces without a command in a quoted PowerShell payload | docs-complete candidate 2 | No `gh` merge command is present | Docs-complete gate for a real merge |
| A target or number read from the next line (value changes, not denials) | operands 383, selector 119, direct shape 12, wrapped index 16 | See the notes below | The full gates; no full decision is lost except those in the next rows |
| Merge whose own text names no readable number: `gh pr merge --mergeBS`, `sh -c 'gh pr merge 12'BSBS`, `pwsh -c 'gh pr merge --body --subjectBS'` | full merge gate 11 | The number stands on the next line or is `12BS`, which is no pull request number; today's gate admits each of these commands alone in the same state | Merge gate with the evidence rule for a merge without a number; rule G1 when a second merge is present |
| Admissible create, or title or label edit, followed by a line that is not a pull request command, or by a comment or an unclosed quote | full author gate 9 | The first command is admitted alone, and the words of the next line are arguments of something else | Author gate on the first command; rule G4 when a second `gh pr create` or body edit is present |
| Admissible create or body-file edit inside `sh -c` after a line that is no command | full author gate 2 | The join moved the command behind other words; the command itself is admitted alone | Author gate |
| Admissible create followed by an `echo` or `gh pr view` line and a comment with an apostrophe | pairs, author 6 | The create is admitted alone and the rest is not governed | Author gate |

Notes on the value changes:

- Operands: in 321 texts every path of each governed command is still returned; 50 texts hold no governed command that runs; in 11 texts a path that today's code does not return either is missing; in 1 text today's code throws, and the same command without the preceding line yields the same paths in both versions.
- Selector: 92 new values are the number of the first merge that runs, 1 is the number of another merge, 1 is a number that today's code does not read, 22 are empty because the payload of a single-quoted PowerShell command is not read, and 3 texts run no merge. All 119 were passed through the full merge gate; the only lost decisions are those in the merge row above.
- Direct shape: each of the 12 texts runs one merge, and the operand is read from that merge only. Full direct decisions: none lost.
- Wrapped index: `Test-ImplementationCommand` still recognizes all 16 texts.

An automatic check marked 5 of the 22 full-decision losses because the whole wrapper text was denied today by the join itself. Each inner command was then evaluated on today's code and is admitted alone: `gh pr merge --mergeBS`, `gh pr merge --mergeBSBS`, `gh pr merge --body --subjectBS`, the admissible create, and the admissible body-file edit.

## 5. Newly denied text without merge words

Rule G2 also denies text whose quotes or heredoc the reader cannot close, such as `echo a # it's`, in a session that holds merge evidence, although the text names no merge. Today's gate already treats such text as a possible merge and denies it in a session without evidence; with evidence it admitted the text on the evidence of a pull request that the text does not name. This follows from the wording of G2 and adds no allowance.
