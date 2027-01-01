# Phase gate P1 (issue #1008)

Timestamp: 2026-12-31T21-37
Command: sh SCRATCH/issue-1008-repo-static.sh; then the launcher `pester` suite with `-TestPath` over DISCOVERY-SELECTION; then the launcher `pytest` suite over the pytest selection
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: static stages clean across the repository. Unit stage: Pester 618 tests, 608 passed, 10 failed (exactly the ten named `[expect-fail]` cases); pytest 45 passed, 0 failed. The gate passes under the expect-fail phase rule. The recorded exit code is that of the Pester run.

| Stage | Command | Exit code | Result |
|---|---|---|---|
| 1 Format | `Invoke-PoshQCFormat -Root` (whole repository) | 0 | 1139 files already formatted, 0 reformatted; `git status --porcelain` empty before and after |
| 2 Lint | `Invoke-PoshQCAnalyze -Root` (whole repository) | 0 | "PSScriptAnalyzer passed: no findings" |
| 3 Type check | not applicable to PowerShell | n/a | n/a |
| 4 Architecture boundary | the repository defines no PowerShell architecture tool; the static isolation check `Invoke-PoshQCLeakScan -Root` was run | 0 | 988 files, 0 failures |
| 5 Unit (Pester) | `env PATH="$PATH:.venv/bin" XDG_STATE_HOME=artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath` (31 files) | 1 | 618 tests, 10 failed, all expected |
| 5 and 6 Unit and contract (pytest) | `env -u VIRTUAL_ENV XDG_STATE_HOME=artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest` (2 files) | 0 | 45 passed |

No Python or TypeScript file changed, so their static stages have no changed input and were not run.

Union and rule: the Pester union is DISCOVERY-SELECTION, the files under `tests/` whose text names `DiscoveryGate.TestSupport` or `DiscoveryCapability.psm1` (31 files, listed in `evidence/other/task-check.P1-T1.*.md`). It contains the selections of P1-T1 to P1-T6. The pytest union is `tests/scripts/dev_tools/test_discovery_publication_contracts.py` and `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`. Jest has no selected tests.

Expected failures, each confirmed failing in `DiscoveryCapability.Tests.ps1`, Describe `observation evidence`:

1. `reports forbidden_tools_denied unsupported for a stale SHELL deny while trusted_attribution holds`
2. `reports forbidden_tools_denied unsupported for a one second past the TTL SHELL deny while trusted_attribution holds`
3. `reports forbidden_tools_denied unsupported for a future-dated SHELL deny while trusted_attribution holds`
4. `reports forbidden_tools_denied unsupported for a one second in the future SHELL deny while trusted_attribution holds`
5. `reports forbidden_tools_denied unsupported for a unparseable SHELL deny while trusted_attribution holds`
6. `reports forbidden_tools_denied unsupported for a wrong-hash SHELL deny while trusted_attribution holds`
7. `rejects a SHELL deny whose handler hash differs from the registered hash only in letter case`
8. `accepts a later valid SHELL deny when an earlier same-agent SHELL deny is stale`
9. `applies the TtlSeconds argument to the SHELL deny`
10. `reports one deficiency for each rejected same-agent SHELL deny`
