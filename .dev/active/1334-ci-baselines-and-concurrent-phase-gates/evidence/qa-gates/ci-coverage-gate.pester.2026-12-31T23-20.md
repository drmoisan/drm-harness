Timestamp: 2026-12-31T23-19
Command: Invoke-TestCadence.ps1 compare -BaselineEvidence .dev/active/1334-ci-baselines-and-concurrent-phase-gates/evidence/baseline/ci-baseline.pester.2026-12-31T22-40.md -Format evidence -HeadRunId 53050181071 -Suite pester
EXIT_CODE: 1
Output Summary:
- pester: status fail; reason 
Result JSON: {"schema_version":1,"command":"compare","exit_code":1,"errors":[],"head_source":"ci-run","head_run_id":53050181071,"suites":[{"suite":"pester","status":"fail","reasons":["COMPARE_REPO_COVERAGE_DROP"],"findings":[{"path":"repo-wide","rule":"repo_line_coverage","baseline":97.15,"head":97.13}]}]}
