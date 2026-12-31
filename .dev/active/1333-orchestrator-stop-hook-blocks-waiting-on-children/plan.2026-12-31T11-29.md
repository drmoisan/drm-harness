# orchestrator-stop-hook-blocks-waiting-on-children (Plan)

- **Issue:** #1333
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T11-29
- **Status:** Ready for preflight
- **Version:** 1.0
- **Work Mode:** full-bug
- **Requirements:** `spec.md` (AC1 to AC22); context in `research/research.2026-12-31T16-35.md`
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT

`<FEATURE>` is `.dev/active/1333-orchestrator-stop-hook-blocks-waiting-on-children`. `<BUNDLE>` is `extensions/drm-harness/resources/claude-customizations`. `SCRATCH` is `<session scratchpad>/issue-1333/`. Tool routes, launchers, and command-text rules are in the `execution-environment` skill.

**Fail-closed evidence rule:** if a required baseline, QA, or coverage-comparison artifact is missing, the audit verdict is BLOCKED or INCOMPLETE, never PASS.

## Scope Decisions

- **Languages.** PowerShell is the only language with changed production or test code. The other changes are Markdown and JSON.
- **pytest.** No `.py` file changes, so Python is not a language in scope: no Python static or coverage baseline and no full pytest run is required by `## Phase 0 Requirements`. The existing Python contract tests read changed Markdown, JSON, and bundle files, so the pytest contract selection below runs in Phase 0 (for comparison), at the phase gate, and in the final QA loop. The full pytest suite runs in CI under AC22.
- **Jest.** No TypeScript file changes, so TypeScript is not a language in scope: no TypeScript static or coverage baseline and no full Jest run is required. Existing Jest tests under `extensions/drm-harness/test/` read the brief copies, `core.json`, and the bundled hook files, so the Jest contract selection below runs at the same three points as the pytest contract selection. The full Jest suites run in CI under AC22.
- **Process-reduction ledger.** No entry. The change corrects a stop gate that evaluated completion when no completion was claimed; it removes no evidence, plan task, or review step. The spec's file list has no ledger file.
- **Live hook checks.** None. Behavior is proven by Pester only.
- **AC22 is pending-CI.** The orchestrator owns it after the pull request opens. No task here checks it off.
- **No text change** to the orchestrate skill, any agent definition, hook registration, checkpoint schema, or validator.

## Test Selections

- **Pester selection:** in `tests/scripts/claude-hooks/`: `subagentstop-*.Tests.ps1`, `validate-orchestrator-output*.Tests.ps1`, `hook-dependency-*.Tests.ps1`, `hook-import-failure-exemptions.FailClosed.Tests.ps1`, `interrupted-child-scenario.Tests.ps1`, `enforce-gate-suites.EpicStateIsolation*.Tests.ps1`, `enforce-completion-consistency*.Tests.ps1`; `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`, `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`, `tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1`; `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`; the suites that scan the hook, skill, or test folders: `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1`, `tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1`, `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`, `tests/scripts/claude-hooks/hook-command-invocation.Issue824.Tests.ps1`; every `*.RepoGate.Tests.ps1` file under `tests/`; and every `.Tests.ps1` file under `tests/` whose text contains `execution-environment`, `core.json`, or `pack-manifests`.
- **pytest contract selection:** in `tests/scripts/dev_tools/`: `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`, `test_push_down_issue_824_follow_ups.py`, `test_execution_environment_brief_contracts.py`, `test_skill_bundle_contract_repo.py`, `test_parallel_orchestrator_surface_contracts.py`, `test_bash_command_shape_surfaces.py`, `test_discovery_documentation_contracts.py`, `test_discovery_publication_contracts.py`, `test_epic_skill_script_citations_shipped.py`, `test_claude_rules_frontmatter.py`, `test_scratch_location_contracts.py`, `test_codex_full_migration_inventory.py`.
- **Jest contract selection:** in `extensions/drm-harness/test/`: `lib/push-down/push-down-ci-contract.test.ts`, `packaging/additive-index-wiring.test.ts`, `packaging/push-down-integration-brief.test.ts` (these three read the brief), `lib/push-down/claude-pack-manifest-completeness.test.ts`, `lib/push-down/push-down-bundle-manifest-completeness.test.ts`, `lib/push-down/push-down-harness.real-bundle.test.ts`, `lib/push-down/push-down-privacy-guard.test.ts` (these four read `core.json` or the bundle trees). It runs through the launcher `jest-extension` suite with the seven paths, each starting with `test/`, as arguments; the launcher places them before its lane exclusions, so Jest reads them as the file selection. No coverage option is passed. `collectCoverage` is `false` in `extensions/drm-harness/jest.config.cjs`, so the per-file `coverageThreshold` map is not evaluated and cannot fail the run.
- **Readers that run in CI only:** `extensions/drm-harness/test/lib/push-down/codex-bundle-publish.integration.test.ts` is in the excluded integration lane. `tests/shell/parallel_bash_manifest_membership.bats` reads `core.json`, but the `bats` suite accepts no file selection, and the file asserts only `.claude/lib/bash/` entries, which this plan does not change; the `shell-coverage` job runs it.

