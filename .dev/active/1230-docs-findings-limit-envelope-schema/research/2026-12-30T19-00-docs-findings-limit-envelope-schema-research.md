# Research: docs-findings-limit-envelope-schema (Issue #1230)

- Issue: #1230
- Work mode: full-bug (preparation mode)
- Feature folder: `.dev/active/1230-docs-findings-limit-envelope-schema`
- Evidence basis: Read, Grep, and Glob over the worktree. No command was run; facts that need `git` are marked for the orchestrator.
- Filename note: the delegation named `research/research.md`, but the task-researcher SubagentStop hook requires `<timestamp>-<short-name>-research.md`. This file is the canonical copy. `research/research.md` has identical content and is a superseded duplicate for the orchestrator to remove. The task-researcher has no clock tool, so the stamp `2026-12-30T19-00` is taken from the session date and the spec's `Last Updated` value.

## 1. Current Behavior

### Truncation logic

- The truncation is in `Get-DocsOrderedFinding` (`.claude/lib/docs/DocsFinding.psm1`), not in `New-DocsCommandResult` itself. `Get-DocsOrderedFinding` de-duplicates findings by `Get-DocsFindingSortKey`, sorts them ordinally (artifact path, pointer, code, related ids, related paths, severity, message, next action), and, when more than `-Limit` (default `100`, `ValidateRange(1, 10000)`) remain, keeps the first `Limit` and appends one finding built by `New-DocsFinding -Code 'FINDINGS_LIMIT' -Severity 'error'` with the message `Findings were truncated to <Limit> of <total>.` and the next action `Resolve the reported findings and run the command again.`
- Severity is the sixth sort key, so errors are not sorted first; an error can fall beyond the bound. `DocsValidation.Tests.ps1` test `fails validation_result on an error beyond the finding bound` demonstrates that case.
- `New-DocsCommandResult` takes a caller-supplied `-ExitCode` (`ValidateSet(0, 1, 2, 3)`) and returns `[pscustomobject]@{ Command; ExitCode; Findings = (Get-DocsOrderedFinding -Finding $Finding); Result; Line }`. It applies the default limit of 100 and never revisits `ExitCode`.
- `ConvertTo-DocsEnvelopeText` writes `exit_code = [long] ExitCode` and `ok = (ExitCode -eq 0)`. `ConvertTo-DocsReportText` counts severities for the summary line.

### How exit codes are derived

There is no central severity-to-exit-code mapping. Each command computes its exit code before calling `New-DocsCommandResult`, usually from `Test-DocsFindingHasError` (error present means 1) or from a finding count:

- `DocsPageCheck.psm1` (`check`): exit 1 when `Test-DocsFindingHasError -Finding $all` is true, otherwise 0. `$all` is ordered with `-Limit 10000`, so it is not truncated and has no marker. A run with more than 100 warnings gets exit 0, and then `New-DocsCommandResult` appends the error marker. This is the defect path.
- `DocsSurfaceDeltaCommands.psm1` (`surface-delta`): exit 1 when `Test-DocsFindingHasError -Finding $outcome.Findings`. `$outcome.Findings` comes from `Get-DocsOrderedFinding` at the default limit in `DocsSurfaceDelta.psm1`, so more than 100 warnings make the internal error marker set exit 1 today. The marker turns a warning-only result into a failure.
- `DocsValidateCommands.psm1` (`validate`): `$exitCode` is 0 when `$validation.Ok`. `DocsValidation.psm1` orders with the finding count as the limit, so nothing is truncated, and `Ok = -not $hasError`. More than 100 warnings give exit 0 and an error marker in the envelope: the defect path.
- `DocsLedgerCommands.psm1` (`update-ledger` success): exit 0 with `@($outcome.Introduced) + $warnings`. This is the defect path when the set exceeds 100.
- `DocsProfileCommands.psm1` (`validate-profile`): exit 0 when `$check.Ok` and there are no root findings. `$check.Ok` comes from `DocsProfile.psm1`, which is `-not (Test-DocsFindingHasError)` over `Get-DocsOrderedFinding` at the default limit, so the marker also makes `Ok` false today.
- `DocsInventory.psm1`: exit 1 when any finding exists. `DocsReferenceWriter.psm1`: exit 1 when `Test-DocsFindingHasError`. `DocsProfileCommands.psm1` `init`: `$rootExitCode` is 1 when root findings exist.
- `Invoke-DocsCommand.ps1`: exit 2 and exit 3 results carry exactly one finding, `-Help` returns exit 0 with no finding, and the process exits with `$outcome.ExitCode`.

