Timestamp: 2027-01-01T04-04
Command: git grep for importers of ParallelAdmissionJson.psm1 and ParallelSchedulingInput.psm1; pwsh -NoProfile -NonInteractive -File SCRATCH/issue-1354-entrycheck.ps1 (one fresh runspace per script: dot-source, then Get-Command for every Verb-Noun command the script names)
EXIT_CODE: 0
Output Summary:
- importers outside tests: .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 (both modules) and ParallelSchedulingInput.psm1 (the JSON module), with their bundle copies; no other script imports either module
- no other entry script has a loss caused by these imports; no additional importer; no blocker

## Per-script results (named / unresolved / runspace errors)

- child-recovery/Invoke-ChildWorktreeRecovery.ps1: 7 / 0 / 0
- ci-gate/Invoke-CiGateParser.ps1: limit. Dot-source stops: "Cannot process command because of one or more missing mandatory parameters: ChecksJson HeadSha." The 3 unresolved names (ConvertTo-CiGateObject, Get-CiGateConclusion, Invoke-CiGateParser) follow from the stopped dot-source; not evaluated.
- ci-gate/Invoke-MergeConfirmationParser.ps1: 6 / 0 / 0
- parallel-drift/Invoke-ParallelDriftDetection.ps1: 16 / 0 / 0
- docs/Invoke-DocsCommand.ps1: 27 / 0 / 0
- project-file-merge/Resolve-MergeableConflict.ps1: 19 / 0 / 0
- regeneration/Invoke-RegenerationPath.ps1: 45 / 12 / 0. Limit: the script imports its modules only in its main body, so a dot-source does not load them. The 12 unresolved names are Regeneration commands (ConvertFrom-RegenerationConfigText, ConvertTo-RegenerationIsoUtc, ConvertTo-RegenerationStamp, Get-RegenerationChangedPath, Get-RegenerationConfinementDecision, Get-RegenerationDeltaDecision, Get-RegenerationIdempotencyDecision, Get-RegenerationInvocationText, Get-RegenerationPathDecision, New-RegenerationDeltaReviewOutcome, New-RegenerationEvent, New-RegenerationEvidenceText); its main-body module state was not evaluated.
- review-verdict/Invoke-ReviewVerdictStatus.ps1: 20 / 0 / 0
- agent-memory/Invoke-AgentMemoryCommitCheck.ps1: limit. Dot-source stops: "Cannot process command because of one or more missing mandatory parameters: WorktreeRoot." The 8 unresolved names follow from the stopped dot-source; not evaluated.
- epic-wave/Invoke-EpicWave.ps1 and epic-wave/Invoke-EpicCrossReadiness.ps1: limit. No InvocationName guard and both end in exit; not dot-sourced. The importer search covers them: neither imports either module.
