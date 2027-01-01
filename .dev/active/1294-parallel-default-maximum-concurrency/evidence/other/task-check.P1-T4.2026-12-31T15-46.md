# Task Check - P1-T4

Timestamp: 2026-12-31T15-46
Command: mcp__drm-harness__run_poshqc_format and mcp__drm-harness__run_poshqc_analyze over .claude/lib/blast-radius, tests/scripts/claude-lib/blast-radius, and the bundle blast-radius folder; pwsh -NoProfile -File SCRATCH/issue-1294-ps-static.ps1 (Invoke-Formatter check, PSScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1, Invoke-PoshQCLeakScan); sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <three push-down files>
EXIT_CODE: 0
Output Summary:
- Format: the first pass reformatted BlastRadiusSpeedFirst.Tests.ps1, so the loop restarted. The second pass changed nothing. Formatter-check findings 0, PSSA findings 0, leak scan PASS (exit 0).
- Selection rule: the new test file; the files the task names as callers of Get-ConfigConflictTolerance; and BlastRadius.Manifest.Tests.ps1, which discovers every .psm1 in the folder.
- Pester selection results: 222 tests, 0 failures, 0 errors (exit 0), workers=4.
  - BlastRadiusSpeedFirst.Tests.ps1: 31 tests, 1 skipped, the entry-point-only absent-key fixture that P1-T5 runs through Get-BlastRadiusConflictEdge.
  - BlastRadius.Manifest: 4. BlastRadiusScheduling: 53. PairCost: 7. ContractWeight: 33. BlastRadiusAggregate: 21. BlastRadiusAccess: 41. BlastRadiusCombination: 22. ParallelAdmissionPrecedenceGate: 10.
- Coverage of the selection: .claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1 97/97 lines (100%); BlastRadiusScheduling.psm1 140/140 lines (100%).
- Parity: the Pester file reads the P1-T1 corpus in place and compares every per-pair decision with the pinned Python expectations. This includes the remediation-minutes order (passed, then member, then 60), the built-in defaults with speed_first absent (15, 60, none; AC-10), the shared-module read_only case, and the first-match-wins case. Every row of speed-first-config-errors.json matches byte for byte (-BeExactly), both directly and through Get-ConfigConflictTolerance. An unknown member other than speed_first is still rejected.
- pytest: test_push_down_claude_resource_contracts.py, test_push_down_claude_pack_manifest_completeness.py, test_push_down_pack_manifest_dependency_closure.py: 34 passed, 0 failed (exit 0).
- Bundle: both .psm1 files are byte-identical to their copies under extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/. core.json lists .claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1.
- File sizes: BlastRadiusSpeedFirst.psm1 375; BlastRadiusScheduling.psm1 543 -> 549; BlastRadiusSpeedFirst.Tests.ps1 218.
- The existing tests that call Get-ConfigConflictTolerance pass unchanged.
