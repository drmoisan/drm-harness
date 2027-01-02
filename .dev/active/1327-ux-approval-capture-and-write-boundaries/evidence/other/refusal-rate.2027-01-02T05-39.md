# refusal-rate (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T05-39
Command: sh SCRATCH/issue-1327-refusal-measure.sh -Mode After (an in-memory classification of the Bash command strings with a recorded hash, with Read-UxWriteBoundaryCommandStructure and Get-UxWriteBoundaryCommandTarget -CommandText of the working tree after the change; no command was run)
EXIT_CODE: 0
Output Summary: After step: 21720 command strings with a recorded hash; 2291 gave an unresolvable record before the change and 2557 give one after it. 1478 are outside the plain forms. No refused command is without a modelled write word or an output operator in its blind texts; the word comparison disregards letter case, as the reader compares. Of the ordinary classes, 79 commands are newly refused: read 39 of 4546 (0.86 percent), test 38 of 1243 (3.06 percent), git 2 of 2094 (0.10 percent), lint 0, build 0. The test class is above 2 percent; its labels are dollar 22, brace 11, heredoc 2, backslash 2, character 1. The commonest label is dollar, which is not one of the two candidate forms, so no plain form was added. Reason per label of the 79: dollar 34, a dollar form outside item 7 or a variable where a command word can stand; brace 19, a live brace; backslash 13, a live backslash outside item 8; heredoc 5, a heredoc outside item 10; character 4, a character outside item 1; parenthesis 2, a parenthesis outside item 9; resolved 2, a plain text on which the readings disagree. Each of the 79 holds a modelled write word or an output operator, and is denied only while a run is active. No file whose name starts with issue-1327-refusal is left under SCRATCH; the script, its launcher, and the hash file were deleted after this record.

COMMANDS: 21720
REFUSED_BEFORE: 2291
REFUSED_AFTER: 2557
UNRESOLVED_AFTER: 1478
READ_ONLY_REFUSED: 0
ORDINARY_NEWLY_REFUSED: 79
CLASS read: 29 of 4546, 68 of 4546
CLASS test: 324 of 1243, 362 of 1243
CLASS git: 8 of 2094, 10 of 2094
CLASS lint: 0 of 0, 0 of 0
CLASS build: 0 of 25, 0 of 25
REASON dollar: 731 of 1478
REASON brace: 276 of 1478
REASON backslash: 201 of 1478
REASON heredoc: 137 of 1478
REASON parenthesis: 105 of 1478
REASON character: 19 of 1478
REASON quote: 6 of 1478
REASON continuation: 3 of 1478
