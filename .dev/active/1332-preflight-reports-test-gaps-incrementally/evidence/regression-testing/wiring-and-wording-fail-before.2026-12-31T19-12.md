Timestamp: 2026-12-31T19-04
Command: the launcher with `pytest` over test_plan_gate_inventory.py, test_plan_gate_document_docs.py, and test_plan_gate_scratch_docs.py; with `jest-extension --runTestsByPath` over plan-gate-inventory.test.ts; and with `pester -TestPath tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`
EXIT_CODE: 1
Output Summary:
- Expected failure in all three runs. pytest: 10 failed, 131 passed. Jest: 5 failed, 121 passed. Pester: 176 failed, 104 passed. No case outside the new and updated ones fails.

## Cases that fail before the change

pytest:

- `test_plan_gate_inventory.py`: `test_evaluate_plan_gates_reports_g14_without_context`, `test_evaluate_plan_gates_reports_g14_with_context`, `test_g14_findings_follow_document_gates`, `test_cli_rejects_plan_with_g14_finding`
- `test_plan_gate_document_docs.py`: `test_rule_file_states_g11_to_g14_sections`, `test_rule_file_states_g14_undetectable_omissions`, `test_plan_contract_copies_carry_design_level_section`
- `test_plan_gate_scratch_docs.py`: `test_rule_file_documents_g10`, `test_atomic_plan_contract_states_shipped_set_through_g10`, `test_discrimination_docstrings_name_g10`

Jest, `plan-gate-inventory.test.ts`:

- `test_evaluate_plan_gates_reports_g14_without_context`, `test_evaluate_plan_gates_reports_g14_with_context`, `test_g14_findings_follow_document_gates`, `test_validate_artifact_rejects_plan_with_g14_finding`, `declares the jest coverage threshold for plan-gate-inventory.ts`

Pester, `planning-contract-wording.Tests.ps1`, by check and surface:

- `PCW-INV-LIST-FIRST-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-LIST-KINDS-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-COMPARE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-ROUND-ONE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-OWN-IMPLEMENTS-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-OWN-PREREQUISITES-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-OWN-NO-RESHAPE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-OWN-NEW-FILE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-ADD-ROW-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-ADD-TASK-PATH-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-ADD-WRITE-SET-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-CREATE-SECTION-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-ABSENCE-VALID-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-TASK-TEXT-ONLY-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-CORRECT-ROW-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-NO-TASK-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-OTHER-SUBSTANTIVE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-SIZE-LINE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-RUN-VALIDATOR-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-FIX-SCOPE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-FIX-REGIONS-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-GATE-CLAUSE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-SECTION-PLACE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-ONE-ROW-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-ONE-LINE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-ROW-FORMS-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-ID-PREFIX-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-EXISTING-TEST-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-NO-TEST-LIMIT-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-GOVERNS-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-G14-LIMIT-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-OLD-PLANS-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-PHASE0-ONCE-*` (4): CLAUDE, AGENTS, CLAUDE-BUNDLE, AGENTS-BUNDLE
- `PCW-INV-EXEC-LIST-*` (8): CLAUDE-EXEC, CLAUDE-EXEC-BUNDLE, CODEX-EXEC, CODEX-EXEC-BUNDLE, COPILOT-EXEC, COPILOT-CS-EXEC, COPILOT-PS-EXEC, COPILOT-PY-EXEC
- `PCW-INV-EXEC-FIX-SCOPE-*` (8): CLAUDE-EXEC, CLAUDE-EXEC-BUNDLE, CODEX-EXEC, CODEX-EXEC-BUNDLE, COPILOT-EXEC, COPILOT-CS-EXEC, COPILOT-PS-EXEC, COPILOT-PY-EXEC
- `PCW-INV-EXEC-COMPLETION-*` (8): CLAUDE-EXEC, CLAUDE-EXEC-BUNDLE, CODEX-EXEC, CODEX-EXEC-BUNDLE, COPILOT-EXEC, COPILOT-CS-EXEC, COPILOT-PS-EXEC, COPILOT-PY-EXEC
- `PCW-INV-EXEC-ADD-MISSING-*` (8): CLAUDE-EXEC, CLAUDE-EXEC-BUNDLE, CODEX-EXEC, CODEX-EXEC-BUNDLE, COPILOT-EXEC, COPILOT-CS-EXEC, COPILOT-PS-EXEC, COPILOT-PY-EXEC
- `PCW-INV-SKILL-FIX-SCOPE-*` (2): CODEX, CODEX-BUNDLE
- `PCW-INV-SKILL-COMPLETION-*` (2): CODEX, CODEX-BUNDLE
- `PCW-INV-REVIEW-*` (8): CLAUDE, CLAUDE-BUNDLE, CODEX, CODEX-BUNDLE, CODEX-REVIEWER, CODEX-REVIEWER-BUNDLE, COPILOT, COPILOT-BUNDLE

## New cases that pass before the change

- `test_cli_accepts_plan_without_inventory` (pytest) and `test_validate_artifact_accepts_plan_without_inventory` (Jest): a plan without the section must stay valid.
- `PCW-INV-LIST-FALLBACK-*` (4 contract copies): the design check already names the Acceptance Criteria of issue.md as the fallback, and the change keeps that text.
- `PCW-INV-CLEAR-AFTER-FIX-*`, `PCW-INV-FIX-RECORD-*`, and `PCW-INV-ONE-RETURN-*` (4 contract copies each): they assert text that the change must keep.
- `PCW-INV-REVIEW-PARITY-COPILOT`: the source and its bundle are already identical, and the change must keep them so.
