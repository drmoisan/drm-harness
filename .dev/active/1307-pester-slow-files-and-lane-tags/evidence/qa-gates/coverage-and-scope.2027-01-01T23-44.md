Timestamp: 2027-01-01T23-44
Command: a SCRATCH comparison of the merged coverage report of the final run with the shard reports of CI run 53187705660, and git diff from the merge base 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1
EXIT_CODE: 0
Output Summary: every changed production PowerShell file is at or above 85% line coverage and every new or changed line is covered; Python line 98.02% (35901/36625), branch 95.56% (13314/13932); scope, size, copy, and weight checks pass.

### Coverage of changed production PowerShell files

| File | Baseline line % (CI run 53187705660) | Final line % | New or changed lines covered |
|---|---|---|---|
| `.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `.claude/lib/blast-radius/BlastRadiusConflict.psm1` | 98.00 (98/100) | 98.20 (109/111) | 100.00 (11/11) |
| `.claude/lib/discovery-validation/DiscoveryEncoding.psm1` | 95.65 (44/46) | 100.00 (53/53) | 100.00 (16/16) |
| `.claude/lib/docs/DocsPythonTokens.psm1` | 100.00 (151/151) | 100.00 (163/163) | 100.00 (24/24) |
| `.claude/lib/docs/DocsSchema.psm1` | 100.00 (132/132) | 100.00 (143/143) | 100.00 (14/14) |
| `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | 98.21 (110/112) | 99.25 (133/134) | 100.00 (23/23) |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusConflict.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryEncoding.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsPythonTokens.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsSchema.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryEncoding.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Lane.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Testing.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1` | not measured | not measured (copy; byte-identical to its source) | - |
| `scripts/powershell/PoshQC/PoshQC.Lane.psm1` | new file | 100.00 (22/22) | 100.00 (22/22) |
| `scripts/powershell/PoshQC/PoshQC.Testing.psm1` | 94.42 (220/233) | 94.65 (230/243) | 100.00 (10/10) |
| `scripts/powershell/PoshQC/PoshQC.psm1` | 88.52 (54/61) | 88.52 (54/61) | no instrumented line |

Repository PowerShell line coverage, final local run: 97.24% (54953/56514). Files below 85%: 0 of the changed files.

Python, baseline CI run 53187705660: line 98.02%, branch 95.56%. Final local run: line 98.02% (35901/36625), branch 95.56% (13314/13932). Thresholds: 85% line, 75% branch. No production Python file changed. The baseline is a CI run, so a drop is judged at S9, CI with CI.

### Scope

- The 70 changed paths outside the feature folder equal the 70 paths of the Write Set.
- No file crosses 700 lines. The highest changed file is tests/scripts/dev_tools/test_execution_environment_brief_contracts.py with 699 lines. It had 704 after [P2-T5] and was shortened before this check without a change to an asserted fact.
- The weights file loses four entries, of the lane files that left the shards, and changes no value.
- The leak allowlist is unchanged and has no stale entry (final-static-powershell).

```text
identical: extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusConflict.psm1
identical: extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsSchema.psm1
identical: extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsPythonTokens.psm1
identical: extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryEncoding.psm1
identical: extensions/drm-harness/resources/lib/discovery-validation/DiscoveryEncoding.psm1
identical: .agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1
identical: extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1
identical: extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1
identical: .agents/skills/execution-environment/SKILL.md
identical: extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md
identical: extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md
identical: extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Lane.psm1
identical: extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Testing.psm1
identical: extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1
identical: extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psd1
identical: extensions/drm-harness/resources/powershell/PoshQC/README.md
--- files that must not change
unchanged: config/test-cadence.json
unchanged: config/test-execution-policy.json
unchanged: config/poshqc-leak-allowlist.json
unchanged: tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1
unchanged: .claude/hooks/enforce-epic-merge-gate-direct-planner.ps1
unchanged: .codex/hooks/enforce-epic-merge-gate-direct-planner.ps1
unchanged: tests/fixtures/epic_merge_gate_direct_planner/decision-table.json
unchanged: scripts/powershell/PoshQC/PoshQC.Parallel.psm1
unchanged: scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1
unchanged: scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1
unchanged: .claude/settings.json
unchanged: CLAUDE.md
unchanged: AGENTS.md
unchanged: config/file-size-baseline.json
--- weights
0	4	config/poshqc-shard-weights.json
```
