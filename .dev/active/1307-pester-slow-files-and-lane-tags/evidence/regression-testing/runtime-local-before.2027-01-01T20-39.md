Timestamp: 2027-01-01T20-39
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <file> (one run per file, 19 files); pwsh -NoProfile -File SCRATCH/x-stopwatch.ps1 -File <file>
EXIT_CODE: 0
Output Summary: before figures of the 19 affected unit files, without coverage, on the unedited tree of commit 329a59462. Every run exited 0 with zero failures. The slowest local file is the epic-state isolation guard (82.2 s).

# Local before figures, without coverage

Local figures come from scoped launcher runs without coverage on a shared host (load average 5 to 16). They give a ratio only; the 60-second limit applies to CI figures. CI figures are testsuite seconds of the CI shards, which measure coverage.

Measurement methods:

- Testsuite and per-`It` seconds: the shard JUnit report of the scoped run.
- `BeforeDiscovery` and `BeforeAll` seconds: a SCRATCH stopwatch script that runs the discovery and setup blocks of the file without the test bodies.
- Process starts: a PATH shim for `git`, `gh`, `pwsh`, `bash`, and `python3`, without the launcher's own start. PowerShell places its own folder first on PATH, so the shim does not see a `pwsh` start made from a test. The Parity file is the only file that makes them; its count is taken from the rows that its discovery block generates: 316 per-hook processes, 28 dispatcher processes, and 2 module-load processes (346 `pwsh` starts) in addition to the 54 `git` starts of the table.

| File | Cases | Testsuite s | `BeforeDiscovery` s | `BeforeAll` s | Process starts | CI run 53187705660 s | Slowest CI evidence-table s |
|---|---|---|---|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 716 | 82.2 | 20.18 | 20.09 | 0 | 333.5 | 654.9 |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 25 | 26.4 | 0.01 | 0.00 | 0 | 255.0 | 255.2 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 816 | 27.9 | 0.07 | 0.00 | 0 | 113.2 | 217.5 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 92 | 36.3 | 0.06 | 0.01 | 54 git | 126.1 | 194.8 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 10 | 17.8 | 0.00 | 0.00 | 0 | 62.0 | 167.3 |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 3 | 5.9 | 0.00 | 0.62 | 0 | 113.6 | 116.2 |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 21 | 36.1 | 0.00 | 1.33 | 0 | 110.5 | 111.5 |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 8 | 29.5 | 0.00 | 0.35 | 0 | 108.8 | 108.5 |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 12 | 30.8 | 0.00 | 0.38 | 0 | 99.3 | 101.4 |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 58 | 9.6 | 0.00 | 0.04 | 0 | 86.3 | 88.7 |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 8 | 9.1 | 0.00 | 0.04 | 0 | 75.6 | 74.6 |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | 26 | 24.9 | 0.00 | 0.96 | 0 | 71.0 | 70.5 |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | 10 | 26.7 | 0.00 | 0.08 | 0 | 49.1 | 83.6 |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | 46 | 9.4 | 0.00 | 0.01 | 0 | 17.9 | 65.0 |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 308 | 17.5 | 0.02 | 0.16 | 0 | 83.8 | not an outlier |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 308 | 16.1 | 0.01 | 0.18 | 0 | 38.2 | not an outlier |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1` | 11 | 0.5 | 0.00 | 0.01 | 0 | 0.8 | not an outlier |
| `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` | 32 | 0.7 | 0.00 | 0.01 | 0 | 0.8 | not an outlier |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1` | 4 | 0.5 | 0.00 | 0.01 | 0 | 1.0 | not an outlier |

## CI-only entries

The local launcher refuses lane files, so these have CI figures only.

