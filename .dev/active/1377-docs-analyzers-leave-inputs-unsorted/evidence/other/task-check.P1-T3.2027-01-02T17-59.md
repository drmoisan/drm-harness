# Task check P1-T3 [expect-fail] (issue #1377)

Timestamp: 2027-01-02T17-57
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the eight test files of Phase 1>`
EXIT_CODE: 1
ExpectedExitCode: 1

Changed files:
- `tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1`
- `tests/scripts/claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1`

Selection: the changed test files. Rule: the task changes only tests, so the changed files are the selection. The edits of P1-T1 to P1-T5 touch different files, so one run checked the five tasks together.

| Step | EXIT_CODE | Result |
| --- | --- | --- |
| `Invoke-PoshQCFormat` | 0 | 0 files rewritten |
| `Invoke-PoshQCAnalyze` | 0 | 0 findings |
| `pester` selection | 1 | 210 tests in 8 files: 196 passed, 14 failed, 0 skipped; 2 of the failures belong to this task |

Output Summary: each new case fails for the stated reason, and every existing case passes. The CLI analyzer bound the last caller in path order (`beta add` instead of `alpha add`). The HTTP analyzer mounted `two/routes.py` instead of `one/routes.py`.

Expected failures of this task:
- binds the first handoff in path order for inputs in reverse path order
- mounts the first path of a shared dotted module for inputs in reverse path order
