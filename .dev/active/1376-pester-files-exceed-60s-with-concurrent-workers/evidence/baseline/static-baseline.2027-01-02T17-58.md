# Static Baseline (Issue #1376)

Timestamp: 2027-01-02T17-58
Command: git merge-base origin/main HEAD; git diff --name-only <merge base> -- tests config; git status --porcelain; Invoke-PoshQCFormat -Root .; Invoke-PoshQCAnalyze -Root .; Invoke-PoshQCLeakScan -Root .
EXIT_CODE: 0
Output Summary: No difference of tests/ and config/ from the merge base. Format check: exit 0, no file rewritten (git status empty after the run). Analyzer: exit 0, 0 findings. Leak scan: exit 0, 1168 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures. There is no existing finding to list.

## Base

- Merge base of origin/main and HEAD: 9d5094026173c950e95c466cda154b52f3f3aa17
- `git diff --name-only` against the merge base for `tests` and `config`: empty.
- `git status --porcelain` for `tests` and `config`: empty.

## Logical line counts of the 16 sources

| File | Lines |
|---|---|
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | 473 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` | 132 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 93 |
| `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` | 230 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1` | 433 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1` | 384 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` | 230 |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 651 |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 568 |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 332 |
| `tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1` | 492 |
| `tests/scripts/claude-lib/docs/DocsScannerContract.Tests.ps1` | 525 |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 195 |
| `tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1` | 543 |
| `tests/scripts/codex-hooks/codex-pretooluse-transport.Tests.ps1` | 451 |
| `tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1` | 234 |
