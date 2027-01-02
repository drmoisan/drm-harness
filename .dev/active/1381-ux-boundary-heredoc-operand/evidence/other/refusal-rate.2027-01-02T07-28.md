# Refusal rate, after step (issue #1381, AC-6)

Timestamp: 2027-01-02T07-28
Command: python3 SCRATCH/issue-1381-measure.py after (an in-memory classification of the commands recorded by the before step with the reader of the working tree; no command was run)
EXIT_CODE: 0
Output Summary: In population (a) the new reader refuses 2561 of 21226 commands and the old reader 2550. In population (b) the figures are 2735 and 2724 of 22708. The 11 newly refused commands are the same in both populations, and each has the cause H2. No command is newly refused for a message heredoc.

Beside the last figure of #1327 (2557 of 21720, 11.77 percent), the new figure is 2561 of 21226 (12.07 percent). The populations are not directly comparable: population (a) has 494 fewer commands than the #1327 snapshot, and the old reader refuses 7 fewer. The conclusion therefore compares old with new only: 11 more refused commands, 0.05 percentage points.

Population (a): commands whose earliest entry is at or before 2027-01-02T04-45 UTC.

COMMANDS: 21226
REFUSED_OLD: 2550
REFUSED_NEW: 2561
NEWLY_REFUSED: 11 (cause SPAN 0, cause H2 11; class read 9, class git 1, class test 0, class lint 0, class build 0, other 1)
NO_LONGER_REFUSED: 0
HASHES_NOT_FOUND: 0
NEWLY_REFUSED_GIT_COMMIT: 2
NEWLY_REFUSED_GIT_COMMIT_UNEXPLAINED: 0

Population (b): all commands at the time of the before step.

COMMANDS: 22708
REFUSED_OLD: 2724
REFUSED_NEW: 2735
NEWLY_REFUSED: 11 (cause SPAN 0, cause H2 11; class read 9, class git 1, class test 0, class lint 0, class build 0, other 1)
NO_LONGER_REFUSED: 0
HASHES_NOT_FOUND: 0
NEWLY_REFUSED_GIT_COMMIT: 2
NEWLY_REFUSED_GIT_COMMIT_UNEXPLAINED: 0

- Shape of the 11: each writes a heredoc with an output redirection to a file name that holds an attached date substitution. The class read comes from the first command word, which is cat in 9 of them.
- The 2 commands counted under git commit hold those words in their text and the same redirection shape. Neither holds a message heredoc as the value of a message option, so nothing was replaced in the second classification, and both stay refused for H2.
- Limit of the sample: 1 command of each population holds a message heredoc of the admitted form. It is a git commit that the old reader refuses already. The measurement therefore gives little information about ordinary commits; the cases `keeps <Form> without a record` and `gives no output during a run for <Form>` prove AC-4.
- A command is refused only while a UX run is active, apart from a receipt-store write.
- Deleted from SCRATCH after this record: the measurement scripts, the old reader files, and the hash data.
