Timestamp: 2027-01-01T22-53
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <one file at a time> (without coverage), and a SCRATCH stopwatch script
EXIT_CODE: 0
Output Summary: after figures of the seven docs and blast-radius files, without coverage, from real runs of the final code; all pass. By the DD-6 rule four files are not shown to be below 60 s on the CI host and are residuals; three are below.

## DD-6 decisions

The rule takes the slowest CI figure, the local after seconds, and the local before seconds. The value computed from them is used for the decision only and is not recorded.

| File | Slowest CI s | Local before s | Local after s | At or above 60 s by the rule |
|---|---|---|---|---|
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 116.2 | 5.9 | 2.9 | no |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 111.5 | 36.1 | 23.1 | YES |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 108.8 | 29.5 | 17.7 | YES |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 101.4 | 30.8 | 20.2 | YES |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 88.7 | 9.6 | 7.7 | YES |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | 71.0 | 24.9 | 18.4 | no |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | 83.6 | 26.7 | 15.7 | no |

## Further pass, limited to the production modules

Two rounds were measured. Round 1 followed the planned changes; round 2, used for the table above and for the decisions, is the final code. In round 1 the Split, UpdateLedger, and PythonTokens files were at or above the limit by the rule, so the one further pass was made:

- `DocsSchema.psm1`: the two composition walks skip scalars without a function call. Composition of the repository schemas fell from 0.34 s to 0.28 s with an identical output digest.
- `DiscoveryEncoding.psm1`: the canonical renderer quotes a key without an escaped character directly and collects members in a list. Ten renderings of one composed schema fell from 0.27 s to 0.19 s with an identical output digest.
- `DocsPythonTokens.psm1`: the token loop reads the match end, the limit, and the keyword list once. 262,144 tokens fell from 0.96 s to 0.81 s.

| File | Round 1 s (load average 3.8 to 5.4) | Round 2 s (load average 6.5 to 8.8) |
|---|---|---|
| `DocsReferenceWriter.Split.Tests.ps1` | 3.2 | 2.9 |
| `DocsLedgerCommands.UpdateLedger.Tests.ps1` | 19.7 | 23.1 |
| `DocsInventoryProperties.Tests.ps1` | 14.9 | 17.7 |
| `BlastRadius.HistoricalRuns.Tests.ps1` | 14.2 | 20.2 |
| `DocsPythonTokens.Tests.ps1` | 7.3 | 7.7 |
| `DocsValidateCommands.Tests.ps1` | 15.6 | 18.4 |
| `EndToEndDocumentationEstate.Tests.ps1` | 14.8 | 15.7 |

The blast-radius file runs no code that changed between the rounds, so its difference is host load. No third round was made to obtain a better figure. Had the decisions used round 1, `DocsInventoryProperties` and `BlastRadius.HistoricalRuns` would be below the limit.

## Residuals

| Residual file | Attribution |
|---|---|
| `DocsLedgerCommands.UpdateLedger.Tests.ps1` | 21 commands, each of which validates and renders several artifacts: the `Test-Json` call, which parses the composed schema on every call, and the schema walk in `DocsSchemaWalk.psm1`, which is outside the Write Set. |
| `DocsInventoryProperties.Tests.ps1` | One property case over repeated inventory builds of both corpora. |
| `BlastRadius.HistoricalRuns.Tests.ps1` | Edge detection over whole recorded runs; the verdict memo is in place. |
| `DocsPythonTokens.Tests.ps1` | One case that builds 262,144 tokens twice, and the Pester pipeline over them; the file must stay byte-identical. |

The PR-head run decides AC-17; until then it stays unchecked. The limit is not changed.

## After figures

| File | Cases | Testsuite s | `BeforeDiscovery` s | `BeforeAll` s | Process starts | CI run 53187705660 s | Slowest CI evidence-table s |
|---|---|---|---|---|---|---|---|
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 3 | 2.9 | 0.00 | 0.20 | 0 | 113.6 | 116.2 |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 21 | 23.1 | 0.00 | 0.78 | 0 | 110.5 | 111.5 |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 8 | 17.7 | 0.00 | 0.36 | 0 | 108.8 | 108.5 |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 12 | 20.2 | 0.00 | 0.33 | 0 | 99.3 | 101.4 |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 58 | 7.7 | 0.00 | 0.04 | 0 | 86.3 | 88.7 |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | 26 | 18.4 | 0.00 | 0.79 | 0 | 71.0 | 70.5 |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | 10 | 15.7 | 0.00 | 0.07 | 0 | 49.1 | 83.6 |

## Per-`It` seconds

Cases of 0.5 s or more are listed by name; the remaining cases of a file are given as a count and a sum.

### `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1`

- 1.33: generate-reference split of a family above the budget.writes the index at the family path plus one page per group, each at or below 921,600 UTF-8 bytes
- 0.86: generate-reference split of a family above the budget.updates a listed existing split page in place and leaves an unchanged group page untouched
- 1 other cases: 0.35 in total, longest 0.35

### `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1`