### Schema rule and exit-code vocabulary

In `.claude/lib/docs/schemas/v1/docs-command-envelope.schema.json`:

- `exit_code`: `{"type": "integer", "enum": [0, 1, 2, 3]}`.
- `findings`: `{"type": "array", "maxItems": 101, ...}`. The value is 100 plus one marker.
- `allOf[0]`: if `exit_code` is 0, then `ok` is `const true` and every `findings[].severity` is in `["warning", "info"]`; otherwise `ok` is `const false`.
- `allOf[1]`: exit 1 requires `findings` `minItems: 1`.
- `allOf[2]`: exit 2 or 3 requires `findings` with `minItems: 1` and `maxItems: 1`, and `result` `null`.
- `DocsSchemaContract.Tests.ps1` (`Envelope schema mutations`, case `exit_code 0 with an error finding`) confirms that the validator rejects an exit-0 error finding at `/findings/0/severity` with `DOCS_SCHEMA_VALUE_NOT_ALLOWED`.
- In the CLI, 0 is success, 1 is findings or failure, 2 is usage (`DOCS_CLI_ARGUMENTS`), and 3 is runtime (`DOCS_CLI_RUNTIME`, `DOCS_RUNTIME_UNSUPPORTED`).

## 2. Callers and Consumers

### `New-DocsCommandResult` callers (all in `.claude/lib/docs/`)

| File | Notes |
|---|---|
| `Invoke-DocsCommand.ps1` | Exit 3 runtime (two sites), exit 0 help, exit 2 usage (two sites). No truncation is reachable. |
| `DocsInventory.psm1` | Exit 1 or 3 failure paths; final result exit 1 when findings exist, otherwise 0. |
| `DocsLedgerCommands.psm1` | Exit 1, 2, and 3 failures; exit 0 coverage report with no findings; exit 0 `update-ledger` success with introduced findings and warnings (defect path). |
| `DocsPageCheck.psm1` | Exit 2 usage; exit 1 missing profile or invalid profile; final result through `Test-DocsFindingHasError` (defect path). |
| `DocsProfileCommands.psm1` | Exit 2 usage, exit 3 init, exit 0 or 1 `init` and `validate-profile`. |
| `DocsReferenceWriter.psm1` | `New-DocsReferenceCommandResult` wrapper; exit through `Test-DocsFindingHasError`. |
| `DocsSurfaceDeltaCommands.psm1` | Exit 2 usage, exit 1 failures, final result through `Test-DocsFindingHasError` over already-bounded findings. |
| `DocsValidateCommands.psm1` | Exit 2 usage, exit 1 failures, final exit from `$validation.Ok` (defect path). |

### Internal `Get-DocsOrderedFinding` default-limit callers

The fix changes how `Test-DocsFindingHasError` reads these results. Calls with the default limit of 100 are in `DocsAnalyzerRegistry.psm1` (three), `DocsPageFrontMatter.psm1`, `DocsProfile.psm1`, `DocsReferenceFrontMatter.psm1`, `DocsReferenceMarkers.psm1` (two), `DocsReferencePlan.psm1` (two), `DocsReferenceWriter.psm1`, `DocsSchema.psm1` (five), `DocsSurfaceDelta.psm1` (three), `DocsSurfaceDeltaCommands.psm1`, and `Invoke-DocsCommand.ps1` (`Test-DocsDispatchTable`).

