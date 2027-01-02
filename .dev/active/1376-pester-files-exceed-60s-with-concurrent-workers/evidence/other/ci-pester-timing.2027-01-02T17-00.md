Timestamp: 2027-01-02T17-00
Command: Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <id> for each run in the table; the times are the JUnit testsuite and testcase times of the downloaded shard artifacts
EXIT_CODE: 1
Output Summary: Each run reports LANES_OK and DIAGNOSTIC_OUTLIER. 53242683843 to 53279076955 are main or pull-request runs without the UX boundary files; 53295636367, 53313629528 and 53320702602 hold them. Runs 53295636367, 53313629528, 53319148863 and 53320702602 are pull_request runs, so the command works on a full pull-request run.

## Files with a sampled maximum of 40 seconds or more

| File (below tests/scripts/) | Max | Median | 53242683843 | 53244560893 | 53252861297 | 53255454025 | 53278600697 | 53279076955 | 53295636367 | 53313629528 | 53319148863 | 53320702602 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1 | 271.9 | 151.5 | - | - | - | - | - | - | 151.5 | 134.8 | - | 271.9 |
| claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1 | 160.9 | 146.0 | - | - | - | - | - | - | 133.3 | 146.0 | - | 160.9 |
| claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1 | 110.7 | 71.0 | 91.3 | 78.4 | 70.0 | 69.8 | 64.7 | 66.7 | 110.7 | 71.9 | 65.4 | 99.2 |
| claude-lib/docs/DocsPythonTokens.Tests.ps1 | 95.9 | 64.1 | 64.6 | 62.5 | 64.8 | 60.8 | 62.5 | 68.2 | 63.5 | 95.9 | 63.6 | 68.9 |
| claude-lib/docs/DocsInventoryProperties.Tests.ps1 | 86.2 | 55.6 | 55.8 | 54.4 | 58.0 | 52.2 | 54.7 | 59.5 | 54.5 | 86.2 | 55.5 | 56.7 |
| claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1 | 84.1 | 69.4 | 71.0 | 67.7 | 61.6 | 79.3 | 79.8 | 65.2 | 77.8 | 49.3 | 67.8 | 84.1 |
| claude-hooks/hook-dependency-failure.Claude.Tests.ps1 | 82.9 | 55.2 | 61.8 | 54.5 | 53.8 | 55.9 | 47.3 | 46.9 | 82.9 | 57.2 | 46.9 | 69.5 |
| codex-hooks/codex-pretooluse-transport.Tests.ps1 | 71.8 | 53.9 | 54.9 | 52.8 | 43.3 | 57.1 | 71.8 | 45.2 | 61.2 | 40.2 | 51.8 | 62.6 |
| claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1 | 70.3 | 52.3 | 51.2 | 39.4 | 56.8 | 66.2 | 65.0 | 53.3 | 40.7 | 70.3 | 42.6 | 50.9 |
| claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1 | 68.4 | 41.2 | 42.2 | 41.4 | 42.0 | 34.9 | 40.9 | 46.6 | 41.0 | 68.4 | 40.7 | 40.0 |
| claude-lib/docs/DocsValidation.Tests.ps1 | 61.5 | 40.1 | 39.7 | 37.7 | 40.8 | 38.1 | 38.7 | 40.9 | 40.6 | 61.5 | 39.0 | 43.1 |
| codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1 | 60.8 | 54.7 | 47.6 | 57.2 | 40.5 | 54.0 | 57.9 | 44.5 | 55.5 | 60.1 | 36.0 | 60.8 |
| claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1 | 60.4 | 45.4 | 45.9 | 45.1 | 45.4 | 43.4 | 41.5 | 45.4 | 43.6 | 60.4 | 47.8 | 59.5 |
| claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1 | 57.6 | 46.3 | - | - | - | - | 45.9 | 42.6 | 57.6 | 42.1 | 46.7 | 56.5 |
| claude-lib/docs/DocsScannerContract.Tests.ps1 | 57.5 | 43.3 | 28.5 | 44.1 | 54.2 | 55.8 | 42.5 | 29.6 | 57.1 | 27.6 | 42.5 | 57.5 |
| claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1 | 57.3 | 35.1 | 34.0 | 57.3 | 29.9 | 53.1 | 38.8 | 36.0 | 44.1 | 34.3 | 26.1 | 34.3 |
| claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Tests.ps1 | 50.2 | 37.8 | 38.2 | 38.0 | 37.6 | 33.4 | 36.8 | 38.1 | 35.0 | 45.9 | 35.6 | 50.2 |
| codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1 | 50.0 | 34.7 | 42.2 | 36.7 | 31.9 | 33.8 | 32.4 | 33.7 | 50.0 | 35.6 | 32.0 | 43.7 |
| claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 | 46.4 | 34.0 | 33.2 | 27.4 | 38.6 | 45.2 | 42.4 | 33.9 | 25.7 | 46.4 | 26.6 | 34.0 |
| claude-lib/docs/DocsValidateCommands.Tests.ps1 | 46.4 | 34.9 | 35.4 | 46.4 | 26.4 | 46.3 | 40.3 | 34.5 | 43.3 | 23.6 | 24.5 | 23.9 |
| claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1 | 44.1 | 33.1 | 30.6 | 31.8 | 27.3 | 37.8 | 41.6 | 30.0 | 40.1 | 23.7 | 34.4 | 44.1 |
| codex-hooks/codex-bundle-hook-probe.Tests.ps1 | 44.0 | 40.9 | 37.4 | 41.7 | 30.4 | 41.2 | 44.0 | 32.5 | 42.5 | 40.5 | 25.7 | 43.8 |

