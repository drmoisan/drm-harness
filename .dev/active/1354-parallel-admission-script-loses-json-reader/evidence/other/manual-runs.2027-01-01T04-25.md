Timestamp: 2027-01-01T04-25
Command: sh SCRATCH/issue-1354-manual3.sh (three pwsh -File starts of .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- the wrapper exited 1 because Run 2 exited 1; the runs started at 2027-01-01T04-24
- Run 1 (guard-run, MAIN checkpoint): exit 0, result open
- Run 2 (assess, branch 1291): exit 1, data rejection of that branch's preparation receipt
- Run 3 (assess, branch 1292): exit 0, one JSON object, staleness verdict stale
- no run printed "is not recognized"
- MAIN checkpoint SHA-256 before and after: 14dd54090564eb5e5fa6fccb65ea8c4d6fc73ce606bef0a75f28a26d24c97e49 (unchanged; modification time also unchanged)
- git status --porcelain of MAIN and of the item worktree, and the file list (size, modification time) under artifacts/orchestration of both, were identical before and after
- [P1-T6] acceptance is met
- the earlier artifact manual-runs.2027-01-01T04-05.md is retained unchanged

The outputs below are complete. Absolute paths in the commands are written as MAIN. The working directory of each run was the item worktree.

## Run 1

```
pwsh -NoProfile -NonInteractive -File .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 guard-run -CheckpointPath MAIN/artifacts/orchestration/parallel-orchestrator-state.json -ManifestMode open
{
  "checked_at": "2027-01-01T04-24",
  "checkpoint_mode": "open",
  "manifest_mode": "open",
  "result": "open"
}
EXIT_CODE=0
```

## Run 2

```
pwsh -NoProfile -NonInteractive -File .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 assess -Branch origin/bug/owner-directive-ledger-no-recovery-for-malformed-line-1291 -FeatureFolder .dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line
parallel admission failed: Preparation receipt stage 'preparation' is not one of none, research, spec, plan, cleared.
EXIT_CODE=1
```

Cause: the file evidence/other/preparation-receipt.2026-12-31T00-55.json on that branch records `"stage": "preparation"`. `ParallelAdmission.psm1` accepts a receipt stage of only none, research, spec, plan, or cleared. This is a data fault of that branch, outside issue 1354. The receipt was read and parsed, so the JSON reader was available. The run stopped before the JSON output step. Neither the receipt nor the accepted stages were changed.

## Run 3

```
pwsh -NoProfile -NonInteractive -File .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 assess -Branch origin/bug/preimplementation-gate-fires-on-other-repositories-1292 -FeatureFolder .dev/active/1292-preimplementation-gate-fires-on-other-repositories
{
  "band": {
    "source": "assessment",
    "value": null
  },
  "base_commit": "e263b616525934a2f9b958e7e3bde4051e751574",
  "next_action": "resume_preparation",
  "plan_hash": "2c633b1e6a976c3c594f24964c25dac7bc721865",
  "plan_path": ".dev/active/1292-preimplementation-gate-fires-on-other-repositories/plan.2026-12-30T19-34.md",
  "preparation_status": "cleared",
  "research_path": ".dev/active/1292-preimplementation-gate-fires-on-other-repositories/research/research.2026-12-31T00-35.md",
  "resume_stage": "preflight",
  "spec_path": ".dev/active/1292-preimplementation-gate-fires-on-other-repositories/spec.md",
  "staleness": {
    "changed_cited_paths": [
      ".agents/skills/execution-environment/SKILL.md",
      ".claude/skills/execution-environment/SKILL.md",
      "extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md",
      "extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json",
      "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md",
      "extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json"
    ],
    "removed_cited_paths": [],
    "verdict": "stale"
  }
}
EXIT_CODE=0
```