Calls that cannot truncate, either `-Limit 10000` or a limit equal to the item count, are in `DocsPageCheck.psm1`, `DocsPageDiataxis.psm1`, `DocsPageOrphans.psm1`, `DocsLedger.psm1`, `DocsLedgerRules.psm1`, `DocsValidation.psm1`, `DocsEvidencePins.psm1`, `DocsParity.psm1`, and `DocsStaleness.psm1`.

### Other consumers

- TypeScript: `extensions/drm-harness/src/docs-command-envelope.ts` (`toEnvelope`, `parseDocsEnvelope`, `formatDocsSummary`) checks the key set, that `exit_code` is 0 to 3, that `ok` agrees with `exit_code`, that each finding has the right shape and a severity in `FINDING_SEVERITIES`, and that the envelope exit code equals the process exit code and the requested command. It does not apply the severity rule for exit 0, does not reference `FINDINGS_LIMIT`, and does not check `maxItems`. `extensions/drm-harness/src/mcp-handlers/docs-handlers.ts` (`handleDocsTool`) passes the envelope through unchanged: `ok` is the envelope `ok`, `summary` comes from `formatDocsSummary`, and `stderr_excerpt` is added only for exit 3. A warning marker is counted under `warnings=` in the MCP summary. No TypeScript change is required. `packages/mcp-server/` has no docs envelope or `FINDINGS_LIMIT` reference (Grep returned nothing).
- Hooks: `.claude/hooks/enforce-docs-complete-gate.ps1` reads the validation receipt (`validation_result`). The receipt comes from `DocsValidation.psm1`, which is not truncated, so the gate is unaffected. `.claude/hooks/validate-docs-role-output.ps1` does not read envelopes, findings, or `FINDINGS_LIMIT`.
- Docs pages, skills, and agents: Grep for `FINDINGS_LIMIT` over `docs/`, `.claude/skills/`, `.claude/agents/`, `.agents/`, and `.codex/` returned no match. Matches for "truncat" are in discovery-workflow skills, not in the docs library.
- Out of scope: the Python discovery runtime (`packages/discovery-runtime/src/drm_harness_discovery/findings.py`) has a separate `FINDINGS_LIMIT` marker that it requires to be `error`. It belongs to the discovery schemas, not to the docs envelope. The two will differ after this fix; record that, and do not change the discovery runtime.

## 3. Candidate Fixes

### (a) Non-zero exit when the error marker is appended

- This would make the envelope valid against the schema (exit 1 with at least one finding).
- It would override a caller-supplied `ExitCode` inside a factory whose contract takes the exit code as an input. A command with more than 100 warnings, which is a passing run, would exit 1. The MCP `ok` would become false and CI or gates that read the exit code would fail on warning volume alone. That penalizes truncation as if it were an error.
- It does not change the internal effect, in which the error marker makes `DocsProfile` `Ok` false and makes `surface-delta` exit 1 for warning-only sets.
- Rejected.

### (b) Change the marker severity

- (b1) Always `warning` or `info`: the envelope becomes valid, but errors dropped beyond the bound would be hidden. In internal callers that read `Test-DocsFindingHasError` on bounded output (`DocsProfile.psm1` `Ok`, `DocsSurfaceDeltaCommands.psm1`, `DocsReferenceWriter.psm1`), an error that sorts past position 100 would no longer register, so a failing result could read as passing. Rejected.
- (b2) Recommended: in `Get-DocsOrderedFinding`, the marker severity is `error` when any dropped finding (positions `Limit` and beyond in the ordered set) has severity `error`, and `warning` otherwise.

### Why (b2)

