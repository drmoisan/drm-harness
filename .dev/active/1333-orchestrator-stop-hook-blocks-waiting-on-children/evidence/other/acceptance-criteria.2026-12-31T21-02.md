# Acceptance criteria (P3-T5)

Timestamp: 2026-12-31T21-02
Command: review of each row of the plan's `## Acceptance Traceability` against the final evidence
EXIT_CODE: 0
Output Summary: AC1 to AC21 are satisfied and checked off in spec.md. AC22 is pending-CI and stays unchecked.

`pester-full` is `evidence/qa-gates/pester-full.2026-12-31T20-40.md`. It records zero failures, so every row it names passed there.

| Criterion | Test or check | Result | Evidence |
|---|---|---|---|
| AC1 | RC-1, RC-11, PH-1, PH-2, PH-16 | pass | `pester-full` |
| AC2 | PH-3 (child absent) | pass | `pester-full` |
| AC3 | RC-6, PH-3 (failed, completed) | pass | `pester-full` |
| AC4 | RC-6, PH-3 (self only) | pass | `pester-full` |
| AC5 | RC-9, RC-12, PH-3 (another parent) | pass | `pester-full` |
| AC6 | RC-6, PH-3 (shell and monitor) | pass | `pester-full` |
| AC7 | RC-2, RC-4 to RC-10, RC-13, PH-3 | pass | `pester-full` |
| AC8 | PH-4 | pass | `pester-full` |
| AC9 | PH-6 | pass | `pester-full` |
| AC10 | PH-7, PH-8, PH-9, PH-13 | pass | `pester-full` |
| AC11 | PH-10 | pass | `pester-full` |
| AC12 | PH-11 | pass | `pester-full` |
| AC13 | PH-12 | pass | `pester-full` |
| AC14 | PH-15 | pass | `pester-full` |
| AC15 | PH-1, PH-14 | pass | `pester-full` |
| AC16 | `hook-dependency-failure.Claude.Tests.ps1`, B1 row for `subagentstop-running-child.ps1` | pass | `pester-full` |
| AC17 | Claude push-down contract tests and the four bundle-reading Jest files; byte comparison of each hook with its bundle copy | pass | `pytest-contracts.2026-12-31T21-02.md`, `jest-contracts.2026-12-31T21-02.md`, `powershell-static.2026-12-31T20-09.md` |
| AC18 | PH-18, `test_brief_copies_are_byte_identical`, `test_execution_environment_fact_is_unchanged_across_copies`, `HarnessGeneration.RepoGate.Tests.ps1`, the three brief-reading Jest files, generator check with no drift | pass | `pester-full`, `pytest-contracts.2026-12-31T21-02.md`, `jest-contracts.2026-12-31T21-02.md`, `powershell-static.2026-12-31T20-09.md` |
| AC19 | PH-17, and a comparison of the header with the code in the self-review | pass | `pester-full` |
| AC20 | Line coverage 99.39%, 97.73%, and 94.44%; no drop | pass | `coverage-comparison.2026-12-31T21-02.md` |
| AC21 | Static stages, full Pester suite, and pytest and Jest contract selections, one pass each with zero failures and no restart; no existing `validate-orchestrator-output*` suite is edited | pass | `powershell-static.2026-12-31T20-09.md`, `pester-full`, `pytest-contracts.2026-12-31T21-02.md`, `jest-contracts.2026-12-31T21-02.md` |
| AC22 | `CI Required Gate` on the pull request head | pending-CI | Owned by the orchestrator; no pull request exists yet |

AC21 covers the stages that run locally. The full pytest and Jest suites and the integration lanes run in CI under AC22, as the plan states.

### Acceptance Criteria Status

- Source: `spec.md`
- Total AC items: 22
- Checked off (delivered): 21
- Remaining (unchecked): 1
- Items remaining: AC22 (CI-dependent): CI is green on the pull request head commit.
