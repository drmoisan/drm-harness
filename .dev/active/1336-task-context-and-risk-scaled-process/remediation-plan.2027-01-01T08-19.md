# task-context-and-risk-scaled-process - Remediation Plan

- **Issue:** #1336
- **Cycle:** 1, design
- **Work Mode:** full-feature
- **Requirements source:** `remediation-inputs.2027-01-01T08-19.md`, finding F1, plus the two stale route descriptions that its `## Notes Outside This Cycle` allows

`<FEATURE>` is `.dev/active/1336-task-context-and-risk-scaled-process`. `<MEM>` is `extensions/drm-harness/resources/claude-customizations/.claude/agent-memory/orchestrator`. `<SUITE>` is `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1`. `SCRATCH` is `<session scratchpad>/issue-1336/`. Tool routes follow the `execution-environment` skill.

When a hook refuses an action, use the form the refusal documents, or stop the task and report it. Do not use another tool or a script for the refused action.

The `## Do Not Do` section of the inputs file applies to every task.

The size report `<FEATURE>/evidence/other/net-size.*.md` stays as it is. Section 5 of `spec.md` limits it to instruction source text and excludes bundles, tests, the feature folder, and the ledger. The two memory notes are bundle files, and the route descriptions are configuration, so both are outside that scope.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Baseline

- [x] [P0-T1] Capture the static baseline of this cycle in `<FEATURE>/evidence/remediation-baseline/static.<timestamp>.md`
  - Behavior: PowerShell format, analyze, and leak scan, and a Prettier check of the three `orchestration-routing.json` copies. Cite, without running a test suite, the greatest `Phase 0 baseline` artifacts `ci-baseline.pester.*.md`, `ci-baseline.pytest.*.md`, `jest.*.md`, and `jest-extension.*.md` in `<FEATURE>/evidence/baseline/`.
  - Acceptance: the artifact records each command, exit code, and finding count, states that the formatter rewrote no file, and names the four cited artifacts.

### Phase 1 — Correct the Stale Route Statements

- [x] [P1-T1] [expect-fail] Add the rows `RSR-MEMORY-RISK-RULE` and `RSR-ROUTE-DESCRIPTION` to `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1`
  - Context:
    - Edit: `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1` | `$script:TextRow`
    - Match: `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1` | `New-RsrRow`
    - Test: `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1` | `RSR-MEMORY-RISK-RULE`
    - Test: `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1` | `RSR-ROUTE-DESCRIPTION`
  - Behavior: the memory row reads `<MEM>/feedback_small_bug_uses_minor_audit.md` and `<MEM>/MEMORY.md`, requires `## Route Decision and Small Path`, and forbids `1-3 production`. The description row reads the three `orchestration-routing.json` copies (`config/`, `extensions/drm-harness/resources/config/`, and `extensions/drm-harness/resources/claude-customizations/config/`), requires both new sentences of P1-T3, and forbids `inside the applicable language budget` and `outside small-path budget`.
  - Acceptance: a run of the suite fails exactly the two memory rows and the three description rows, and every other test passes; `<FEATURE>/evidence/regression-testing/route-statement-fail.<timestamp>.md` records the run with `ExpectedExitCode:` and the five failing test names.
- [x] [P1-T2] Correct `extensions/drm-harness/resources/claude-customizations/.claude/agent-memory/orchestrator/feedback_small_bug_uses_minor_audit.md` and its line in `extensions/drm-harness/resources/claude-customizations/.claude/agent-memory/orchestrator/MEMORY.md`, and record the disposition
  - Behavior: the description, the first paragraph, and "How to apply" of the note, and the `small-bug-uses-minor-audit` index line, select the small path by the risk rule of `## Route Decision and Small Path` in the `orchestrate` skill and name no file count. The frontmatter `description` names the risk rule without the `##` heading, because an unquoted YAML value reads a space followed by `#` as a comment. The file name, the `name` field, and the statements on `minor-audit`, the `## Acceptance Criteria` section of `issue.md`, and no `spec.md` stay. A new `<FEATURE>/evidence/other/search-dispositions.<timestamp>.md` carries the greatest earlier record with the row of these two notes changed to `updated`.
  - Acceptance: both `RSR-MEMORY-RISK-RULE` rows pass, and the new record has no `documented gap` row for either note.
- [x] [P1-T3] Replace the `description` of `routes.small` and `routes.large` in `config/orchestration-routing.json` and its two bundle copies
  - Context:
    - Edit: `config/orchestration-routing.json` | `routes.small.description`
    - Edit: `config/orchestration-routing.json` | `routes.large.description`
    - Test: `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1` | `RSR-ROUTE-DESCRIPTION`
  - Behavior: `small` reads `Minor-audit path for small work, as selected by the risk rule on Claude Code or by the language budget on Codex.` and `large` reads `Full feature or bug path for work outside the small path, as selected by the risk rule on Claude Code or by the language budget on Codex.` No other value changes.
  - Existing tests: a search of `tests/`, `extensions/drm-harness/test/`, `scripts/`, and `extensions/drm-harness/src/` found no assertion of either old string and no fixed hash of the file. Four tests compare copies and stay unchanged, because all copies change alike: `test_orchestration_routing_config_parity.py`, `test_routing_config_remains_a_shared_resource_outside_codex_bundle`, `keeps the three routing copies byte-identical` in `docs-authoring-roles.Registration.Tests.ps1`, and `pins the bundled routing source byte-identical to the repo-root file` in `claude-config-carriage.test.ts`.
  - Acceptance: all three `RSR-ROUTE-DESCRIPTION` rows pass and the three copies are byte-identical.
