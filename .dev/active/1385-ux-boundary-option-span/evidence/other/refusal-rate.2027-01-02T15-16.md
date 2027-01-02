# Refusal rate, final, on the merged tree (issue #1385)

Timestamp: 2027-01-02T15-16
Command: sh SCRATCH/issue-1385-rate.sh rate2 old pre2 new2, then python3 SCRATCH/issue-1385-rate.py (a classification of recorded Bash commands through in-memory seams; no command was run)
EXIT_CODE: 0
Output Summary: Of 24354 recorded commands the old reader refuses 2910, the reader before this item 2921, and the new reader 2921. This item refuses no further recorded command. Against the old reader 11 commands are newly refused, each for the cause that #1381 recorded.

Population: the distinct Bash command strings in the local Claude Code transcripts of this repository at 2027-01-02T13-20 UTC (999 transcript files), the same population as in the Stage A record. Limit: one owner, one machine, one repository, and agent commands only.

COMMANDS: 24354
REFUSED_OLD: 2910 (4e067b323f3284ad7cd7f720ebba74cb9d900e29)
REFUSED_BEFORE_THIS_ITEM: 2921 (3b19e131c, the merge base with the integration branch after the merge)
REFUSED_NEW: 2921 (aa59c9949c9ac91c3f29e1b22748332521ca3265)

| Comparison | Newly refused | By cause | By command class | No longer refused | Newly refused `git commit` |
| --- | --- | --- | --- | --- | --- |
| New against old | 11 | attached live substitution in a redirection operand 11 | read 10, git 1 | 0 | 2, both with that cause |
| New against the reader before this item | 0 | none | none | 0 | 0 |

- A command counts as refused when the hook denies it during a fixture run with no approved gate, or without a run. Each refusal has an unresolvable record. A path of a real worktree is outside the fixture worktrees, so this count does not include refusals of exact targets.
- Shape of the 11: a read command that writes its output to a file name with an attached date substitution. The 2 commands counted under `git commit` hold these words in their text and the same redirection.
- Limit of the sample: 1 command of the population holds a message heredoc of the admitted form, and all three readers refuse it. The measurement therefore says little about spans; the decision rows of P1-T2 and the 1808 ordinary texts of the comparison cover them.
- The reference value of #1381 (2561 of 21226) belongs to another population and is not compared.
