# Preflight Fixes, Round Two (Issue #1307)

Timestamp: 2026-12-31T02-06
Plan: .dev/active/1307-pester-slow-files-and-lane-tags/plan.2026-12-30T20-23.md
Command: env -u VIRTUAL_ENV poetry -C <worktree root> run python scripts/dev_tools/validate_orchestration_artifacts.py plan <plan path>
EXIT_CODE: 0
Output Summary: Round-one defects confirmed resolved (DD-5 mechanical outcome, [P4-T5] for R12 with the gate moved to [P4-T6], lowercase-tag case in [P1-T1]). Four trivial defects fixed in task text and the Design Decisions preamble; no task was added, removed, or reordered. The Python CLI plan validator passes before and after the fixes.

## Round-One Defect Confirmation

1. DD-5 states a fixed outcome for an unsupported profile rule (no tracked change, a profile-after entry, escalation); [P4-T1] to [P4-T4] reference it and no task stops for a plan revision.
2. Spec R12 is implemented by [P4-T5] with a mechanical 20% share rule, three named test rows in the change branch, a decision record in both branches, and the `DocsInventoryProperties.Tests.ps1` comment disposition; [P4-T6] is the Phase 4 gate.
3. [P1-T1] carries the lowercase `-Tag 'integration'` case as a regression guard that passes before and after the change; the previous expression uses the case-insensitive `-match`, so the stated pass-before outcome holds.

## Fixes

1. [P1-T1] | literal formatting | `Get-TestCadenceTaggedLane` is not in the `Export-ModuleMember` list of `TestCadenceDiagnostic.psm1`, and `-Lane` is mandatory. The task now states that the new rows call it inside `InModuleScope TestCadenceDiagnostic` with `-Lane` built by `Get-TestExecutionExcludedLane`. The asserted rows and outcomes are unchanged.
2. [P2-T1] | stale anchor | `scripts/powershell/PoshQC/README.md` has no parameter table; parameters are documented as bullets under `## Configuration`. The task now names a bullet in that section beside the `Lane exclusions (issue #1158)` bullet.
3. DD-5 and [P5-T3] | citation correction | AC-9 depends only on the R10 change of [P4-T3]. When the DD-5 rule for R10 does not hold, AC-9 cannot be met, and [P5-T3] had no N/A provision for it, so its no-FAIL acceptance could not be met in that branch. DD-5 and [P5-T3] now name AC-9 alongside AC-10 for the R10 branch, using the escalation mechanism DD-5 already defines. The branch in which the change is made is unaffected. Classification note: this is recorded as trivial because it applies DD-5's existing outcome to the one criterion coupled to R10 and changes no assertion in the supported branch; the orchestrator may treat it as substantive.
4. [P5-T3] | citation correction | The plan's `## CI-Dependent Criteria` section assigns the PR-head parts of AC-11 and AC-14 to the orchestrator at S9, but [P5-T3] listed only AC-8, AC-12, and AC-17 as CI-dependent. [P5-T3] now states that the AC-11 and AC-14 rows evaluate their in-branch parts and that their CI-dependent parts are not a FAIL ground.