- Invariant: `Test-DocsFindingHasError(output) == Test-DocsFindingHasError(input)` for every call. If the input has an error, either a kept error remains or every error was dropped, in which case the marker is `error`. If the input has no error, the kept findings have none and the marker is `warning`. Bounding therefore never creates or removes an error.
- Schema: an exit-0 caller passes only `warning` and `info` findings, as required by the schema and by the callers' own derivation, so the marker is `warning` and the envelope is valid at up to 101 items. Exit 1 keeps `minItems: 1`. Exit 2 and 3 carry one finding and are never truncated.
- Callers that branch on the exit code are unchanged: no caller-supplied exit code is overridden.
- Truncation semantics: the marker states truthfully whether the hidden findings include an error.
- `warning` rather than `info` for the non-error case: truncation means findings are hidden, which needs the reader's attention. A maximum-dropped-severity rule (`info` when only `info` findings are dropped) would also be valid against the schema. The planner keeps `warning` unless the owner directs otherwise.
- Intended behavior changes, all corrections of results that the marker alone made false:
  - `surface-delta` with more than 100 warnings and no error now exits 0, where it exited 1 before.
  - `validate-profile` with more than 100 warning-only profile findings now gets `Ok` true and exits 0.
  - `check`, `validate`, and the `update-ledger` success path with more than 100 warnings now emit a schema-valid exit-0 envelope.

### Envelope schema

The schema does not need to change. `maxItems: 101` and the exit-0 severity rule stay as they are.

### Adjacent pre-existing edge, not required by the fix

When the input to `Get-DocsOrderedFinding` already holds a marker from an inner truncation (for example `surface-delta`, whose `$outcome.Findings` is already bounded to 101 and is bounded again by `New-DocsCommandResult`), the outer call truncates again and can emit two `FINDINGS_LIMIT` findings, and the total in the message counts the inner marker. Under (b2) the invariant still holds, because an inner `error` marker counts as a dropped or kept error. The planner records this edge and adds a test that pins the double-bound severity outcome. It does not redesign marker merging in this item.

### Rejected alternatives (summary)

- (a) Exit-code override in `New-DocsCommandResult`: it overrides caller contracts and fails passing runs.
- (b1) An unconditional non-error marker: it hides dropped errors from internal `Test-DocsFindingHasError` callers.
- A fail-fast guard in `New-DocsCommandResult` that throws on exit 0 with an error finding: it does not fix the defect and turns it into a runtime error (exit 3).

## 4. Existing Tests and Disposition Under (b2)

| Test | Asserts | Disposition |
|---|---|---|
| `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1`, `Get-DocsOrderedFinding`, `bounds the findings at Limit and appends one FINDINGS_LIMIT error finding` | 5 findings with `-Limit 3` give 4 findings, the last is `FINDINGS_LIMIT` with severity `error`. | Unchanged and passing. The `New-TestFinding` default severity is `error`, so the dropped findings are errors and the marker stays `error`. The title remains accurate. |
| `DocsFinding.Tests.ps1`, the other `Get-DocsOrderedFinding`, `Test-DocsFindingHasError`, `New-DocsCommandResult`, and `ConvertTo-DocsReportText` cases | Ordering, empty input, the ok rule, byte identity, the summary line. | Unaffected; no case truncates. |
| `tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1`, `fails validation_result on an error beyond the finding bound` | The receipt is unbounded with no marker; in `Get-DocsOrderedFinding -Limit 100` no non-marker error is kept. | Unchanged and passing. The planner may add an assertion that the marker in `$bounded` has severity `error`, because the dropped set holds the only error. |
| `tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1`, `Envelope schema mutations`, case `exit_code 0 with an error finding` | The schema rejects an exit-0 error. | Unchanged; the schema is unchanged. |
| Envelope validity checks in `DocsInventory.Tests.ps1`, `DocsLedgerCommands.Tests.ps1`, `DocsLedgerCommands.UpdateLedger.Tests.ps1`, `DocsPageCheck.Tests.ps1`, `DocsReferenceIntegration.Tests.ps1`, `DocsSurfaceDeltaCommands.Tests.ps1`, `DocsValidateCommands.Tests.ps1`, `Invoke-DocsCommand.Tests.ps1`, `DocsCompleteIntegration.Tests.ps1`, `DocsInventory.PythonNative.Tests.ps1` | `Test-DocsArtifactText -ArtifactKind 'docs-command-envelope'` returns no finding. | Unaffected. Grep for counts near 100 and 101 found no fixture in these suites that exceeds 100 findings. |
| `DocsPageCheck.Tests.ps1`, `DocsProfile.Tests.ps1`, `DocsValidateCommands.Families.Tests.ps1` (`Get-DocsOrderedFinding` order) | Ordering only. | Unaffected. |
| TypeScript: `extensions/drm-harness/test/docs-command-envelope.test.ts`, `test/mcp-handlers/docs-handlers.test.ts`, `test/mcp-server.docs.test.ts`, `test/repo-automation-execute-docs.test.ts` | Fixture envelopes; `exit_code` and `ok` checks. | Unaffected; none references `FINDINGS_LIMIT`. |

