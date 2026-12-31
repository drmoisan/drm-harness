# Preflight Fixes (merged tree)

Timestamp: 2026-12-31T23-29
Plan: .dev/active/1293-coordinator-cannot-adopt-external-child/plan.2026-12-30T20-22.md

## Fix 1

- Location: `## Existing Tests That Assert Changed Surfaces (dispositions)`
- Defect class: incomplete citation list
- Observation: the section did not name `NestingDepthContract.Tests.ps1` or fifteen other suites that read the skill, the agent, or the rule. Each asserts text, registrations, or byte identity that the plan's additive edits preserve, so no task, file set, or asserted value depends on the omission.
- Change made: one disposition entry for `NestingDepthContract.Tests.ps1`, and grouped entries for six Pester suites, eight pytest suites, and one Jest suite, each with disposition unchanged and the reason.

## Fix 2

- Location: the same section and [P1-T2]
- Defect class: incomplete anchor (seam set of the cited model suite)
- Observation: `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` discovers every suite in `tests/scripts/claude-hooks/` and requires baseline mocks in the outermost `BeforeAll`. The plan did not cite it, and [P1-T2] did not state where the seams are registered.
- Change made: a disposition entry was added, and [P1-T2] states that the seams are registered in the outermost `BeforeAll` with the `EpicStateIsolation.Baseline.Helpers.ps1` dot-source, as the cited suite does. The cases and outcomes are unchanged.