## Design

New sibling `.claude/hooks/subagentstop-running-child.ps1` (functions only, no script-scope state):

- `Get-SubagentStopChildMetadataText -Path`: default reader; returns the file text, or `$null` when the file is absent.
- `Get-SubagentStopRunningChildId -Envelope [-ReadChildMetadata <scriptblock>]`: applies the five pause conditions of the spec and returns the attributed ids. Any exception yields no ids, except that a failure for one candidate skips only that candidate. The transcript path is resolved through `Get-TranscriptPathFromEnvelope`, and its leaf is compared case-sensitively.

`.claude/hooks/validate-orchestrator-output-routing.ps1` gains:

- `Test-OrchestratorOutputCompletionClaim -Checkpoint`: the terms of `Test-CompletionAsserted`, including its trimming and case-insensitive comparison.
- `Test-OrchestratorOutputRecordedHalt -Checkpoint -ArtifactType`: the three valid-halt conditions; false for every type other than `orchestrator-state`, and false on an exception. It tests the type of the `blocked_reason` property value directly, because `Get-OrchestratorStateUnconditionalError` accepts null and a one-element array that holds a valid value.

`.claude/hooks/validate-orchestrator-output.ps1` changes:

- One guarded single-statement load of the new sibling, in the form of the other siblings.
- `Invoke-OrchestratorOutputValidation`: for a valid envelope, the pause check runs before `Resolve-OrchestratorOutputItemTarget`. A block decision carrying a halt flag returns the halted note when `StopHookActive` releases it.
- `Get-OrchestratorOutputBlockDecision`: a routing failure on a valid halt is held as a non-repairable decision with its existing token; the owner-directive and pass-down checks run next and take precedence; the held decision is then returned before the feature-folder probe. For `orchestrator-state`, a `human_interaction` halt is repairable when completion is claimed and otherwise carries the halt flag.
- Precedence: the current code order is kept, so the `human_interaction` check returns before the routing and owner-directive checks. A checkpoint with a `human_interaction` halt, a valid `blocked_reason`, an owner-directive error, and no completion claim is blocked once with the `human_interaction` message and then released with the halted note. PH-11 pins this.

## Existing Tests of Changed Functions

| Changed function | Existing suites that assert it | Disposition |
|---|---|---|
| `Invoke-OrchestratorOutputValidation` | `validate-orchestrator-output.Reentry`, `.Envelope`, `.TargetWorktree`, `.FeatureFolder`, `.MutationRejection`, `.OwnerDirectives`, `.OwnerDirectivePassDown`, `.WaveBarrier`, `.WorktreeResolution`, `.model-routing`, `.artifact-type-dispatch`, and the base suite; `validate-orchestrator-output-resolution`; `subagentstop-envelope-orchestrator-family.Registration` (REG-3, REG-4); `subagentstop-uncaught-error` (U1) | Unchanged. No envelope in them carries `background_tasks`, and none asserts the absence of a note on a halt release. O-12 and O-13 record no `blocked_reason`, so they stay block-always. |
| `Get-OrchestratorOutputBlockDecision` | The same suites and `validate-orchestrator-output.human-interaction` | Unchanged. O-11 and O-STR use `next_step` `x`, so no completion is claimed. The `.artifact-type-dispatch` row `executes the hook-internal Test-HumanInteractionShape on the checkpoint path` claims completion with a `human_interaction` halt, but asserts only the first stop, which stays blocked with the same message. |
| Hook load sequence | `hook-dependency-failure.Claude` (B1, B2, B3), `hook-dependency-failure.SpecialCases`, `hook-dependency-guard-completeness`, `hook-import-failure-exemptions.FailClosed` (H7 to H10) | Unchanged. B1 discovers the new edge and adds its row automatically. |
| `Test-CompletionAsserted` | `enforce-completion-consistency*` | Not changed; read by the parity test only. |
| `Invoke-RoutingContractValidation`, `Test-OrchestratorCheckpointStructure` | `.artifact-type-dispatch`, `.model-routing` | Not changed. |

