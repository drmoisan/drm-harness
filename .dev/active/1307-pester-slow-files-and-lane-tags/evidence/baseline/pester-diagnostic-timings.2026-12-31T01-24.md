Timestamp: 2026-12-31T01-24
Command: gh run download 52841640722 -n poshqc-test-results-shard-<1..6>; Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 52841640722; per-testsuite and per-testcase times read from the six pester-junit.xml files
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- diagnose exits 1 with DIAGNOSTIC_FAILED on the green CI push run 52841640722 on main (head e263b6165); parallel PARALLEL_OK (6 workers, 6 shards); lanes DIAGNOSTIC_LANE_IN_UNIT_RUN (9 files); outliers DIAGNOSTIC_OUTLIER (9 files, median 0.618 s, threshold 60 s).

## Diagnose output
```json
{"schema_version":1,"command":"diagnose","exit_code":1,"errors":[],"run_id":52841640722,"suites":[{"suite":"pester","status":"fail","reason":"DIAGNOSTIC_FAILED","local_run_scope":null,"checks":[{"check":"parallel","status":"pass","reason":"PARALLEL_OK","files":[],"worker_count":6,"shard_count":6},{"check":"lanes","status":"fail","reason":"DIAGNOSTIC_LANE_IN_UNIT_RUN","files":[{"path":"tests/scripts/claude-hooks/test-execution-policy.Tests.ps1","lane":"integration"},{"path":"tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1","lane":"integration"},{"path":"tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1","lane":"integration"},{"path":"tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1","lane":"integration"},{"path":"tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1","lane":"integration"},{"path":"tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1","lane":"integration"},{"path":"tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1","lane":"integration"},{"path":"tests/scripts/claude-lib/docs/DocsReferenceIntegration.Tests.ps1","lane":"integration"},{"path":"tests/scripts/codex-hooks/hook-dispatch.Tests.ps1","lane":"integration"}]},{"check":"outliers","status":"fail","reason":"DIAGNOSTIC_OUTLIER","files":[{"path":"tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1","seconds":503.086},{"path":"tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1","seconds":128.882},{"path":"tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1","seconds":120.3},{"path":"tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1","seconds":186.39},{"path":"tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1","seconds":157.523},{"path":"tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1","seconds":60.523},{"path":"tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1","seconds":115.863},{"path":"tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1","seconds":112.377},{"path":"tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1","seconds":72.592}],"median_seconds":0.618,"threshold_seconds":60.0}]}]}

```

## Per-file JUnit timings (CI run 52841640722)

Per-shard summed testsuite time (s): {"shard-1": 763.3, "shard-2": 464.5, "shard-3": 405.9, "shard-4": 822.4, "shard-5": 423.5, "shard-6": 776.3}

### tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1
- testsuite seconds: 503.1; testcases: 683; shards: ['shard-1']; sum of testcase seconds: 219.8
  - 14.66s  discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1 complies with the baseline isolation form for every closure seam
  - 9.22s  discovery guard (both hook surfaces).AC-4 tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1 complies with the baseline isolation form for every closure seam
  - 8.34s  discovery guard (both hook surfaces).AC-5 process-spawning report codex-hooks
  - 6.01s  discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/hook-dependency-failure.SpecialCases.Tests.ps1 complies with the baseline isolation form for every closure seam
  - 4.99s  discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/hook-release-allowance-context.Tests.ps1 complies with the baseline isolation form for every closure seam
  - 4.65s  discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1 complies with the baseline isolation form for every closure seam
  - 3.64s  discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Tests.ps1 complies with the baseline isolation form for every closure seam
  - 3.58s  discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-absolute-paths.Tests.ps1 complies with the baseline isolation form for every closure seam

### tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1
- testsuite seconds: 128.9; testcases: 25; shards: ['shard-2']; sum of testcase seconds: 128.8
  - 64.74s  hook-imported modules write nothing to the success or warning stream (issue #792).N2: mirror findings equal repository findings
  - 32.32s  hook-imported modules write nothing to the success or warning stream (issue #792).N1: mirror reports no success- or warning-stream write in any module or helper imported by a registered hook
  - 31.55s  hook-imported modules write nothing to the success or warning stream (issue #792).N1: repository reports no success- or warning-stream write in any module or helper imported by a registered hook
  - 0.02s  hook-imported modules write nothing to the success or warning stream (issue #792).N3: discovers registered PreToolUse and SubagentStop hooks from both registrations
  - 0.02s  hook-imported modules write nothing to the success or warning stream (issue #792).N6: reports an offender in a module imported transitively by a synthetic registered hook
  - 0.01s  hook-imported modules write nothing to the success or warning stream (issue #792).N8: does not report a Write-Output in a registered entry script dot-sourced by another hook
  - 0.01s  hook-imported modules write nothing to the success or warning stream (issue #792).N7: does not report a Write-Output in a registered entry script invoked directly
  - 0.01s  hook-imported modules write nothing to the success or warning stream (issue #792).N5: does not report Write-Verbose

### tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1
- testsuite seconds: 120.3; testcases: 816; shards: ['shard-3']; sum of testcase seconds: 120.1
  - 2.06s  hook dependency guard structural completeness (issue #786).S4: repository claude PreToolUse .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 leaves no transitive edge uncovered or non-terminating
  - 2.05s  hook dependency guard structural completeness (issue #786).S5: mirror claude PreToolUse .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 pre-loads every runtime edge under a guard
  - 2.03s  hook dependency guard structural completeness (issue #786).S4: mirror claude PreToolUse .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 leaves no transitive edge uncovered or non-terminating
  - 2.01s  hook dependency guard structural completeness (issue #786).S4: repository codex PreToolUse .codex/hooks/enforce-orchestration-preimplementation-gate.ps1 leaves no transitive edge uncovered or non-terminating
  - 1.99s  hook dependency guard structural completeness (issue #786).S5: repository claude PreToolUse .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 pre-loads every runtime edge under a guard
  - 1.60s  hook dependency guard structural completeness (issue #786).S4: mirror claude PreToolUse .claude/hooks/enforce-pr-author-skill.ps1 leaves no transitive edge uncovered or non-terminating
  - 1.60s  hook dependency guard structural completeness (issue #786).S5: mirror claude PreToolUse .claude/hooks/enforce-pr-author-skill.ps1 pre-loads every runtime edge under a guard
  - 1.57s  hook dependency guard structural completeness (issue #786).S5: repository claude SubagentStop .claude/hooks/validate-orchestrator-output.ps1 pre-loads every runtime edge under a guard

### tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1
- testsuite seconds: 186.4; testcases: 92; shards: ['shard-4']; sum of testcase seconds: 186.1
  - 10.00s  PreToolUse dispatcher per-hook parity (issue #1159).claude envelope write-oversize-test-file yields the same per-hook and combined decisions in both modes
  - 9.91s  PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-direct-test-runner yields the same per-hook and combined decisions in both modes
  - 9.59s  PreToolUse dispatcher per-hook parity (issue #1159).codex envelope bash-standalone-merge yields the same per-hook and combined decisions in both modes
  - 9.44s  PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-direct-issue-create yields the same per-hook and combined decisions in both modes
  - 9.42s  PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-dangerous-pattern yields the same per-hook and combined decisions in both modes
  - 9.32s  PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-poetry-outside-venv yields the same per-hook and combined decisions in both modes
  - 9.19s  PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-allow yields the same per-hook and combined decisions in both modes
  - 7.93s  PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-missing-tool-input yields the same per-hook and combined decisions in both modes

### tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1
- testsuite seconds: 157.5; testcases: 10; shards: ['shard-4']; sum of testcase seconds: 157.4
  - 26.71s  named import-failure handler exemptions guard (issue #786).G2: mirror reports no scoped import-failure handler outside the named-exemption list
  - 26.64s  named import-failure handler exemptions guard (issue #786).G1: mirror finds every named handler exemption at its handler site
  - 26.36s  named import-failure handler exemptions guard (issue #786).G3: mirror finds the deny code of every named handler exemption in its deny path
  - 26.30s  named import-failure handler exemptions guard (issue #786).G2: repository reports no scoped import-failure handler outside the named-exemption list
  - 25.82s  named import-failure handler exemptions guard (issue #786).G3: repository finds the deny code of every named handler exemption in its deny path
  - 25.50s  named import-failure handler exemptions guard (issue #786).G1: repository finds every named handler exemption at its handler site
  - 0.04s  named import-failure handler exemptions guard (issue #786).GF1: reports a named exemption whose handler site no longer exists
  - 0.03s  named import-failure handler exemptions guard (issue #786).GF3: reports a named exemption whose deny code no longer appears in its deny path

### tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1
- testsuite seconds: 60.5; testcases: 3; shards: ['shard-5']; sum of testcase seconds: 47.5
  - 23.35s  generate-reference split of a family above the budget.updates a listed existing split page in place and leaves an unchanged group page untouched
  - 12.45s  generate-reference split of a family above the budget.writes the index at the family path plus one page per group, each at or below 921,600 UTF-8 bytes
  - 11.74s  generate-reference split of a family above the budget.reports a stale listed split page as REFERENCE_SPLIT_GROUP_STALE and neither writes nor deletes it

### tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1
- testsuite seconds: 115.9; testcases: 8; shards: ['shard-6']; sum of testcase seconds: 101.0
  - 46.98s  Inventory snapshot properties over both corpora.property: inputs of 1,048,575 and 1,048,576 bytes are accepted and 1,048,577 bytes yields the over-bound code with no element and no inputs entry
  - 36.38s  Inventory snapshot properties over both corpora.property: the snapshot text is byte-identical under permuted ListFile order and repeated builds with a fixed clock
  - 7.00s  Inventory snapshot properties over both corpora.property: marker values in every TOML, template env, JSON Schema and YAML value position never appear in the snapshot text and element properties carry only key and shape names
  - 5.03s  Ordinal ordering under a differing culture.property: App and app stay distinct and the element, input and diagnostic order equals ordinal order with CurrentCulture set to a culture whose collation differs
  - 3.71s  Inventory snapshot properties over both corpora.property: an unclassifiable Python input yields PYTHON_LEXER_UNCLASSIFIED with no element from that file while another file keeps its elements
  - 0.95s  Inventory snapshot properties over both corpora.property: every element_id equals Get-DocsElementId of its kind, path and declaration and every element records analysis_method scanner
  - 0.77s  Inventory snapshot properties over both corpora.property: every source_sha256 equals Get-DocsDeclarationSha256 over the captured text and line_range; an edit inside the range changes it, an edit outside or a line-ending variant does not, and an architecture-component changes for an edit anywhere
  - 0.22s  Corpus census.every CORPUS_CODES code has at least one python corpus expected_diagnostics entry, every expected code in both corpora matches the 1020 grammar, and the four IN_TEST_ROWS are proven in test code

### tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1
- testsuite seconds: 112.4; testcases: 21; shards: ['shard-6']; sum of testcase seconds: 111.1
  - 10.41s  update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.emits schema-valid byte-identical Json envelopes
  - 9.68s  update-ledger set-disposition and remove-entry.exits 1 naming the missing owner or target for deferred
  - 9.18s  update-ledger set-disposition and remove-entry.exits 1 with DOCS_UPDATE_TARGET_INVALID for an absent element or limit
  - 6.67s  update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.set-dimension creates the row and derives evidence_pin_ids
  - 6.45s  update-ledger set-disposition and remove-entry.removes matrix rows and pins of a dropped binding
  - 6.42s  update-ledger set-disposition and remove-entry.remove-entry removes the entry, rows and pins
  - 6.41s  update-ledger set-disposition and remove-entry.remove-entry removes the entry, rows and pins of an element that left the snapshot
  - 6.25s  update-ledger set-disposition and remove-entry.exits 0 when only pre-existing errors for other elements exist and carries no error finding

### tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1
- testsuite seconds: 72.6; testcases: 26; shards: ['shard-6']; sum of testcase seconds: 71.0
  - 12.84s  validate.makes zero WriteText calls without WriteReceipt in every mode
  - 8.87s  validate.emits schema-valid byte-identical Json envelopes
  - 4.63s  validate.writes only the receipt at validation_receipt on pass and on fail with WriteReceipt
  - 4.50s  validate.exits 1 with null result when the profile does not load
  - 4.34s  validate receipt revision rule against HEAD (issue #1169).reports DOCS_RECEIPT_REVISION_REJECTED beginning with RECEIPT_SOURCE_DRIFT and writes no receipt
  - 4.32s  validate receipt revision rule against HEAD (issue #1169).reports DOCS_RECEIPT_REVISION_REJECTED beginning with RECEIPT_REVISION_NOT_ANCESTOR and writes no receipt
  - 4.29s  validate receipt revision rule against HEAD (issue #1169).reports DOCS_RECEIPT_REVISION_REJECTED beginning with RECEIPT_REVISION_UNRESOLVED and writes no receipt
  - 4.02s  validate.pins the receipt revision to the Revision argument

### tests/scripts/claude-hooks/test-execution-policy.Tests.ps1
- testsuite seconds: 1.3; testcases: 212; shards: ['shard-1']; sum of testcase seconds: 1.2
  - 0.04s  test-execution-policy helper .codex/hooks/test-execution-policy.ps1 (issue #1158).merge semantics.merges objects by key and replaces arrays
  - 0.04s  test-execution-policy helper .codex/hooks/test-execution-policy.ps1 (issue #1158).suite command builder.adds no exclusion for a bats suite
  - 0.02s  test-execution-policy helper .codex/hooks/test-execution-policy.ps1 (issue #1158).lane selection.returns $null for runner pester and arguments @('-Tag', 'Unit')
  - 0.02s  test-execution-policy helper .claude/hooks/test-execution-policy.ps1 (issue #1158).merge semantics.keeps a one-element array as an array after the merge
  - 0.02s  test-execution-policy helper .codex/hooks/test-execution-policy.ps1 (issue #1158).defaults.returns every default when no configuration text exists
  - 0.02s  test-execution-policy helper .claude/hooks/test-execution-policy.ps1 (issue #1158).suite command builder.leaves the pester command unchanged when no extras are supplied
  - 0.02s  test-execution-policy helper .claude/hooks/test-execution-policy.ps1 (issue #1158).lane selection.returns golden for runner mstest and arguments @('--filter', 'TestCategory=Golden')
  - 0.02s  test-execution-policy helper .claude/hooks/test-execution-policy.ps1 (issue #1158).defaults.gives pytest the exact command words poetry run pytest -n auto

### tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1
- testsuite seconds: 0.6; testcases: 12; shards: ['shard-2']; sum of testcase seconds: 0.6
  - 0.36s  Invoke-HookDispatchRunner (per-process).starts pwsh -NoProfile -File with the payload on stdin through the default process seam
  - 0.09s  Invoke-HookDispatchRunner (in-process).runs every later hook when the first hook denies
  - 0.03s  Invoke-HookDispatchRunner (in-process).invokes the resolved hook script with the default call and reads its exit code
  - 0.02s  Invoke-HookDispatchRunner (in-process).captures the success, warning and information streams after the Console.Out text
  - 0.01s  Invoke-HookDispatchRunner (in-process).maps a terminating error to a non-blocking error
  - 0.01s  Invoke-HookDispatchRunner (in-process).restores stdin, error writer, output writer and location after a hook that throws
  - 0.01s  Invoke-HookDispatchRunner (in-process).replays the payload on stdin for every hook
  - 0.01s  Invoke-HookDispatchRunner (in-process).captures error records and the error writer as stderr

### tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1
- testsuite seconds: 3.4; testcases: 12; shards: ['shard-2']; sum of testcase seconds: 0.5
  - 0.13s  Seed from prepared items.orders the cohorts into the fixture cohort table
  - 0.13s  Seed from prepared items.assesses item 1101 as cleared and fresh with admit_prepared
  - 0.04s  Seed from prepared items.assesses item 1102 as cleared and fresh with admit_prepared
  - 0.03s  Seed from prepared items.builds the committed scheduling record
  - 0.03s  Seed from prepared items.accepts the seeded orchestrator cohort table
  - 0.02s  Add a half-prepared item.reports stage spec and resumes preparation at plan
  - 0.02s  Seed from prepared items.reuse-edges reuses the committed record for a matching plan hash
  - 0.02s  Seed from prepared items.reuses recorded edges read by ref from the plan branch for a matching plan hash

### tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1
- testsuite seconds: 1.0; testcases: 6; shards: ['shard-2']; sum of testcase seconds: 0.9
  - 0.70s  Invoke-HookCostProcessSet.starts every hook concurrently with the payload on stdin and reports count, CPU, wall and max exit code
  - 0.10s  Invoke-MeasureHookProcessCost.uses the default reader against the repository root
  - 0.05s  Invoke-MeasureHookProcessCost.samples every scenario of both runtimes and returns the report lines
  - 0.02s  Invoke-MeasureHookProcessCost.propagates a scenario derivation failure
  - 0.02s  Invoke-MeasureHookProcessCost.passes the report to the writer when an output path is given
  - 0.00s  Invoke-HookCostProcessSet.returns zero processes for a scenario without hooks

### tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1
- testsuite seconds: 0.3; testcases: 25; shards: ['shard-3']; sum of testcase seconds: 0.2
  - 0.03s  TestCadenceDiagnostic lanes check (DG-3).TCD-LANES-CLASSIFIER-SEAM takes its suffixes from Get-TestExecutionExcludedLane
  - 0.02s  TestCadenceDiagnostic parallel check (DG-2).TCD-PARALLEL-SINGLE-WORKER fails with 0 worker(s)
  - 0.02s  TestCadenceDiagnostic diagnose command.TCD-NO-CLOCK reads no clock
  - 0.02s  TestCadenceDiagnostic lanes check (DG-3).TCD-LANES-PESTER-TAG adds a file tagged Integration
  - 0.01s  TestCadenceDiagnostic parallel check (DG-2).TCD-PARALLEL-PASS passes with two shard JUnit files that ran tests
  - 0.01s  TestCadenceDiagnostic diagnose command.TCD-NOT-RUN gives not-run with DIAGNOSTIC_ARTIFACTS_UNAVAILABLE when the artifact seam fails
  - 0.01s  TestCadenceDiagnostic parallel check (DG-2).TCD-PARALLEL-NO-JUNIT fails when no JUnit artifact is configured
  - 0.01s  TestCadenceDiagnostic diagnose command.TCD-LOCAL-RUN-SCOPE-INFORMATIONAL reports the run-scope record without changing the status

### tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1
- testsuite seconds: 42.7; testcases: 12; shards: ['shard-5']; sum of testcase seconds: 42.7
  - 26.04s  Every registered Codex PreToolUse handler accepts every tool name its matcher admits.allows every registered handler for every tool name its own matcher admits
  - 7.84s  Every registered Codex PreToolUse handler accepts every tool name its matcher admits.fails closed with exit 2 for invalid JSON on every registered handler
  - 7.68s  Every registered Codex PreToolUse handler accepts every tool name its matcher admits.fails closed with exit 2 for empty stdin on every registered handler
  - 1.04s  Every registered Codex PreToolUse handler accepts every tool name its matcher admits.reports enforce-completion-consistency in its own stderr rather than its neighbour
  - 0.02s  Every registered Codex PreToolUse handler accepts every tool name its matcher admits.registers one PreToolUse table invoking the dispatcher in command and command_windows
  - 0.02s  Every registered Codex PreToolUse handler accepts every tool name its matcher admits.AC-20 zero registrations return an empty array that is not null
  - 0.01s  Every registered Codex PreToolUse handler accepts every tool name its matcher admits.parses at least three matcher groups and every registered handler from config.toml
  - 0.01s  Every registered Codex PreToolUse handler accepts every tool name its matcher admits.AC-20 one registration returns an array of count one

### tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1
- testsuite seconds: 17.5; testcases: 3; shards: ['shard-6']; sum of testcase seconds: 16.1
  - 10.21s  docs-complete integration.exits 0 with a pass receipt after set-disposition Write and pin Write
  - 3.14s  docs-complete integration.exits 0 with a pass receipt on the complete fixture
  - 2.79s  docs-complete integration.exits 1 with a fail receipt naming the undocumented element and the stale page

### tests/scripts/claude-lib/docs/DocsReferenceIntegration.Tests.ps1
- testsuite seconds: 36.0; testcases: 15; shards: ['shard-6']; sum of testcase seconds: 35.1
  - 3.85s  generate-reference with the 1021 check command.passes check again after seeded prose is inserted around and between blocks and the pages are regenerated (seed 11)
  - 3.77s  generate-reference with the 1021 check command.passes check again after seeded prose is inserted around and between blocks and the pages are regenerated (seed 23)
  - 3.76s  generate-reference with the 1021 check command.passes check again after seeded prose is inserted around and between blocks and the pages are regenerated (seed 101)
  - 3.68s  generate-reference determinism and block removal.gives identical written page texts and envelope bytes across two runs and a shuffled element order
  - 3.64s  generate-reference with the 1021 check command.passes check again after seeded prose is inserted around and between blocks and the pages are regenerated (seed 47)
  - 3.61s  generate-reference with the 1021 check command.passes check again after seeded prose is inserted around and between blocks and the pages are regenerated (seed 211)
  - 2.67s  generate-reference with the 1021 check command.passes check with zero findings after -Write and a README.md entry page
  - 2.53s  generate-reference determinism and block removal.removes the block of an element that leaves the snapshot, reports it, exits 0 and keeps every other line

### tests/scripts/codex-hooks/hook-dispatch.Tests.ps1
- testsuite seconds: 0.9; testcases: 33; shards: ['shard-6']; sum of testcase seconds: 0.7
  - 0.38s  Invoke-CodexHookDispatchRunner.starts pwsh -NoProfile -File with the payload on stdin through the default process seam
  - 0.04s  Invoke-CodexHookDispatchRunner.runs every later hook when the first hook denies
  - 0.04s  Invoke-CodexHookDispatchRunner.maps a hook that ends without exit to exit code 0
  - 0.03s  Invoke-CodexHookDispatchRunner.restores stdin, error writer, output writer and location after a hook that throws
  - 0.03s  Test-CodexHookDispatchMatcher.admits apply_patch when the matcher admits Edit or Write
  - 0.02s  Read-CodexHookDispatchRegistry.blocks a bad-isolation registry with HOOK_DISPATCH_BLOCKED
  - 0.02s  Invoke-CodexHookDispatchRunner.invokes the resolved hook script with the default call and reads its exit code
  - 0.02s  Read-CodexHookDispatchRegistry.parses the Codex command shape with its timeout and defaults isolation to per-process
