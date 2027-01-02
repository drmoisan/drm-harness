# coverage-delta (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T05-54
Command: read of artifacts/pester/powershell-coverage.xml of the P2-T7 run; line counts of the six files
EXIT_CODE: 0
Output Summary: Coverage record of cycle 4. SOURCE, SCAN, and STRUCT are at 100.00 percent line coverage in both hook trees; the entry files are at 95.86 and 94.00 percent. Every figure is at or above 85 percent and none is below its figure before the cycle. SOURCE 498, STRUCT 339, CMD 490, SX 279, PF 281, PC 388 lines, each below 500.

Source: `artifacts/pester/powershell-coverage.xml` of the P2-T7 run (`phase-gate.P2.2027-01-02T05-53.md`). Before-cycle figures: `evidence/remediation-baseline/baseline-citation.2027-01-02T04-43.md`.

## Line coverage

| File | Before the cycle | After (covered / total) | After | At or above 85% | Below the before figure |
| --- | --- | --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` (SOURCE) | 223 / 223 (100.00%) | 233 / 233 | 100.00% | yes | no |
| `.codex/hooks/ux-write-boundary-command.ps1` (SOURCE) | 223 / 223 (100.00%) | 233 / 233 | 100.00% | yes | no |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` (SCAN) | 148 / 148 (100.00%) | 148 / 148 | 100.00% | yes | no |
| `.codex/hooks/ux-write-boundary-command-scan.ps1` (SCAN) | 148 / 148 (100.00%) | 148 / 148 | 100.00% | yes | no |
| `.claude/hooks/ux-write-boundary-command-structure.ps1` (STRUCT) | new file | 175 / 175 | 100.00% | yes | n/a |
| `.codex/hooks/ux-write-boundary-command-structure.ps1` (STRUCT) | new file | 175 / 175 | 100.00% | yes | n/a |
| `.claude/hooks/enforce-ux-write-boundary.ps1` (ENTRY) | 117 / 123 (95.12%) | 139 / 145 | 95.86% | yes | no |
| `.codex/hooks/enforce-ux-write-boundary.ps1` (ENTRY) | 119 / 128 (92.97%) | 141 / 150 | 94.00% | yes | no |

PowerShell has no branch measurement. The uncovered lines of the entry files are the same seam defaults and script-body lines as before the cycle (6 and 9 lines); every line that the cycle added is covered.

## Line counts (each below 500)

| File | Lines |
| --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` (SOURCE) | 498 |
| `.claude/hooks/ux-write-boundary-command-structure.ps1` (STRUCT) | 339 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (CMD) | 490 |
| `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` (SX) | 279 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` (PF) | 281 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1` (PC) | 388 |

Other changed files, for information: the entry files have 366 and 386 lines; `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` has 487 lines and `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` has 519 lines, which is above the 500-line guidance tier and below the 700-line advisory tier; no gate applies to it.
