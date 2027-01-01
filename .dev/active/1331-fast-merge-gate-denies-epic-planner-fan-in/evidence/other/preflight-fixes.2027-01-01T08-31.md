# Preflight Fixes (issue #1331)

Timestamp: 2027-01-01T08-31
Plan: .dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/plan.2027-01-01T03-07.md
Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan .dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/plan.2027-01-01T03-07.md
EXIT_CODE: 0
Output Summary: plan validation passed after the fixes. No task was added, removed, or reordered.

- Commit rule, [P2-T7], [P3-T4]: wording of the commit condition. Each task is committed on its own, so the phase-gate commit cannot hold all changes of the phase; the 0017 rule now applies to each task commit that edits a recorded region.
- [P2-T2]: states the 500-line bound that session-root-reads-850.Constraints.Tests.ps1 pins on the Claude gate, which holds exactly 500 lines today, how the added dot-source line is offset, and the disposition of that suite and of legacy-codex-hook-contracts.Tests.ps1.
- [P2-T2]: corrected the reason why the existing direct-leg gate rows are unaffected.
- [P3-T1]: added the other existing suites that read the epic-plan skill, and excluded the promoted intake record from the working-tree check.
- [P4-T6]: AC-27 stays unchecked as pending CI when the baseline is a CI baseline, as the acceptance-criteria-tracking skill requires.
- Requirement Test Inventory R-001: the row is created by [P2-T3]; the task list now names it.
- Requirement Test Inventory PF-001 to PF-019: added missing tests, each owned by an existing task.
- Write Set: added the promoted intake record, which the branch creates.
- Size Justification: corrected the line-count wording.
