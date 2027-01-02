# ux-handoff-input-needs-orchestration-checkpoint (Plan)

- **Issue:** #1391
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T11-51
- **Status:** Draft
- **Version:** 0.2
- **Work Mode:** full-bug. Requirements: `spec.md` and the research file under `research/`.
- **Runtime tiers:** pester=CURRENT

Paths named `<FEATURE>` are `.dev/active/1391-ux-handoff-input-needs-orchestration-checkpoint`. `SCRATCH` is `<session scratchpad>/issue-1391/`. Tool routes follow the `execution-environment` skill. The helper is `enforce-orchestration-preimplementation-gate-ux-records.ps1`.

**Batch budget:** four production copies of the helper exceed the direct-mode limit of three. The executor runs under the item's orchestrator checkpoint with route `large`, which is exempt. If a hook or permission refuses any action, stop and report; do not perform it another way.

**Base:** the implementation base may include a version bump only; no condition depends on a version string.

## Implementation Plan

### Phase 0 — Baselines

- [ ] [P0-T1] Record the PowerShell static baseline (PoshQC format and analyze) in `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`; done when the artifact holds each command, `EXIT_CODE`, finding count, and the `git status --porcelain` result before and after format.
- [ ] [P0-T2] Record the `Phase 0 baseline` of `pester` with `Invoke-TestCadence.ps1 baseline` (CI merge-base evidence) as `<FEATURE>/evidence/baseline/ci-baseline.pester.<timestamp>.md`; only on `local-fallback`, run the launcher `pester` suite once into `<FEATURE>/evidence/baseline/phase0-pester.<timestamp>.md` with the reason code. Done when the artifact records pass and fail counts, repo-wide coverage, helper coverage, and `Duration seconds:`.

### Phase 1 — Failing regression tests

- [ ] [P1-T1] [expect-fail] Add handoff-input rows to `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1`: exempt relative and absolute forms, Write and Edit decisions not denied, and near misses denied (`handoff-citations.json`, another name, `.yaml`, case variant, non-kebab slug, extra folder level, `..`), plus `git add` and `git commit` of the path classified as implementation. Only the admitted-path rows fail.
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | `Context 'Test-OrchestrationGateUxRecordPath'`
    - Edit: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | `Context 'gate decision with no ready checkpoint (AC-79)'`
    - Match: `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | `Test-OrchestrationGateUxRecordPath`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | `exempts <Form>`
- [ ] [P1-T2] [expect-fail] Add the same admitted and near-miss cases to `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1`, with relative and absolute path rows, an `apply_patch` marker row, and `git add` and `git commit` rows. Only the admitted-path rows fail.
  - Context:
    - Edit: `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | `classifies the record form <Form> as not an implementation path`
    - Edit: `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | `AC-80 classifies <Command> as an implementation command`
    - Match: `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | `Test-ImplementationCommand`
    - Test: `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | `AC-79 does not classify a patch with only exempt <Marker> markers`
- [ ] [P1-T3] [expect-fail] Add the shared rows: admitted relative and absolute `PathCases`, near-miss `PathCases`, and `git add` and `git commit` `CommandCases` in `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1`; and one `$statement` row, token `.dev/ux/<workflow-slug>/handoff/handoff-input.json`, in `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1`.
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1` | `$script:PathCases`
    - Edit: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | `$statement`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | `states <Statement> in brief copy <Copy>`
- [ ] [P1-T4] [phase-gate] Run the phase gate over the suites of [P1-T1] to [P1-T3] (including `enforce-orchestration-preimplementation-gate.Parity.Tests.ps1`). It passes when the only failures are the admitted-path rows of both suites, the two admitted shared path cases on each surface, and the new help-block and four brief rows, each confirmed failing. List them by name in `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md` and record the fail-before run in `<FEATURE>/evidence/regression-testing/fail-before.<timestamp>.md`.

