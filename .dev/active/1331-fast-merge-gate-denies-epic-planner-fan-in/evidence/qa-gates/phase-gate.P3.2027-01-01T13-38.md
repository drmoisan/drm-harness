# Phase gate P3 [P3-T4]

Timestamp: 2027-01-01T13-38
Command: inline gate: sh SCRATCH/issue-1331-repostatic.sh, then sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <union>, run-test-suite.sh jest-extension <selection>, and run-test-suite.sh pester -TestPath <union>
EXIT_CODE: 0
Output Summary: every stage passes on the tree of the [P3-T3] commit.

- Stage 1 format: `Invoke-PoshQCFormat` across the repository, EXIT_CODE: 0, no file changed; `black --check .`, EXIT_CODE: 0, 1081 files unchanged.
- Stage 2 lint: `Invoke-PoshQCAnalyze` across the repository, EXIT_CODE: 0, 0 findings; `ruff check .`, EXIT_CODE: 0, 0 findings.
- Stage 3 type check: `pyright`, EXIT_CODE: 0, 0 errors, 0 warnings.
- Stage 4 architecture boundary: PoshQC leak scan, EXIT_CODE: 0, 0 failures (1022 files).
- Stage 5 unit:
  - Pester, EXIT_CODE: 0, 3874 tests, 0 failed, 0 skipped, 139 s: every suite that reads `epic-plan`, `execution-environment`, the harness generator, or the process-reduction ledger.
  - pytest, EXIT_CODE: 0, 162 passed, 0 failed.
  - Jest, EXIT_CODE: 0, 71 suites, 1084 passed, 0 failed, 1 existing skip: every push-down and packaging test and every other test that reads the brief or a `core.json` manifest, including `push-down-integration-brief.test.ts`.
- Stage 6 contract: `Invoke-HarnessGeneration.ps1 -Check`, EXIT_CODE: 0, no drift; Codex agent variant generator `--check`, EXIT_CODE: 0.
- Stage 7 integration: runs in CI. The first Jest selection held `codex-bundle-publish.integration.test.ts`, which the launcher refused as a CI-only lane (`TEST_EXECUTION_POLICY_BLOCKED`). The file was removed from the selection and CI runs it.
- The [P3-T3] commit holds the brief and the 0017 change together and carries `reduction: 0017`.
