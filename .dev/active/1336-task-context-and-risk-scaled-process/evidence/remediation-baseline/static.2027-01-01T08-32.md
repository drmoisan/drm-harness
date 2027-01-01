Timestamp: 2027-01-01T08-32
Command: Invoke-PoshQCFormat, Invoke-PoshQCAnalyze, and Invoke-PoshQCLeakScan with -Root <worktree> (script under SCRATCH); npx prettier --check on the three orchestration-routing.json copies
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Invoke-PoshQCFormat: exit 0; 0 files rewritten (1166 files reported already formatted; git status shows no modified file).
- Invoke-PoshQCAnalyze: exit 0; 0 findings.
- Invoke-PoshQCLeakScan: exit 0; 1013 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures.
- Prettier check: exit 1; 3 findings, one per copy of orchestration-routing.json. The three files are unchanged on this branch from the merge base, so the findings predate this cycle. No file was rewritten. The repository script format:check does not include these paths.
- Run from 08:31:19 to 08:32:36 UTC. No test suite was run.

Cited Phase 0 baselines of the orchestration, all below evidence/baseline/:

- ci-baseline.pester.2027-01-01T07-10.md
- ci-baseline.pytest.2027-01-01T07-10.md
- jest.2027-01-01T04-37.md
- jest-extension.2027-01-01T04-37.md
