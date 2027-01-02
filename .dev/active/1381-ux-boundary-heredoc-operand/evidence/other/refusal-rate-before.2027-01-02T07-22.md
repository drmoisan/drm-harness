# Refusal rate, before step (issue #1381)

Timestamp: 2027-01-02T07-22
Command: python3 SCRATCH/issue-1381-measure.py before (an in-memory classification of the distinct Bash command strings of the local Claude Code session transcripts with the merge-base reader; no command was run)
EXIT_CODE: 0
Output Summary: Population (a) holds 21226 distinct commands, of which the old reader refuses 2550. Population (b) holds 22708, of which it refuses 2724. The hash, the refused flag, and the population of each command are kept in SCRATCH only.

Population (a): commands whose earliest entry is at or before 2027-01-02T04-45 UTC.

COMMANDS: 21226
REFUSED_OLD: 2550

Beside the #1327 snapshot, 2557 of 21720: 494 fewer commands and 7 fewer refused. The population is therefore not identical to that snapshot.

Population (b): all commands at the time of this step.

COMMANDS: 22708
REFUSED_OLD: 2724

Old reader: hook-command-scanner.ps1, hook-command-heredoc.ps1, ux-write-boundary-command-scan.ps1, ux-write-boundary-command-structure.ps1, and ux-write-boundary-command.ps1 at the merge base of origin/epic/ux-gated-workflow-integration and HEAD, written to SCRATCH.