New tests the plan should add (no temporary files; in-memory findings only):

1. `DocsFinding.Tests.ps1`: the marker is `warning` when every dropped finding is `warning` or `info`, including a case where a kept finding is an `error`.
2. `DocsFinding.Tests.ps1`: the marker is `error` when the only error is among the dropped findings.
3. `DocsFinding.Tests.ps1`: `Test-DocsFindingHasError` returns the same value for input and output across the bound. Cover the three cases above; seeded random sets are optional.
4. `DocsFinding.Tests.ps1`: `New-DocsCommandResult -ExitCode 0` with 101 distinct warnings gives 101 findings, the last a `warning` `FINDINGS_LIMIT`, and `ExitCode` 0.
5. Schema-level regression: the envelope text of case 4, passed to `Test-DocsArtifactText -ArtifactKind 'docs-command-envelope'`, returns no finding. The natural home is `DocsSchemaContract.Tests.ps1`, which already builds `$script:Composed` through `DocsSchema.psm1`; it must import `DocsFinding.psm1` explicitly for `New-DocsCommandResult` and `ConvertTo-DocsEnvelopeText`. Also check exit 1 with 150 findings that include a dropped error: the marker is `error`, and the result is at most 101 items and valid.
6. The double-bound edge: `Get-DocsOrderedFinding` over an already bounded set with a warning marker yields no `error`.

Fail-before: test 5, and test 4's severity assertion, fail on the current tree, where the marker is `error` and the schema returns `DOCS_SCHEMA_VALUE_NOT_ALLOWED` at `/findings/100/severity`. This is the regression proof.

## 5. Mirrors and Contract Tests

- Production copies of `DocsFinding.psm1` (Glob `**/DocsFinding.psm1`): `.claude/lib/docs/DocsFinding.psm1` and `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1`. There is no `.agents` or `.codex` copy, and the module header states the mirror is byte-identical.
- The file is listed in `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`. The fix adds no file, so the manifest needs no change.
- Contract tests to run after the edit: `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` (equal bundle text), `test_push_down_claude_pack_manifest_completeness.py`, and `test_push_down_pack_manifest_dependency_closure.py` (no new `$PSScriptRoot` dependency is expected).
- The schema file and its bundle copy do not change.
- Orchestrator to confirm: the current byte identity of the two `DocsFinding.psm1` copies, for example `git diff --no-index --stat` on the two paths, before the edit.

## 6. Coverage Configuration

- `config/poshqc-coverage.json` roots include `.claude/lib`, so `.claude/lib/docs/DocsFinding.psm1` is in the Pester coverage population. The bundle copy is under `extensions/`, which is not a root, so it is not measured.
- The test file is `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1`, which mirrors `.claude/lib/docs/`. `config/poshqc-shard-weights.json` lists `DocsFinding`. A new test file would be assigned to a shard automatically; adding tests to existing files is preferred.
- PowerShell gate: 85% line coverage per changed file, no branch gate. The new `error` and `warning` marker branches are covered by tests 1 and 2.

## 7. Production-File Count