## Case times of the files with a sampled maximum of 55 seconds or more

Seconds are from the run in which the file was slowest. Cases below 1 second are summed. Setup is the file time minus the sum of the cases.

### tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1

Run 53320702602: file 271.9, cases 514, sum of cases 269.9, setup 2.0, cases below 1 second 15.9

- 102.3: ux-write-boundary-command.ps1 plain forms in .claude/hooks.generated form rows.has no differing row among the excluded rows
- 73.6: ux-write-boundary-command.ps1 plain forms in .codex/hooks.generated form rows.has no differing row among the excluded rows
- 47.9: ux-write-boundary-command.ps1 plain forms in .claude/hooks.generated form rows.has no differing row among the plain rows
- 30.1: ux-write-boundary-command.ps1 plain forms in .codex/hooks.generated form rows.has no differing row among the plain rows

### tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1

Run 53320702602: file 160.9, cases 562, sum of cases 158.9, setup 2.1, cases below 1 second 17.1

- 75.2: ux-write-boundary-command.ps1 probe table in .claude/hooks.has no differing row in the generated probe table
- 66.6: ux-write-boundary-command.ps1 probe table in .codex/hooks.has no differing row in the generated probe table

### tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1

Run 53295636367: file 110.7, cases 21, sum of cases 107.3, setup 3.3, cases below 1 second 0.0

- 11.6: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.emits schema-valid byte-identical Json envelopes
- 8.3: update-ledger set-disposition and remove-entry.exits 1 naming the missing owner or target for deferred
- 8.2: update-ledger set-disposition and remove-entry.exits 1 with DOCS_UPDATE_TARGET_INVALID for an absent element or limit
- 7.5: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.writes only through Invoke-DocsArtifactWrite with Write
- 6.6: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.set-dimension creates the row and derives evidence_pin_ids
- 6.4: update-ledger set-disposition and remove-entry.plans the ledger write and makes no WriteText call without Write
- 6.0: update-ledger set-disposition and remove-entry.removes matrix rows and pins of a dropped binding
- 5.9: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.rejects pin, unpin and set-dimension on a precision-limit id
- 5.3: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.unpin removes the pin and its id from every row
- 4.9: update-ledger set-disposition and remove-entry.remove-entry removes the entry, rows and pins of an element that left the snapshot
- 4.9: update-ledger set-disposition and remove-entry.exits 0 when only pre-existing errors for other elements exist and carries no error finding
- 4.2: update-ledger set-disposition and remove-entry.remove-entry removes the entry, rows and pins
- 4.0: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.sync-refs refreshes analysis_method and sets both refs
- 3.8: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.exits 3 with one DOCS_CLI_RUNTIME naming the path on a digest conflict
- 3.6: update-ledger set-disposition and remove-entry.records analysis_method from the current element
- 3.5: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.exits 3 for an injected write failure, an injected read failure and a non-UTC clock
- 3.3: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.prints the summary line without Json
- 3.1: update-ledger set-disposition and remove-entry.exits 1 naming the missing rationale for excluded and writes nothing
- 2.7: update-ledger set-disposition and remove-entry.set-disposition Limit writes the deferred scanner entry and clears DOCS_LEDGER_LIMIT_UNRECORDED
- 2.3: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.re-pins the same element and page under the same pin_id and clears staleness
- 1.3: update-ledger set-disposition and remove-entry.creates a document with the 1020 header and a repository-derived id

### tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1

Run 53313629528: file 95.9, cases 58, sum of cases 95.7, setup 0.2, cases below 1 second 5.8

