# Preflight fixes: remediation cycle 2

Timestamp: 2027-01-01T13-20
Plan: .dev/active/1329-ux-visual-evidence-and-design-tools/remediation-plan.2027-01-01T13-13.md
Command: `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>`
EXIT_CODE: 0
Output Summary: the plan passes before and after the fixes. No task was added, removed, or reordered.
Signal: PREFLIGHT: ALL CLEAR

1. [P1-T3] | missing test and rule, added by the delegation | M7: `failed` refuses an observation that shows no outcome of a call. Changed: the comparison table, the case list, the code table, the kept-behavior list, the task text, and the rows PF-001 and PF-002. `spec.md` and the existing tests do not contradict the rule: every accepted `failed` case of the suites has `ok: false`.
2. [P1-T1] | missing test | The read-back form of `resume` with `board_id` `[]` (F4 item 2 names both forms); row PF-003.
3. Rules for Every Task | commit rule replaced by the delegation | Each task is committed after its task check; no push and no checkpoint edit.
