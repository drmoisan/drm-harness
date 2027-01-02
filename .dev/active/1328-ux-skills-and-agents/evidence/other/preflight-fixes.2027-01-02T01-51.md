# Preflight Fixes - Issue #1328 (plan version 1.1)

Timestamp: 2027-01-02T01-51
Plan: .dev/active/1328-ux-skills-and-agents/plan.2026-12-30T20-19.md

## Fixes

1. U6 and [P1-T10] | evidence left to the executor | The "class names" of `## Uncovered Paths` were not defined. They are now the `<Class>` values of the case `AC-51 lists <Class> in <Location>` in the #1327 skill contract suite, compared without backticks and case.
2. [P1-T1] | ordering of a cited path | The path test runs in Phase 1, before [P2-T1] creates the hook. The skills name the hook by file name only.
3. [P1-T1], [P1-T10] | signature match with delivered files | Added tokens: `-Profile` (required by `Test-UxGateReadiness` for G3 and G4), `NextAction` of a profile refusal, `Valid` of the record check, and the three module files in the call form (`UxApprovalReceiptLookup.psm1` does not export the functions of `UxApprovalReceipt.psm1`).
4. [P1-T7], [P1-T9] | ambiguous file set | The `ux-*` globs also matched `ux-approve`, which #1327 already lists. The text now names the four new skills.
5. [P2-T1] | rule order | The U3 cases cover `ux-reviewer`, whose write also meets U2. The order U6, U0, U1, U3, U2, U4, U5 is stated.
6. [P2-T1], [P2-T3] | contradictory literal | The dependency-failure prefix lacked the rule form that the spec and the case `starts every deny reason with the rule prefix` require. It is now `UX_AGENT_WRITE_SCOPE_BLOCKED: rule U6 -` in the hook and in `$script:ReasonPrefix`.
7. [P1-T4], [P2-T3] | asserting tests without a disposition | Named the #1327 suites that read the brief; each stays unchanged.
8. [P2-T2], inventory | missing test | Added PF-01 (reviewer write with no target) and PF-02 (U3 for Edit, MultiEdit, NotebookEdit), and the backslash spelling of the absolute store root.

No task, acceptance criterion, or scope changed.
Validation: branch-current Python CLI, subcommand `plan`, exit 0.