Two production files: `.claude/lib/docs/DocsFinding.psm1` and its bundle mirror `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1`. The `.DESCRIPTION` of `Get-DocsOrderedFinding`, which states "one FINDINGS_LIMIT error finding is appended", is updated in the same file. No TypeScript, schema, hook, skill, or docs page change. Two PowerShell production files are within the direct-mode budget of three.

## Numeric Derivation Evidence

Numeric claim: the fix touches 2 production files.

- Complete Family: every file that defines or emits the docs-library `FINDINGS_LIMIT` marker and must change under (b2), including bundle mirrors under `extensions/drm-harness/resources/` and any `.agents` or `.codex` copy.
- Exhaustive Search Scope: the whole worktree.
- Inclusion Rules: a production (non-test, non-`.dev`) file whose code constructs the docs `FINDINGS_LIMIT` finding or decides its severity.
- Exclusion Rules: test files; `.dev/` feature records; `packages/discovery-runtime/` (a separate marker under the discovery schema, out of scope); the envelope schema, which is unchanged.
- Primary Search Strategy or Query Expression: Glob `**/DocsFinding.psm1`.
- Primary Member Set: `.claude/lib/docs/DocsFinding.psm1`; `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1`.
- Primary Count: 2.
- Cross-check Search Strategy or Query Expression: Grep `New-DocsCommandResult|Test-DocsFindingHasError|Get-DocsOrderedFinding|FINDINGS_LIMIT` (count mode) over the worktree, filtered to production paths outside `.dev/`, `tests/`, and `packages/discovery-runtime/`, keeping the files whose matches include the literal `'FINDINGS_LIMIT'` construction (the files with 12 matches: the definition site).
- Cross-check Member Set: `.claude/lib/docs/DocsFinding.psm1`; `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1`.
- Cross-check Count: 2.
- Member-set Comparison: the normalized sets are identical (the same two paths), so the count of 2 stands.

## Pre-Mortem

- Review checklists: a reviewer could flag a behavior change in `surface-delta` (exit 1 to exit 0 for warning-only sets above 100) and `validate-profile` as unscoped. Mitigation: the plan lists these as intended corrections in the spec scope, and the PR body states them.
- Coverage: the new severity branch in `Get-DocsOrderedFinding` could be left uncovered on one side. Mitigation: tests 1 and 2 cover both the `error` and the `warning` marker paths, and the per-file line figure for `DocsFinding.psm1` is read from `artifacts/pester/powershell-coverage.xml` and compared with the Phase 0 baseline.
- Mirror parity: an edit to `.claude/lib/docs/DocsFinding.psm1` without the bundle copy fails `test_push_down_claude_resource_contracts.py`. Mitigation: one task edits both copies byte-identically and runs the push-down contract tests. The execution-environment brief states no fact this fix changes, so no brief update is needed.
- File size: `DocsFinding.psm1` (283 lines) and `DocsFinding.Tests.ps1` (246 lines) are far below 500. If the schema regression test goes into `DocsSchemaContract.Tests.ps1`, the planner checks its line count against the 700 and 800 tiers first.
- Test isolation: a new schema test that imports `DocsFinding.psm1` into `DocsSchemaContract.Tests.ps1` must remove it in `AfterAll`, as `DocsFinding.Tests.ps1` does, so that `Invoke-PoshQCLeakScan` and same-shard suites see no residual module state. No temporary files; findings are built in memory.
- CI-only behavior: the tests are pure and in-memory with no paths, drive letters, or `origin/main` reads, so the Linux hook-suite job and the Windows shards behave the same. The suites are under `tests/scripts/claude-lib/docs`, which the Windows Pester shards run.
- Evidence: the fail-before proof must show the schema rejection (`DOCS_SCHEMA_VALUE_NOT_ALLOWED` at `/findings/100/severity`) on the current tree before the fix. Mitigation: the plan records a task-check run of the new test before the code change under `evidence/regression-testing/`, with `Timestamp`, `Command`, `EXIT_CODE`, and `Output Summary`.
