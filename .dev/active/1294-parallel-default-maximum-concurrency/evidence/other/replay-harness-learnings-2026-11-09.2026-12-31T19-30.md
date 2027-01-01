# Replay: harness-learnings-2026-11-09 (AC-20)

Timestamp: 2026-12-31T19-30
Command: `env -u VIRTUAL_ENV poetry -C <worktree> run python SCRATCH/issue-1294-gen-replay.py`. The script wrote `tests/fixtures/blast_radius/historical-runs/harness-learnings-2026-11-09.json`.
EXIT_CODE: 0

## Inputs

- Radii: copied verbatim from `.dev/parallel/harness-learnings-2026-11-09/parallel.md`, covering the eight items 1156 to 1163.
- Bands: C3 for every item (`parallel-kickoff.md`).
- `estimated_minutes`: computed as `5 x plan_tasks + 39`, where 39 is the sum of the stated defaults (review 14, PR 3, CI 17, merge 5). The `plan_tasks` values come from `parallel-scheduling-policy.json`:

  | Item | 1156 | 1157 | 1158 | 1159 | 1160 | 1161 | 1162 | 1163 |
  |---|---|---|---|---|---|---|---|---|
  | `plan_tasks` | 35 | 32 | 43 | 41 | 19 | 24 | 34 | 35 |
  | `estimated_minutes` | 214 | 199 | 254 | 244 | 134 | 159 | 209 | 214 |

- Configuration: the committed `config/blast-radius.json`, embedded in the fixture as `config`.

## Results

Detected pairs (unchanged contention relation): 28.

| Section | Edges | Tolerated overlaps | Cohorts | Cohort count | Max width |
|---|---|---|---|---|---|
| safety_first | 28 | 0 | [[1156], [1157], [1158], [1159], [1160], [1161], [1162], [1163]] | 8 | 1 |
| speed_first | 0 | 28 | [[1156, 1157, 1158, 1159, 1160, 1161, 1162, 1163]] | 1 | 8 |

- Under `speed_first`, every detected pair is a tolerated overlap. The edge set is empty, so it is a subset of the `safety_first` edge set, and `compute_cohorts` places all eight items in one cohort.
- Python asserts both sections in `test_blast_radius_historical_runs.py`. That file also checks that the no-mode call equals `safety_first`, the subset relation, and the single cohort.
- PowerShell asserts the same member sets for both sections in `BlastRadius.HistoricalRuns.Tests.ps1`, through `Get-BlastRadiusConflictEdge -Mode`.
