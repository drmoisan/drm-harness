# Task Check - P1-T5

Timestamp: 2026-12-31T15-59
Command: mcp__drm-harness__run_poshqc_format (twice, so the loop restarted after a rewrite) and mcp__drm-harness__run_poshqc_analyze over .claude/lib/blast-radius, tests/scripts/claude-lib/blast-radius, and the bundle blast-radius folder; pwsh -NoProfile -File SCRATCH/issue-1294-ps-static.ps1 (Invoke-Formatter check, PSScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1, Invoke-PoshQCLeakScan); sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>
EXIT_CODE: 0
Output Summary:
- Format: the first pass reformatted BlastRadiusScheduling.Tests.ps1 and the second pass changed nothing. Formatter-check findings 0, PSSA findings 0, leak scan PASS.
- Changes, dispatch only:
  - Get-BlastRadiusPairDecision and Get-BlastRadiusConflictEdge take -Mode (default safety_first) and -RemediationMinutes. Get-BlastRadiusPairDecision also takes -EstimatedA and -EstimatedB.
  - An unknown mode throws "scheduling mode must be one of safety_first, speed_first, got '<mode>'.", the same text as the Python reference.
  - Get-OrderedSchedulingItem reads the optional item estimated_minutes.
  - cost_class is recorded only when speed_first priced the pair, so safety_first records are unchanged.
  - Get-AggregateCappedPair is skipped under speed_first when conflict_tolerance is present.
  - BlastRadiusSpeedFirst.psm1 is imported with -ErrorAction Stop, so a missing module fails at load time. The import was added in P1-T4.
  - The bundle copy is byte-identical.
- Selection rule: the files the task names, plus BlastRadiusSpeedFirst.Tests.ps1 and BlastRadius.Manifest.Tests.ps1, which import the changed module.
- Pester selection: 379 tests, 0 failures, 0 errors (exit 0), workers=4.
  - BlastRadiusScheduling.Tests.ps1: 93 (was 53). PairCost: 7. ContractWeight: 33. BlastRadiusAggregate: 21. BlastRadiusAccess: 41. HistoricalRuns: 9. Parity: 82. BlastRadiusCombination: 22. ParallelDrift: 26. ParallelAdmissionPrecedenceGate: 10. BlastRadiusSpeedFirst: 31 (1 skipped, the entry-point-only fixture, which this task now covers through Get-BlastRadiusConflictEdge). BlastRadius.Manifest: 4.
- New tests:
  - AC-3 identity, each with no -Mode and with -Mode safety_first and each equal to its pinned expectation with no cost_class key: the seven scheduling fixtures, the AFTER output of the three historical runs (epic-655-followups, backlog-2026-09-26, followups-2026-09-27), and every case of the three aggregate fixtures.
  - The speed-first corpus end to end with -Mode speed_first. It includes the remediation-minutes cases. The aggregate cap is not applied.
  - AC-7, absent key: the strict output (cost 1, benefit 1, no cost_class) equals safety_first.
  - AC-7, no aggregate cap: item 1 keeps three tolerated overlaps with summed cost above C1, while Get-AggregateCappedPair would promote one.
  - Get-BlastRadiusPairDecision -Mode speed_first returns cost_class remediation and hard false.
  - An unknown mode is rejected by both functions.
- Coverage of the selection: BlastRadiusScheduling.psm1 160/160 lines (100%); BlastRadiusSpeedFirst.psm1 97/97 lines (100%).
- File sizes: BlastRadiusScheduling.psm1 549 -> 641; BlastRadiusScheduling.Tests.ps1 374 -> 543.
- The existing tests that assert the changed functions pass unchanged under the default mode.
