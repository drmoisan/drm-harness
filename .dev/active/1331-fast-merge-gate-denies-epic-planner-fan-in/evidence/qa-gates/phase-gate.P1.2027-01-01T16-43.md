# Remediation phase gate [P1-T6]

Timestamp: 2027-01-01T16-43
Command: sh SCRATCH/issue-1331-repostatic.sh; pwsh -NoProfile -File SCRATCH/issue-1331-r-static.ps1; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <57 files>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <2 files> --cov --cov-branch
EXIT_CODE: 0
Output Summary: every stage passes in one pass on the tree of the [P1-T5] commit. No file was rewritten and nothing was restarted.

- Stage 1 format: PoshQC format, exit 0, no file changed; `black --check .`, exit 0, 1085 files unchanged.
- Stage 2 lint: PoshQC analyze, exit 0, 0 findings; `ruff check .`, exit 0, 0 findings. `Invoke-Formatter` and `Invoke-ScriptAnalyzer` run directly on the 12 changed PowerShell files: 0 changes, 0 findings.
- Stage 3 type check: `pyright`, exit 0, 0 errors, 0 warnings. PowerShell has no type checker.
- Stage 4 architecture boundary: PoshQC leak scan, exit 0, 0 failures in 1028 files.
- Stage 5 unit, Pester in coverage mode: exit 0, 4398 tests, 0 failures, 0 skipped, 57 files: the seven suites of the change and the union of all task selections. Four queue timeouts (exit 75) came before the run.
- Stage 5 unit, pytest: exit 0, 23 passed, first without coverage arguments and then again in coverage mode. No Python file changed in this cycle.
- Stage 6 contract: `Invoke-HarnessGeneration.ps1 -Check`, exit 0, no drift; Codex agent variant generator `--check`, exit 0.
- Stage 7 integration: runs in CI.

Line coverage from the Pester run (threshold 85%):

| File | Covered | Line coverage | Not covered |
|---|---|---|---|
| `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` | 117 of 117 | 100.00% | none |
| `.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` | 117 of 117 | 100.00% | none |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` (unchanged) | 219 of 219 | 100.00% | none |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` (unchanged) | 219 of 219 | 100.00% | none |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | 150 of 152 | 98.68% | 299, 303 |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 189 of 192 | 98.44% | 67, 166, 469 |

No line that this cycle changed is uncovered: the changed gate lines are 357 in the Claude gate and 464 and 466 in the Codex gate.
