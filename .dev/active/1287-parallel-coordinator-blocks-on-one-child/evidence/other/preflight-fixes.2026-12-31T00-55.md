# Preflight Fixes — Issue #1287

Timestamp: 2026-12-31T00-55
Plan: .dev/active/1287-parallel-coordinator-blocks-on-one-child/plan.2026-12-30T19-33.md
Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan .dev/active/1287-parallel-coordinator-blocks-on-one-child/plan.2026-12-30T19-33.md
EXIT_CODE: 0
Output Summary: plan validation passed after the fixes below (Python CLI and installed MCP validator both pass; 20 canonical tasks, 91 physical lines).

## Fixes (task text and preamble only; no task added, removed, or reordered)

1. Preamble `Existing tests that read the edited files, and their disposition:` | citation completeness | Added four existing tests that read the edited files and were not listed, each with disposition unchanged because unaffected: `tests/scripts/dev_tools/test_orchestrator_state_remediation_docs.py` (asserts `completed_attempts`, `completed_attempts + 1`, and "three completed attempts" in the skill source), `tests/scripts/dev_tools/test_claude_rules_frontmatter.py` (rule `paths:` reach), `tests/scripts/claude-hooks/enforce-parallel-drift-gate.Tests.ps1` (kickoff marker line), and `tests/scripts/claude-hooks/validate-orchestrator-output-resolution.Tests.ps1` (agent SubagentStop registration count). The phase-gate selection rule reads this list, so the four files join the phase-gate unions.
2. [P2-T1] | literal-formatting (wrap-tolerant token quoting) | Quoted the [P1-T1] tokens whose wording differs from the spec rule text, so the subsection carries the asserted literal: "foreground Agent" as plain text (R1), "every non-withdrawn item is terminal" (R2), "regardless of which item produced the event" (R4), "No foreground command waits on a single item" (R6), "does not finish while any item is non-terminal" (R7).
3. [P2-T1] acceptance | unobservable condition reworded | "T10 (skill part)" pass replaced by "T10 fails only on the two AGENT copies", which is the observable state of the single T10 It block after the skill-only edit.
4. [P2-T2] | literal-formatting (asserted token) | Stated that step 3 keeps the literal "90 minutes", a T13 token, so the rewording to a 90-minute bound does not remove it.
5. [P3-T1] | literal-formatting (asserted token) | Named the T10 and T11 literals the agent subsection carries: "does not finish while any item is non-terminal", "wake source", `next_step: event_loop`, and no `await_item_` literal.

## Decision recorded (no fix)

- Python static baseline: not required in Phase 0. The `atomic-plan-contract` Phase 0 rule takes static baselines "for the languages touched", and the plan changes no Python file; the pytest gate runs only because Python contract tests read the edited Markdown. The phase gates already run format, lint, and type check across the repository, which covers Python.