### Phase 2 — Fix and statements

- [ ] [P2-T1] Extend `$script:OrchestrationGateUxRecordPattern` with the literal `handoff/handoff-input` alternative (research `## Recommended Change`) and add the path form to the help block, in `.claude/hooks/` and `.codex/hooks/` and both bundle copies. Keep `-cmatch`, the anchors, slug rule, `..` guard, and the text `G[1-4]`. Done when the four helper files are byte-identical and neither gate file changed; in this task's check, the four brief rows added by [P1-T3] still fail, by name, until [P2-T2].
  - Context:
    - Edit: `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | `$script:OrchestrationGateUxRecordPattern`
    - Match: `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | `Test-OrchestrationGateUxRecordPath`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | `keeps the four copies of the ux-records helper byte-identical`
- [ ] [P2-T2] In the `.agents/skills/` sources, state the admitted write: the `Denied write` bullet of `ux-implementation-handoff` (keep the report-and-do-not-work-around rule), the `Preview and production code` exception list of `ux-orchestrate` (keep `.dev/ux/` and `.json`), and the `UX record leg` item of `execution-environment` (full path form; staging and commit still need a checkpoint). Run the harness generator (Invoke-HarnessGeneration), then copy each source to the codex bundle. The `Denied write` and `Preview and production code` bullets each name `handoff/handoff-input.json`, and a row set in the ux-records parity suite asserts that in all four copies of both skills (the existing `ux-skills-and-agents-contract` and `ux-implementation-handoff-skill-contract` suites are unaffected). Done when those rows pass, `-Check` reports no drift, and each source equals its bundle copy.
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | `Describe 'UX record path leg parity contracts (issue #1327)'`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | `states the admitted handoff input write in the <Label> bullet of <Path>`
- [ ] [P2-T3] Reword the `Handoff input` bullet under `## Limits` in `docs/ux-gated-workflow.md` to state that the file-tool write is admitted without a ready checkpoint while `git add` and `git commit` are not; keep the name `handoff-input.json`. Add a row to the ux-records parity suite asserting that this bullet names `handoff-input.json`, `git add`, and `git commit`. Done when that row and the UxAcceptance.Traceability suite pass.
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | `Describe 'UX record path leg parity contracts (issue #1327)'`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | `states that staging stays gated in the docs Handoff input bullet`
- [ ] [P2-T4] [phase-gate] Run the phase gate; the unit stage covers every Pester, pytest, and Jest test file under the test trees that names a file changed in Phases 1 and 2 (by file or skill name), plus `HarnessGeneration.RepoGate.Tests.ps1` and the two push-down resource contract pytest files. Done when it passes with zero failures, recorded in `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`.

### Phase 3 — Final QA

- [ ] [P3-T1] Run PoshQC format then analyze, the generator with `-Check`, and `pytest -n auto` through the launcher over the pytest files of the [P2-T4] union; restart on any rewrite or failure (observe `git status --porcelain` before and after format). Record the format, analyze, and `-Check` commands, exit codes, and finding counts in `<FEATURE>/evidence/qa-gates/final-static-powershell.<timestamp>.md`, and the pytest command, exit code, and counts in `<FEATURE>/evidence/qa-gates/final-pytest.<timestamp>.md`.
- [ ] [P3-T2] Run the full launcher `pester` suite with coverage. Record in `<FEATURE>/evidence/qa-gates/final-pester.<timestamp>.md`: counts, `Pass type:`, `Tier:`, `Restart reason:`, `Trigger files:`, `Duration seconds:`, and baseline, post-change, and changed-code (helper) coverage. Done when failures are zero, line coverage is at least 85 percent, and a local baseline shows no drop (a CI baseline is compared at S9).
- [ ] [P3-T3] Perform the self-review required by the `atomic-plan-contract` skill against the merge-base diff of `origin/main` and `HEAD` plus `git status --porcelain`, including the superseded-statements and multi-runtime edge-value rows, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`. Done when no row is FAIL.

## Write Set

- `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` (modify)
- `.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` (modify)
- `.agents/skills/ux-implementation-handoff/SKILL.md` (modify)
- `.claude/skills/ux-implementation-handoff/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-implementation-handoff/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-implementation-handoff/SKILL.md` (modify)
- `.agents/skills/ux-orchestrate/SKILL.md` (modify)
- `.claude/skills/ux-orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-orchestrate/SKILL.md` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
- `docs/ux-gated-workflow.md` (modify)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` (modify)

