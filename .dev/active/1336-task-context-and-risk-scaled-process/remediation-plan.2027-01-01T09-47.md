# task-context-and-risk-scaled-process - Remediation Plan

- **Issue:** #1336
- **Cycle:** 2, proportionate
- **Work Mode:** full-feature
- **Requirements source:** `remediation-inputs.2027-01-01T09-47.md`, finding CI1

`<FEATURE>` is `.dev/active/1336-task-context-and-risk-scaled-process`. `<HOOK>` is the file name `enforce-batch-budget-route.ps1` in its four copies: `.claude/hooks/`, `.codex/hooks/`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/`. `SCRATCH` is `<session scratchpad>/issue-1336/`. Tool routes follow the `execution-environment` skill.

When a hook refuses an action, use the form the refusal documents, or stop the task and report it. Do not use another tool or a script for the refused action.

The `## Do Not Do` section of the inputs file applies to every task. `Invoke-PoshQCAnalyze` and `Invoke-PoshQCFormat` skip folders whose names start with a dot on Linux, so their results do not cover `<HOOK>`.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Baseline

- [x] [P0-T1] Capture the static baseline of this cycle in `<FEATURE>/evidence/remediation-baseline/static.<timestamp>.md`
  - Behavior: a direct `Invoke-ScriptAnalyzer` run over each of the four `<HOOK>` copies with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`. This record and the failing CI check named in finding CI1 are the fail-before evidence. Cite, without running a test suite, the greatest `ci-baseline.pester.*.md`, `ci-baseline.pytest.*.md`, `jest.*.md`, and `jest-extension.*.md` in `<FEATURE>/evidence/baseline/`.
  - Acceptance: the artifact records the command, its exit code, and 12 findings of `PSUseLiteralInitializerForHashtable`, three per copy, names the CI job of CI1, and names the four cited artifacts.

### Phase 1 — Correct the Analyzer Findings

- [x] [P1-T1] Replace the three hashtable constructions in `Test-BatchBudgetLargePathRoute` of `.claude/hooks/enforce-batch-budget-route.ps1` and its three other copies, after adding the missing name-case rows
  - Context:
    - Edit: `.claude/hooks/enforce-batch-budget-route.ps1` | `Test-BatchBudgetLargePathRoute`
    - Edit: `tests/scripts/claude-hooks/enforce-batch-budget.RouteDecision.Tests.ps1` | `Get-SmallCheckpoint`
    - Edit: `tests/scripts/codex-hooks/codex-batch-budget.RouteDecision.Tests.ps1` | `Get-SmallCheckpoint`
    - Test: `tests/scripts/claude-hooks/enforce-batch-budget.RouteDecision.Tests.ps1` | `BUD-NAME-CASE`
    - Test: `tests/scripts/codex-hooks/codex-batch-budget.RouteDecision.Tests.ps1` | `BUD-NAME-CASE`
  - Behavior: `$members`, `$decision`, and `$signals` become `[System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)`. No suppression and no `@{}` is used. Every route decision stays as it is, including null from a missing key.
  - Rows: both suites already hold case-variant rows for a signal name (`BUD-SIGNALS-INVALID case`), the route value (`BUD-ROUTE-MISMATCH case`), and the selected route (`BUD-SELECTED-CASE`), and missing-key rows for `route_decision` (`BUD-NO-RECORD`), `route` (`BUD-ROUTE-MISMATCH absent`), and a signal (`BUD-SIGNALS-INVALID missing` and `unknown`). The missing rows are added to the `keeps the cap` cases of both suites: `BUD-NAME-CASE record` (the key is spelled `Route_Decision`), `BUD-NAME-CASE route` (`Route`), and `BUD-NAME-CASE signals` (`Signals`, which also leaves the `signals` key missing).
  - Existing tests: every test that reads `<HOOK>` stays unchanged, because behavior does not change.
  - Acceptance: the six new rows pass against the unchanged hooks and again after the edit, both `RouteDecision` suites pass, a direct analyzer run reports 0 findings in the four copies, and the four copies are byte-identical.
- [x] [P1-T2] Write `.dev/engineering/process-reductions/patches/0020-risk-scaled-small-path.patch` again and commit the cycle
  - Behavior: after the last edit to a listed path, write the patch as `## Stored Patch` of `0020-risk-scaled-small-path.md` states, from the commit that its `## Files Changed` names. That list already holds the four copies and both suites. One commit holds the edits of P1-T1 and the patch, with `reduction: 0020` in its subject.
  - Acceptance: `git apply -R --check` of the patch exits 0, `ProcessReductionChain.Ledger.Tests.ps1` passes, and the committed subject contains `reduction: 0020`.
