# Research: preimplementation gate exemption for handoff-input.json (issue #1391)

## Current State

- `$script:OrchestrationGateUxRecordPattern` and `Test-OrchestrationGateUxRecordPath` are in `enforce-orchestration-preimplementation-gate-ux-records.ps1` (four copies: `.claude/hooks`, `.codex/hooks`, both bundles). `Test-ImplementationPath` calls it; otherwise `.json` is an implementation path. The comparison is `-cmatch`, anchored with `(?:^|/)` and `\z`, and any `..` segment returns false.
- No change to either gate file is needed. Codex `apply_patch` classification uses the same function.

## Recommended Change

Extend the one pattern:

`(?:^|/)\.dev/ux/(?:application-profile\.json|[a-z0-9]+(?:-[a-z0-9]+)*/(?:approvals/G[1-4]-[1-9][0-9]*(?:\.manifest)?|handoff/handoff-input)\.json)\z`

The existing anchors, case rule, slug rule and `..` guard then apply to the new form. Keep the text `G[1-4]` (the parity suite mutates it).

Rejected: a second literal or pattern in the helper or the gate. It adds a second matching rule with no benefit.

## Behavior

- Allowed without a ready checkpoint: Write, Edit, or `apply_patch` of `.dev/ux/<slug>/handoff/handoff-input.json`, relative or absolute (backslashes are normalized by the gate).
- Still gated: any other name or extension in `handoff/` (including `handoff-citations.json`), case variants, non-kebab slug, extra folder level, `..`, and `git add` / `git commit`.

## Statements That Become False

1. Helper help block (four copies): "Exempt path forms (the JSON record files ..., and nothing else)". Add the fourth form. The existing parity tokens must stay.
2. `ux-implementation-handoff` skill, `## Handoff Input`, "Denied write" bullet.
3. `ux-orchestrate` skill, `## Enforcement Boundaries`, "Preview and production code": the exception list is incomplete. Keep the tokens `.dev/ux/` and `.json` (asserted by `ux-skills-and-agents-contract.Tests.ps1`).
4. `execution-environment` brief, "UX record leg" item: lists three exempt forms.
5. `docs/ux-gated-workflow.md`, `## Limits`, "Handoff input". Reword, do not delete: `UxAcceptance.Traceability.Tests.ps1` requires `handoff-input.json` in that section.

Items 2-4: edit the `.agents` source, run the harness generator for `.claude`, and keep both bundles equal.

Unaffected: `ux-design` skill scratch-file sentence (about parameter and payload files) and `ux-orchestrate` "Staging limit".

## Tests

- No test found that asserts a deny of this path, and none found that asserts the "Denied write" wording. The Traceability row checks only the file name. Search covered `tests/` UX, claude-runtime contract, and gate parity case files.
- Add rows: both `...gate-ux-records.Tests.ps1` suites (exempt relative and absolute forms; negatives for other name, extension, case variant, `..`, extra level, `handoff-citations.json`, `git add` and commit) and `...gate.Parity.Cases.ps1`.
- Optional: a help-block and brief token row for the new form in `...ux-records.Parity.Tests.ps1` (that suite applies each row to all four brief copies).

## Other PreToolUse Hooks

- `enforce-ux-write-boundary`: confirmed with one qualification. Shipped profile patterns (`src/**`, `sidecar/**`, `previews/**`, `.storybook/**`, `mocks/**`) do not match, so the class is `other` and is not denied, including when `ux-state.json` is unreadable. It is denied when the application profile is unreadable or malformed (`ux-write-boundary-policy.ps1`, `Get-UxWriteBoundaryTargetCode`).
- `enforce-ux-agent-write-scope`: `ux-reviewer` is denied (rule U2, outside `review/`). Facilitator and designer protections do not name this path. The coordinator in the root session writes the file, so no effect.
- Others in the `Write|Edit` group target other file types or paths (test purity, batch budget, evidence locations, checkpoint, feature folder, Mermaid). The discovery gate acts on discovery agents. This is from registration and hook purpose, not a line-by-line read of each hook; no live write was run.

## Pre-Mortem

- Review checklists: a wider pattern admits more than one file. Keep `handoff/handoff-input` literal and add the negative rows.
- Coverage: the helper has one function already exercised by both suites; not expected to change coverage.
- Mirror parity: four helper copies and four copies of each skill and the brief must match; run the generator `-Check` and the parity suites.
- File size: not a concern for the helper (under 100 lines). The four helper copies exceed the direct-mode budget of three production PowerShell files, so use a checkpoint-backed route.
- Test isolation: rows are pure path strings with no file or git access.
- CI-only behavior: the Linux hook-suite job is case-sensitive; use forward slashes in new fixtures.
- Evidence: fail-before is available by running the new exempt rows against the present pattern; store under `<FEATURE>/evidence/regression-testing/`. A branch hook change is proven by Pester only, not by a live write from an isolated subagent.
