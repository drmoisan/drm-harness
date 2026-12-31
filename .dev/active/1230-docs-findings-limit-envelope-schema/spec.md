# 2026-11-23-docs-findings-limit-envelope-schema (Spec)

- **Issue:** #1230
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-30T18-59
- **Status:** Draft
- **Version:** 0.2

## Context
A docs command that produces more than 100 findings exits 0 with output that breaks its schema. `New-DocsCommandResult` appends an `error` `FINDINGS_LIMIT` finding when the finding set exceeds its default limit of 100, but it leaves `ExitCode` at 0, while the envelope schema requires every finding of an exit-0 envelope to be `warning` or `info`.

Environment:
- OS/version: any (observed by code reading on Windows 11, PowerShell 7.6)
- Python version: not applicable (PowerShell docs library)
- Command/flags used: any docs command routed through `.claude/lib/docs/Invoke-DocsCommand.ps1` (for example `docs-check`, `coverage`, `validate`) whose finding set holds more than 100 `warning` or `info` findings
- Data source or fixture: a docs profile and snapshot that produce more than 100 non-error findings

Impact / Severity:
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low


## Repro & Evidence
Steps to Reproduce:
1. Build a docs estate whose command run yields more than 100 findings, all of severity `warning` or `info`.
2. Run the command through `Invoke-DocsCommand.ps1` with `-Json`.
3. Validate the emitted envelope against `.claude/lib/docs/schemas/v1/docs-command-envelope.schema.json`.

Expected:
Either the exit code is non-zero when an `error` finding is present, or the truncation marker is not an `error` finding, so that the envelope satisfies its own schema (exit 0 implies only `warning` and `info` findings).

Actual:
The envelope carries 101 findings, the last of which is an `error` `FINDINGS_LIMIT` finding, and the exit code is 0. The envelope therefore fails the schema rule that an exit-0 envelope carries no `error` finding.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: found by code reading in `New-DocsCommandResult` (`.claude/lib/docs/DocsFinding.psm1`) during research for issue #1221; recorded as Decision 13 of that item.


## Scope & Non-Goals
- In scope:
  - The severity of the `FINDINGS_LIMIT` marker that `Get-DocsOrderedFinding` in `.claude/lib/docs/DocsFinding.psm1` appends when it truncates a finding set.
  - The `.DESCRIPTION` text of `Get-DocsOrderedFinding`, which currently states that one `FINDINGS_LIMIT` error finding is appended.
  - The byte-identical bundle mirror `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1`.
  - New Pester tests in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` and `tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1`.
  - The intended behavior corrections listed under `### Boundaries and invariants to preserve`, which follow from the fix and are part of this item's scope.
- Out of scope / non-goals:
  - Any change to `docs-command-envelope.schema.json` or its bundle copy; `maxItems: 101` and the exit-0 severity rule stay as they are.
  - Any change to `New-DocsCommandResult`'s handling of the caller-supplied `ExitCode`; no exit code is recomputed or overridden.
  - A redesign of marker merging when a set that already holds a `FINDINGS_LIMIT` marker is bounded again (the double-bound edge). This item pins the current outcome with a test only.
  - Changes to the TypeScript envelope consumers (`extensions/drm-harness/src/docs-command-envelope.ts`, `extensions/drm-harness/src/mcp-handlers/docs-handlers.ts`), hooks, skills, agents, or docs pages.
- Explicitly excluded systems, integrations, or datasets:
  - The Python discovery runtime (`packages/discovery-runtime/src/drm_harness_discovery/findings.py`) and its separate `FINDINGS_LIMIT` marker, which its own schema requires to be `error`. After this fix the docs marker and the discovery marker differ; that difference is intended and is not changed here.

## Root Cause Analysis
The truncation is performed by `Get-DocsOrderedFinding` in `.claude/lib/docs/DocsFinding.psm1`, which `New-DocsCommandResult` calls with the default limit of 100. When more than `Limit` distinct findings remain, it keeps the first `Limit` and appends a `FINDINGS_LIMIT` finding with the fixed severity `error`. `New-DocsCommandResult` takes its `ExitCode` from the caller and does not revisit it. Callers derive the exit code from the untruncated set (for example through `Test-DocsFindingHasError`), so a warning-only set above the limit is given exit 0, and the appended `error` marker then violates the envelope schema rule that exit 0 carries only `warning` and `info` findings (`allOf[0]` of `docs-command-envelope.schema.json`).

