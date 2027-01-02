# Research addendum: premises re-checked on main 49c91879d (Issue #1307)

This note supplements `research.2026-12-31T01-25.md`. Where the two differ, this note is authoritative. Seconds below are measured. Local figures come from prototype edits in scratch copies of the tree, run with Pester coverage enabled unless stated, on a Linux host that other work was also using; they show ratios, not CI times. No tracked file was changed.

## 1. Premises

- Lanes: unchanged. The same nine files are classified `integration` in the unit run in all five newest green `CI` push runs on `main` (`evidence/baseline/pester-diagnostic-timings.2027-01-01T06-48.md`). `_poshqc.yml`, `scripts/powershell/PoshQC/`, `TestCadenceDiagnostic.psm1`, `config/test-cadence.json`, and the lane sections of `config/test-execution-policy.json` did not change on `main` between e263b616 and 49c91879d.
- Outliers: all five hook and runtime guard files remain outliers in every run. The docs outliers vary by run. Fifteen distinct files were an outlier in at least one of the five runs.
- Main changes that affect the plan: #1339 rewrote the launcher admission (`Invoke-TestSuite.ps1`, `config/test-execution-policy.json` `cpuPercent`), #1334 added `Invoke-PhaseGate.ps1` and the CI merge-base baseline, #1332 added `## Requirement Test Inventory`. None changes the lane contract or the CI unit filter.

## 2. Files that were not in the earlier baseline

| File | Runs as outlier (of 5) | Cause (read from the code and the shard JUnit) |
|---|---|---|
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 3 (68 to 99 s) | `Test-MergeablePath` in `.claude/lib/blast-radius/BlastRadiusConflict.psm1` is called for every path of both radii for every pair, so each item's paths are re-evaluated once per other item and once per configuration. In two fixtures, 21,395 calls covered 965 distinct (entry, pattern list) pairs. |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 3 (68 to 89 s) | One case lexes two inputs of 262,144 and 262,145 NAME tokens, each separated by a space (45 s of 53 s in run 53097571034). Cost is the number of statements `Get-DocsPythonToken` runs per token under the coverage tracer. |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | 3 (63 to 65 s) | Two cases each call `Get-RepositoryPythonInvocationFinding`, one full repository scan each (32.1 s and 31.8 s). |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 1 (75 s) | `Get-CheckpointCallSite` parses every production PowerShell file again for each of six command names (about 8 s each). |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` | 4 (61 to 72 s) | Lane file; it leaves the unit shards with the CI lane exclusion (R3). |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | 1 (68 s) | Schema composition per command (R10). |

## 3. Docs cause that the earlier research did not identify

`ConvertTo-DiscoveryJsonString` in `.claude/lib/discovery-validation/DiscoveryEncoding.psm1` (called through `ConvertTo-DocsCanonicalJson`) runs a `foreach` and a `switch` for every character of every string. `New-DocsPythonNativeRequest` passes it a whole 1,048,576-byte source, and the reference writer passes it pages of up to 921,600 bytes. Function-level timing of the size-bound case of `DocsInventoryProperties.Tests.ps1` attributes 12.55 s of 13.9 s to `New-DocsPythonNativeRequest`.

Replacing the loop by literal runs between the matches of one escape pattern (quote, backslash, and U+0000 to U+001F, with the same escape forms) returned identical output for 3,000 seeded random strings that included controls, quotes, surrogates, and non-ASCII characters.

## 4. Measured prototype effect (local, coverage enabled)

| File | Before | After | Prototypes applied |
|---|---|---|---|
| `DocsReferenceWriter.Split.Tests.ps1` | 36.4 s | 1.8 s | escape runs, composition cache, lexer path |
| `DocsInventoryProperties.Tests.ps1` | 46.7 s | 23.8 s | the same three |
| `DocsLedgerCommands.UpdateLedger.Tests.ps1` | 48.7 s | 30.4 s | the same three |
| `DocsValidateCommands.Tests.ps1` | 32.0 s | 16.1 s | the same three |
| `EndToEndDocumentationEstate.Tests.ps1` | 30.8 s | 11.5 s | the same three |
| `DocsPythonTokens.Tests.ps1` (58 cases) | 27.7 s | 18.1 s | lexer path |
| `BlastRadius.HistoricalRuns.Tests.ps1` | 42.2 s | 22.7 s | mergeable-verdict memo |

The lexer path: after a successful match, a NAME or WHITESPACE token, which cannot contain a newline, is added directly with its line and column, and skips the newline accounting and the remaining group tests. The token-limit check is kept. Every case of the listed suites passed with the prototypes, including all 58 cases of `DocsPythonTokens`.

## 5. Consequences for the spec

- R11 (share the first run of `DocsReferenceWriter.Split.Tests.ps1`) is not needed: the escape change removes the cost, and the test file needs no edit.
- R12 (conditional analyzer re-import change) is not needed: with the changes above the docs files have a measured reduction, and no profile result requires the import change. `DocsAnalyzerRegistry.psm1` is not edited.
- The profile gate of R1 for the docs and blast-radius files is satisfied by section 4. Before and after figures are still recorded for each file.
- New work: the escape change, the mergeable-verdict memo, the lexer path, one shared repository scan in `enforcement-hooks-no-python-invocation.Tests.ps1`, and one shared parse in `enforcement-hooks-checkpoint-path-explicit.Tests.ps1`.
- Residual risk: the epic-state isolation guard (508 to 642 s) is still the file most likely to stay above 60 s; its fix has not been prototyped. `DocsLedgerCommands.UpdateLedger.Tests.ps1` was 111 s in the slowest run and could remain above 60 s on a runner as slow as that one.

## 6. Copies of the additional production files

- `DiscoveryEncoding.psm1`: three copies (`.claude/lib/discovery-validation/`, `extensions/drm-harness/resources/lib/discovery-validation/`, `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/`).
- `BlastRadiusConflict.psm1`, `DocsPythonTokens.psm1`, `DocsSchema.psm1`: two copies each (`.claude/lib/...` and the `claude-customizations` bundle).
- Precedent for a content-keyed cache in the blast-radius library: the glob regex cache of `BlastRadiusGlob.psm1` (issue #776).
