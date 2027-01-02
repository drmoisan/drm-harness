Timestamp: 2027-01-02T01-42
Command: inline gate: check-only Invoke-Formatter over the Write Set, Invoke-PoshQCAnalyze -Root ., Invoke-PoshQCLeakScan -Root ., then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <all tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation*.Tests.ps1 files and tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1>`
EXIT_CODE: 0
Output Summary: one clean pass. Format: no file differs, git status equal before and after. Analyze: 0 findings. Leak scan: 0 failures. Unit stage: total 1156 failed 0 skipped 0 (exit 0).

| Stage | Exit code | Result |
|---|---|---|
| Format (check only) | 0 | 9 Write Set files formatted |
| Analyze | 0 | no finding in the repository |
| Leak scan | 0 | Leak scan: 1060 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures. |
| Unit stage | 0 | total 1156 failed 0 skipped 0 |

## Unit stage by file

| File | Cases | Seconds (local, no coverage) |
|---|---|---|
| enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 | 939 | 8.130 |
| test-name-uniqueness.Tests.ps1 | 5 | 8.163 |
| enforce-gate-suites.EpicStateIsolation.BlockContext.Tests.ps1 | 8 | 0.560 |
| enforce-gate-suites.EpicStateIsolation.Memo.Tests.ps1 | 10 | 0.223 |
| enforce-gate-suites.EpicStateIsolation.SyntaxIndex.Tests.ps1 | 83 | 0.922 |
| enforce-gate-suites.EpicStateIsolation.Tests.ps1 | 25 | 0.755 |
| enforce-gate-suites.EpicStateIsolation.Branches.Tests.ps1 | 22 | 0.759 |
| enforce-gate-suites.EpicStateIsolation.HookReference.Tests.ps1 | 44 | 0.490 |
| enforce-gate-suites.EpicStateIsolation.Predicate.Tests.ps1 | 10 | 0.120 |
| enforce-gate-suites.EpicStateIsolation.Probe.Tests.ps1 | 10 | 0.779 |
