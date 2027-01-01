Timestamp: 2027-01-01T04-51
Command: the static commands below, then .claude/skills/test-execution-policy/scripts/run-test-suite.sh with pester -TestPath <union>, pytest <union>, and jest-extension <union>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Stage 1 format: PowerShell, 2060 files, 0 with drift; Black, 1081 files unchanged; Prettier, all files formatted. Exit 0 each.
- Stage 2 lint: `Invoke-PoshQCAnalyze -Root .`, no findings; Ruff, 0; ESLint, 0. Exit 0 each.
- Stage 3 type check: Pyright, 0 errors; TypeScript source and test projects, 0 errors. Exit 0 each.
- Stage 4 architecture: `Invoke-PoshQCLeakScan -Root .`, 0 failures, exit 0. The repository defines no other architecture-boundary check.
- Stage 6 contract: `Invoke-HarnessGeneration.ps1 -Check`, no drift, exit 0; Codex variant generator `--check`, exit 0.
- Stage 5 Pester union: exit 1, 49 tests, 32 passed, 17 failed.
- Stage 5 pytest union: exit 0, 88 passed, 0 failed.
- Stage 5 Jest union: exit 0, 105 passed, 0 failed.
- Expected failures, the failing list of [P1-T1], which phase 2 makes pass: T2, T4, T5, T9, T10, T12, T15, T16, T18, T19, T20, T21, T22, T23, T24, T25, T26 of `parallel-coordinator-event-loop-skill-contract.Tests.ps1`. There is no other failure.
- Restart: in the first pass one direct `Invoke-ScriptAnalyzer` call ended with an internal null-reference error and no finding. The gate was run again from stage 1 with the repository entry point `Invoke-PoshQCAnalyze`, which retries that engine error. This record is the clean second pass.
- Working tree: `git status --porcelain` was the same before and after the static stages.

Union and rule (the selections of [P1-T1] to [P1-T3], each a changed test file):

- tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.artifact-type-dispatch.Tests.ps1
- tests/scripts/dev_tools/test_validate_parallel_orchestrator_state.py
- extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-core.test.ts
