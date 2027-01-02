# Final QA confirmation pass: comparison and result (issue #1327)

Timestamp: 2027-01-01T21-26
Command: the commands of `confirmation-static.*.md`, `confirmation-pester.*.md`, `confirmation-pytest.*.md`, and `confirmation-jest-extension.*.md`, read through `sh SCRATCH/issue-1327-cov.sh`, `python3 SCRATCH/issue-1327-jcov.py`, `python3 SCRATCH/issue-1327-r1-junit.py`, and the JSON coverage report of the pytest run
EXIT_CODE: 0
Head SHA: 68a0ce773d9ed2fe848579ce8b40b8908d100198
Output Summary: One full confirmation pass of the toolchain on head 68a0ce773, verification only. Every stage exited 0 on the first attempt: no restart, no file rewritten, no failing test, and no launcher queue timeout. Repo-wide coverage of each suite is above its Phase 0 baseline and above the previous final pass at 85b6a6360. The working tree was clean before the evidence files of this pass were written.

## Stage results

| Stage group | Exit code | Result |
| --- | --- | --- |
| Static stages (format, lint, type check) for Python, TypeScript, PowerShell | 0 | 0 findings |
| Leak scan | 0 | 0 failures |
| Architecture boundary | n/a | the repository defines no architecture-boundary command |
| Contract and generation checks (quality tiers, Codex generator check, harness generation check) | 0 | no drift |
| Pester full run with coverage | 0 | 40749 passed, 0 failed, 19 skipped; line 97.27% |
| pytest full run with coverage | 0 | 17956 passed, 0 failed, 7 skipped; line 96.77%, branch 92.94% |
| Extension Jest full run with coverage | 0 | 7920 passed, 0 failed, 1 skipped; line 97.78%, branch 95.41% |
| Integration (stage 7) | n/a | CI only; not run locally |

## Coverage against the Phase 0 baseline and the previous final pass

| Suite | Metric | Phase 0 baseline | Previous final pass (85b6a6360) | This pass (68a0ce773) | Result |
| --- | --- | --- | --- | --- | --- |
| Pester | repo-wide line | 97.1824% | 97.1842% | 97.2652% | no drop |
| pytest | `scripts.dev_tools` line | 96.7412% | 96.7414% | 96.7681% | no drop |
| pytest | `scripts.dev_tools` branch | 92.8777% | 92.8777% | 92.9445% | no drop |
| Jest (extension) | total line | 97.7769% | 97.7769% | 97.7879% | no drop |
| Jest (extension) | total branch | 95.3874% | 95.3874% | 95.4117% | no drop |

## Named checks

- `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`: 46 tests, 0 failed.
- `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`: 5 tests, 0 failed.
- 500-line bound of the Codex preimplementation gate: `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1` (54 tests, 0 failed; its case for `enforce-orchestration-preimplementation-gate.ps1` in the repository and the bundle is in the JUnit report) and `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` (44 tests, 0 failed). Both copies of the gate are 500 physical lines.

## Limits

- Pester and Jest: the repo-wide figures and the per-file figures of the feature files were compared. A comparison of every file of those two coverage reports with the baseline reports was not computed, because the script written for it was refused by the test-execution hook (below) and was not replaced. The pytest per-file comparison over every file was computed and shows no drop.
- Integration and golden lanes run in CI only.

## Hook refusals in this pass

1. Bash call that chained a directory change before a file print: refused by the Bash command-shape hook (a directory change followed by a file-reading command in one command line is forbidden). Next step: the same files were printed by absolute path with no directory change, which is the form the refusal names.
2. Bash call `python3 SCRATCH/issue-1327-confirm-read.py SCRATCH`: refused by the test-execution policy hook, which classified the script file as a hidden wrapper that starts a suite and named the launcher as the form to use. The script reads report files and starts no suite. Next step: the script was not run and was not reworded. The figures were read with helper scripts that earlier cycles of this item had already used (`issue-1327-cov.sh`, `issue-1327-jcov.py`, `issue-1327-r1-junit.py`), unchanged, and the every-file comparison for Pester and Jest was left out (see Limits).
3. Stop hook of the executor, twice while the Pester run was in progress: it required a plan path line and then an acceptance-criteria summary in the output. Next step: the plan path was stated and the run continued until the suites finished.