The same fixed `error` severity also has an internal effect: callers that read `Test-DocsFindingHasError` over an already bounded set (`DocsProfile.psm1` `Ok`, `DocsSurfaceDeltaCommands.psm1`) treat a warning-only set above the limit as failing. The defect is independent of documentation families and affects every docs command; issue #1221 does not reach it and does not change it.


## Proposed Fix

### Design summary (what changes where):
Adopt research recommendation (b2). In `Get-DocsOrderedFinding`, the appended `FINDINGS_LIMIT` marker has severity `error` when any dropped finding (the ordered, de-duplicated findings beyond position `Limit`) has severity `error`, and severity `warning` otherwise. The marker code, message (`Findings were truncated to <Limit> of <total>.`), next action, and position (last) are unchanged. The envelope schema is unchanged, and `New-DocsCommandResult` continues to pass the caller-supplied `ExitCode` through without modification.

Rejected alternatives, recorded in the research: (a) forcing a non-zero exit code when the marker is appended, because it overrides caller contracts and fails passing runs on warning volume alone; (b1) an unconditional non-error marker, because it hides dropped errors from internal `Test-DocsFindingHasError` callers; a fail-fast guard in `New-DocsCommandResult`, because it converts the defect into a runtime failure instead of fixing it.

### Boundaries and invariants to preserve:
- Invariant: for every call, `Test-DocsFindingHasError(output) == Test-DocsFindingHasError(input)`, where input is the `-Finding` argument and output is the `Get-DocsOrderedFinding` result. Bounding never creates or removes an error.
- Schema validity: an exit-0 caller passes only `warning` and `info` findings, so the marker is `warning` and the envelope is valid at up to 101 items. Exit 1 keeps at least one finding. Exit 2 and exit 3 results carry one finding and are never truncated.
- No caller-supplied exit code is overridden.
- Ordering, de-duplication, the `Limit` parameter contract (default 100, `ValidateRange(1, 10000)`), and the marker's message and next action are unchanged.
- Intended behavior corrections (results that the fixed `error` marker alone made false):
  - `surface-delta` with more than 100 warning or info findings and no error now exits 0, where it exited 1 before.
  - `validate-profile` with more than 100 warning-only profile findings now reports `Ok` true and exits 0.
  - `check`, `validate`, and the `update-ledger` success path with more than 100 warning or info findings now emit a schema-valid exit-0 envelope.
- Double-bound edge (pre-existing, pinned, not redesigned): when the input already holds a `FINDINGS_LIMIT` marker from an inner truncation and is bounded again, the outer call can emit two `FINDINGS_LIMIT` findings and the total in its message counts the inner marker. Under (b2) the invariant still holds because an inner `error` marker counts as a kept or dropped error. This item adds a test that pins the severity outcome only.

### Dependencies or blocked work:
- None. The fix does not depend on issue #1221 and does not block it.

### Implementation strategy (what changes, not sequencing):
	