- 79.2: Get-DocsPythonToken diagnostics.reports PYTHON_TOKEN_LIMIT above 262,144 tokens and accepts exactly 262,144 (built in test code, below 1,048,576 bytes)
- 5.7: Get-DocsPythonToken window boundaries.property: long inputs reconstruct their spans and lines
- 5.0: Get-DocsPythonToken properties.property: Get-DocsPythonToken spans reconstruct the input text

### tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1

Run 53313629528: file 86.2, cases 8, sum of cases 62.5, setup 23.7, cases below 1 second 0.2

- 46.6: Inventory snapshot properties over both corpora.property: the snapshot text is byte-identical under permuted ListFile order and repeated builds with a fixed clock
- 7.0: Inventory snapshot properties over both corpora.property: marker values in every TOML, template env, JSON Schema and YAML value position never appear in the snapshot text and element properties carry only key and shape names
- 2.6: Ordinal ordering under a differing culture.property: App and app stay distinct and the element, input and diagnostic order equals ordinal order with CurrentCulture set to a culture whose collation differs
- 2.2: Inventory snapshot properties over both corpora.property: inputs of 1,048,575 and 1,048,576 bytes are accepted and 1,048,577 bytes yields the over-bound code with no element and no inputs entry
- 1.4: Inventory snapshot properties over both corpora.property: an unclassifiable Python input yields PYTHON_LEXER_UNCLASSIFIED with no element from that file while another file keeps its elements
- 1.3: Inventory snapshot properties over both corpora.property: every element_id equals Get-DocsElementId of its kind, path and declaration and every element records analysis_method scanner
- 1.2: Inventory snapshot properties over both corpora.property: every source_sha256 equals Get-DocsDeclarationSha256 over the captured text and line_range; an edit inside the range changes it, an edit outside or a line-ending variant do

### tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1

Run 53320702602: file 84.1, cases 308, sum of cases 79.9, setup 4.3, cases below 1 second 78.7

