# Preflight fixes (Issue #1389)

Timestamp: 2027-01-02T15-18
Plan: .dev/active/1389-remove-old-command-aliases/plan.2027-01-02T10-04.md

- P1-T1, P1-T3, P2-T1 | G15 context block | Added the `Context:` block that the branch validator reported as missing.
- P1-T2 | G15 context block | Added the `Context:` block. The validator does not report this task, because its task line names no code file, but the task changes code.
- P2-T3 | G15 context block | Reworded the task line to start with "Run". The task runs the guard and changes no code. The steps and their order are unchanged.
- P1-T2, P1-T4 | integration lane | Excluded integration-lane files from the local selection. `extension.integration.test.ts` and `extension.collect-commit-context.integration.test.ts` import the test doubles, and the contract allows them in CI only.
- P2-T1, Requirement Test Inventory | missing test | Added the test `readme states the keybindings limit and the settings copy` and row PF-001 for two README requirements of the spec that no test checked.

Validation after the edits: the branch Python validator and the installed MCP validator both pass.
