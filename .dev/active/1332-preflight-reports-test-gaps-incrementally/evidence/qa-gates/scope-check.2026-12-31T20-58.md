Timestamp: 2026-12-31T20-58
Command: git diff --name-status --no-renames against the merge base of origin/main and HEAD, git status --porcelain, git log --diff-filter=A for the entry 0018 file, and git diff filtered for the six preflight literals
EXIT_CODE: 0
Output Summary:

- 102 files changed since the merge base. Working tree when checked: clean.
- 64 files are in `## Files Changed` of entry 0018: files that the plan names, or their generated or bundled outputs. 34 are under the feature folder, 3 are ledger files, and 1 is the promotion record. No other file changed.
- Files under `.claude/hooks/` or `.codex/hooks/`: 0. MCP tool schema files: 0.
- Preflight literals: no signal or line format is added, removed, or renamed. Each removed line that holds a literal has a replacement that keeps the literal, or its literal is kept in the replacing text. The other added lines are prose, test tokens, and the promotion record.
- Reduction commit subject: `feat: preflight test inventory and plan gate G14, reduction: 0018 (#1332)`. It contains `reduction: 0018`, and its file list holds the entry, the patch, and the index.

## Changed files since the merge base

```text
M	.agents/skills/atomic-executor/SKILL.md
M	.agents/skills/atomic-plan-contract/SKILL.md
M	.claude/agents/atomic-executor.md
M	.claude/agents/feature-review.md
M	.claude/rules/plan-acceptance-gates.md
M	.claude/skills/atomic-plan-contract/SKILL.md
M	.codex/agents/atomic-executor-c1.toml
M	.codex/agents/atomic-executor-c2.toml
M	.codex/agents/atomic-executor-c3-elevated.toml
M	.codex/agents/atomic-executor-c3.toml
M	.codex/agents/atomic-executor-c4.toml
M	.codex/agents/atomic-executor.toml
M	.codex/agents/feature-review.toml
M	.codex/agents/feature-reviewer-c1.toml
M	.codex/agents/feature-reviewer-c2.toml
M	.codex/agents/feature-reviewer-c3-elevated.toml
M	.codex/agents/feature-reviewer-c3.toml
M	.codex/agents/feature-reviewer-c4.toml
M	.codex/agents/feature-reviewer.toml
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/static-powershell.2026-12-31T18-50.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/static-python.2026-12-31T18-50.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/static-typescript.2026-12-31T18-50.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/test-cadence-tier.2026-12-31T16-28.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/tests-jest.2026-12-31T18-51.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/tests-pester.2026-12-31T18-51.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/tests-pytest.2026-12-31T18-51.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P1-T1.2026-12-31T18-52.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P1-T2.2026-12-31T18-53.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P1-T3.2026-12-31T18-54.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P1-T4.2026-12-31T18-55.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P1-T5.2026-12-31T18-56.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P2-T2.2026-12-31T19-12.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P2-T3.2026-12-31T19-15.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P2-T4.2026-12-31T19-18.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P2-T5.2026-12-31T19-21.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P2-T6.2026-12-31T19-27.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/coverage-comparison.2026-12-31T20-57.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-jest.2026-12-31T20-57.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-pester.2026-12-31T20-57.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-pytest.2026-12-31T20-57.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-static-powershell.2026-12-31T20-57.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-static-python.2026-12-31T20-57.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-static-typescript.2026-12-31T20-57.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/phase-gate.P1.2026-12-31T19-04.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/phase-gate.P2.2026-12-31T19-53.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/sync-check.2026-12-31T20-16.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/regression-testing/g14-python-fail-before.2026-12-31T18-52.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/regression-testing/g14-typescript-fail-before.2026-12-31T18-54.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/regression-testing/wiring-and-wording-fail-before.2026-12-31T19-12.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/issue.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/plan.2026-12-31T11-26.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/research/2026-12-31-preflight-test-inventory-research.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/spec.md
A	.dev/engineering/process-reductions/0018-preflight-test-inventory.md
M	.dev/engineering/process-reductions/README.md
A	.dev/engineering/process-reductions/patches/0018-preflight-test-inventory.patch
A	.dev/potential/promoted/2026-12-31-preflight-reports-test-gaps-incrementally.md
M	.github/agents/atomic_executor.agent.md
M	.github/agents/csharp-atomic-executor.agent.md
M	.github/agents/feature-review.agent.md
M	.github/agents/powershell-atomic-executor.agent.md
M	.github/agents/python-atomic-executor.agent.md
M	extensions/drm-harness/jest.config.cjs
M	extensions/drm-harness/resources/claude-customizations/.claude/agents/atomic-executor.md
M	extensions/drm-harness/resources/claude-customizations/.claude/agents/feature-review.md
M	extensions/drm-harness/resources/claude-customizations/.claude/rules/plan-acceptance-gates.md
M	extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md
M	extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-executor/SKILL.md
M	extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c1.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c2.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3-elevated.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c4.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-review.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer-c1.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer-c2.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer-c3-elevated.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer-c3.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer-c4.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer.toml
M	extensions/drm-harness/resources/customizations/.github/agents/atomic_executor.agent.md
M	extensions/drm-harness/resources/customizations/.github/agents/csharp-atomic-executor.agent.md
M	extensions/drm-harness/resources/customizations/.github/agents/feature-review.agent.md
M	extensions/drm-harness/resources/customizations/.github/agents/powershell-atomic-executor.agent.md
M	extensions/drm-harness/resources/customizations/.github/agents/python-atomic-executor.agent.md
M	extensions/drm-harness/src/lib/validate/plan-gate-discrimination.ts
A	extensions/drm-harness/src/lib/validate/plan-gate-inventory.ts
A	extensions/drm-harness/test/lib/validate/plan-gate-inventory-parity.test.ts
A	extensions/drm-harness/test/lib/validate/plan-gate-inventory.test.ts
M	scripts/dev_tools/plan_gate_discrimination.py
A	scripts/dev_tools/plan_gate_inventory.py
M	scripts/harness-generation/sources/agents/atomic-executor.md
M	scripts/harness-generation/sources/agents/feature-review.md
M	scripts/harness-generation/sources/rules/plan-acceptance-gates.json
M	scripts/harness-generation/sources/rules/plan-acceptance-gates.md
M	tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1
M	tests/scripts/dev_tools/test_plan_gate_document_docs.py
A	tests/scripts/dev_tools/test_plan_gate_inventory.py
A	tests/scripts/dev_tools/test_plan_gate_inventory_parity.py
M	tests/scripts/dev_tools/test_plan_gate_scratch_docs.py
```

