# Preflight Fixes

Timestamp: 2026-12-31T16-15
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/plan.2026-12-30T20-18.md

Preflight of plan Version 0.5. The entry below is an in-place fix to task text and plan preamble. No task was added, removed, or reordered. The plan was validated after the fix with the installed MCP validator (`artifact_type: "plan"`, result ok) and with the branch-current Python CLI (`plan validation passed`, exit 0).

## Fixes

1. Settled Facts item 5, P6-T7, P6-T11 | changed existing behavior with an asserting test outside the task file set (validator-blind class of the execution-environment brief) | P6-T5 appends `enforce-ux-write-boundary.ps1` to the Claude registry group with matcher `Write|Edit|MultiEdit|NotebookEdit|Bash`, which holds `enforce-docs-role-write-scope.ps1` alone today. Test `registers exactly one PreToolUse write-scope group in <Path>` of `tests/scripts/claude-runtime/docs-authoring-roles.Registration.Tests.ps1` counts that group through the helper `Get-HookGroupCount`, which requires the group to hold exactly one hook, so it returns 0 for both registry copies once P6-T5 lands. The plan named no disposition for this test. Changes made: a disposition bullet in Settled Facts item 5 (update, with the reason; the SubagentStop test of the same file and `owner-directive-pass-down.Registration.Tests.ps1` unchanged because unaffected); the test update added to P6-T7, whose acceptance now reads "the five suites pass"; the file named in the P6-T11 union. The design of P6-T5 and every other acceptance condition are unchanged.

## Substantive defect returned, not fixed

- P7-T8: the acceptance condition "every changed file inside the spec's `## Proposed File Inventory` or `<FEATURE>`" cannot be met, because tasks of this plan edit files that the spec inventory does not name: `tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1`, `tests/scripts/claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1`, `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`, and `tests/scripts/claude-runtime/docs-authoring-roles.Registration.Tests.ps1` (P6-T7), and the Codex bundle `shared.json` pack manifest (P6-T4). The correction changes what is asserted, so it was not made in place.