## Test Inventory (binding names)

"Both stops" means `stop_hook_active` absent and true. RC rows are in `tests/scripts/claude-hooks/subagentstop-running-child.Tests.ps1`; PH rows are in `tests/scripts/claude-hooks/validate-orchestrator-output.PauseAndHalt.Tests.ps1`.

| Row | Asserts |
|---|---|
| RC-1 | One attributed running child is returned when other entries are completed or failed, and when the array has exactly one element; two attributed running children return both ids |
| RC-2 | A candidate whose metadata is absent, unparseable, or whose read throws does not discard another attributed candidate |
| RC-3 | Duplicate entries return one id and cause one read |
| RC-4 | `agent_id` missing, non-string, empty, 129 characters, `../x`, or ending in a newline: no ids and no read; 128 characters is accepted |
| RC-5 | `background_tasks` missing, null, empty, a string, or a single object: no ids and no read |
| RC-6 | Only the agent itself; only shell or monitor entries; `type` `Subagent`; `status` `completed`, `failed`, `pending`, or `Running`; `id` missing, non-string, empty, 129 characters, ending in a newline, or containing a path separator; non-object entries: no ids and no read, one case each |
| RC-7 | A malformed entry beside a valid one does not discard the valid one, and only the valid one's metadata is read; one case each for a non-object entry, a missing `id`, a missing `type`, a missing `status`, and an `id` that fails the pattern |
| RC-8 | `agent_transcript_path` missing, blank, a number, with a leaf other than `agent-<agent_id>.jsonl`, or with a leaf that differs from it only in case: no ids and no read, one case each. A path starting with `~`: the child id is returned, and the metadata path passed to the reader is under `$HOME` with no `~` |
| RC-9 | Metadata null, unparseable, with an array root, or with `parentAgentId` missing, non-string, different, or differing only in case: no ids |
| RC-10 | A reader that throws for the only candidate: no ids and no exception |
| RC-11 | The only path read is `agent-<child id>.meta.json` beside the transcript; the transcript itself is never read |
| RC-12 | The default reader returns the committed fixture text and `$null` for an absent file; with no reader argument, `child-1` is attributed to `parent-1` and `child-2` is not |
| RC-13 | A null envelope returns no ids |
| PH-1 | Several children, one attributed and running: allowed on both stops for each of the three artifact types, with a note starting `ORCHESTRATOR_STOP_PAUSED:` that states completion was not evaluated and gives the count 1; no checkpoint read and no item-target resolution. With two attributed children, the note gives the count 2 |
| PH-2 | PH-1 for `orchestrator-state` with empty assistant text |
| PH-3 | Full check (`Ok`, `Message`, and `Note` equal to the result without `background_tasks`) on both stops for: child absent, child failed, child completed, self only, child of another parent, shell and monitor only, missing `agent_id`, `background_tasks` as an object, transcript leaf mismatch, missing metadata file, and a throwing metadata reader |
| PH-4 | A checkpoint field stating that a child is running, without payload evidence, does not pause on either stop |
| PH-5 | An invalid envelope that carries running-child evidence still returns the payload-anomaly block |
| PH-6 | A completion claim with unmet requirements is blocked on both stops with `blocked_reason` `none` and with `validator_failed`; the `none` case is repeated with the default routing invoker |
| PH-7 | A valid halt is blocked on the first stop with `ROUTING_CONTRACT_BLOCKED:` and the report-and-halt line, and allowed on the second with a note starting `ORCHESTRATOR_STOP_HALTED:` that states the run is halted, not complete; repeated with the default routing invoker and a mocked checkpoint loader |
| PH-8 | PH-7 with a routing error that names `model_routing_receipts`: `MODEL_ROUTING_BLOCKED:` once, then released |
| PH-9 | The three hook files call no file-writing command (`Set-Content`, `Add-Content`, `Out-File`, `New-Item`, or a `File` write method), checked through the AST |
| PH-10 | Not a halt, blocked on both stops with a failing routing result. Each case is an otherwise valid halt with only the named fault: missing required key `plan-path` (not one of the hook's own four fields `objective`, `completed_steps`, `next_step`, `last_updated`); unknown `blocked_reason`; `blocked_reason` `none` with no completion claim, repeated with the default routing invoker and a mocked checkpoint loader; `blocked_reason` a number, null, or the one-element array `["awaiting_ci"]`; a malformed optional record; and `Get-OrchestratorStateUnconditionalError` throwing |
| PH-11 | `human_interaction` halt for `orchestrator-state`: without a completion claim, blocked once and released with the halted note; with each of the five completion terms, blocked on both stops. Precedence case: with a valid `blocked_reason` and an owner-directive error added and no completion claim, blocked once with the `human_interaction` message, then released with the halted note |
| PH-12 | A valid halt with an owner-directive error, and one with a pass-down error, neither with a `human_interaction` record, are each blocked on both stops with the `OWNER_DIRECTIVE_BLOCKED` reason |
| PH-13 | A valid halt never calls `Get-OrchestratorOutputFeatureFolderDecision`, and is released on the second stop |
| PH-14 | Epic and parallel checkpoints with a `blocked_reason` give the same result as without it, for a passing and a failing routing result, on both stops; these checkpoints meet every other valid-halt condition (all `orchestrator-state` required keys present, no completion claim), so only the type excludes them. For each of the two types, a `human_interaction` halt without a completion claim, and one with `next_step` `complete`, is blocked on the first stop and released on the second with no halted note |
| PH-15 | `Test-OrchestratorOutputCompletionClaim` equals `Test-CompletionAsserted` for each of the five completion terms, a padded and a differently cased term, no term, and null |
| PH-16 | The entry script exits 0 and writes the paused note to stderr |
| PH-17 | The hook's comment header contains both note tokens and states the pause, the valid halt, and the block-once and block-always rules |
| PH-18 | In each of the four brief copies, one bullet of `## Hook Execution Context` contains both note tokens, `claude -p`, and `OWNER_DIRECTIVE_RELAY_MISSING` |

## Pre-Mortem

- Review checklists: a reviewer could read the halt release as a completion bypass. PH-6, PH-10, and PH-11 prove that false completion and malformed halts stay blocked on both stops, and the self-review task walks all three templates before handoff.
- Coverage: early-return and catch branches of the new sibling could fall below the threshold. Each unmet condition has an RC row, and RC-12 runs the default reader against a committed fixture.
- Mirror parity: each production task copies its bundle file in the same task, and [P2-T1] adds the `core.json` entry. The execution-environment brief states how this hook behaves, so [P2-T6] updates it in all four byte-identical copies through its `.agents` source and the generator.
- File size: the main hook stays near the 500-line guidance tier because the predicates live in the two siblings; new tests go into two new files rather than the Reentry suite. No file approaches the 800-line hard limit.
- Test isolation: the hook force-imports modules and can leave stale bindings, so the PauseAndHalt suite registers the baseline mocks of `EpicStateIsolation.Baseline.Helpers.ps1` and ends with `Reset-EpicStateProbeModuleBinding`. The running-child suite loads `subagentstop-target-worktree.ps1` for `Get-TranscriptPathFromEnvelope`, so it registers the same baseline mocks that the epic-state isolation guard requires. The PauseAndHalt suite restores the console streams and `LASTEXITCODE` after PH-16. No test creates a file. Parallel gates: one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and one Jest run of the Jest contract selection through its normal parallel workers, each re-run only after a fix.
- CI-only behavior: the Linux hook job is case-sensitive and has no transcript directory. Fixtures are committed, paths are built from `$PSScriptRoot` with `Join-Path`, and no test depends on a real transcript or on `artifacts/` state.
- Evidence: artifacts could carry host paths or agent ids. Fixtures use synthetic ids, scratch locations are recorded as `SCRATCH`, and every artifact has the four schema fields and a clock-read stamp.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Capture the static PowerShell baseline over the repository: format check, PSScriptAnalyzer with the repository settings, `Invoke-PoshQCLeakScan`, and `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`.
  - Acceptance: `<FEATURE>/evidence/baseline/powershell-static.<timestamp>.md` records each command, exit code, and finding count.
- [x] [P0-T2] Run the `Phase 0 baseline` of the full Pester suite over the scan folders of `config/poshqc-scan.json` once, in parallel with coverage.
  - Acceptance: `<FEATURE>/evidence/baseline/pester-full.<timestamp>.md` records pass and fail counts, repository line coverage, and the line coverage of `validate-orchestrator-output.ps1` and `validate-orchestrator-output-routing.ps1`.
- [x] [P0-T3] Run the pytest contract selection (`tests/scripts/dev_tools/` files listed in `## Test Selections`) and the Jest contract selection (`extensions/drm-harness/test/` files listed there) once each before any change. When `extensions/drm-harness/node_modules` is absent, first install it from the committed lock file with `npm ci`, which changes no tracked file.
  - Acceptance: `<FEATURE>/evidence/baseline/pytest-contracts.<timestamp>.md` and `<FEATURE>/evidence/baseline/jest-contracts.<timestamp>.md` each record `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:` with the selection and the pass and fail counts. The first states that no Python file is in scope; the second states that no TypeScript file changes, so no TypeScript static or coverage baseline applies.

### Phase 1 — Failing Tests

- [x] [P1-T1] [expect-fail] Create `tests/scripts/claude-hooks/subagentstop-running-child.Tests.ps1` with rows RC-1 to RC-13, and the fixtures `tests/fixtures/subagentstop-running-child/agent-child-1.meta.json` (`parentAgentId` `parent-1`) and `agent-child-2.meta.json` (`parentAgentId` `parent-2`).
  - Rows other than RC-12 use an in-memory recording reader passed through `-ReadChildMetadata`.
  - Acceptance: every RC row fails because the sibling does not exist, recorded by name in `<FEATURE>/evidence/regression-testing/fail-before-running-child.<timestamp>.md` with `ExpectedExitCode` equal to the observed non-zero exit code.
- [x] [P1-T2] [expect-fail] Create `tests/scripts/claude-hooks/validate-orchestrator-output.PauseAndHalt.Tests.ps1` with rows PH-1 to PH-18.
  - Pause rows build `agent_transcript_path` as `agent-parent-1.jsonl` in the fixture folder, so the default metadata reader runs; the transcript file does not exist and `-ReadTranscriptHead` supplies its text. The throwing-reader case of PH-3 and the two-children case of PH-1 mock `Get-SubagentStopChildMetadataText`. PH-15 dot-sources `enforce-completion-consistency.ps1` inside its own `Describe`.
  - One case (`It`) covers both stops where its row names both or states a block followed by a release.
  - Expected failures: PH-1, PH-2, the throwing-reader case of PH-3, PH-7, PH-8, PH-9, PH-11, PH-12, PH-13, PH-15, PH-16, PH-17, PH-18; every case of these rows fails, including the two-children case of PH-1 and the precedence case of PH-11 (released today without the halted note). Expected passes, which pin current behavior: the other cases of PH-3, and every case of PH-4, PH-5, PH-6, PH-10 (including both `none` runs, null, and the one-element array), and PH-14 (including the `human_interaction` halt with a completion claim for both types).
  - Acceptance: the failing and passing cases match these lists, recorded by name in `<FEATURE>/evidence/regression-testing/fail-before-pause-and-halt.<timestamp>.md` with `ExpectedExitCode` equal to the observed non-zero exit code.
- [x] [P1-T3] [phase-gate] Run the phase gate: format, lint, leak scan, generator check, and one parallel Pester run over the two new suites and `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation*.Tests.ps1`. The pytest and Jest unions are empty ("no selected tests").
  - Acceptance: the only failures are the rows [P1-T1] and [P1-T2] list as expected failures, listed by name in `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.

### Phase 2 — Fix

Task checks in this phase may still report PH rows that a later task of this phase makes pass; each check lists them by name.

- [x] [P2-T1] Add `.claude/hooks/subagentstop-running-child.ps1` as described in `## Design`, its byte-identical copy at `<BUNDLE>/.claude/hooks/subagentstop-running-child.ps1`, and its entry in `<BUNDLE>/pack-manifests/core.json` beside the other `subagentstop-` entries. It reads the `background_tasks` property value directly, not through `Get-JsonPropertyValue`.
  - Acceptance: RC-1 to RC-13 pass, and `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, and the four bundle-reading files of the Jest contract selection pass.
- [ ] [P2-T2] Add the guarded load and the pause check to `.claude/hooks/validate-orchestrator-output.ps1` and its bundle copy. The note is `ORCHESTRATOR_STOP_PAUSED:` followed by the number of attributed running child agents and the statement that completion was not evaluated.
  - Acceptance: PH-1 to PH-5 and PH-16 pass; the B1 row of `hook-dependency-failure.Claude.Tests.ps1` for this hook and `subagentstop-running-child.ps1` passes; `hook-dependency-guard-completeness.Tests.ps1` passes.
- [ ] [P2-T3] Add `Test-OrchestratorOutputCompletionClaim` and `Test-OrchestratorOutputRecordedHalt` to `.claude/hooks/validate-orchestrator-output-routing.ps1` and its bundle copy, and extend that file's description to name them.
  - Acceptance: PH-15 passes.
- [ ] [P2-T4] Implement the halt flow, the `human_interaction` completion-claim rule, and the `ORCHESTRATOR_STOP_HALTED:` note in `.claude/hooks/validate-orchestrator-output.ps1` and its bundle copy.
  - Acceptance: PH-6 to PH-14 pass, and every existing `validate-orchestrator-output*` suite passes with no edit to its file.
- [ ] [P2-T5] Update the comment header of `.claude/hooks/validate-orchestrator-output.ps1` and its bundle copy to describe the pause and its evidence, the valid halt, the two tokens, and which conditions block once or on every stop. Update the function help of the two changed functions to match.
  - Acceptance: PH-17 passes.
- [ ] [P2-T6] Add one bullet to `## Hook Execution Context` of `.agents/skills/execution-environment/SKILL.md`, between the bullets `Agent memory Codex gap (#1273)` and `Records-only legs (#1296)`, then run `Invoke-HarnessGeneration.ps1` and copy the source to `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`. The generator writes the `.claude` copy and its bundle copy.
  - The bullet states facts only: the pause rule and its evidence, the valid-halt rule, both tokens, that a paused parent is not resumed in `claude -p` and Agent SDK sessions, and that `OWNER_DIRECTIVE_RELAY_MISSING` is not evaluated during a pause.
  - Acceptance: PH-18, `test_brief_copies_are_byte_identical`, `ProcessReductionChain.Ledger.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, and all seven files of the Jest contract selection pass, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift. The task check records the Jest command, exit code, and pass and fail counts beside the pytest ones.
- [ ] [P2-T7] [phase-gate] Run the phase gate: format, lint, leak scan, generator check, one parallel Pester run over the Pester selection, one parallel pytest run over the pytest contract selection in `tests/scripts/dev_tools/`, and one Jest run over the Jest contract selection in `extensions/drm-harness/test/`.
  - Acceptance: one clean pass with zero failures, including every RC and PH row, recorded with the union and its rule, and with the command, exit code, and pass and fail counts of each of the three runs, in `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`.

### Phase 3 — Final QA

If any step of this phase fails or changes a file, fix the cause and restart from [P3-T1].

- [ ] [P3-T1] Run the final static stages: format check, PSScriptAnalyzer, leak scan, and `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` across the repository.
  - Acceptance: `<FEATURE>/evidence/qa-gates/powershell-static.<timestamp>.md` records each command, exit code 0, zero findings, and no file rewritten by the formatter.
- [ ] [P3-T2] Run the full Pester suite over the scan folders of `config/poshqc-scan.json` once, in parallel with coverage.
  - Acceptance: `<FEATURE>/evidence/qa-gates/pester-full.<timestamp>.md` records zero failures, repository line coverage, the line coverage of the three changed or added hook files, and the runtime-tier fields (`Pass type: full`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, `Duration seconds:`).
- [ ] [P3-T3] Run the pytest contract selection in `tests/scripts/dev_tools/` and the Jest contract selection in `extensions/drm-harness/test/` once each, in parallel mode.
  - Acceptance: `<FEATURE>/evidence/qa-gates/pytest-contracts.<timestamp>.md` and `<FEATURE>/evidence/qa-gates/jest-contracts.<timestamp>.md` each record `Timestamp:`, `Command:`, `EXIT_CODE:` 0, `Output Summary:` with the pass count and zero failures, and the same runtime-tier fields with `Pass type: selection`; no test fails that passed in the matching [P0-T3] artifact.
- [ ] [P3-T4] Compare the latest `<FEATURE>/evidence/qa-gates/pester-full.*.md` with the [P0-T2] artifact `<FEATURE>/evidence/baseline/pester-full.*.md`.
  - Acceptance: `<FEATURE>/evidence/qa-gates/coverage-comparison.<timestamp>.md` records baseline, final, and changed-line coverage; each of the three hook files is at 85% line coverage or higher; the two existing files and the repository figure show no drop; and no test fails that passed at baseline. It states that no branch gate applies to PowerShell.
- [ ] [P3-T5] Check off AC1 to AC21 in `.dev/active/1333-orchestrator-stop-hook-blocks-waiting-on-children/spec.md`, each only when its row in `## Acceptance Traceability` is satisfied, and leave AC22 unchecked.
  - Acceptance: `<FEATURE>/evidence/other/acceptance-criteria.<timestamp>.md` lists each criterion with its test result and evidence file, and lists AC22 as pending-CI.
- [ ] [P3-T6] Perform the self-review: resolve the three templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the branch diff from the merge base of `origin/main` and `HEAD`, including untracked files.
  - Acceptance: `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` has one PASS, FAIL, or N/A row per checklist item, names the selectors and no absolute path, and has no FAIL row. It confirms that no existing `validate-orchestrator-output*` test file is in the diff. A FAIL row is fixed and the phase is re-run before the file is rewritten.

## Acceptance Traceability

| AC | Tasks | Tests |
|---|---|---|
| AC1 | P2-T1, P2-T2 | RC-1, RC-11, PH-1, PH-2, PH-16 |
| AC2 | P2-T1, P2-T2 | PH-3 (child absent) |
| AC3 | P2-T1, P2-T2 | RC-6, PH-3 (failed, completed) |
| AC4 | P2-T1, P2-T2 | RC-6, PH-3 (self only) |
| AC5 | P2-T1, P2-T2 | RC-9, RC-12, PH-3 (another parent) |
| AC6 | P2-T1, P2-T2 | RC-6, PH-3 (shell and monitor) |
| AC7 | P2-T1, P2-T2 | RC-2, RC-4 to RC-10, RC-13, PH-3 |
| AC8 | P2-T2 | PH-4 |
| AC9 | P2-T3, P2-T4 | PH-6 |
| AC10 | P2-T3, P2-T4 | PH-7, PH-8, PH-9, PH-13 |
| AC11 | P2-T3, P2-T4 | PH-10 |
| AC12 | P2-T4 | PH-11 |
| AC13 | P2-T4 | PH-12 |
| AC14 | P2-T3 | PH-15 |
| AC15 | P2-T2, P2-T4 | PH-1, PH-14 |
| AC16 | P2-T2 | B1 row for `subagentstop-running-child.ps1` |
| AC17 | P2-T1 to P2-T5 | The Claude push-down contract tests in the pytest contract selection, and the four bundle-reading files of the Jest contract selection |
| AC18 | P2-T6 | PH-18, `test_brief_copies_are_byte_identical`, `test_execution_environment_fact_is_unchanged_across_copies`, `HarnessGeneration.RepoGate.Tests.ps1`, and the three brief-reading files of the Jest contract selection |
| AC19 | P2-T5 | PH-17 |
| AC20 | P3-T2, P3-T4 | Full Pester coverage run |
| AC21 | P3-T1 to P3-T3 | Full Pester suite, pytest contract selection, and Jest contract selection |
| AC22 | Orchestrator, after the pull request opens | Pending-CI: `CI Required Gate` on the pull request head |