## Pre-Mortem

- Review checklists: a wider pattern could admit a second file; the literal name and near-miss rows of [P1-T1] to [P1-T3] prevent it, and no existing test is removed or weakened.
- Coverage: the only production change is one pattern in a function both suites execute; [P3-T2] records baseline and post-change figures.
- Mirror parity: four helper copies ([P2-T1]) and four copies of each skill and of the execution-environment brief ([P2-T2], which is the brief update) are checked by the parity suites, push-down contracts, and generator `-Check`.
- File size: the helper stays under 100 lines and the shared cases file stays well under 500.
- Test isolation: new rows are pure strings with no file, git, clock, or network access; gates use one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers, each re-run only after a fix.
- CI-only behavior: new paths use forward slashes and exact case for the case-sensitive Linux hook job; no job is added, so full CI stays within 15 minutes. A branch hook is proven by Pester, not by a live isolated-subagent write.
- Evidence: all artifacts are under `<FEATURE>/evidence/`; fail-before is recorded in [P1-T4] before the helper changes.

## Requirement Test Inventory

- R-001 | relative and absolute handoff input path admitted in the Claude gate | P1-T1, P2-T1 | TEST: exempts <Form>
- R-002 | Write and Edit admitted with no ready checkpoint | P1-T1, P2-T1 | TEST: AC-79 does not deny <Tool> of <Form> with no ready checkpoint
- R-003 | Codex relative and absolute path admitted | P1-T2, P2-T1 | TEST: classifies the record form <Form> as not an implementation path
- R-004 | Codex apply_patch of the path admitted | P1-T2, P2-T1 | TEST: AC-79 does not classify a patch with only exempt <Marker> markers
- R-005 | handoff-citations.json, other name, other extension, case variant stay denied | P1-T1, P1-T2, P1-T3 | TEST: does not exempt <Condition>
- R-006 | non-kebab slug, extra folder level, and .. segment stay denied | P1-T1, P1-T2, P1-T3 | TEST: classifies <Condition> as an implementation path
- R-007 | git add and git commit of the path stay implementation commands | P1-T1, P1-T2, P1-T3 | TEST: AC-80 classifies <Command> as an implementation command
- R-008 | helper copies byte-identical and G[1-4] preserved | P2-T1 | TEST: keeps the four copies of the ux-records helper byte-identical
- R-009 | help block lists the handoff input form | P1-T3, P2-T1 | TEST: states <Statement> in the helper help block
- R-010 | brief states the admitted write in every copy | P1-T3, P2-T2 | TEST: states <Statement> in brief copy <Copy>
- R-011 | handoff and orchestrate skills state the admitted write | P2-T2 | TEST: states the admitted handoff input write in the <Label> bullet of <Path>
- R-012 | docs Limits bullet rewritten and keeps the file name | P2-T3 | TEST: states that staging stays gated in the docs Handoff input bullet
- R-013 | generator reports no drift | P2-T2, P3-T1 | TEST: HarnessGeneration.RepoGate.Tests.ps1
- R-014 | enforce-ux-write-boundary unchanged | P3-T3 | NO-TEST: no file change; the self-review diff listing shows it
- PF-001 | neither preimplementation gate file changes | P2-T1, P3-T3 | NO-TEST: absence of a change; the merge-base diff listing of the self-review shows it
