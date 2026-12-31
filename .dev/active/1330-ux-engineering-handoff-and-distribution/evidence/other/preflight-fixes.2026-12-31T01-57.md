# Preflight Fixes (Round Two)

Timestamp: 2026-12-31T01-57
Plan: .dev/active/1330-ux-engineering-handoff-and-distribution/plan.2026-12-30T20-19.md

## Fix 1

- Location: [P0-T5]
- Defect class: citation correction
- Change: the parenthetical stated that the four `--cov=` values are the `source` list of `[tool.coverage.run]` in `pyproject.toml`. That list spells the second root `scripts/dev_tools`, and the plan spells it `scripts.dev_tools`. The text now states that `scripts/dev_tools` is written in its dotted form. The arguments and the baseline-to-final comparison are unchanged.

## Fix 2

- Location: [P4-T4]
- Defect class: literal correction that keeps what is asserted
- Change: `promote_potential` builds the issue title as `<prefix>: <feature_name>`, with the prefix `Feature` from `TITLE_PREFIXES` and the feature name from the entry heading after `strip_potential_marker` runs. The bare literal `ux-sample-slice-1` therefore cannot equal the issue title. The task now asserts the issue title `Feature: ux-sample-slice-1` and states that the feature name is `ux-sample-slice-1`. The intent of the assertion is unchanged.

## Fix 3

- Location: [P1-T1]
- Defect class: validator-blind defect (an existing test outside the task's file set asserts the new file)
- Change: `tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1` discovers every `.claude/lib/` module on disk. It asserts module-scope fail-fast error preference, guarded sibling imports, the help-block statement, and the file-size limit. The task text now names that test and adds it to the task check selection. The task's acceptance is unchanged.
