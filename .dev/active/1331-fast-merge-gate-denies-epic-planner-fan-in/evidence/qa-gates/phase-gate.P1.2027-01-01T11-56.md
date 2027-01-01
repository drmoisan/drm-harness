# Phase gate P1 [P1-T2]

Timestamp: 2027-01-01T11-56
Command: inline gate: sh SCRATCH/issue-1331-repostatic.sh, then sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union of the Phase 1 selections>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: stages 1 to 6 pass. The only unit failures are the two expected `INCIDENT-ADMIT` rows of [P1-T1].

- Stage 1 format: `Invoke-PoshQCFormat` across the repository, EXIT_CODE: 0, no file changed (`git status --porcelain` equal before and after); `black --check .`, EXIT_CODE: 0, 1081 files unchanged.
- Stage 2 lint: `Invoke-PoshQCAnalyze` across the repository, EXIT_CODE: 0, 0 findings; `ruff check .`, EXIT_CODE: 0, 0 findings.
- Stage 3 type check: `pyright`, EXIT_CODE: 0, 0 errors, 0 warnings, 0 informations.
- Stage 4 architecture boundary: PoshQC leak scan, EXIT_CODE: 0, 0 failures (1016 files).
- Stage 5 unit: 829 tests, 827 passed, 2 failed, 0 skipped, 237 s, 4 workers. Failures, both expected:
  - `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1`: `INCIDENT-ADMIT admits the canonical fan-in merge of a prepared child (AC-1)`
  - `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1`: `INCIDENT-ADMIT admits the canonical fan-in merge of a prepared child (AC-1)`
- Stage 6 contract: `Invoke-HarnessGeneration.ps1 -Check`, EXIT_CODE: 0, no drift; Codex agent variant generator `--check`, EXIT_CODE: 0.
- Stage 7 integration: runs in CI.
- Union: both gate suites and the seven `enforce-gate-suites.EpicStateIsolation.*` suites.