- [x] [P1-T3] [phase-gate] Run the remediation gate and record it in `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`
  - Behavior: stages 1 to 6 across the repository. In addition, a direct `Invoke-ScriptAnalyzer` run and a direct `Invoke-Formatter` comparison (the settings `Invoke-PoshQCFormat` uses, no file written) cover every PowerShell file below a dot folder that `git diff --name-only origin/main...HEAD` lists, with `git status --porcelain` recorded beside it for any uncommitted file. The artifact states that the PoshQC analyze and format stages skip these files on Linux.
  - Unit stage, through the launcher:
    - Pester, in coverage mode: every `*.Tests.ps1` file under `tests/scripts/` that a search for `(python|powershell)-batch-budget|enforce-batch-budget-route` matches, plus `PreToolUseDispatch.Parity`, `risk-scaled-route-contract`, `ProcessReductionChain.Ledger`, `ProcessReductionLedger`, `ProcessReductionLedger.Index`, and `PushDownPrivacy.RepoGate`.
    - pytest, under `tests/scripts/dev_tools/`: `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_customizations.py`, and `test_push_down_pack_manifest_dependency_closure.py`.
    - Jest (`jest-extension`), under `extensions/drm-harness/test/lib/push-down/`: `claude-pack-manifest-completeness`, `push-down-bundle-manifest-completeness`, and `push-down-harness.real-bundle`.
  - Coverage: read from `artifacts/pester/powershell-coverage.xml` the line coverage of each changed `<HOOK>` copy. A copy that the report does not list is recorded as not listed, with the byte-identity result.
  - Acceptance: every stage exits 0 with no failed test and no rewritten file, both direct checks report 0 files with findings or format differences, and each listed copy meets the PowerShell threshold and is not below its figure in the greatest `coverage-comparison.*.md`. A fix to a listed path repeats the patch step of P1-T2.

### Phase 2 — Final Review

- [x] [P2-T1] Write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` for the cycle
  - Behavior: resolve the templates with `resolve_policy_audit_template_asset` and the selectors `template`, `code-review-template`, and `feature-audit-template`. Walk only the rows that the four copies, the two suites, and the patch affect, against the branch diff from the merge base of `origin/main` and `HEAD`.
  - Acceptance: one PASS, FAIL, or N/A row per affected checklist item, rows for the required result of CI1, **Superseded statements**, **Multi-runtime edge values**, and the stored patch; no FAIL row.

## Requirement Test Inventory

- R-001 | CI1: zero analyzer findings in the four copies, without a suppression or `@{}` | P1-T1 | NO-TEST: analyzer result, observed by the direct runs of P0-T1, P1-T1, and P1-T3
- R-002 | CI1: ordinal name comparison and every route decision stay | P1-T1 | TEST: BUD-NAME-CASE
- R-003 | CI1: the four copies stay identical | P1-T1 | TEST: codex-batch-budget-route-parity.Tests.ps1
- R-004 | The gate checks changed PowerShell files below dot folders directly | P1-T3 | NO-TEST: gate evidence, checked by P2-T1
- R-005 | Ledger entry 0020 holds a patch that matches the tree | P1-T2 | TEST: ProcessReductionChain.Ledger.Tests.ps1

## Pre-Mortem

- Review checklists: CI1 has inventory rows, and P2-T1 walks the affected rows.
- Coverage: the per-file figure of each listed `<HOOK>` copy is recorded at the gate; the three changed statements run on the small route that both suites exercise.
- Mirror parity: all four copies change in P1-T1 and are compared for byte identity; manifests, generated files, and the execution-environment brief are unchanged.
- File size: `<HOOK>` and both suites stay far below 500 lines.
- Test isolation: one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest with its normal parallel workers, each repeated only after a fix.
- CI-only behavior: the CI analyzer runs on Windows and reads dot folders, which the Linux PoshQC stages skip; the direct runs cover them.
- Evidence: every artifact is written below `<FEATURE>/evidence/` with a stamp read from the clock.

## Write Set

- `.claude/hooks/enforce-batch-budget-route.ps1` (modify)
- `.codex/hooks/enforce-batch-budget-route.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-batch-budget-route.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-batch-budget-route.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-batch-budget.RouteDecision.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/codex-batch-budget.RouteDecision.Tests.ps1` (modify)
- `.dev/engineering/process-reductions/patches/0020-risk-scaled-small-path.patch` (modify)
