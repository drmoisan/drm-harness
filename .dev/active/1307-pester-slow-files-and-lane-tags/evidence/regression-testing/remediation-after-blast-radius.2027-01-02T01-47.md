Timestamp: 2027-01-02T01-47
Command: SCRATCH scripts over the changed module: issue-1307-snap-br.ps1 (two runs), issue-1307-trace-br.ps1 (two traced runs each for the original and the changed library), dd5.ps1; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the two files>` without coverage; sha256sum of both module copies
EXIT_CODE: 0
Output Summary: the blast-radius snapshot is byte-identical; the traced speed_first case falls from 9.32 s to 1.78 s (5.2-fold, target 3-fold met); HistoricalRuns falls from 14.331 s to 10.975 s in the launcher. Both module copies are byte-identical. No further pass is needed. The CI figure decides.

Local times are ratios only.

## Output identity

| Snapshot | Before | After (two runs) |
|---|---|---|
| Blast radius: 1055 lines, 325 edges, 79 tolerated overlaps, 607 detections, both scheduling modes | `e8e434526f9875be5d7a814c956609848d3fdb5ae5db3a8bceaedca57509c4ff` | `e8e434526f9875be5d7a814c956609848d3fdb5ae5db3a8bceaedca57509c4ff` |

A direct comparison of `Test-SpeedFirstModuleReadOnly` before and after, over 4158 combinations of configuration, path list, access list, and module (2688 of them raise an error, 17 give true), shows 0 differences in verdict, error message, and error identifier.

Both copies of `BlastRadiusSpeedFirst.psm1` have SHA-256 `1d10b51e91d0d2232dbcc543aca479f579774fa75d4b41f1142ba5d0eea6187c`.

## Traced figures (DD-6), seconds, larger of two runs

| Case of harness-learnings-2026-11-09 | Before, [P0-T2] | Before, same load | After | Ratio (same load) |
|---|---|---|---|---|
| speed_first | 11.63 | 9.32 | 1.78 | 5.2 |
| safety_first (not changed by DD-5) | 6.14 | 4.71 | 4.74 | 1.0 |

The load average was 6 to 10 in [P0-T2] and 2 to 3 in the second set.

## R13 figures (launcher, no coverage, 2 workers, same selection), seconds

| Part of the HistoricalRuns suite | Before | After | Ratio |
|---|---|---|---|
| Suite, 12 cases | 14.331 | 10.975 | 1.3 |
| speed_first section, harness-learnings-2026-11-09 | 5.10 | 0.81 | 6.3 |
| Detection at tolerance 0, followups-2026-09-27 (now the slowest case) | 2.38 | 2.48 | 1.0 |

## DD-6 decision

- The traced target (at least 3-fold) is met.
- The decision input of rule R1 (slowest CI figure, multiplied by the local after time and divided by the local before time) is 47 s, below 60 s. It is a decision input and not a result.
- No further pass is made and no residual is recorded. The remaining time is detection work that CR-2 does not name.
