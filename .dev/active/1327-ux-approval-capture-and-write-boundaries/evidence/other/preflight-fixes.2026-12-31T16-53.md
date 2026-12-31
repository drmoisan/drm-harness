# Preflight Fixes

Timestamp: 2026-12-31T16-53
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/plan.2026-12-30T20-18.md (Version 0.7)

## Fix 1

- Task: P1-T1
- Defect class: wording (trivial; the asserted value is unchanged)
- Defect: the last sentence of the task stated that a QT008 line for a folder this plan does not create "is recorded ... and is not corrected by this task", next to an acceptance condition that requires `scripts.dev_tools.check_quality_tiers` to exit 0 and print a line starting `quality-tiers: OK`. `main` of `scripts/dev_tools/check_quality_tiers.py` returns 1 and prints no OK line when any QT error is reported, so the sentence could be read as tolerating a state in which the acceptance condition cannot hold.
- Change made: the sentence now states that the check exits 1 for any QT line, that a QT008 line for a folder this plan does not create leaves the acceptance unmet, that the line is recorded in the task-check evidence with the folder name, that the task adds no entry for that folder, and that the missing upstream entry is reported as the cause. The acceptance condition (exit 0, the `quality-tiers: OK` line, no QT007 or QT008 line for `.claude/lib/ux-approval`) is unchanged.
- Basis read from the tree:
  - `main` of `scripts/dev_tools/check_quality_tiers.py`: any error returns 1; the OK line is printed only with no error.
  - A module-form run against this worktree exited 0 with `quality-tiers: OK (41 entries, 41 discovered projects)`; `.claude/lib/ux-workflow` is absent, so no QT008 line exists for it today.
  - The upstream spec of issue #1326 (`## Proposed File Inventory` and its acceptance criteria) assigns the `quality-tiers.yml` entry for `.claude/lib/ux-workflow` to that child, so the state in which P1-T1 runs (after P0-T7 confirms the upstream library) holds that entry.
- Self-check: the new sentence cites no line number and no commit identifier, quotes only asserted literals and names, and uses neutral wording.

## Validation after the fix

- MCP `validate_orchestration_artifacts` (artifact_type plan): ok before the fix.
- Python CLI `scripts.dev_tools.validate_orchestration_artifacts plan`: re-run after the fix; result recorded in the preflight return.