- [x] [P1-T4] Refresh `.dev/engineering/process-reductions/0020-risk-scaled-small-path.md` and write its stored patch last, then commit the cycle
  - Context:
    - Edit: `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1` | `RSR-LEDGER-ENTRY`
    - Test: `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1` | `RSR-LEDGER-ENTRY`
  - Behavior: `## Files Changed` gains the two `<MEM>` files and `config/orchestration-routing.json`, each marked `source`, and the two config copies, each marked as a bundle copy of it. The `Required` list of the existing `RSR-LEDGER-ENTRY` row gains the full repository-relative paths of these five files. After the last edit to a listed path, write `patches/0020-risk-scaled-small-path.patch` again as that entry's `## Stored Patch` states, from the commit that `## Files Changed` names. One commit holds the edits of P1-T1 to P1-T4, with `reduction: 0020` in its subject.
  - Acceptance: `git apply -R --check` of the stored patch exits 0, `ProcessReductionChain.Ledger.Tests.ps1` and the `RSR-LEDGER-ENTRY` row pass, and the committed subject contains `reduction: 0020`.
- [ ] [P1-T5] [phase-gate] Run the remediation gate and record it in `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`
  - Behavior: stages 1 to 6 across the repository. The unit stage runs, through the launcher, the union of the tests that read a repository copy of a changed file:
    - Pester, in coverage mode: `<SUITE>`, `docs-authoring-roles.Registration`, `ProcessReductionChain.Ledger`, `ProcessReductionLedger`, `ProcessReductionLedger.Index`, `HarnessGeneration.RepoGate`, `PushDownPrivacy.RepoGate`, `ModelRouting.Parity`, `CodexDeployment.GeneratedFamilies.Parity`, `CodexDiscoveryRouting`, `enforce-model-routing-receipt`, `OrchestratorStateRoutingMatrix`, and `legacy-codex-hook-contracts` (`.Tests.ps1` files under `tests/scripts/`).
    - pytest, under `tests/scripts/dev_tools/`: `test_orchestration_routing_config_parity.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_claude_customizations.py`, `test_push_down_claude_config_carriage.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_codex_model_policy_config_parity.py`, `test_codex_topology_policy_config_parity.py`, `test_codex_discovery_routing.py`, `test_compute_complexity_floor.py`, and `test_resolve_delegation_model.py`.
    - Jest (`jest-extension`), under `extensions/drm-harness/test/lib/`: `validate/orchestrator-state-child-ci`, `-concurrent-review`, `-fast-mode`, `-issue-adoption`, `-issue-adoption-parity`, `-route-decision`, `-routing.promotion-type`, and `-promotion-type-parity`, `validate/codex-discovery-routing`, and `push-down/claude-pack-manifest-completeness`, `push-down/push-down-bundle-manifest-completeness`, `push-down/push-down-harness.real-bundle`, and `push-down/claude-config-carriage` (`.test.ts` files).
  - Acceptance: every stage exits 0 with no failed test and no rewritten file. No production code file changes in this cycle, so the artifact states that no per-file coverage figure applies and the orchestration's final-gate figures stand. A fix to a listed path repeats the patch step of P1-T4.

### Phase 2 — Final Review

- [ ] [P2-T1] Write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` for the cycle
  - Behavior: resolve the templates with `resolve_policy_audit_template_asset` and the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the branch diff from the merge base of `origin/main` and `HEAD`.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item, one row per required result of F1 and one for the route descriptions, the rows **Superseded statements** and **Multi-runtime edge values**, and a row that the stored patch matches the listed files; no FAIL row.

## Requirement Test Inventory

- R-001 | F1 result 1: the note and index line use the risk rule and name no file count | P1-T2 | TEST: RSR-MEMORY-RISK-RULE
- R-002 | F1 result 2: a row reads both files, fails before and passes after | P1-T1 | TEST: RSR-MEMORY-RISK-RULE
- R-003 | F1 result 3: a newly stamped disposition record states both files as updated | P1-T2 | NO-TEST: evidence file in the feature folder, checked by P2-T1
- R-004 | F1 result 4: ledger 0020 lists the files and the patch is written last | P1-T4 | TEST: RSR-LEDGER-ENTRY
- R-005 | Route descriptions are true for Claude and Codex in all three copies | P1-T3 | TEST: RSR-ROUTE-DESCRIPTION

## Pre-Mortem

- Review checklists: the four required results of F1 and the description correction each have an inventory row and a self-review row.
- Coverage: not applicable, because no production code file changes; the test file is outside the coverage denominator.
- Mirror parity: the three routing copies change in P1-T3 and are compared by the new row and three existing tests; the two notes exist only in the bundle; manifests, generated files, and the execution-environment brief are unchanged.
- File size: `<SUITE>` stays far below 500 lines.
- Test isolation: one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest with its normal parallel workers, all through the launcher, each repeated only after a fix.
- CI-only behavior: the rows read tracked files by repository-relative forward-slash paths, so they behave the same on Linux and Windows.
- Evidence: every artifact is written below `<FEATURE>/evidence/` with a stamp read from the clock.

## Write Set

- `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/agent-memory/orchestrator/feedback_small_bug_uses_minor_audit.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/agent-memory/orchestrator/MEMORY.md` (modify)
- `config/orchestration-routing.json` (modify)
- `extensions/drm-harness/resources/config/orchestration-routing.json` (modify)
- `extensions/drm-harness/resources/claude-customizations/config/orchestration-routing.json` (modify)
- `.dev/engineering/process-reductions/0020-risk-scaled-small-path.md` (modify)
- `.dev/engineering/process-reductions/patches/0020-risk-scaled-small-path.patch` (modify)