| Entry | CI run 53187705660 s | Slowest CI evidence-table s |
|---|---|---|
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` (excluded by file suffix) | 67.4 | 71.5 |
| R7 lane blocks of `PreToolUseDispatch.Parity.Tests.ps1` (per-hook parity and module loading), which move to `PreToolUseDispatch.Parity.Integration.Tests.ps1` | 125.8 (sum of its cases) | inside the 194.8 of the file |

## Per-`It` seconds

Cases of 0.5 s or more are listed by name; the remaining cases of a file are given as a count and a sum.

### `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`

- 2.29: discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1 complies with the baseline isolation form for every closure seam
- 1.45: discovery guard (both hook surfaces).AC-5 process-spawning report codex-hooks
- 1.16: discovery guard (both hook surfaces).AC-4 tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1 complies with the baseline isolation form for every closure seam
- 1.07: discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1 complies with the baseline isolation form for every closure seam
- 0.88: discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/hook-dependency-failure.SpecialCases.Tests.ps1 complies with the baseline isolation form for every closure seam
- 0.71: discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/hook-release-allowance-context.Tests.ps1 complies with the baseline isolation form for every closure seam
- 0.70: discovery guard (both hook surfaces).AC-4 tests/scripts/claude-hooks/hook-command-invocation.Issue824Regression.Tests.ps1 complies with the baseline isolation form for every closure seam
- 709 other cases: 24.07 in total, longest 0.49

### `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1`

- 10.53: hook-imported modules write nothing to the success or warning stream (issue #792).N1: repository reports no success- or warning-stream write in any module or helper imported by a registered hook
- 10.37: hook-imported modules write nothing to the success or warning stream (issue #792).N2: mirror findings equal repository findings
- 5.05: hook-imported modules write nothing to the success or warning stream (issue #792).N1: mirror reports no success- or warning-stream write in any module or helper imported by a registered hook
- 22 other cases: 0.18 in total, longest 0.04

### `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`

- 0.51: hook dependency guard structural completeness (issue #786).S4: repository claude PreToolUse .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 leaves no transitive edge uncovered or non-terminating
- 815 other cases: 27.06 in total, longest 0.49

### `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1`

- 1.92: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-direct-test-runner yields the same per-hook and combined decisions in both modes
- 1.83: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-dangerous-pattern yields the same per-hook and combined decisions in both modes
- 1.82: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-direct-issue-create yields the same per-hook and combined decisions in both modes
- 1.71: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-allow yields the same per-hook and combined decisions in both modes
- 1.70: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-poetry-outside-venv yields the same per-hook and combined decisions in both modes
- 1.53: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope bash-direct-test-runner yields the same per-hook and combined decisions in both modes
- 1.47: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope bash-standalone-merge yields the same per-hook and combined decisions in both modes
- 1.43: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope bash-worktree-removal yields the same per-hook and combined decisions in both modes
- 1.41: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope bash-missing-tool-input yields the same per-hook and combined decisions in both modes
- 1.39: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope write-allow yields the same per-hook and combined decisions in both modes
- 1.38: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope bash-unknown-launcher-context yields the same per-hook and combined decisions in both modes
- 1.37: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope bash-allow yields the same per-hook and combined decisions in both modes
- 1.36: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope write-oversize-test-file yields the same per-hook and combined decisions in both modes
- 1.36: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope bash-poetry-outside-venv yields the same per-hook and combined decisions in both modes
- 1.32: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope agent-allow yields the same per-hook and combined decisions in both modes
- 1.30: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope patch-non-canonical-evidence yields the same per-hook and combined decisions in both modes
- 1.29: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope patch-allow yields the same per-hook and combined decisions in both modes
- 1.21: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope write-non-canonical-evidence yields the same per-hook and combined decisions in both modes
- 1.14: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope write-missing-tool-input yields the same per-hook and combined decisions in both modes
- 1.08: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope bash-missing-tool-input yields the same per-hook and combined decisions in both modes
- 1.03: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope patch-missing-tool-input yields the same per-hook and combined decisions in both modes
- 1.02: PreToolUse dispatcher module loading (issue #1159).loads each stateless shared module once per call
- 0.97: PreToolUse dispatcher per-hook parity (issue #1159).claude envelope agent-missing-tool-input yields the same per-hook and combined decisions in both modes
- 0.75: PreToolUse dispatcher module loading (issue #1159).loads each stateless shared module once per call
- 0.58: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope mcp-allow yields the same per-hook and combined decisions in both modes
- 0.55: PreToolUse dispatcher per-hook parity (issue #1159).codex envelope mcp-missing-tool-input yields the same per-hook and combined decisions in both modes
- 66 other cases: 2.10 in total, longest 0.48

### `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1`

- 5.94: named import-failure handler exemptions guard (issue #786).G1: repository finds every named handler exemption at its handler site
- 2.75: named import-failure handler exemptions guard (issue #786).G1: mirror finds every named handler exemption at its handler site
- 2.26: named import-failure handler exemptions guard (issue #786).G3: mirror finds the deny code of every named handler exemption in its deny path
- 2.26: named import-failure handler exemptions guard (issue #786).G2: repository reports no scoped import-failure handler outside the named-exemption list
- 2.18: named import-failure handler exemptions guard (issue #786).G3: repository finds the deny code of every named handler exemption in its deny path
- 2.18: named import-failure handler exemptions guard (issue #786).G2: mirror reports no scoped import-failure handler outside the named-exemption list
- 4 other cases: 0.04 in total, longest 0.02

### `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1`

- 1.92: generate-reference split of a family above the budget.updates a listed existing split page in place and leaves an unchanged group page untouched
- 1.78: generate-reference split of a family above the budget.writes the index at the family path plus one page per group, each at or below 921,600 UTF-8 bytes
- 0.86: generate-reference split of a family above the budget.reports a stale listed split page as REFERENCE_SPLIT_GROUP_STALE and neither writes nor deletes it
- 0 other cases: 0.00 in total, longest 0.00

### `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1`

- 4.86: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.emits schema-valid byte-identical Json envelopes
- 3.28: update-ledger set-disposition and remove-entry.plans the ledger write and makes no WriteText call without Write
- 2.64: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.writes only through Invoke-DocsArtifactWrite with Write
- 2.43: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.rejects pin, unpin and set-dimension on a precision-limit id
- 2.34: update-ledger set-disposition and remove-entry.removes matrix rows and pins of a dropped binding
- 2.10: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.set-dimension creates the row and derives evidence_pin_ids
- 1.98: update-ledger set-disposition and remove-entry.exits 1 with DOCS_UPDATE_TARGET_INVALID for an absent element or limit
- 1.83: update-ledger set-disposition and remove-entry.exits 1 naming the missing owner or target for deferred
- 1.71: update-ledger set-disposition and remove-entry.records analysis_method from the current element
- 1.51: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.exits 3 with one DOCS_CLI_RUNTIME naming the path on a digest conflict
- 1.50: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.exits 3 for an injected write failure, an injected read failure and a non-UTC clock
- 1.39: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.sync-refs refreshes analysis_method and sets both refs
- 1.07: update-ledger set-disposition and remove-entry.exits 0 when only pre-existing errors for other elements exist and carries no error finding
- 1.07: update-ledger set-disposition and remove-entry.remove-entry removes the entry, rows and pins of an element that left the snapshot
- 1.06: update-ledger set-disposition and remove-entry.remove-entry removes the entry, rows and pins
- 1.00: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.unpin removes the pin and its id from every row
- 0.85: update-ledger set-disposition and remove-entry.exits 1 naming the missing rationale for excluded and writes nothing
- 0.83: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.prints the summary line without Json
- 0.55: update-ledger set-disposition and remove-entry.set-disposition Limit writes the deferred scanner entry and clears DOCS_LEDGER_LIMIT_UNRECORDED
- 0.52: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.re-pins the same element and page under the same pin_id and clears staleness
- 1 other cases: 0.38 in total, longest 0.38

### `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1`

- 11.07: Inventory snapshot properties over both corpora.property: the snapshot text is byte-identical under permuted ListFile order and repeated builds with a fixed clock
- 1.56: Inventory snapshot properties over both corpora.property: marker values in every TOML, template env, JSON Schema and YAML value position never appear in the snapshot text and element properties carry only key and shape names
- 1.55: Inventory snapshot properties over both corpora.property: inputs of 1,048,575 and 1,048,576 bytes are accepted and 1,048,577 bytes yields the over-bound code with no element and no inputs entry
- 1.26: Ordinal ordering under a differing culture.property: App and app stay distinct and the element, input and diagnostic order equals ordinal order with CurrentCulture set to a culture whose collation differs
- 0.86: Inventory snapshot properties over both corpora.property: an unclassifiable Python input yields PYTHON_LEXER_UNCLASSIFIED with no element from that file while another file keeps its elements
- 3 other cases: 0.40 in total, longest 0.20

### `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1`

- 8.90: Blast-radius historical runs under a scheduling mode (issue #1294).matches the pinned speed_first section for harness-learnings-2026-11-09
- 7.14: Blast-radius historical runs.matches detection at tolerance 0 for followups-2026-09-27
- 2.90: Blast-radius historical runs under a scheduling mode (issue #1294).matches the pinned safety_first section for harness-learnings-2026-11-09
- 2.80: Blast-radius historical runs.matches detection at tolerance 0 for backlog-2026-09-26
- 2.38: Blast-radius historical runs.reproduces the pinned AFTER edges and tolerated overlaps for followups-2026-09-27
- 1.63: Blast-radius historical runs.reproduces the pinned BEFORE edges for backlog-2026-09-26
- 1.57: Blast-radius historical runs.reproduces the pinned BEFORE edges for followups-2026-09-27
- 1.00: Blast-radius historical runs.matches detection at tolerance 0 for epic-655-followups
- 0.83: Blast-radius historical runs.reproduces the pinned AFTER edges and tolerated overlaps for epic-655-followups
- 0.68: Blast-radius historical runs.reproduces the pinned AFTER edges and tolerated overlaps for backlog-2026-09-26
- 2 other cases: 0.37 in total, longest 0.37

### `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1`

- 5.72: Get-DocsPythonToken diagnostics.reports PYTHON_TOKEN_LIMIT above 262,144 tokens and accepts exactly 262,144 (built in test code, below 1,048,576 bytes)
- 1.37: Get-DocsPythonToken properties.property: Get-DocsPythonToken spans reconstruct the input text
- 56 other cases: 1.99 in total, longest 0.30

### `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1`

- 2.71: enforcement hooks supply the checkpoint path explicitly.every production call to Invoke-OrchestratorStatePreflight supplies CheckpointPath explicitly
- 2.38: enforcement hooks supply the checkpoint path explicitly.every production call to Get-PrAuthorCheckpointContent supplies CheckpointPath explicitly
- 1.00: enforcement hooks supply the checkpoint path explicitly.every production call to Test-PrAuthorReceiptVerification supplies CheckpointPath explicitly
- 0.96: enforcement hooks supply the checkpoint path explicitly.every production call to Get-ModelRoutingCheckpoint supplies CheckpointPath explicitly
- 0.91: enforcement hooks supply the checkpoint path explicitly.every production call to Test-EpicBaseBranchOverride supplies CheckpointPath explicitly
- 0.85: enforcement hooks supply the checkpoint path explicitly.every production call to Get-PrdFeatureCheckpointFolder supplies CheckpointPath explicitly
- 2 other cases: 0.03 in total, longest 0.02

### `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1`

- 8.41: validate.makes zero WriteText calls without WriteReceipt in every mode
- 2.18: validate.emits schema-valid byte-identical Json envelopes
- 1.59: validate.writes only the receipt at validation_receipt on pass and on fail with WriteReceipt
- 1.27: validate receipt revision rule against HEAD (issue #1169).reports DOCS_RECEIPT_REVISION_REJECTED beginning with RECEIPT_REVISION_UNRESOLVED and writes no receipt
- 1.15: validate receipt revision rule against HEAD (issue #1169).reports DOCS_RECEIPT_REVISION_REJECTED beginning with RECEIPT_SOURCE_DRIFT and writes no receipt
- 1.09: validate receipt revision rule against HEAD (issue #1169).reports DOCS_RECEIPT_REVISION_REJECTED beginning with RECEIPT_REVISION_NOT_ANCESTOR and writes no receipt
- 1.04: validate.pins the receipt revision to the Revision argument
- 1.03: validate.exits 1 with null result when the profile does not load
- 0.95: validate.prints the summary line without Json
- 0.78: validate.exits 3 for an injected read failure, a receipt write failure and a non-UTC clock
- 0.76: validate.reports DOCS_LEDGER_LIMIT_UNRECORDED in ledger mode
- 0.58: validate receipt revision rule against HEAD (issue #1169).names the drifted source path in the rejection message
- 0.57: validate.exits 1 with DOCS_SNAPSHOT_UNPINNED for a null snapshot revision in docs-complete
- 0.52: validate receipt revision (issue #1169).defaults -Revision to the snapshot revision under -WriteReceipt and writes that revision
- 0.51: validate receipt revision rule against HEAD (issue #1169).allows an ancestor snapshot revision with no source drift and writes the receipt
- 11 other cases: 1.10 in total, longest 0.45

### `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1`

- 10 other cases: 0.11 in total, longest 0.08

### `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`

- 5.57: enforcement hooks must not invoke Python.repository scan.reports no Python invocation beyond the allowlist across the guarded tree
- 2.99: enforcement hooks must not invoke Python.repository scan.carries no stale allowlist entry
- 44 other cases: 0.52 in total, longest 0.10

### `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`

- 4.54: Codex planning fan-in route of the direct-merge leg (issue #1331).uses the git calls of the spec table for every row
- 1.23: Codex planning fan-in route of the direct-merge leg (issue #1331).makes no git call beyond the listing for orders 1 to 8
- 306 other cases: 11.15 in total, longest 0.29

### `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`

- 3.61: Claude planning fan-in route of the direct-merge leg (issue #1331).uses the git calls of the spec table for every row
- 1.06: Claude planning fan-in route of the direct-merge leg (issue #1331).makes no git call beyond the listing for orders 1 to 8
- 306 other cases: 10.75 in total, longest 0.28

### `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1`

- 11 other cases: 0.27 in total, longest 0.12

### `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1`

- 32 other cases: 0.40 in total, longest 0.06

### `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1`

- 4 other cases: 0.27 in total, longest 0.16
