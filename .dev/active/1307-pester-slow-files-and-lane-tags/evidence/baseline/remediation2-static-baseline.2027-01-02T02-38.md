Timestamp: 2027-01-02T02-38
Command: a SCRATCH script: Invoke-Formatter compared with the file text (check only) over every PowerShell file that the branch changes or the Write Set names; Invoke-PoshQCAnalyze -Root .; Invoke-PoshQCLeakScan -Root .; poetry run black --check .; poetry run ruff check .; poetry run pyright; git status --porcelain before and after
EXIT_CODE: 0
Output Summary: no check has a finding: 67 PowerShell files formatted, 0 analyzer findings, 0 leak-scan failures, Black 1086 files unchanged, Ruff passed, Pyright 0 errors. git status --porcelain is equal before and after. No suite ran.

The `Phase 0 baseline` is `evidence/baseline/ci-baseline.2027-01-01T20-28.md`. The case count before this cycle is 38193 (`evidence/qa-gates/remediation-final-pester.2027-01-02T02-00.md`). Commit checked: aa285e946.

| Check | Exit code | Result |
|---|---|---|
| Format, check only | 0 | 67 files checked, 0 would change |
| Analyze, repository | 0 | 0 findings |
| Leak scan | 0 | 1061 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures |
| Black | 0 | 1086 files would be left unchanged |
| Ruff | 0 | all checks passed |
| Pyright | 0 | 0 errors, 0 warnings |

| File | Logical lines |
|---|---|
| `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` | 422 |
| `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1` | 507 |
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.BlockContext.Tests.ps1` | 161 |
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.HookReference.Tests.ps1` | 478 |
| `.github/workflows/_poshqc.yml` | 273 |
| `.github/workflows/README.md` | 208 |
| `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1` | 315 |
| `tests/scripts/powershell/PoshQC/PoshQC.TestingLaneInclusion.Tests.ps1` | 117 |
| `tests/scripts/powershell/PoshQC/PoshQC.CoverageMerge.Tests.ps1` | 189 |
| `config/poshqc-shard-weights.json` | 819 |
| `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` | 841 |
| `.agents/skills/execution-environment/SKILL.md` | 288 |
| `.claude/skills/execution-environment/SKILL.md` | 288 |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` | 288 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` | 288 |
| `scripts/powershell/PoshQC/README.md` | 136 |
| `extensions/drm-harness/resources/powershell/PoshQC/README.md` | 136 |