#### Files/modules to change:
- `.claude/lib/docs/DocsFinding.psm1` (production).
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1` (bundle mirror, kept byte-identical to the source).
- `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` (new tests).
- `tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1` (new schema-level regression tests; imports `DocsFinding.psm1` explicitly and removes it in `AfterAll`).

#### Functions/classes/CLI commands impacted:
- `Get-DocsOrderedFinding`: marker severity selection and `.DESCRIPTION` text.
- Indirectly, through unchanged callers: `New-DocsCommandResult` and every docs command whose result exceeds 100 findings (`check`, `validate`, `update-ledger`, `surface-delta`, `validate-profile`), and every internal default-limit caller of `Get-DocsOrderedFinding` that reads `Test-DocsFindingHasError` on the bounded output.

#### Data flow and validation changes:
- After ordering and de-duplication, when the count exceeds `Limit`, the marker severity is computed from the dropped slice: `error` if any dropped finding has severity `error`, otherwise `warning`. No other data flow changes.

#### Error handling and logging updates:
- No new errors, logging, or telemetry. Parameter validation is unchanged.

#### Rollback/feature-flag considerations (if applicable):
- No feature flag. Rollback is a revert of the change to both `DocsFinding.psm1` copies and the added tests.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:
- `Get-DocsOrderedFinding -Finding <findings> [-Limit <int>]` returns an array of at most `Limit + 1` findings. When truncation occurs, the last element is a `FINDINGS_LIMIT` finding whose `severity` is `error` if any dropped finding is `error`, and `warning` otherwise.
- `New-DocsCommandResult` and `ConvertTo-DocsEnvelopeText` output shapes are unchanged.

#### Required configuration keys and defaults:
- None. The default limit of 100 is unchanged.

#### Backward-compatibility expectations:
- The envelope schema and the TypeScript consumers are unchanged. A `warning` marker is counted under `warnings=` in the MCP summary produced by `formatDocsSummary`; no consumer references `FINDINGS_LIMIT`.
- The behavior changes listed under intended behavior corrections are the only externally visible differences.

#### Performance constraints (latency/throughput/memory):
- The severity check scans the dropped slice once; the added cost is linear in the dropped count and negligible relative to the existing sort.

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access): callers that pass exit 0 pass only `warning` and `info` findings, as the schema and their own exit-code derivation require. No existing test fixture exceeds 100 findings outside the truncation tests identified in the research.
- Constraints (budget, performance, compatibility): the two `DocsFinding.psm1` copies stay byte-identical; tests use in-memory findings only and create no temporary files; test files stay below the 700-line advisory tier.
- External dependencies (services, libraries, releases): none.

## Data / API / Config Impact
- User-facing or API changes: the `FINDINGS_LIMIT` marker in docs envelopes and reports is `warning` when no dropped finding is `error`. Exit codes change only for the intended corrections (`surface-delta`, `validate-profile`).
- Data or migration considerations: none.
- Logging/telemetry updates (if any): none.
- Compatibility notes (CLI flags, config schemas, versioning): no CLI flag, schema, or version change. The pack manifest `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` needs no change because no file is added.

## Test Strategy
Seeded from issue:

- [ ] Unit coverage areas: `New-DocsCommandResult` with 101 non-error findings asserts that the result is schema-valid (either a non-zero exit code or a non-error truncation marker).
- [ ] Integration scenario to retest: envelope schema validation of a command result above the limit.
- [ ] Manual verification notes: confirm the MCP docs handlers (`docs-handlers.ts`) render the chosen shape.

- Regression tests to add or update:
  - `DocsFinding.Tests.ps1`: `New-DocsCommandResult -ExitCode 0` with 101 distinct warnings yields 101 findings, the last a `warning` `FINDINGS_LIMIT`, and `ExitCode` 0.
  - `DocsSchemaContract.Tests.ps1`: the envelope text of that result passed to `Test-DocsArtifactText -ArtifactKind 'docs-command-envelope'` returns no finding. On the current tree this fails with `DOCS_SCHEMA_VALUE_NOT_ALLOWED` at `/findings/100/severity`; the fail-before run is the regression proof.
- Unit tests (Pester) for the fixed behavior and boundaries:
  - The marker is `warning` when every dropped finding is `warning` or `info`, including a case where a kept finding is `error`.
  - The marker is `error` when the only `error` is among the dropped findings.
  - `Test-DocsFindingHasError` returns the same value for input and output across the bound, for the three cases: no error, error only among kept findings, error only among dropped findings.
  - The existing test `bounds the findings at Limit and appends one FINDINGS_LIMIT error finding` remains unchanged and passing.
- Edge cases and negative scenarios (invalid inputs, missing data, boundary values):
  - Exactly `Limit` findings: no marker is appended.
  - Exit 1 with 150 findings including a dropped `error`: the marker is `error`, the result has at most 101 findings, and the envelope is schema-valid.
  - Double-bound edge: `Get-DocsOrderedFinding` over an already bounded, warning-only set that carries a `warning` marker yields no `error` finding.
- Error handling and logging verification: parameter validation of `Get-DocsOrderedFinding` and `New-DocsCommandResult` is unchanged; existing tests cover it.
- Coverage impact and targets for changed lines/modules: line coverage of `.claude/lib/docs/DocsFinding.psm1` at or above 85%, read from `artifacts/pester/powershell-coverage.xml`; both marker severity branches covered. PowerShell has no branch-coverage gate.
- Toolchain commands to run (format → lint → type-check → test): PowerShell formatting (`Invoke-Formatter`), PSScriptAnalyzer, the Pester suite, and the push-down contract tests `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, and `test_push_down_pack_manifest_dependency_closure.py`.
- Manual validation steps (if required): confirm by reading `formatDocsSummary` and `handleDocsTool` that a `warning` marker is rendered as a warning in the MCP summary; no code change is expected.


