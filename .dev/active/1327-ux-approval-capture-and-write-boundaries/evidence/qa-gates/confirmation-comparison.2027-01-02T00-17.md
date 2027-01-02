# Final QA confirmation pass, cycle 3: comparison and result (issue #1327, [P3-T7])

Timestamp: 2027-01-02T00-17
Command: the commands of `confirmation-static.2027-01-01T23-49.md`, `confirmation-pester.2027-01-02T00-01.md`, `confirmation-pytest.2027-01-02T00-13.md`, and `confirmation-jest-extension.2027-01-02T00-16.md`; their JUnit, JaCoCo, JSON, and summary reports read with `sh SCRATCH/issue-1327-r3-read.sh` and with inline `python3` readers of the report copies under `SCRATCH`
EXIT_CODE: 0
Head SHA: b54249aa2 (the tree of every run is that of commit 761d3d1fb outside the plan, two checkboxes, and evidence)
Output Summary: One full confirmation pass of the toolchain, verification only. Every stage exited 0: no restart, no file rewritten, and no failing test. Repo-wide coverage of each suite is above its Phase 0 baseline and not below the confirmation pass of cycle 2 at 68a0ce773. No changed production file is below its figure before the cycle. The working tree was clean after each run.

## Stage results

| Stage group | Exit code | Result |
| --- | --- | --- |
| Static stages (format, lint, type check) for Python, TypeScript, PowerShell | 0 | 0 findings |
| Leak scan | 0 | 0 failures |
| Architecture boundary | n/a | the repository defines no architecture-boundary command |
| Contract and generation checks (quality tiers, Codex generator check, harness generation check) | 0 | no drift |
| Pester full run with coverage | 0 | 41532 passed, 0 failed, 19 skipped; line 97.28% |
| pytest full run with coverage | 0 | 17956 passed, 0 failed, 7 skipped; line 96.77%, branch 92.94% |
| Extension Jest full run with coverage | 0 | 7920 passed, 0 failed, 1 skipped; line 97.78%, branch 95.41% |
| Integration (stage 7) | n/a | CI only; not run locally |

## Tests against the Phase 0 baseline

| Suite | Phase 0 baseline | Confirmation pass of cycle 2 | This pass | New failing tests |
| --- | --- | --- | --- | --- |
| Pester | 36668 tests, 0 failed | 40768 tests, 0 failed, 19 skipped | 41551 tests, 0 failed, 19 skipped | 0 |
| pytest | 17814 passed, 0 failed, 7 skipped | 17956 passed, 0 failed, 7 skipped | 17956 passed, 0 failed, 7 skipped | 0 |
| Jest (extension) | 7795 passed, 0 failed, 1 skipped | 7920 passed, 0 failed, 1 skipped | 7920 passed, 0 failed, 1 skipped | 0 |

The Pester run holds 783 more tests than the cycle 2 pass. The two new suites account for 696 of them (probe table 562, scan 134); the rest are rows added to existing suites in this cycle. The difference was not itemized case by case.

## Coverage against the Phase 0 baseline and the cycle 2 pass

| Suite | Metric | Phase 0 baseline | Cycle 2 pass (68a0ce773) | This pass | Result |
| --- | --- | --- | --- | --- | --- |
| Pester | repo-wide line | 97.1824% | 97.2652% (57438 of 59053) | 97.2786% (57730 of 59345) | no drop |
| pytest | `scripts.dev_tools` line | 96.7412% | 96.7681% | 96.7681% | no drop |
| pytest | `scripts.dev_tools` branch | 92.8777% | 92.9445% | 92.9445% | no drop |
| Jest (extension) | total line | 97.7769% | 97.7879% | 97.7879% | no drop |
| Jest (extension) | total branch | 95.3874% | 95.4117% | 95.4117% | no drop |

## Changed production files (Pester line coverage)

| File | Before the cycle (P0-T2 citation) | This pass | Result |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 226 / 226 = 100.00% | 223 / 223 = 100.00% | no drop |
| `.codex/hooks/ux-write-boundary-command.ps1` | 226 / 226 = 100.00% | 223 / 223 = 100.00% | no drop |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` | new file | 148 / 148 = 100.00% | above 85% |
| `.codex/hooks/ux-write-boundary-command-scan.ps1` | new file | 148 / 148 = 100.00% | above 85% |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 116 / 122 = 95.08% | 117 / 123 = 95.12% | no drop |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 118 / 127 = 92.91% | 119 / 128 = 92.97% | no drop |

The bundle copies of these files are byte-identical resources and are not measured separately.

## Per-file comparison over every measured file

- Pester: the JaCoCo report of this pass (568 files) against the Phase 0 baseline report copy (535 files) and the cycle 2 report copy (566 files): no file is absent and no file has a lower line percentage.
- pytest: 235 files against 233 (baseline) and 235 (cycle 2): no file absent, no lower line or branch percentage.
- Jest: 332 files against 330 (baseline) and 332 (cycle 2): no file absent, no lower line or branch percentage.

## Named checks in the full Pester run

- `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`: 46 tests, 0 failed.
- `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`: 5 tests, 0 failed.
- `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` (hash identity and the 500-line bound of the three twin files): 0 failed.

## Limits

- Integration and golden lanes run in CI only; AC-59 to AC-62 wait for integration CI.
- Queue timeouts (launcher exit 75) in this pass: 5, all before the pytest run, each repeated unchanged.