- 2.65: update-ledger set-disposition and remove-entry.exits 1 naming the missing owner or target for deferred
- 2.21: update-ledger set-disposition and remove-entry.plans the ledger write and makes no WriteText call without Write
- 1.74: update-ledger set-disposition and remove-entry.removes matrix rows and pins of a dropped binding
- 1.47: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.emits schema-valid byte-identical Json envelopes
- 1.45: update-ledger set-disposition and remove-entry.exits 1 with DOCS_UPDATE_TARGET_INVALID for an absent element or limit
- 1.29: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.set-dimension creates the row and derives evidence_pin_ids
- 1.26: update-ledger set-disposition and remove-entry.records analysis_method from the current element
- 1.11: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.writes only through Invoke-DocsArtifactWrite with Write
- 1.05: update-ledger set-disposition and remove-entry.exits 0 when only pre-existing errors for other elements exist and carries no error finding
- 0.94: update-ledger set-disposition and remove-entry.exits 1 naming the missing rationale for excluded and writes nothing
- 0.92: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.rejects pin, unpin and set-dimension on a precision-limit id
- 0.90: update-ledger set-disposition and remove-entry.remove-entry removes the entry, rows and pins of an element that left the snapshot
- 0.89: update-ledger set-disposition and remove-entry.remove-entry removes the entry, rows and pins
- 0.76: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.unpin removes the pin and its id from every row
- 0.53: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.exits 3 for an injected write failure, an injected read failure and a non-UTC clock
- 0.52: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.exits 3 with one DOCS_CLI_RUNTIME naming the path on a digest conflict
- 0.52: update-ledger set-disposition and remove-entry.set-disposition Limit writes the deferred scanner entry and clears DOCS_LEDGER_LIMIT_UNRECORDED
- 0.51: update-ledger pin, unpin, set-dimension, sync-refs and the Write commit.sync-refs refreshes analysis_method and sets both refs
- 3 other cases: 1.03 in total, longest 0.46

### `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1`

- 7.33: Inventory snapshot properties over both corpora.property: the snapshot text is byte-identical under permuted ListFile order and repeated builds with a fixed clock
- 0.98: Inventory snapshot properties over both corpora.property: marker values in every TOML, template env, JSON Schema and YAML value position never appear in the snapshot text and element properties carry only key and shape names
- 6 other cases: 1.52 in total, longest 0.46

### `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1`

- 6.73: Blast-radius historical runs under a scheduling mode (issue #1294).matches the pinned speed_first section for harness-learnings-2026-11-09
- 3.01: Blast-radius historical runs.matches detection at tolerance 0 for followups-2026-09-27
- 2.73: Blast-radius historical runs.matches detection at tolerance 0 for backlog-2026-09-26
- 1.39: Blast-radius historical runs.reproduces the pinned BEFORE edges for followups-2026-09-27
- 1.12: Blast-radius historical runs.reproduces the pinned AFTER edges and tolerated overlaps for backlog-2026-09-26
- 1.12: Blast-radius historical runs.reproduces the pinned BEFORE edges for backlog-2026-09-26
- 1.03: Blast-radius historical runs under a scheduling mode (issue #1294).matches the pinned safety_first section for harness-learnings-2026-11-09
- 0.74: Blast-radius historical runs.reproduces the pinned AFTER edges and tolerated overlaps for followups-2026-09-27
- 0.68: Blast-radius historical runs.matches detection at tolerance 0 for epic-655-followups
- 0.52: Blast-radius historical runs.reproduces the pinned AFTER edges and tolerated overlaps for epic-655-followups
- 2 other cases: 0.47 in total, longest 0.46

### `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1`

- 4.08: Get-DocsPythonToken diagnostics.reports PYTHON_TOKEN_LIMIT above 262,144 tokens and accepts exactly 262,144 (built in test code, below 1,048,576 bytes)
- 1.28: Get-DocsPythonToken properties.property: Get-DocsPythonToken spans reconstruct the input text
- 56 other cases: 1.98 in total, longest 0.36

### `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1`

- 4.74: validate.makes zero WriteText calls without WriteReceipt in every mode
- 2.08: validate.emits schema-valid byte-identical Json envelopes
- 1.92: validate.writes only the receipt at validation_receipt on pass and on fail with WriteReceipt
- 1.24: validate.pins the receipt revision to the Revision argument
- 0.74: validate receipt revision rule against HEAD (issue #1169).reports DOCS_RECEIPT_REVISION_REJECTED beginning with RECEIPT_REVISION_NOT_ANCESTOR and writes no receipt
- 0.74: validate receipt revision rule against HEAD (issue #1169).reports DOCS_RECEIPT_REVISION_REJECTED beginning with RECEIPT_REVISION_UNRESOLVED and writes no receipt
- 0.72: validate.exits 1 with DOCS_SNAPSHOT_UNPINNED for a null snapshot revision in docs-complete
- 0.70: validate receipt revision rule against HEAD (issue #1169).reports DOCS_RECEIPT_REVISION_REJECTED beginning with RECEIPT_SOURCE_DRIFT and writes no receipt
- 0.69: validate.reports DOCS_LEDGER_LIMIT_UNRECORDED in ledger mode
- 0.68: validate.exits 3 for an injected read failure, a receipt write failure and a non-UTC clock
- 0.67: validate.prints the summary line without Json
- 15 other cases: 2.00 in total, longest 0.38

### `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1`

- 10 other cases: 0.13 in total, longest 0.08
