# Preflight Fixes, Round Two — #1336

Timestamp: 2027-01-01T04-28
Plan: .dev/active/1336-task-context-and-risk-scaled-process/plan.2026-12-31T22-50.md

Each entry changes task text or an inventory row. No task was added, removed, or reordered, and the write set is unchanged.

- PREFLIGHT-FIX: P3-T1 | unnamed existing tests | named the two `hook-dependency-failure` suites, which assert the deny codes of the edited hooks and stay unchanged
- PREFLIGHT-FIX: P4-T2 | incomplete section content | stated that the planner keeps its OB-5 return of `plan-path` and the `PREFLIGHT:` signal, and that this signal is not executor clearance
- PREFLIGHT-FIX: P4-T4 | stale text not named | named the sentence of `## Change Budget Routing` that makes the file estimate the first action
- PREFLIGHT-FIX: P4-T5 | stale text not named | stated that the separate preflight and Phase-0-only bullets of each Claude router become one bullet
- PREFLIGHT-FIX: R-073 | wrong task list | added P4-T5, which states the combined run in the promotion skill and the routers
- PREFLIGHT-FIX: P4-T7 | missing dispositions | added the `orchestrator` description and the `atomic-planner` preflight sentence, each still correct, with the reason
- PREFLIGHT-FIX: P4-T9 | ambiguous exclusion | stated that the two bundle-only legacy C# files are excluded as bundle files

Validation after the last edit: `poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan` exited 0 with "plan validation passed".
