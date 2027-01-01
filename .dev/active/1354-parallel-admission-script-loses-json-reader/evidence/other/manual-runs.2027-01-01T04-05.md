Timestamp: 2027-01-01T04-05
Command: sh SCRATCH/issue-1354-manual.sh (two pwsh -File starts of .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1)
EXIT_CODE: 1
Output Summary:
- Run 1 (guard-run): exit 0, result open
- Run 2 (assess, branch 1291): exit 1, data rejection of the branch's preparation receipt; no "is not recognized" text
- [P1-T6] acceptance (both runs exit 0) is NOT met; the task stays unchecked
- the main-checkout checkpoint SHA-256 was the same before and after: 14dd54090564eb5e5fa6fccb65ea8c4d6fc73ce606bef0a75f28a26d24c97e49

## Run 1

```
pwsh -NoProfile -NonInteractive -File .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 guard-run -CheckpointPath MAIN/artifacts/orchestration/parallel-orchestrator-state.json -ManifestMode open
{
  "checked_at": "2027-01-01T04-04",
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

Cause: the receipt on that branch (evidence/other/preparation-receipt.2026-12-31T00-55.json) records "stage": "preparation". Resolve-ParallelAdmissionStage in ParallelAdmission.psm1 accepts only none, research, spec, plan, cleared. This is a data and contract matter outside issue 1354. The receipt was read and parsed, so the JSON reader was available; the run stopped before the staleness check and the JSON output step.

## Diagnostic run (not part of the task; does not replace Run 2)

```
pwsh -NoProfile -NonInteractive -File .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 assess -Branch origin/bug/preimplementation-gate-fires-on-other-repositories-1292 -FeatureFolder .dev/active/1292-preimplementation-gate-fires-on-other-repositories
{"preparation_status": "cleared", "resume_stage": "preflight", "next_action": "resume_preparation", "staleness": {"verdict": "stale", ...}, "base_commit": "e263b616525934a2f9b958e7e3bde4051e751574", ...}  (abridged to these fields)
EXIT_CODE=0
```
