Timestamp: 2027-01-02T04-47
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <pytest union>; the same launcher with pester -TestPath <Pester union>
EXIT_CODE: 0
Output Summary:
- One clean pass, run inline because the next phase is the final phase. No file was rewritten (empty tree status after the static stages).
- Static stages (pwsh -NoProfile -File SCRATCH/issue-1378-ps-repo.ps1; sh SCRATCH/issue-1378-py-static.sh gate):
  - Invoke-PoshQCFormat on the repository: exit 0, 0 files reformatted.
  - Invoke-PoshQCAnalyze on the repository: exit 0, no findings.
  - Invoke-PoshQCLeakScan: exit 0; 1079 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures.
  - black --check . : exit 0, 1087 files unchanged. ruff check --no-fix : exit 0, 0 findings. pyright : exit 0, 0 errors.
  - actionlint 1.7.12 on .github/workflows/_quality-checks.yml : exit 0, 0 findings.
  - generate_codex_agent_variants --check : exit 0. check_quality_tiers : exit 0, 42 entries, 42 discovered projects.
- Rule that produced the union: the test files that name, read, or test a file changed in this phase.
- pytest union: exit 0; 87 passed, 0 failed.
  - tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py
  - tests/scripts/dev_tools/test_host_environment_contracts.py
  - tests/scripts/dev_tools/test_ruff_config_alignment.py
  - tests/scripts/dev_tools/test_execution_environment_brief_contracts.py
- Pester union: exit 0; 605 tests, 0 failures, 0 errors.
  - tests/scripts/ci/Select-PythonTestShard.Tests.ps1
  - tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1
  - tests/scripts/workflows/CiJobTimeLimit.Tests.ps1
  - tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1
  - tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1
  - tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1