- 1.2: Claude planning fan-in route of the direct-merge leg (issue #1331).baseline mock interception probe

### tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1

Run 53295636367: file 82.9, cases 310, sum of cases 75.9, setup 7.0, cases below 1 second 75.9


### tests/scripts/codex-hooks/codex-pretooluse-transport.Tests.ps1

Run 53278600697: file 71.8, cases 51, sum of cases 71.2, setup 0.5, cases below 1 second 11.7

- 11.7: Codex PreToolUse hooks honour the native stdin transport contract.allows a safe Edit payload on every group handler
- 9.3: Codex PreToolUse hooks honour the native stdin transport contract.allows a safe Write payload on every group handler
- 7.7: Codex PreToolUse hooks honour the native stdin transport contract.allows a well-formed apply_patch payload whose tool_input maps to no file edit (command:'noop')
- 6.7: Codex PreToolUse hooks honour the native stdin transport contract.allows a safe apply_patch payload on every group handler
- 6.4: Codex PreToolUse hooks honour the native stdin transport contract.allows a well-formed apply_patch payload whose tool_input maps to no file edit (command:'')
- 6.2: Codex PreToolUse hooks honour the native stdin transport contract.fails closed with exit 2 for a missing tool_input on every group handler
- 6.0: Codex PreToolUse hooks honour the native stdin transport contract.fails closed with exit 2 for a null tool_input on every group handler
- 1.7: Codex PreToolUse hooks honour the native stdin transport contract.fails closed with exit 2 when a batch-budget payload omits session_id
- 1.7: Codex PreToolUse hooks honour the native stdin transport contract.allows an apply_patch update that touches only ungoverned files with a missing source
- 1.1: Codex PreToolUse hooks honour the native stdin transport contract.emits only the native deny envelope for enforce-checkpoint-monotonic.ps1 on a forbidden Write payload
- 1.1: Codex PreToolUse hooks honour the native stdin transport contract.emits only the native deny envelope for enforce-evidence-locations.ps1 on a forbidden apply_patch payload

### tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1

Run 53313629528: file 70.3, cases 389, sum of cases 69.2, setup 1.1, cases below 1 second 69.2


### tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1

Run 53313629528: file 68.4, cases 12, sum of cases 64.9, setup 3.6, cases below 1 second 0.8

- 25.2: Blast-radius historical runs.matches detection at tolerance 0 for followups-2026-09-27
- 7.9: Blast-radius historical runs under a scheduling mode (issue #1294).matches the pinned safety_first section for harness-learnings-2026-11-09
- 7.9: Blast-radius historical runs under a scheduling mode (issue #1294).matches the pinned speed_first section for harness-learnings-2026-11-09
- 6.6: Blast-radius historical runs.reproduces the pinned AFTER edges and tolerated overlaps for followups-2026-09-27
- 5.4: Blast-radius historical runs.reproduces the pinned BEFORE edges for followups-2026-09-27
- 4.7: Blast-radius historical runs.matches detection at tolerance 0 for backlog-2026-09-26
- 2.0: Blast-radius historical runs.reproduces the pinned AFTER edges and tolerated overlaps for backlog-2026-09-26
- 1.8: Blast-radius historical runs.reproduces the pinned BEFORE edges for backlog-2026-09-26
- 1.6: Blast-radius historical runs.matches detection at tolerance 0 for epic-655-followups
- 1.0: Blast-radius historical runs.reproduces the pinned AFTER edges and tolerated overlaps for epic-655-followups

### tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1

Run 53313629528: file 61.5, cases 15, sum of cases 59.7, setup 1.8, cases below 1 second 0.7

- 12.4: Invoke-DocsValidation profile and ledger layers.fails validation_result on an error beyond the finding bound
- 6.7: Invoke-DocsValidation matrix and docs-complete layers.returns a schema-valid receipt pinned to the revision in matrix and docs-complete modes on pass and fail
- 6.2: Invoke-DocsValidation matrix and docs-complete layers.makes DOCS_STALE_PAGE an error only above max_stale_pages
- 5.2: Invoke-DocsValidation matrix and docs-complete layers.matrix mode reports DOCS_STALE_PAGE as a warning
- 5.0: Invoke-DocsValidation matrix and docs-complete layers.reports DOCS_SNAPSHOT_UNPINNED for a null snapshot revision in docs-complete
- 4.9: Invoke-DocsValidation matrix and docs-complete layers.reports DOCS_BOUND_PAGE_MISSING for a bound page outside the page-path set
- 4.3: Invoke-DocsValidation profile and ledger layers.reports DOCS_REVISION_MISMATCH for a differing non-null snapshot revision
- 3.6: Invoke-DocsValidation matrix and docs-complete layers.passes deferred and precision-limit entries with allow_deferred true and reports DOCS_DEFERRED_NOT_ALLOWED with false
- 3.6: Invoke-DocsValidation matrix and docs-complete layers.reports DOCS_PARITY_REQUIRED_DIMENSION for fail and not-assessed
- 2.8: Invoke-DocsValidation profile and ledger layers.returns a schema-valid receipt pinned to the revision in profile and ledger modes on pass and fail
- 2.0: Invoke-DocsValidation profile and ledger layers.reports schema findings for a schema-invalid ledger
- 1.3: Invoke-DocsValidation profile and ledger layers.reports DOCS_INPUT_UNREADABLE for an absent snapshot or ledger
- 1.0: Invoke-DocsValidation profile and ledger layers.raises the receipt defect guard for a receipt that fails its schema

### tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1

Run 53320702602: file 60.8, cases 160, sum of cases 60.6, setup 0.2, cases below 1 second 51.7

- 1.5: Codex routing PowerShell wrappers match the Python CLI corpus (issue #697).matches the Python CLI for deployment case dep-discovery-requirements-reconciler-c4 through pwsh -File
- 1.2: Codex routing PowerShell wrappers match the Python CLI corpus (issue #697).matches the Python CLI for deployment case dep-discovery-requirements-reconciler-c3 through pwsh -File
- 1.1: Codex routing PowerShell wrappers match the Python CLI corpus (issue #697).matches the Python CLI for topology case topo-powershell-budget-exceeded through pwsh -File
- 1.0: Codex routing PowerShell wrappers match the Python CLI corpus (issue #697).matches the Python CLI for topology case topo-standalone-small through pwsh -File
- 1.0: Codex routing PowerShell wrappers match the Python CLI corpus (issue #697).matches the Python CLI for topology case topo-epic-preparation-child through pwsh -File
- 1.0: Codex routing PowerShell wrappers match the Python CLI corpus (issue #697).matches the Python CLI for topology case topo-cross-cutting through pwsh -File
- 1.0: Codex routing PowerShell wrappers match the Python CLI corpus (issue #697).matches the Python CLI for topology case topo-epic-execution-child through pwsh -File
- 1.0: Codex routing PowerShell wrappers match the Python CLI corpus (issue #697).matches the Python CLI for topology case topo-discovery-root-override through pwsh -File

### tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1

Run 53313629528: file 60.4, cases 252, sum of cases 56.0, setup 4.4, cases below 1 second 54.7

- 1.4: Claude direct-merge leg of the epic merge gate (issue #1246).row set data integrity (PD-9).gives every index alternative exactly one entry and every entry an index alternative

### tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1

Run 53295636367: file 57.6, cases 131, sum of cases 54.6, setup 3.1, cases below 1 second 47.7

- 1.8: enforce-epic-merge-gate one merge for each text (issue #1367).MM-01 denies with the reason token EPIC_MERGE_GATE_MULTIPLE_ACTIONS: two calls with one mutation each
- 1.4: enforce-epic-merge-gate one merge for each text (issue #1367).MM-01 denies with the reason token EPIC_MERGE_GATE_MULTIPLE_ACTIONS: merge of 99 and pr merge
- 1.4: enforce-epic-merge-gate one merge for each text (issue #1367).MM-01 denies with the reason token EPIC_MERGE_GATE_MULTIPLE_ACTIONS: one call with two mutations
- 1.2: enforce-epic-merge-gate one merge for each text (issue #1367).MM-01 denies with the reason token EPIC_MERGE_GATE_MULTIPLE_ACTIONS: merge of 99 and auto-merge mutation
- 1.1: enforce-epic-merge-gate one merge for each text (issue #1367).MM-01 denies with the reason token EPIC_MERGE_GATE_MULTIPLE_ACTIONS: merge of 99 and merge mutation

### tests/scripts/claude-lib/docs/DocsScannerContract.Tests.ps1

Run 53320702602: file 57.5, cases 55, sum of cases 56.0, setup 1.5, cases below 1 second 5.1

- 7.3: Scanner contract.bounds.does not select an oversize or undecodable JSON input for extension-import (no parsed manifest root) and emits nothing for it
- 7.3: Scanner contract.bounds.reports an oversize and an undecodable selected input for dotnet-public-api as blocking under its own identifier with no element from those paths
- 6.9: Scanner contract.bounds.reports an oversize and an undecodable selected input for dotnet-http as blocking under its own identifier with no element from those paths
- 6.7: Scanner contract.bounds.reports an oversize and an undecodable selected input for dotnet-config as blocking under its own identifier with no element from those paths
- 6.3: Scanner contract.bounds.reports an oversize and an undecodable selected input for typescript-exports as blocking under its own identifier with no element from those paths
- 6.2: Scanner contract.bounds.reports an oversize and an undecodable selected input for typescript-http as blocking under its own identifier with no element from those paths
- 6.1: Scanner contract.bounds.reports an oversize and an undecodable selected input for typescript-cli as blocking under its own identifier with no element from those paths
- 2.6: Scanner contract.determinism.gives byte-identical output for dotnet-http over two identical runs and three seeded shuffled input orders
- 1.5: Scanner contract.determinism.gives byte-identical output for typescript-cli over two identical runs and three seeded shuffled input orders

### tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1

Run 53244560893: file 57.3, cases 93, sum of cases 51.6, setup 5.7, cases below 1 second 8.6

- 8.5: BlastRadiusScheduling.Scheduling mode identity (issue #1294, AC-3).reproduces the AFTER output of followups-2026-09-27 with no -Mode
- 8.1: BlastRadiusScheduling.Scheduling mode identity (issue #1294, AC-3).reproduces the AFTER output of followups-2026-09-27 with -Mode safety_first
- 4.8: BlastRadiusScheduling.Scheduling fixtures.reproduces the expected decisions for scheduling-1164-committed-minutes
- 4.1: BlastRadiusScheduling.Scheduling mode identity (issue #1294, AC-3).reproduces scheduling-1164-committed-minutes with no -Mode
- 4.1: BlastRadiusScheduling.Scheduling mode identity (issue #1294, AC-3).reproduces the AFTER output of backlog-2026-09-26 with no -Mode
- 3.4: BlastRadiusScheduling.Scheduling mode identity (issue #1294, AC-3).reproduces scheduling-1164-committed-minutes with -Mode safety_first
- 2.8: BlastRadiusScheduling.Scheduling mode identity (issue #1294, AC-3).reproduces the AFTER output of backlog-2026-09-26 with -Mode safety_first
- 2.2: BlastRadiusScheduling.speed_first scheduling (issue #1294).reproduces the pinned speed-first output of speed-first-ac5-surfaces-same-file-contract
- 2.1: BlastRadiusScheduling.speed_first scheduling (issue #1294).reproduces the pinned speed-first output of speed-first-ac4-read-only-and-mergeable
- 1.8: BlastRadiusScheduling.Scheduling mode identity (issue #1294, AC-3).reproduces the AFTER output of epic-655-followups with no -Mode
- 1.0: BlastRadiusScheduling.Scheduling mode identity (issue #1294, AC-3).reproduces the AFTER output of epic-655-followups with -Mode safety_first