## Acceptance Criteria
- [x] `Get-DocsOrderedFinding` in `.claude/lib/docs/DocsFinding.psm1` appends a `FINDINGS_LIMIT` marker with severity `error` when any dropped finding has severity `error`, and severity `warning` otherwise, verified by new Pester tests in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` that cover a warning-and-info-only dropped set (including a kept `error`) and a set whose only `error` is dropped.
- [x] A Pester test in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` asserts `Test-DocsFindingHasError(output) == Test-DocsFindingHasError(input)` across the bound for an input with no error, an input whose errors are all kept, and an input whose only error is dropped.
- [x] A Pester test in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` asserts that `New-DocsCommandResult -ExitCode 0` with 101 distinct warning findings returns 101 findings, the last being a `warning` `FINDINGS_LIMIT` marker, and `ExitCode` 0.
- [x] A Pester test in `tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1` asserts that the envelope text of the exit-0, 101-warning result passed to `Test-DocsArtifactText -ArtifactKind 'docs-command-envelope'` returns no finding, and a second test asserts that an exit-1 result built from 150 findings with a dropped `error` has at most 101 findings, an `error` marker, and a schema-valid envelope.
- [x] Fail-before regression evidence is recorded under `.dev/active/1230-docs-findings-limit-envelope-schema/evidence/regression-testing/` with `Timestamp`, `Command`, `EXIT_CODE`, and `Output Summary`, showing that the new schema-level test fails on the unfixed tree with `DOCS_SCHEMA_VALUE_NOT_ALLOWED` at `/findings/100/severity` and passes after the fix.
- [x] A Pester test in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` pins the double-bound edge: `Get-DocsOrderedFinding` over an already bounded warning-only set that carries a `warning` `FINDINGS_LIMIT` marker yields no `error` finding; marker merging is not redesigned.
- [x] The existing test `bounds the findings at Limit and appends one FINDINGS_LIMIT error finding` in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` and the existing `Envelope schema mutations` case `exit_code 0 with an error finding` in `tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1` pass without modification.
- [x] The `.DESCRIPTION` of `Get-DocsOrderedFinding` states the conditional marker severity (`error` when a dropped finding is `error`, otherwise `warning`) and no longer states that an error finding is always appended.
- [x] `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1` is byte-identical to `.claude/lib/docs/DocsFinding.psm1`, verified by `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` passing.
- [x] `docs-command-envelope.schema.json` and its bundle copy are unchanged, and `New-DocsCommandResult` passes the caller-supplied `ExitCode` through unchanged, verified by the branch diff.
- [x] Line coverage of `.claude/lib/docs/DocsFinding.psm1` is at or above 85% in `artifacts/pester/powershell-coverage.xml`, with both the `error` and the `warning` marker branches executed.
- [x] The Pester gate completes with no new failures relative to the Phase 0 baseline, and formatting and PSScriptAnalyzer stages pass in the same clean toolchain pass.

## Risks & Mitigations
- Technical or operational risks:
  - A reviewer could read the `surface-delta` and `validate-profile` exit-code changes as unscoped behavior changes.
  - One marker severity branch could be left uncovered.
  - An edit to one `DocsFinding.psm1` copy without the other fails the push-down contract test.
  - A new import of `DocsFinding.psm1` in `DocsSchemaContract.Tests.ps1` could leak module state into same-shard suites.
- Mitigations and rollbacks:
  - The intended behavior corrections are listed in this spec and are to be stated in the PR body.
  - Separate tests cover the `error` and `warning` marker paths, and the per-file coverage figure is compared with the Phase 0 baseline.
  - Both copies are edited in one task and the push-down contract tests are run afterward.
  - The schema test file removes the imported module in `AfterAll`. Rollback is a revert of the branch.

## Rollout & Follow-up
- Release/rollout steps: merge through the standard PR flow; the bundle mirror is delivered to destination repositories by the next push-down.
- Post-fix monitoring or clean-up tasks: a follow-up issue may be opened to redesign marker merging for the double-bound edge if it is judged worth changing; it is not required by this fix.
- Links: issue #1230 (https://github.com/drmoisan/drm-copilot/issues/1230); related issue #1221 (Decision 13); research `.dev/active/1230-docs-findings-limit-envelope-schema/research/2026-12-30T19-00-docs-findings-limit-envelope-schema-research.md`.
