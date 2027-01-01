# 2026-12-10-owner-directive-ledger-no-recovery-for-malformed-line (Plan)

- **Issue:** #1291
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01T01-01
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-bug (acceptance source: `spec.md`, 21 criteria AC-1 to AC-21 in list order)
- **Supersedes:** `plan.2026-12-30T19-34.md` in the same folder, which stays unchanged as history and is not executed.

**Fail-closed evidence rule:** If any required baseline, QA, or coverage artifact is missing, the audit verdict must be BLOCKED or INCOMPLETE, never PASS.

**Evidence accounting rule:** Each evidence-producing task names its artifact. Do not mark evidence-backed work complete without the artifact.

**Runtime tier rule:** Runtime tiers: pester=CURRENT pytest=CURRENT (evidence: the file in `evidence/baseline/` whose name starts with test-cadence-tier). Both suites follow the CURRENT cadence of `### Runtime Tiers` in the `atomic-plan-contract` skill.

**Process-reduction ledger:** No entry is added. The change corrects a stop-hook block that is false and cannot be repaired within the append-only rule. It removes no evidence, plan task, gate, or review step that verifies anything: coverage gaps, conflicts, and checkpoint errors still block, and every ledger error is still reported. [P4-T5] records this decision.

## Conventions

- `FEATURE` is `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line`. Evidence goes to `FEATURE/evidence/<kind>/<name>.<timestamp>.md`, stamped from the UTC clock at write time, with `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`. A consumed artifact is the lexicographically greatest match of its name.
- `SCRATCH` is `<session scratchpad>/issue-1291/`; evidence records the token `SCRATCH`, never a host path.
- Tool routes, launchers, command-text restrictions, and CI shape are owned by the `execution-environment` and `test-execution-policy` skills. Pester counts come from `artifacts/pester/pester-junit.xml` and per-file coverage from `artifacts/pester/powershell-coverage.xml`; a failing run writes no merged JUnit file, so its results are read from `artifacts/pester/parallel/shard-<i>/`.
- `HOOK` is `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`. `HOOK-BUNDLE` is `extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`.
- `PASS-DOWN-TESTS` is `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`. `NEW-TESTS` is the new file `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1`; a new file keeps `PASS-DOWN-TESTS` below the 500-line guidance tier. `WORDING-TESTS` is the new file `tests/scripts/claude-runtime/owner-directive-ledger-warning-wording.Tests.ps1`.
- Pinned warning (asserted value): `OWNER_DIRECTIVE_LEDGER_INVALID: <ledger errors joined by '; '>; the listed ledger lines are never selected and are ignored.` It carries no `OWNER_DIRECTIVE_BLOCKED:` prefix, and each error keeps its `item-ledger: ` or `parent-ledger: ` prefix.
- Each task check writes `FEATURE/evidence/other/task-check.P<N>-T<M>.<timestamp>.md` as `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill states.

## Write Set

- `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` (modify)
- `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1` (create)
- `tests/scripts/claude-runtime/owner-directive-ledger-warning-wording.Tests.ps1` (create)
- `.agents/skills/owner-directives/SKILL.md` (modify)
- `.claude/skills/owner-directives/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/owner-directives/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/owner-directives/SKILL.md` (modify)
- `scripts/harness-generation/sources/rules/orchestrator-state.md` (modify)
- `.claude/rules/orchestrator-state.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/rules/orchestrator-state.md` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
- `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/**` (modify)

## Pre-Mortem

- Review checklists: a reviewer may flag the repeated warning or the token that still reads `INVALID`; the spec accepts both, [P3-T1] states the recovery procedure, and [P4-T5] walks the three review templates against the branch diff.
- Coverage: the writer and both replaced branches could stay unexercised; [P1-T1] names tests for the item branch, the parent branch, and the writer, and [P4-T4] judges the figure by the baseline source that [P0-T2] recorded.
- Mirror parity: the hook pair, four owner-directives copies, two rule copies with their source, and four brief copies can drift; [P2-T3] copies the hook, [P3-T4] runs the generator and copies the two Codex bundle files that the generator does not write, and `WORDING-TESTS` reads every copy. [P3-T3] is the brief-update task that the brief's maintenance rule requires.
- File size: the hook and test files could pass the 500-line guidance tier; the hook gains one small function and loses two returns, new tests go to new files, and [P4-T1] records line counts and the `FileSizePolicy.RepoGate` result.
- Test isolation: a parity stub could hide a missing production function, and the writer could reach real stderr; [P2-T1] removes the stub, all ledger text is in memory, the writer is either mocked or given a `StringWriter`, and [P4-T1] runs the leak scan.
- CI-only behavior: the Linux hook-suite job is case-sensitive, so paths use `Join-Path` and `/synthetic-worktrees/` keys; isolated subagents run the default branch's hooks, so no acceptance depends on a live stop, and the CI baseline can be unavailable, so [P0-T2] states the approved fallback.
- Evidence: a CI baseline compared with a local run would mix platforms; [P4-T4] compares a drop locally only against a local baseline, and every final test artifact carries the Runtime Tiers fields.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Capture the static baseline: formatter check without rewrite and PSScriptAnalyzer for `HOOK`, `HOOK-BUNDLE`, and `PASS-DOWN-TESTS`, and `scripts/harness-generation/Invoke-HarnessGeneration.ps1` in `-Check` mode. Python is unchanged, so its static baseline records `N/A - no Python file in the change`. Acceptance: `FEATURE/evidence/baseline/static-baseline.<timestamp>.md` records each command, exit code, finding count per file, and the drift count with any drifted path.
- [x] [P0-T2] Record the `Phase 0 baseline` of the `pester` and `pytest` suites with the `baseline` command of `.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`, in evidence format. Both branches below are approved, and each suite takes the branch the command reports for it:
  - `ci-merge-base`: that evidence is the baseline of the suite; no local full run is made.
  - `local-fallback` (exit 3): run the suite once locally as a full run with coverage, and record the reason code the command printed (for example `BASELINE_NO_GREEN_RUN` or `CI_BASELINE_UNAVAILABLE`).
  Acceptance (AC-20, baseline part): one `FEATURE/evidence/baseline/ci-baseline.<suite>.<timestamp>.md` per suite records the source, the reason code or `none`, pass and fail counts, failing test names, repo-wide coverage, elapsed seconds, and, for `pester`, the line coverage of `HOOK`. The `baseline` command prints no duration, so a CI baseline records as elapsed seconds the seconds of the suite in the tier evidence file and names that file. This file is the Phase 0 baseline that AC-20 names, under either branch. A CI baseline that omits the figure for `HOOK` records that fact, and `pester` takes the local branch.

### Phase 1 — Regression Tests (fail before)

- [x] [P1-T1] [expect-fail] Create `NEW-TESTS` (`tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1`) against the unchanged `HOOK`. Reuse the module imports, `/synthetic-worktrees/` fixtures, `Get-CheckpointFileContent` seam, and `AfterAll` probe reset of `PASS-DOWN-TESTS`, with helpers in `BeforeAll` script scope. Declare a stub `Write-OrchestratorOutputOwnerPassDownWarning` (`[string] $Message`, `[System.IO.TextWriter] $Writer`) before `HOOK` is dot-sourced so that it can be mocked in both trees.
  Decision tests, with the writer mocked to record `$Message` (each is an expected failure):
  - `allows the issue repro item stop and warns about ledger lines #1 and #2`: ids `OD-PDF-1`, `OD-PDF-2`, `OD-1`, `OD-2`; the decision is `$null`, one warning names both lines, and the ledger and the clock are each read once.
  - `blocks an item checkpoint lacking OD-1 with OWNER_DIRECTIVE_RELAY_MISSING after writing the warning`.
  - `allows the <Kind> parent with an invalid ledger line when every running child holds the valid entry` and `blocks the <Kind> parent with an invalid ledger line when a running child lacks the valid entry`, each for `epic` and `parallel`; the warning names `parent-ledger: Ledger line #1`.
  - `warns about a ledger line that is not a JSON object and allows the stop`.
  - `warns about a corrected line that reuses an invalid line's id as a B4 duplicate`: both lines are named and nothing is selected.
  - `warns about a ledger line that fails <Rule> and allows the stop`, for B2, B3, B5, B6, B7, and B8, each row with one violating line and the rule's message fragment.
  - `warns and allows when every <Source> line is invalid and no other source holds an entry`, for `item-ledger` and `parent-ledger`.
  - `reports an invalid parent ledger line of a linked item through the item decision`: the warning holds `parent-ledger: Ledger line #1`.
  - `keeps the item-ledger and parent-ledger prefixes in one warning`.
  - `still blocks a conflict between sources when the ledger also holds an invalid line`: `OWNER_DIRECTIVE_RELAY_MISSING` plus one warning.
  - `formats the warning as the pinned OWNER_DIRECTIVE_LEDGER_INVALID line`: `-BeExactly` on the full text for two errors, with no `OWNER_DIRECTIVE_BLOCKED:`.
  Writer and help tests, in a second `Describe` without the mock (each is an expected failure):
  - `writes the message as one line to a supplied StringWriter`: text equals the message plus `[System.Environment]::NewLine`.
  - `declares [Console]::Error as the default Writer`: parse the `HOOK` file and read the parameter default, without invoking the function.
  - `describes an invalid ledger line as a non-blocking warning in the file help`: the header names the warning and does not hold `OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID`.
  - `names only OWNER_DIRECTIVE_RELAY_MISSING in the Code parameter help`.
  Guard tests that pass before and after the fix:
  - `writes no warning for a valid-only ledger (<Case>)`, for item allow, item block, parent allow, and parent block, each asserting the decision the existing suite asserts.
  - `does not route <Source> errors to the ledger warning`, for `item-checkpoint` and `parent-checkpoint`.
  - `adds no Import-Module command to the hook sibling`.
  Acceptance (AC-11, fail-before part): `FEATURE/evidence/regression-testing/fail-before.<timestamp>.md` records the command, exit code 1, `ExpectedExitCode: 1`, and every test result; each expected failure fails, each guard test passes, and the repro test fails because the decision message begins `OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID:`.
- [x] [P1-T2] [phase-gate] Run the phase gate per `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill. It has expected failures, so it runs inline. The Pester union is `NEW-TESTS`; pytest records "no selected tests". Acceptance: the only failures are the expected failures of [P1-T1], and `FEATURE/evidence/qa-gates/phase-gate.P1.<timestamp>.md` lists them by name with the union and the rule that produced it.

### Phase 2 — Minimal Fix

- [x] [P2-T1] Fix `HOOK` (`.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`) and remove the stub from `NEW-TESTS`, so that a missing production function fails the tests. In `HOOK`:
  - Add `Write-OrchestratorOutputOwnerPassDownWarning` with a mandatory `[string] $Message` and an optional `[System.IO.TextWriter] $Writer = [Console]::Error`; it calls `$Writer.WriteLine($Message)`, as `Write-OrchestratorOutputAllowNote` does.
  - In `Get-OrchestratorOutputOwnerPassDownItemDecision` and `Get-OrchestratorOutputOwnerPassDownParentDecision`, replace the ledger-invalid block return with one writer call that carries the pinned warning, then continue to the existing coverage check.
  - Correct the file `.DESCRIPTION` sentence and the `.PARAMETER Code` help of `New-OrchestratorOutputOwnerPassDownBlock`.
  `Get-OrchestratorOutputOwnerPassDownLedgerError`, the entry hook, the PreToolUse hook, and the `.claude/lib/orchestrator-state/` modules are unchanged. Acceptance (AC-1 to AC-8, AC-12): every test of `NEW-TESTS` passes without the stub. The task check lists the three tests that [P2-T2] updates as its only failures.
- [x] [P2-T2] Update `PASS-DOWN-TESTS` (`tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`), because three tests assert the block that [P2-T1] removes. Mock the writer inside `Register-PassDownStopSeam`, rename the three tests as follows, and assert a `$null` decision plus the warning text in each:
  - `reports an invalid parent ledger line as OWNER_DIRECTIVE_LEDGER_INVALID` becomes `warns about an invalid parent ledger line without blocking`.
  - `reports an invalid item ledger line as OWNER_DIRECTIVE_LEDGER_INVALID` becomes `warns about an invalid item ledger line without blocking`.
  - `reports a non-ASCII ledger line with a mismatched digest as OWNER_DIRECTIVE_LEDGER_INVALID` becomes `warns about a non-ASCII ledger line with a mismatched digest without blocking`.
  Other suites that name `HOOK` or its symbols are unchanged because they assert no ledger-invalid block; [P2-T4] lists and runs them:
  - `validate-orchestrator-output.PauseAndHalt.Tests.ps1`: PH-12 mocks the pass-down decision with `OWNER_DIRECTIVE_RELAY_MISSING`, and PH-18 reads another brief bullet.
  - `hook-import-failure-exemptions.FailClosed.Tests.ps1` asserts load failures, `interrupted-child-scenario.Tests.ps1` calls only the child seam, and `owner-directive-pass-down.Registration.Tests.ps1` reads the `core.json` listing.
  Acceptance (AC-11): the file passes, no test in `tests/scripts/claude-hooks/` asserts the removed block, and the file stays at or below 500 lines.
- [x] [P2-T3] Copy `HOOK` to `HOOK-BUNDLE` byte-identically. Acceptance (AC-13): the SHA-256 digests are equal and `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` passes in the task check.
- [x] [P2-T4] [phase-gate] Run the phase gate per `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill, concurrently where that section allows it. The pytest union is `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`. The Pester union is:
  - In `tests/scripts/claude-hooks/`: `NEW-TESTS`, `PASS-DOWN-TESTS`, every `validate-orchestrator-output*.Tests.ps1` file, `interrupted-child-scenario.Tests.ps1`, `hook-import-failure-exemptions.FailClosed.Tests.ps1`, `enforce-owner-directive-pass-down.Tests.ps1`, `enforce-owner-directive-pass-down.NonAscii.Tests.ps1`, and `owner-directive-pass-down-target.Tests.ps1`.
  - In `tests/scripts/claude-runtime/`: `owner-directive-pass-down.Registration.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `enforcement-hooks-checkpoint-path-explicit.Tests.ps1`.
  - In `tests/scripts/claude-lib/orchestrator-state/`: every `OrchestratorStateOwnerDirective*.Tests.ps1` file.
  Acceptance (AC-9, AC-10, AC-18): every selected test passes; the diff from the merge base of `origin/main` and `HEAD`, read with `git status --porcelain`, shows no change to `.claude/hooks/enforce-owner-directive-pass-down.ps1`, to any `.claude/lib/orchestrator-state/` module, or to the two suites that AC-10 names; `FEATURE/evidence/qa-gates/phase-gate.P2.<timestamp>.md` records the union, the rule, and each stage's exit code.

### Phase 3 — Documentation Sources and Mirror Copies

- [x] [P3-T1] Edit `.agents/skills/owner-directives/SKILL.md`, keeping its existing sentences. `## Coordinator Ledger` states that a line that fails B2-B8 or is not a JSON object is never selected, does not block the stop hook, and is reported as the non-blocking warning `OWNER_DIRECTIVE_LEDGER_INVALID:`, and that a corrected entry is appended with the `Write` tool as a new line with a new `id`. `## Claude Pass-Down Hook` states that the stop hook reports invalid ledger lines as a stderr warning. Acceptance (AC-14, source part): both sections hold these statements and `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1` has no failure other than copy parity, which [P3-T4] restores.
- [x] [P3-T2] Edit `scripts/harness-generation/sources/rules/orchestrator-state.md`. In `## Owner-Directive Scope and Backward Compatibility`, replace the ledger-invalid block bullet with the statement that such a line is written as the non-blocking stderr warning `OWNER_DIRECTIVE_LEDGER_INVALID:` and is never selected, and correct the sentence that introduces the list. In the first `## Enforcement` section, the bullet "Owner-directive pass-down (issue #1157)" states that the token is a non-blocking warning. The Codex-only second `## Enforcement` section is unchanged. Acceptance (AC-15, source part): the source holds both statements and no `OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID`.
- [x] [P3-T3] Brief update: in `.agents/skills/execution-environment/SKILL.md`, `## Hook Execution Context`, the bullet "Owner-directive pass-down (#1157)" states that the stop hook writes an invalid ledger line as the non-blocking stderr warning `OWNER_DIRECTIVE_LEDGER_INVALID:`. Every other token of the section stays. Acceptance (AC-16, source part): the bullet holds the statement and no other bullet changes.
- [ ] [P3-T4] Run `scripts/harness-generation/Invoke-HarnessGeneration.ps1` once, then in `-Check` mode. It writes six targets: the `.claude/` copies of the two skills and the rule, and their `claude-customizations` bundle copies. It does not write the two Codex bundle copies, and `-Check` does not report them, although the spec's file list attributes them to the generator. Then copy `.agents/skills/owner-directives/SKILL.md` and `.agents/skills/execution-environment/SKILL.md` byte-identically to `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/owner-directives/SKILL.md` and `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`. Acceptance (AC-14 to AC-17):
  - `-Check` exits 0 with no drift, and no generated target was edited by hand.
  - Outside `FEATURE`, the paths that `git status --porcelain` lists after the task and did not list immediately before it are exactly the six generated targets and the two Codex bundle copies. The second listing is read before the task commit. Edits of earlier tasks are in both listings, or in neither once committed, and do not count.
  - Each Codex bundle copy has the SHA-256 digest of its `.agents` source.
- [ ] [P3-T5] Create `WORDING-TESTS` (`tests/scripts/claude-runtime/owner-directive-ledger-warning-wording.Tests.ps1`), which reads each tracked copy by section and collapses whitespace before it compares:
  - `states the non-blocking warning and the recovery procedure in Coordinator Ledger of <Copy>` and `states the stderr warning in Claude Pass-Down Hook of <Copy>`, for the four owner-directives copies.
  - `states the non-blocking warning in the scope section of <Copy>` and `states the non-blocking warning in the Enforcement bullet of <Copy>`, for the rule source, `.claude/rules/orchestrator-state.md`, and its bundle copy.
  - `states the non-blocking warning in the pass-down bullet of <Copy>`, for the four brief copies.
  - `holds no statement of the removed block in <Copy>`, for all eleven files.
  Acceptance (AC-14 to AC-16): every test passes in the task check.
- [ ] [P3-T6] [phase-gate] Run the phase gate per `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill. The next phase is the final QA phase, so it runs inline and writes `FEATURE/evidence/qa-gates/phase-gate.P3.<timestamp>.md`. The union is every contract test that reads an owner-directives copy, the orchestrator-state rule, or the brief, derived again from the tree and holding at least:
  - In `tests/scripts/claude-runtime/`: `WORDING-TESTS`, every `*-skill-contract.Tests.ps1` and `*-wording.Tests.ps1` file, `NestingDepthContract.Tests.ps1`, `copilot-layer-retirement.Tests.ps1`, `docs-authoring-roles.WorkflowText.Tests.ps1`, `documentation-workflow.CommitStage.Tests.ps1`, and `documentation-workflow.EpicRouting.Tests.ps1`.
  - In `tests/scripts/claude-hooks/`: `cleanup-merged-worktrees.SkillText.Tests.ps1`, `enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1`, `enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1`, `hook-release-allowance-context.Parity.Tests.ps1`, `release-merge.Parity.Tests.ps1`, `release-pull-request.Parity.Tests.ps1`, `validate-feature-review-coverage.RunScope.Tests.ps1`, `enforce-epic-merge-gate.Release.Tests.ps1`, and `validate-orchestrator-output.PauseAndHalt.Tests.ps1`.
  - Other Pester files: `tests/scripts/codex-hooks/enforce-epic-merge-gate-release.Tests.ps1`, `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectiveSelection.Tests.ps1`, `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`, `tests/scripts/dev-tools/StageTimingDocumentation.Tests.ps1`, `tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1`, `tests/scripts/harness/HarnessInventory.Tests.ps1`, `tests/scripts/harness-generation/HarnessSkillMirror.Tests.ps1`, and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`.
  - In `tests/scripts/dev_tools/` (pytest): `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_issue_824_follow_ups.py`, `test_execution_environment_brief_contracts.py`, `test_bash_command_shape_surfaces.py`, `test_discovery_documentation_contracts.py`, `test_single_pass_preflight_contracts.py`, `test_claude_rules_frontmatter.py`, `test_orchestrator_state_blocked_reason.py`, `test_orchestrator_state_remediation_docs.py`, `test_orchestrator_state_required_keys_docs.py`, and `test_parallel_issue_adoption_skill_contracts.py`.
  - In `extensions/drm-harness/test/` (Jest, selection only; no TypeScript file changes): `packaging/push-down-integration-brief.test.ts`, `packaging/additive-index-wiring.test.ts`, and `lib/push-down/push-down-ci-contract.test.ts`.
  Acceptance (AC-14 to AC-17): every selected test passes; the evidence file records the union, the rule, and each stage's exit code.

### Phase 4 — Final QA Loop

- [ ] [P4-T1] Run the PowerShell static stages on the five changed `.ps1` files: formatter (the files are byte-unchanged after the run), PSScriptAnalyzer, `Invoke-PoshQCLeakScan`, and `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`. Python static stages record `N/A - no Python file in the change`. Restart here after any failure or rewrite. Acceptance (AC-18, AC-19 path part, AC-21): `FEATURE/evidence/qa-gates/final-qc-static.<timestamp>.md` records each command with exit code 0, zero findings, zero leaks, each file's logical line count (none above 800), and that the three test files hold no drive letter, backslash path literal, or temporary-file call.
- [ ] [P4-T2] Run the final Pester gate: one full run of the `pester` suite with coverage. Acceptance (AC-19, AC-21): `FEATURE/evidence/qa-gates/final-qc-pester.<timestamp>.md` records `Pass type: full`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, `Duration seconds:`, zero failures, repo-wide line coverage, and the line coverage of `HOOK`. After a failure, fix and restart from [P4-T1].
- [ ] [P4-T3] Run the final pytest gate: one full run of the `pytest` suite with coverage. Acceptance (AC-13, AC-16, AC-17, AC-21): `FEATURE/evidence/qa-gates/final-qc-pytest.<timestamp>.md` records the same Runtime Tiers fields as [P4-T2], zero failures, and repo-wide line and branch coverage. After a failure, fix and restart from [P4-T1].
- [ ] [P4-T4] Evaluate coverage in `FEATURE/evidence/qa-gates/coverage-comparison.<timestamp>.md`. Acceptance (AC-20): it records the baseline source of each suite from [P0-T2]; `HOOK` at or above 85% line coverage; the writer and both changed branches covered; the repo-wide thresholds met; and, for each suite, the approved branch that applies:
  - Local baseline: no new failing test and no drop, repo-wide or for `HOOK`, against it.
  - CI baseline: the local drop comparison is recorded as `N/A - CI baseline; judged CI against CI at S9`, and the no-drop part of AC-20 is closed by the S9 coverage comparison with the same baseline.
  A missing figure or a shortfall makes the result remediation-required, never PASS.
- [ ] [P4-T5] Self-review: resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk each against the branch diff from the merge base of `origin/main` and `HEAD`. Acceptance: `FEATURE/evidence/qa-gates/self-review.<timestamp>.md` names the selectors, never a returned path, and holds one PASS, FAIL, or N/A row per checklist item; an AC-1 to AC-21 evidence map that marks the Linux job (AC-19) and, with a CI baseline, the S9 comparison (AC-20) as decided in CI; a "Superseded statements" row; a "Multi-runtime edge values" row (N/A: rules B2-B8 are unchanged and the hook has no twin); the decision to add no process-reduction ledger entry with its reason; and the two follow-up items of the spec's `## Rollout & Follow-up` (Bash-append guard, ledger-append helper), named for the orchestrator to file. A FAIL row is fixed and the loop restarts from [P4-T1], so the plan never completes with one.

## Requirement Test Inventory

- R-001 | Repro item stop is allowed and the warning names both `OD-PDF` lines (AC-1) | P1-T1, P2-T1 | TEST: `allows the issue repro item stop and warns about ledger lines #1 and #2`
- R-002 | A missing valid entry still blocks, and the warning is written first (AC-2) | P1-T1, P2-T1 | TEST: `blocks an item checkpoint lacking OD-1 with OWNER_DIRECTIVE_RELAY_MISSING after writing the warning`
- R-003 | Parent with an invalid line is allowed when every running child holds the valid entry (AC-3) | P1-T1, P2-T1 | TEST: `allows the <Kind> parent with an invalid ledger line when every running child holds the valid entry`
- R-004 | Parent still blocks when a running child lacks the valid entry (AC-3) | P1-T1, P2-T1 | TEST: `blocks the <Kind> parent with an invalid ledger line when a running child lacks the valid entry`
- R-005 | A line that is not a JSON object is warned about and does not block (AC-4) | P1-T1, P2-T1 | TEST: `warns about a ledger line that is not a JSON object and allows the stop`
- R-006 | A reused id is a B4 duplicate, is not selected, and does not block by itself (AC-5) | P1-T1, P2-T1 | TEST: `warns about a corrected line that reuses an invalid line's id as a B4 duplicate`
- R-007 | Each of B2, B3, B5, B6, B7, and B8 is non-blocking and warned about | P1-T1, P2-T1 | TEST: `warns about a ledger line that fails <Rule> and allows the stop`
- R-008 | A ledger whose every line is invalid with no other source gives a warning and `$null` | P1-T1, P2-T1 | TEST: `warns and allows when every <Source> line is invalid and no other source holds an entry`
- R-009 | An invalid parent ledger line of a linked item is warned about in the item decision | P1-T1, P2-T1 | TEST: `reports an invalid parent ledger line of a linked item through the item decision`
- R-010 | Every ledger error is in the one warning and keeps its source prefix | P1-T1, P2-T1 | TEST: `keeps the item-ledger and parent-ledger prefixes in one warning`
- R-011 | A conflict between sources still blocks with RELAY_MISSING beside an invalid line | P1-T1, P2-T1 | TEST: `still blocks a conflict between sources when the ledger also holds an invalid line`
- R-012 | Pinned warning token, separator, ending, and absent BLOCKED prefix (AC-7) | P1-T1, P2-T1 | TEST: `formats the warning as the pinned OWNER_DIRECTIVE_LEDGER_INVALID line`
- R-013 | The writer writes the message as one line to a supplied TextWriter (AC-8) | P1-T1, P2-T1 | TEST: `writes the message as one line to a supplied StringWriter`
- R-014 | The optional Writer parameter defaults to `[Console]::Error` (AC-8) | P1-T1, P2-T1 | TEST: `declares [Console]::Error as the default Writer`
- R-015 | The change adds no module import (AC-8) | P1-T1, P2-T1 | TEST: `adds no Import-Module command to the hook sibling`
- R-016 | A valid-only ledger writes no warning and keeps every decision (AC-6) | P1-T1, P2-T1 | TEST: `writes no warning for a valid-only ledger (<Case>)`
- R-017 | A checkpoint without owner keys and without a ledger behaves as before | P2-T4 | TEST: `keeps today''s decision for an unlinked item without owner_directives or ledger, with no parent call and no clock read`
- R-018 | Item and parent checkpoint errors are not routed to the warning (AC-9) | P1-T1, P2-T1 | TEST: `does not route <Source> errors to the ledger warning`
- R-019 | Checkpoint B and R violations still block with OWNER_DIRECTIVE_BLOCKED (AC-9) | P2-T4 | TEST: `U6 blocks a record that cites OD-9 absent from owner_directives` and `S8 joins two violations in entry order with a semicolon separator`
- R-020 | A running-child gap still blocks with RELAY_MISSING when the ledger is valid | P1-T1, P2-T4 | TEST: `writes no warning for a valid-only ledger (<Case>)`, parent block case
- R-021 | A conflict still blocks when the ledger is valid | P2-T4 | TEST: `reports a conflict between the item checkpoint and the parent ledger`
- R-022 | A Write that appends an invalid line is still denied (AC-10) | P2-T4 | TEST: `denies a main-session Write that <Case>` and `rejects an appended line that fails a B rule and ignores errors of existing lines`
- R-023 | A pre-existing invalid line is still tolerated by the PreToolUse guard (AC-10) | P2-T4 | TEST: `emits nothing for an item ledger whose only line fails a B rule` and `holds the worker for the valid entry only when the ledger also holds an invalid line`
- R-024 | The ledger stays append-only | P2-T4 | TEST: `rejects a write that changes an existing line` and `rejects a write that removes an existing line`
- R-025 | Invalid lines are never selected, and B4 semantics are unchanged | P2-T4 | TEST: `<Rule> drops the violating ledger line and keeps the valid sibling` and `B4 keeps the first entry of a duplicated id and drops the second`
- R-026 | The guard hook, the append check, and the selection modules have no code change (AC-10) | P2-T4 | NO-TEST: absence of a change is a property of the branch diff; the merge-base diff in the phase-gate.P2 artifact shows it
- R-027 | A non-ASCII line with a mismatched digest is warned about and does not block | P2-T1, P2-T2 | TEST: `warns about a non-ASCII ledger line with a mismatched digest without blocking`
- R-028 | The existing item ledger test asserts the warning instead of the block (AC-11) | P2-T2 | TEST: `warns about an invalid item ledger line without blocking`
- R-029 | The existing parent ledger test asserts the warning instead of the block (AC-11) | P2-T2 | TEST: `warns about an invalid parent ledger line without blocking`
- R-030 | The repro test fails on the pre-change tree (AC-11) | P1-T1, P1-T2 | NO-TEST: a test cannot assert its own result on an earlier tree; the fail-before artifact records the failure
- R-031 | The file help no longer states that a failing ledger line blocks (AC-12) | P1-T1, P2-T1 | TEST: `describes an invalid ledger line as a non-blocking warning in the file help`
- R-032 | The Code parameter help names only RELAY_MISSING (AC-12) | P1-T1, P2-T1 | TEST: `names only OWNER_DIRECTIVE_RELAY_MISSING in the Code parameter help`
- R-033 | The hook and its bundle copy are byte-identical (AC-13) | P2-T3 | TEST: `test_bundled_claude_payload_contains_all_repo_runtime_contracts`
- R-034 | Coordinator Ledger states non-selection, non-blocking, warning, and recovery by Write with a new id (AC-14) | P3-T1, P3-T4, P3-T5 | TEST: `states the non-blocking warning and the recovery procedure in Coordinator Ledger of <Copy>`
- R-035 | Claude Pass-Down Hook states the stderr warning (AC-14) | P3-T1, P3-T4, P3-T5 | TEST: `states the stderr warning in Claude Pass-Down Hook of <Copy>`
- R-036 | The rule's scope section states the non-blocking warning (AC-15) | P3-T2, P3-T4, P3-T5 | TEST: `states the non-blocking warning in the scope section of <Copy>`
- R-037 | The rule's Enforcement bullet states the non-blocking warning (AC-15) | P3-T2, P3-T4, P3-T5 | TEST: `states the non-blocking warning in the Enforcement bullet of <Copy>`
- R-038 | The brief's pass-down bullet states the non-blocking warning (AC-16) | P3-T3, P3-T4, P3-T5 | TEST: `states the non-blocking warning in the pass-down bullet of <Copy>`
- R-039 | No document still states the removed block | P3-T1, P3-T2, P3-T3, P3-T5 | TEST: `holds no statement of the removed block in <Copy>`
- R-040 | The brief copies stay identical and keep the other tokens (AC-16) | P3-T3, P3-T4, P3-T6 | TEST: `test_brief_copies_are_byte_identical` and `test_brief_has_required_headings`
- R-041 | The generator reports no drift (AC-17) | P3-T4, P3-T6 | TEST: `reports no drift for any generated target in the working tree`
- R-042 | The Codex bundle matches its root files (AC-17) | P3-T4, P3-T6 | TEST: `test_bundled_codex_and_agents_payload_contains_all_repo_runtime_contracts`
- R-043 | The change adds no file read, and the clock is read once | P1-T1, P2-T1 | TEST: `allows the issue repro item stop and warns about ledger lines #1 and #2`
- R-044 | A block still exits 2 and an allowed stop still exits 0 with its note on stderr | P2-T4 | TEST: `E-ORC-1 blocks with exit 2 when last_assistant_message is empty` and `H13 exits 0 and writes the fallback note to stderr when stdin names no transcript`
- R-045 | Tests use no temporary file, no unmocked stderr, and leave no global state (AC-18) | P1-T1, P2-T2, P4-T1 | NO-TEST: this is a property of the test files themselves; the leak scan and text check in the final-qc-static artifact show it
- R-046 | The tests pass on the case-sensitive Linux job (AC-19) | P1-T1, P2-T2, P4-T5 | NO-TEST: the platform result exists only in the CI job `poshqc / PowerShell hook suites (Linux)` on the pull request
- R-047 | Hook coverage is at or above 85% with no drop (AC-20) | P0-T2, P4-T2, P4-T4 | NO-TEST: coverage is measured by the gate run and not by a test; the coverage-comparison artifact or the S9 comparison shows it
- R-048 | No changed production or test file exceeds 800 lines (AC-21) | P4-T1 | TEST: `reports zero ratchet violations against config/file-size-baseline.json`
- R-049 | The full toolchain completes in one clean pass (AC-21) | P4-T1, P4-T2, P4-T3 | NO-TEST: a pass of the whole toolchain is observed from the gate exit codes in the three final-qc artifacts
