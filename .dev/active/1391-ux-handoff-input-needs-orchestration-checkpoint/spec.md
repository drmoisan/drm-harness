# ux-handoff-input-needs-orchestration-checkpoint (Spec)

- **Issue:** #1391
- **Parent (optional):** none (follows epic #1325, decision CD-2)
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T11-51
- **Status:** Draft
- **Version:** 0.1

## Context
- The last step of the UX workflow writes `.dev/ux/<workflow-slug>/handoff/handoff-input.json`. The preimplementation gate denies that write without a ready orchestration checkpoint, so the workflow cannot finish on its own.
- Environments: Claude Code and Codex file-tool writes, all supported systems. Severity: medium. Observed on `main` at `5dcb9339e`.

## Repro & Evidence
1. Use a checkout without a ready orchestration checkpoint.
2. Write `.dev/ux/example/handoff/handoff-input.json` with the file tool.

Expected: the write is admitted, as UX approval records are. Actual: it is denied with `PREIMPLEMENTATION_GATE_BLOCKED`, deterministically.

## Scope & Non-Goals
- In scope: admit a file-tool write of exactly that path in the Claude and Codex gates (owner-approved single addition, 2027-01-02), and correct the statements this makes false.
- Out of scope: any other file in `handoff/` (including `handoff-citations.json`), any other name, extension, or case variant, and any path with `..`. `git add` and `git commit` stay implementation operations.
- `enforce-ux-write-boundary` is not changed unless a test proves that it blocks this write. Research found that it does not.

## Root Cause Analysis
- `$script:OrchestrationGateUxRecordPattern`, used by `Test-OrchestrationGateUxRecordPath`, admits only the application profile and the records and manifests under `approvals/`. Any other `.json` is classified as an implementation path by `Test-ImplementationPath`.

## Proposed Fix
- Extend that one pattern in `enforce-orchestration-preimplementation-gate-ux-records.ps1` with the literal `handoff/handoff-input` alternative, and add the form to the help block. Apply the same bytes to the `.claude`, `.codex`, and bundle copies.
- Preserve the `-cmatch` comparison, the anchors, the kebab-case slug rule, the `..` guard, and the text `G[1-4]` (the parity suite mutates it). Neither gate file changes.
- Correct these statements (edit the `.agents` source, run the harness generator, keep bundles equal):
  - `ux-implementation-handoff` skill, "Denied write" bullet.
  - `ux-orchestrate` skill, "Preview and production code" exception list (keep the `.dev/ux/` and `.json` tokens).
  - `execution-environment` skill, "UX record leg" item.
  - `docs/ux-gated-workflow.md`, `## Limits`, "Handoff input" (reword; keep the file name).
- Rollback: revert the change. No data, configuration, or version-dependent condition is involved.

## Assumptions, Constraints, Dependencies
- No existing test is weakened or removed. No condition depends on a version string.
- Full CI completes within 15 minutes.
- The mirrored helper copies exceed the direct-mode production-file budget, so delivery uses a checkpoint-backed route.
- A branch hook change is proven by Pester, not by a live write from an isolated subagent.

## Test Strategy
- Add exempt and denied rows to `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1`, the same-named suite under `tests/scripts/codex-hooks/`, and `enforce-orchestration-preimplementation-gate.Parity.Cases.ps1`.
- Optionally add help-block and brief token rows to `...gate-ux-records.Parity.Tests.ps1`, and a class `other` row for the write boundary only if it is cheap.
- Record fail-before (new exempt rows against the present pattern) under `<FEATURE>/evidence/regression-testing/`.
- Run the PowerShell format, analyze, and Pester loop, and the generator with `-Check`.

## Acceptance Criteria
- [ ] With no ready checkpoint, the Claude and Codex `...gate-ux-records.Tests.ps1` suites pass rows that admit `.dev/ux/<workflow-slug>/handoff/handoff-input.json` as a relative path, as an absolute path, and through Codex `apply_patch`.
- [ ] The same suites pass rows that keep these denied: `handoff-citations.json`, another name, another extension, a case variant, a non-kebab slug, an extra folder level, a `..` segment, and `git add` and `git commit` of the admitted path.
- [ ] `enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` and `enforce-orchestration-preimplementation-gate.Parity.Tests.ps1` pass with the helper copies byte-identical, and the helper help block lists the `handoff-input.json` form.
- [ ] The skill, brief, and docs statements listed under Proposed Fix describe the admitted write in every copy, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift.

## Risks & Mitigations
- A wider pattern could admit more than the one file. Mitigation: keep the literal file name and the denied rows above.

## Rollout & Follow-up
- Ships with the next extension release and push-down. No monitoring or clean-up task.
- Links: https://github.com/drmoisan/drm-harness/issues/1391 and `research/2027-01-02T16-55-handoff-input-gate-exemption-research.md`.
