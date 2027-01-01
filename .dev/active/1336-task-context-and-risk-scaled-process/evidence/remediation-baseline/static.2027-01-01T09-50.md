Timestamp: 2027-01-01T09-50
Command: sh SCRATCH/issue-1336-analyze-hooks.sh (direct Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 over each of the four copies of enforce-batch-budget-route.ps1)
EXIT_CODE: 0
Output Summary:
- Static baseline of remediation cycle 2. PSScriptAnalyzer 1.25.0. No test suite ran.
- 12 findings of PSUseLiteralInitializerForHashtable, three per copy.

| Copy | Findings |
|---|---|
| `.claude/hooks/enforce-batch-budget-route.ps1` | 3 |
| `.codex/hooks/enforce-batch-budget-route.ps1` | 3 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-batch-budget-route.ps1` | 3 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-batch-budget-route.ps1` | 3 |

The four copies are byte-identical (one SHA-256 digest).

## Fail-before evidence

This record and the failing CI check of finding CI1: job `poshqc / PowerShell QC static`, step `Analyze PowerShell`, CI run 53119834073 on pull request #1361.

## Cited Phase 0 baseline artifacts (not re-run)

- `evidence/baseline/ci-baseline.pester.2027-01-01T09-33.md`
- `evidence/baseline/ci-baseline.pytest.2027-01-01T09-33.md`
- `evidence/baseline/jest.2027-01-01T04-37.md`
- `evidence/baseline/jest-extension.2027-01-01T04-37.md`
