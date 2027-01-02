Timestamp: 2027-01-02T03-47
Command: Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 53242683843
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: PARALLEL_OK and LANES_OK. The outliers check reports DIAGNOSTIC_OUTLIER for four shard files. The exit code 1 follows from that check, which is the recorded AC-17 residual.

Result JSON: {"schema_version": 1, "command": "diagnose", "exit_code": 1, "errors": [], "run_id": 53242683843, "suites": [{"suite": "pester", "status": "fail", "reason": "DIAGNOSTIC_FAILED", "local_run_scope": {"scope": "full", "started_utc": "2027-01-02T03:21:38.6445883Z", "completed_utc": "2027-01-02T03:28:11.1929313Z"}, "checks": [{"check": "parallel", "status": "pass", "reason": "PARALLEL_OK", "files": [], "worker_count": 6, "shard_count": 6}, {"check": "lanes", "status": "pass", "reason": "LANES_OK", "files": []}, {"check": "outliers", "status": "fail", "reason": "DIAGNOSTIC_OUTLIER", "files": [{"path": "tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1", "seconds": 70.954}, {"path": "tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1", "seconds": 64.621}, {"path": "tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1", "seconds": 91.304}, {"path": "tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1", "seconds": 61.84}], "median_seconds": 1.2355, "threshold_seconds": 60.0}]}]}
