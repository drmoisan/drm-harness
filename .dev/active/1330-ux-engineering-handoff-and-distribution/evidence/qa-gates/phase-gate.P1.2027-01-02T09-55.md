# Phase gate P1 (issue #1330)

Timestamp: 2027-01-02T09-55
Command: static stages (1 to 4 and the contract checks of 6) for Python, TypeScript, and PowerShell; the `pester`, `pytest`, and `jest-extension` suites of `.claude/skills/test-execution-policy/scripts/run-test-suite.sh` over the union below (5 and 6)
EXIT_CODE: 0
Output Summary: clean pass, run inline on commit 86d0330fd with a clean tree. Pester 6864 passed, pytest 2137 passed, Jest 1376 passed; 0 failed.

| Stage | Result |
| --- | --- |
| Python: `black --check`, `ruff check`, `pyright`, Codex variant generator `--check`, quality-tier check | exit 0 each |
| TypeScript: Prettier check, ESLint, TSC | exit 0 each |
| PowerShell: format check and analyzer over 1320 scanned files | 0 to format, 0 findings |
| PowerShell: format check and analyzer over 995 further tracked files | 0 drift, 0 findings |
| PowerShell: leak scan; `Invoke-HarnessGeneration.ps1 -Check` | exit 0 each |
| Pester, with coverage, 0 skipped | 6864 passed, 0 failed |
| pytest `tests/scripts/dev_tools -k "push_down or ux or parity or skill_bundle" --no-cov` | 2137 passed, 5 skipped, 0 failed |
| `jest-extension push-down` | 92 suites, 1376 passed, 1 skipped, 0 failed |

Union: the selections of [P1-T1] to [P1-T5] and the standing selection, widened to the folders `tests/scripts/claude-lib/ux-workflow`, `tests/scripts/claude-runtime`, `tests/scripts/harness`, and `tests/scripts/harness-generation`. It includes the three RepoGate suites, `enforcement-hooks-no-python-invocation.Tests.ps1` (46), and `test-name-uniqueness.Tests.ps1` (5). Skips are the host conditions of the baseline.

Line coverage of the changed PowerShell files: `UxImplementationHandoff.psm1` 174 of 174, `UxHandoffDocument.psm1` 166 of 166, `Invoke-UxImplementationHandoff.ps1` 41 of 41, `enforce-ux-agent-write-scope.ps1` 86 of 86.

Earlier passes of this gate:

- Commit 66b637930: `reports no Python invocation beyond the allowlist across the guarded tree` failed, because the writer called script blocks through variables that the guard cannot verify. Commit 86d0330fd calls the checks by name and takes the injected blocks as `[scriptblock]` parameters. The allowlist and the guard are unchanged. An intermediate form had 1 analyzer finding (`PSReviewUnusedParameter`, in three copies), which the same commit corrects. Every stage was then run again from the first.
- Three launcher calls ended with exit 75 (queue timeout, no test run) while another run held the lock, and were repeated.
