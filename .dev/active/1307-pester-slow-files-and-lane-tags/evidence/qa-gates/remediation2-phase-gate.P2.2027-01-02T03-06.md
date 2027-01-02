Timestamp: 2027-01-02T03-06
Command: SCRATCH/c2/issue-1307-static2.sh gate2; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath (42 suites); sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest (8 test files)
EXIT_CODE: 0
Output Summary: one clean pass on merge commit e59d672ab4141be0c58d03976d785e2b3de839af. Pester 2329 passed, pytest 80 passed, 0 failed, 0 skipped. The gate ran inline. The tree check of [P2-T3] is not part of this result, because a hook refused it.

| Stage | Result | Exit code |
|---|---|---|
| Format, check-only | 67 files, 0 would change | 0 |
| PSScriptAnalyzer | 0 findings; one transient engine error was retried by the command and passed | 0 |
| Leak scan | 1079 files, 0 failures (80 exempt, 2 allowlisted) | 0 |
| `git status --porcelain` before and after | equal | 0 |
| Pester, workers=4, 12.06 s | 2329 passed, 0 failed, 0 skipped | 0 |
| Pytest, 8 workers, 1.20 s | 80 passed | 0 |

Pester selection: all suites in `tests/scripts/workflows/`; `PoshQC.Parallel*`, `PoshQC.Lane`, `PoshQC.TestingLane*`, `PoshQC.Shard*`, and `PoshQC.CoverageMerge`; the four suites of [P2-T4]; the nine guard suites; and `test-name-uniqueness.Tests.ps1`. The suites that changed on both sides are in this list.

Pytest selection: the brief contract test, both resource contract tests, both pack-manifest completeness tests, the bundled parity test, the dependency-closure test, and the Codex core closure test that main added.