## Files of the reduction commit

```text
M	.agents/skills/atomic-executor/SKILL.md
M	.agents/skills/atomic-plan-contract/SKILL.md
M	.claude/agents/atomic-executor.md
M	.claude/agents/feature-review.md
M	.claude/rules/plan-acceptance-gates.md
M	.claude/skills/atomic-plan-contract/SKILL.md
M	.codex/agents/atomic-executor-c1.toml
M	.codex/agents/atomic-executor-c2.toml
M	.codex/agents/atomic-executor-c3-elevated.toml
M	.codex/agents/atomic-executor-c3.toml
M	.codex/agents/atomic-executor-c4.toml
M	.codex/agents/atomic-executor.toml
M	.codex/agents/feature-review.toml
M	.codex/agents/feature-reviewer-c1.toml
M	.codex/agents/feature-reviewer-c2.toml
M	.codex/agents/feature-reviewer-c3-elevated.toml
M	.codex/agents/feature-reviewer-c3.toml
M	.codex/agents/feature-reviewer-c4.toml
M	.codex/agents/feature-reviewer.toml
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P2-T2.2026-12-31T19-12.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P2-T3.2026-12-31T19-15.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P2-T4.2026-12-31T19-18.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P2-T5.2026-12-31T19-21.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/other/task-check.P2-T6.2026-12-31T19-27.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/phase-gate.P2.2026-12-31T19-53.md
A	.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/regression-testing/wiring-and-wording-fail-before.2026-12-31T19-12.md
M	.dev/active/1332-preflight-reports-test-gaps-incrementally/plan.2026-12-31T11-26.md
A	.dev/engineering/process-reductions/0018-preflight-test-inventory.md
M	.dev/engineering/process-reductions/README.md
A	.dev/engineering/process-reductions/patches/0018-preflight-test-inventory.patch
M	.github/agents/atomic_executor.agent.md
M	.github/agents/csharp-atomic-executor.agent.md
M	.github/agents/feature-review.agent.md
M	.github/agents/powershell-atomic-executor.agent.md
M	.github/agents/python-atomic-executor.agent.md
M	extensions/drm-harness/jest.config.cjs
M	extensions/drm-harness/resources/claude-customizations/.claude/agents/atomic-executor.md
M	extensions/drm-harness/resources/claude-customizations/.claude/agents/feature-review.md
M	extensions/drm-harness/resources/claude-customizations/.claude/rules/plan-acceptance-gates.md
M	extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md
M	extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-executor/SKILL.md
M	extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c1.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c2.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3-elevated.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c4.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-review.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer-c1.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer-c2.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer-c3-elevated.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer-c3.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer-c4.toml
M	extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/feature-reviewer.toml
M	extensions/drm-harness/resources/customizations/.github/agents/atomic_executor.agent.md
M	extensions/drm-harness/resources/customizations/.github/agents/csharp-atomic-executor.agent.md
M	extensions/drm-harness/resources/customizations/.github/agents/feature-review.agent.md
M	extensions/drm-harness/resources/customizations/.github/agents/powershell-atomic-executor.agent.md
M	extensions/drm-harness/resources/customizations/.github/agents/python-atomic-executor.agent.md
M	extensions/drm-harness/src/lib/validate/plan-gate-discrimination.ts
M	extensions/drm-harness/test/lib/validate/plan-gate-inventory.test.ts
M	scripts/dev_tools/plan_gate_discrimination.py
M	scripts/harness-generation/sources/agents/atomic-executor.md
M	scripts/harness-generation/sources/agents/feature-review.md
M	scripts/harness-generation/sources/rules/plan-acceptance-gates.json
M	scripts/harness-generation/sources/rules/plan-acceptance-gates.md
M	tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1
M	tests/scripts/dev_tools/test_plan_gate_document_docs.py
M	tests/scripts/dev_tools/test_plan_gate_inventory.py
M	tests/scripts/dev_tools/test_plan_gate_scratch_docs.py
```

