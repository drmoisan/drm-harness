Timestamp: 2027-01-01T09-23
Command: the static commands below, then sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh with pester -TestPath <selection>, pytest <selection> in coverage mode, jest-extension <selection> in coverage mode, and jest <selection> in coverage mode
EXIT_CODE: 0
Output Summary:
- Form: sync check of `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill. No full suite ran. The coverage reports cover the selection only and are not gate figures.
- Merge: `1ea26e5b6` merges `origin/main` `7f04459d6` (#1360, issue #1291). It had no conflict. The new merge base is `7f04459d6`.
- Overlap: seven files changed on both sides: the four `execution-environment` skill copies, the two `orchestrator-state` rule copies, and the rule source under `scripts/harness-generation/sources/rules/`. The generator check reports no drift.
- Unit stage: Pester 8232 test cases, 0 failures, 0 errors; pytest 2443 passed, 0 failed; Jest (extension) 1437 passed, 0 failed, 51 suites; Jest (root) 1437 passed, 0 failed, 51 suites, over the same files.

## Ledger and Text Check

- The stored patch of entry 0020 was regenerated from `7f04459d6` with `--binary` and `--no-renames` over the 128 paths of `## Files Changed`, 18 of them created. The derivation commit in the entry is now `7f04459d6`. Commit `cbbc5db25`.
- The paths derived from `7f04459d6` equal the listed paths. The only lines of the patch that changed are the `index` lines of the seven shared files, so the patch holds none of the #1360 changes.
- `git apply -R --check` of the patch exits 0, and `ProcessReductionChain.Ledger.Tests.ps1`, which reverts every entry newest-first, passes.

## Static Stages and Stage 6

One run over the whole repository on `cbbc5db25`, 84 seconds, no file rewritten.

| Command | Exit code | Findings |
|---|---|---|
| `poetry run black --check .` | 0 | 0 (1085 files unchanged) |
| `poetry run ruff check .` | 0 | 0 |
| `poetry run pyright` | 0 | 0 |
| `npm run format:check`, `npm run lint`, `npm run typecheck` (root) | 0 each | 0 |
| `npx prettier --check`, `npm run lint`, `npm run typecheck` (extension) | 0 each | 0 |
| `Invoke-PoshQCFormat`, `Invoke-PoshQCAnalyze` | 0 each | 0 |
| `Invoke-PoshQCLeakScan` | 0 | 0 failures (1015 files, 81 findings, 79 exempt, 2 allowlisted) |
| `python -m scripts.dev_tools.check_quality_tiers` | 0 | 0 (41 entries) |
| `python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | 0 |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

## Unit Selection

Rule: the selection of `sync-check.2027-01-01T08-03.md`; the tests of the #1360 files; every test that names one of the seven shared files; the remediation suites; and the mirrored tests of the production files this branch changes, added so that the coverage reports describe those files.

| Suite | Exit code | Seconds | Result |
|---|---|---|---|
| pester (70 paths) | 0 | 241 | 8232 cases, 0 failures |
| pytest (93 files) | 0 | 20 | 2443 passed |
| jest-extension (51 files) | 0 | 4 | 1437 passed |
| jest (the same 51 files) | 0 | 4 | 1437 passed |

Queue timeouts (exit 75), each run again and not counted as failures: one for pytest and two for jest-extension, 90 seconds each. The holder was a Pester run of another worktree. The run from the first static command to the last suite took 09:04:31 to 09:23:03 UTC.

Coverage reports, all written after `cbbc5db25` and each inside the `selection` window of its run-scope record: `artifacts/pester/powershell-coverage.xml`, `artifacts/python/lcov.info`, `coverage/lcov.info`, and `extensions/drm-harness/coverage/lcov.info`.

## Deviations

- `jest` was run in addition to the three named suites, because the review coverage hook reads `coverage/lcov.info`, which only the root suite writes.
- `jest-extension` ran with `--coverageThreshold={}`. The per-file thresholds of the extension configuration apply to a full run, not to a selection.
- A first pytest attempt named files with shell globs. It ended with exit 75 before any test ran, and the run used literal file names.
- Per-file coverage of the changed files was not extracted; see the refusals below. The per-file figures of the final QA loop stand.

## Hook Refusals

- `PREIMPLEMENTATION_GATE_BLOCKED` (`TARGET_WORKTREE_NOT_DERIVABLE`): a commit command held a shell variable. It was issued again with literal paths, the documented form.
- `TEST_EXECUTION_POLICY_BLOCKED`: a script under `SCRATCH` that launched the suites. The suites were run as direct launcher commands, the documented form.
- `TEST_EXECUTION_POLICY_BLOCKED`: a script under `SCRATCH` that only read coverage reports, reported as a hidden suite launch. The step was dropped and not done another way.
