# Reader comparison, final, on the merged tree (issue #1385, AC-3)

Timestamp: 2027-01-02T15-16
Command: sh SCRATCH/issue-1385-compare.sh full2 SCRATCH/issue-1385-texts.json old split new2 pre2, then python3 SCRATCH/issue-1385-analyze.py and SCRATCH/issue-1385-forms.py (one process per reader and runtime; the hook decision is read through in-memory seams; no generated command was executed)
EXIT_CODE: 0
Duration seconds: 815
Output Summary: 15000 synthetic texts, seed 1385, on a tree that holds #1386. For both runtimes the new reader loses 0 refusals without a run and 0 during a run whose gates are not all approved, and 0 STORE paths in every state. No class is excepted. Both controls lose refusals in the F7 class and in the F8 class. This record replaces the one of Stage A.

## Readers

| Name | Commit | Files |
| --- | --- | --- |
| Old | 4e067b323f3284ad7cd7f720ebba74cb9d900e29 | `.claude/hooks`, `.codex/hooks`, and `.claude/lib` whole, `ux-write-boundary-policy.ps1` included; 517 files, each equal to its blob hash in that commit |
| Control | 11ef08c16d585b4c04e0f2338015733cba964950 (the split of P1-T1) | the same folders; 522 files equal |
| Before this item | 3b19e131c (the merge base after the merge; #1381 and #1386, without this item) | the same folders, every file equal to its blob hash |
| New | aa59c9949c9ac91c3f29e1b22748332521ca3265 | the same folders; 522 files equal |

## Generator

The generator, the seed, the 15000 texts, the groups, and the states are those of the Stage A record in this folder (`reader-comparison.2027-01-02T13-36.md`): 4265 texts with a span in an option name, 2484 with a literal operand beside a counted span, 4971 free sequences, 1472 redirections, and 1808 ordinary texts of AC-4. Each state is read with the session root and with the sibling worktree as the working directory, so each row has 30000 decisions. No approval receipt was written.

## Results, equal for the Claude and the Codex runtime

| State | Refused, old | Refused, new | Lost refusals | STORE, old | STORE, new | Lost STORE paths |
| --- | --- | --- | --- | --- | --- | --- |
| No run | 5152 | 7860 | 0 | 5152 | 7860 | 0 |
| Session root, no gate approved | 10159 | 22646 | 0 | 5152 | 7860 | 0 |
| Session root, G4 not approved | 9782 | 22568 | 0 | 5152 | 7860 | 0 |
| Sibling worktree only | 11848 | 14124 | 0 | 5152 | 7860 | 0 |
| Four gates approved | not compared | not compared | not compared | 5152 | 7860 | 0 |

- With four gates approved the new reader refuses STORE paths only (7860 of 7860). The other refusals of the old reader in that state end by the decision of #1386.
- The decisions of the two runtimes of the new reader are equal in all 15000 texts.

## Controls

| State | Lost by the split commit | of these STORE | Lost by the reader before this item | of these STORE |
| --- | --- | --- | --- | --- |
| No run | 592 | 592 | 590 | 590 |
| Session root, no gate approved | 926 | 592 | 926 | 590 |
| Session root, G4 not approved | 864 | 592 | 864 | 590 |
| Sibling worktree only | 4975 | 592 | 4903 | 590 |
| Four gates approved | not compared | 592 | not compared | 590 |

- Split commit: 2998 texts with a loss; F7 class 760, F8 class 2238.
- Reader before this item, with #1386: F7 class 760, F8 class 2194. The store rule of #1386 alone does not restore the lost refusals.

## Newly refused forms against the old reader

7145 texts. No ordinary text of AC-4 is among them, and none of the 1808 is refused at all.

Refused already by the reader before this item, 4578 texts:

| Texts | Form | Reason |
| --- | --- | --- |
| 2227 | a span as, or in, an operand of a modelled command | the span hides the written path |
| 1139 | a span in an option token, as a target directory or beside another counted span or a STORE text | the same |
| 719 | a span as, or in, a redirection operand | the same |
| 240 | a span as, or in, the command word | the command that runs is not readable |
| 210 | a live substitution attached to a redirection operand | the path is not readable |
| 33 | a STORE path beside a variable, a substitution, or sudo -s | the blind read checks each word against STORE, and #1386 refuses a hidden target beside the name of the store folder |
| 10 | a STORE path that is only read, beside a hidden target of another kind (a glob, a directory option, or an option without its value) | the store name rule of #1386 and its accepted cost |

Refused by this item, 2567 texts:

| Texts | Form | Reason |
| --- | --- | --- |
| 2567 | a span in the name part of an option token of cp, mv, or sed, or in an option-like token of sed after `--` | the hidden letters can be the target-directory option or the in-place option, so the written path is not known |

- Shapes: `cp -SPANt DIR a b`, `cp -SPAN a b`, `mv --SPAN=DIR a`, `sed -SPANi SCRIPT FILE`, `sed --in-SPAN SCRIPT FILE`, and, with the price that the spec names, the read-only `sed -SPAN SCRIPT FILE`. The two forms that the spec expected are confirmed.

## Difference from the reader before this item that AC-3 does not cover

11 texts of the form `cp -SPANt DIR a b` are refused by the reader before this item and admitted by the new reader, each in one state and one worktree. The explanation in the Stage A record applies: the earlier reader took the last operand as the destination, the old and the new reader take the folder after `t`. The old reader admits these texts in the same state, so no refusal of AC-3 is lost.