## Changed lines that hold a preflight literal

The stored patch repeats these lines and is left out. Each line is followed by the files that hold it.

````text
-3. Fix trivial defects in place in task text only (never add, remove, or reorder tasks), record each fix in `<FEATURE>/evidence/other/preflight-fixes.<timestamp>.md`, and report it as a `PREFLIGHT-FIX:` line with a `preflight-fix-record:` path.
````

- `.agents/skills/atomic-executor/SKILL.md`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-executor/SKILL.md`

````text
+3. Fix trivial defects in place in task text and the test inventory only (never add, remove, or reorder tasks), record each fix in `<FEATURE>/evidence/other/preflight-fixes.<timestamp>.md`, and report it as a `PREFLIGHT-FIX:` line with a `preflight-fix-record:` path.
````

- `.agents/skills/atomic-executor/SKILL.md`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-executor/SKILL.md`

````text
-- **Run the design check.** Within the same single pass, with no new delegation and no new artifact, the preflight executor reads the feature's spec.md (or the Acceptance Criteria of issue.md when the folder has no spec.md) and, for each rule, parameter, and boundary it states, names the task that implements it and the test that would fail if the rule were broken. A rule, parameter, or boundary with no implementing task, or with no test that would fail if it were broken, is a substantive defect and is returned as a `PREFLIGHT-DEFECT:` line; it extends the substantive class that already holds an acceptance criterion with no implementing task. The pass records nothing beyond those lines.
````

- `.agents/skills/atomic-plan-contract/SKILL.md`
- `.claude/skills/atomic-plan-contract/SKILL.md`
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md`

````text
+	- **Compare.** The executor compares that list with the inventory and the task text, names for each requirement the task that implements it and the test that would fail if the rule were broken, and settles every difference in round one, either in place or as a `PREFLIGHT-DEFECT:` line.
````

- `.agents/skills/atomic-plan-contract/SKILL.md`
- `.claude/skills/atomic-plan-contract/SKILL.md`
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md`

````text
+	- **Missing test.** When an existing task can own a missing test, add a `PF-` row to `## Requirement Test Inventory` and report `PREFLIGHT-FIX:`; add the test file path to that task's text when the plan does not name it, and to `## Write Set` when the plan has that section. When the plan has no inventory section, create it only if a test is missing, with only the missing rows. The absence of the section is not a defect. When a test is named only in task text and the section exists, add the row in place.
````

