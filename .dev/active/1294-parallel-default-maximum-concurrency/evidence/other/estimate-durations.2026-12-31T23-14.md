# estimate-durations on the working tree (P5-T7)

Timestamp: 2026-12-31T23-14
Command: from the worktree root, `pwsh -NoProfile -NonInteractive -File .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 estimate-durations` and `pwsh -NoProfile -NonInteractive -File .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 estimate-durations -PlanPath 1294=.dev/active/1294-parallel-default-maximum-concurrency/plan.2026-12-30T19-37.md` (run through SCRATCH/issue-1294-estimate.sh)
EXIT_CODE: 0
Output Summary: both runs exit 0 with empty stderr; in both, `stage_sources.review` is `measured` (17 minutes), so the stage-timing files under the resolved `.dev` root were listed and read; the second run's `items` entry for 1294 has `plan_task_count` 36, which equals the number of task IDs in the plan (36 checklist lines matching `[P<n>-T<m>]`).

## Run 1 (no -PlanPath) - exit 0

```json
{
  "items": {},
  "remediation_minutes": 48,
  "remediation_source": "measured",
  "stage_minutes": {
    "ci": 24,
    "merge": 5,
    "pr": 4,
    "review": 17
  },
  "stage_sources": {
    "ci": "measured",
    "merge": "default",
    "pr": "measured",
    "review": "measured"
  }
}
```

## Run 2 (-PlanPath 1294=<plan path>) - exit 0

```json
{
  "items": {
    "1294": {
      "estimated_minutes": 230,
      "plan_task_count": 36
    }
  },
  "remediation_minutes": 48,
  "remediation_source": "measured",
  "stage_minutes": {
    "ci": 24,
    "merge": 5,
    "pr": 4,
    "review": 17
  },
  "stage_sources": {
    "ci": "measured",
    "merge": "default",
    "pr": "measured",
    "review": "measured"
  }
}
```

## Checks

- `estimated_minutes` 230 = 36 tasks x 5 minutes + review 17 + pr 4 + ci 24 + merge 5.
- `merge` is `default` (5 minutes) in both runs; the task requires a measured `review` source only.
- The remediation-cycle cost is measured (48 minutes).
