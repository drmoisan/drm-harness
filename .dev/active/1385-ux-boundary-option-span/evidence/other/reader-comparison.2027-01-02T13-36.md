# Reader comparison, Stage A (issue #1385, AC-3)

Timestamp: 2027-01-02T13-36
Command: sh SCRATCH/issue-1385-compare.sh full1 SCRATCH/issue-1385-texts.json old split new1, then python3 SCRATCH/issue-1385-analyze.py and SCRATCH/issue-1385-forms.py (one process per reader and runtime; the hook decision is read through in-memory seams; no generated command was executed)
EXIT_CODE: 0
Output Summary: 15000 synthetic texts, seed 1385. For both runtimes the new reader loses 0 refusals without a run and 0 during a run whose gates are not all approved, and 0 STORE paths in every state. No class is excepted. The control, the reader of the split commit, loses refusals in 2998 texts, in the F7 class and in the F8 class.

## Readers

| Name | Commit | Files |
| --- | --- | --- |
| Old | 4e067b323f3284ad7cd7f720ebba74cb9d900e29 | `.claude/hooks`, `.codex/hooks`, and `.claude/lib` whole, `ux-write-boundary-policy.ps1` included; 517 files, each equal to its blob hash in that commit |
| Control | 11ef08c16d585b4c04e0f2338015733cba964950 (the split of P1-T1) | the same folders; 522 files equal |
| New | 977430c444322381a5e336a26d6956027b2d1214 (P1-T3) | the same folders; 522 files equal |

- The libraries that ENTRY loads are equal in the three commits. The library files that differ (evidence capture and handoff writer) are not loaded by ENTRY.

## Generator

- Groups: 4265 texts with a span in an option name of cp, mv, or sed; 2484 with a literal operand beside a counted span; 4971 free sequences of options, option-like values, operands, spans, and `--` over cp, mv, sed, rm, tee, touch, and mkdir; 1472 redirections; 1808 ordinary texts of AC-4. 12361 of the 15000 texts are distinct.
- Operands: STORE (home-relative, absolute, with dot segments, and the folder), governed production and preview paths, paths of the sibling worktree (absolute and relative), and other paths. A third part of the texts stands beside other commands, prefix words, reserved words, a comment, a heredoc, a directory change, or a subshell.
- Ordinary texts: commits with a heredoc message and a `Co-Authored-By` trailer, pull-request and issue bodies, and grep, sed -n, sed -e, awk, and jq with a span as their pattern or script.
- States: no run; a run in the session root with no gate approved, and with G1 to G3 approved; a run only in the sibling worktree with no gate approved; a run with all four gates approved in both worktrees. The states are labeled in-memory fixtures. No approval receipt was written. Each state is read with the session root and with the sibling worktree as the working directory, so each row below has 30000 decisions.

## Results, equal for the Claude and the Codex runtime

| State | Refused, old | Refused, new | Lost refusals | STORE, old | STORE, new | Lost STORE paths |
| --- | --- | --- | --- | --- | --- | --- |
| No run | 5152 | 7258 | 0 | 5152 | 7258 | 0 |
| Session root, no gate approved | 10159 | 22646 | 0 | 5152 | 7258 | 0 |
| Session root, G4 not approved | 9782 | 22568 | 0 | 5152 | 7258 | 0 |
| Sibling worktree only | 11848 | 13613 | 0 | 5152 | 7258 | 0 |
| Four gates approved | not compared | not compared | not compared | 5152 | 7258 | 0 |

The decisions of the two runtimes of the new reader are equal in all 15000 texts.

## Control

| State | Lost refusals | Lost STORE paths |
| --- | --- | --- |
| No run | 592 | 592 |
| Session root, no gate approved | 926 | 592 |
| Session root, G4 not approved | 864 | 592 |
| Sibling worktree only | 4975 | 592 |
| Four gates approved | not compared | 592 |

- F7 class (the text gives no record at all): 760 texts. F8 class (a record exists, and the exact target of the sibling worktree is missing): 2238 texts. Both classes are therefore covered by the generator.

## Newly refused forms

No ordinary text of AC-4 is newly refused, and none of the 1808 is refused at all.

Refused already by the reader before this item (#1381), 4491 texts:

| Texts | Form | Reason |
| --- | --- | --- |
| 2199 | a span as, or in, an operand of a modelled command | the span hides the written path |
| 1100 | a span in an option token, as a target directory or beside another counted span | the same |
| 716 | a span as, or in, a redirection operand | the same |
| 240 | a span as, or in, the command word | the command that runs is not readable |
| 210 | a live substitution attached to a redirection operand | the path is not readable |
| 26 | a STORE path beside a variable, a substitution, or sudo -s | the words of the blind read are checked against STORE |

Refused by this item, 2579 texts:

| Texts | Form | Reason |
| --- | --- | --- |
| 2579 | a span in the name part of an option token of cp, mv, or sed, or in an option-like token of sed after `--` | the hidden letters can be the target-directory option or the in-place option, so the written path is not known |

- Shapes: `cp -SPANt DIR a b`, `cp -SPAN a b`, `mv --SPAN=DIR a`, `sed -SPANi SCRIPT FILE`, `sed --in-SPAN SCRIPT FILE`, and, with the price that the spec names, the read-only `sed -SPAN SCRIPT FILE`.

## Difference from the reader before this item that AC-3 does not cover

11 texts of the form `cp -SPANt DIR a b` are refused by the control and admitted by the new reader in one state and one worktree each. The control took the last operand as the destination. The old and the new reader take the folder after `t`, which is the destination that cp uses when the span holds option letters without a value. The new reader gives a record for the worktree of the session in each of these texts. A span that holds the letter `S` before `t` would make the last operand the destination again; with a run only in another worktree such a call is judged by the folder, as the old reader judged it.

## Scratch files

The generator, the readers, the texts, and the outputs stay in SCRATCH for the final comparison of P2-T1 and are deleted at the end of P2-T8.