- `.agents/skills/atomic-plan-contract/SKILL.md`
- `.claude/skills/atomic-plan-contract/SKILL.md`
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md`

````text
-- Fix trivial defects in place, in task text only; never add, remove, or reorder tasks. Report each fix as `PREFLIGHT-FIX: <task id or heading> | <defect class> | <change made>` and name the fix record as `preflight-fix-record: <path>`.
````

- `.codex/agents/atomic-executor-c1.toml`
- `.codex/agents/atomic-executor-c2.toml`
- `.codex/agents/atomic-executor-c3-elevated.toml`
- `.codex/agents/atomic-executor-c3.toml`
- `.codex/agents/atomic-executor-c4.toml`
- `.codex/agents/atomic-executor.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c1.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c2.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3-elevated.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c4.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml`
- `scripts/harness-generation/sources/agents/atomic-executor.md`

````text
+- Fix trivial defects in place, in task text and the test inventory only; never add, remove, or reorder tasks. Report each fix as `PREFLIGHT-FIX: <task id or heading> | <defect class> | <change made>` and name the fix record as `preflight-fix-record: <path>`.
````

- `.codex/agents/atomic-executor-c1.toml`
- `.codex/agents/atomic-executor-c2.toml`
- `.codex/agents/atomic-executor-c3-elevated.toml`
- `.codex/agents/atomic-executor-c3.toml`
- `.codex/agents/atomic-executor-c4.toml`
- `.codex/agents/atomic-executor.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c1.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c2.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3-elevated.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c4.toml`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml`
- `scripts/harness-generation/sources/agents/atomic-executor.md`

````text
+Moves one defect class of single-pass preflight. A missing test that an existing plan task can own moves from "returned to the planner" to "fixed in place": the preflight executor adds a `PF-` row to `## Requirement Test Inventory` and reports it as `PREFLIGHT-FIX:`. A requirement with no implementing task, and a test that no existing task can own, are still returned as `PREFLIGHT-DEFECT:`. In the same change, preflight lists every testable requirement before it reads the plan's inventory, new plans carry the inventory, validator rule G14 checks its rows, the executor confirms every named test before completion, and feature review verifies every row as a Blocking check. The two short-path Phase 0 paragraphs that `## Non-Overridable Evidence Path Clause` repeated are removed there and stay in `## Phase 0 Requirements`. The `Merge commit:` line carries the issue number as a stand-in until the orchestrator writes the pull request number.
````

- `.dev/engineering/process-reductions/0018-preflight-test-inventory.md`

````text
+2. Run preflight round one; it returns `PREFLIGHT: REVISIONS REQUIRED` with a set of missing-test defects.
````

- `.dev/potential/promoted/2026-12-31-preflight-reports-test-gaps-incrementally.md`

````text
+Preflight round one enumerates every spec rule, field, and error code, maps each to a named test row, and reports every unmapped item as a `PREFLIGHT-DEFECT:` line in that single round. After one revision that fixes the full list, round two returns `PREFLIGHT: ALL CLEAR` unless the revision itself introduced a defect.
````

- `.dev/potential/promoted/2026-12-31-preflight-reports-test-gaps-incrementally.md`

````text
+- Snippet: `PREFLIGHT: REVISIONS REQUIRED` after each revision, with a new `PREFLIGHT-DEFECT:` set each time; preparation then halts with `blocked_reason: validator_failed`.
````

- `.dev/potential/promoted/2026-12-31-preflight-reports-test-gaps-incrementally.md`

````text
+- [ ] Integration scenario to retest: re-run preparation of #1298 or #1328 from their recorded plans and confirm that one revision reaches `PREFLIGHT: ALL CLEAR`.
````

- `.dev/potential/promoted/2026-12-31-preflight-reports-test-gaps-incrementally.md`

````text
+        'ROUND-ONE'         = 'settles every difference in round one, either in place or as a `PREFLIGHT-DEFECT:` line'
````

- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`

````text
+        'ADD-ROW'           = 'add a `PF-` row to `## Requirement Test Inventory` and report `PREFLIGHT-FIX:`'
````

- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`

````text
+        'CLEAR-AFTER-FIX'   = '`PREFLIGHT: ALL CLEAR` may follow in-place fixes'
````

- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`
