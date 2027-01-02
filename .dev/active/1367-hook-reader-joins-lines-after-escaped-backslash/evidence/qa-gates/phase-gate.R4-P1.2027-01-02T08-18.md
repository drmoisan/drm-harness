Timestamp: 2027-01-02T08-18
Command: sh SCRATCH/issue-1367-qc.sh -Leak; run_poshqc_format; run_poshqc_analyze; run-test-suite.sh pester -DurationLimitMinutes 45 -TestPath <selection>; run-test-suite.sh pytest <5 files>
EXIT_CODE: 0
Duration seconds: 77 (Pester)
Output Summary:
Commit under test: 5cdb52308, with uncommitted files in the feature folder only. One clean pass without a rewrite, a failure, or an expected failure.

| Stage | Exit code | Result |
|---|---|---|
| Format, repository-wide | 0 | 1250 files, 0 would change; `run_poshqc_format` ok and no changed file afterwards |
| Analyze, repository-wide | 0 | 0 findings; `run_poshqc_analyze` ok |
| Leak scan | 0 | 1087 files, 0 failures |
| Pester selection, the 201 files listed in `task-check.P1-T4.2027-01-02T07-46.md` | 0 | 12795 passed, 0 failed, 0 skipped |
| pytest selection, 5 files | 0 | 45 passed, 0 failed |

Queue timeouts (exit 75), each run again: one of the Pester selection and two of the pytest selection. Another worktree held the lock.

pytest files under `tests/scripts/dev_tools/`: `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`.
