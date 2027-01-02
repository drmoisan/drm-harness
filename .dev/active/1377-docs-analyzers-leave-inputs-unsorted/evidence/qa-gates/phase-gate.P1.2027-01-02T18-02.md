# Phase gate P1 (issue #1377)

Timestamp: 2027-01-02T18-01
Head: 52d67e635068e46656c8b93c3e420d234f031033
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerArchitecture.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerConfigFiles.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerPythonApi.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1 tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1

The gate ran inline, because the phase has expected failures.

| Stage | Command | EXIT_CODE | Result |
| --- | --- | --- | --- |
| 1 Format | `Invoke-PoshQCFormat` over the repository | 0 | 1351 files, 0 rewritten |
| 2 Lint | `Invoke-PoshQCAnalyze` over the repository | 0 | 1343 files, 0 findings |
| 3 Type check | none | n/a | PowerShell has no type checker |
| 4 Architecture boundaries | `Invoke-PoshQCLeakScan` | 0 | 1168 files, 0 failures |
| 5 Unit | the command above | 1 | 210 tests: 196 passed, 14 failed (all expected), 0 skipped |
| 6 Contracts | `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

Union: the eight test files that P1-T1 to P1-T5 changed. Rule: a task that changes only tests selects its changed test files. The phase changes no Python and no TypeScript file, so those languages have no selected tests.

Output Summary: PASS. The only failures are the 14 expected cases, each confirmed failing for the reason that its task states. Every other test passes.

| Test file | Expected failure | Reason |
| --- | --- | --- |
| `DocsAnalyzerPythonHttp.Tests.ps1` | Invoke-DocsAnalyzerPythonHttp.mounts the first path of a shared dotted module for inputs in reverse path order | the last path in path order is mounted (P1-T3) |
| `UxHandoffDocument.Tests.ps1` | UxHandoffDocument.New-UxHandoffCitationList.sorts boards and a shared foundation with their own hash and approval | the rows come back in insertion order (P1-T5) |
| `DocsAnalyzerPythonApi.Tests.ps1` | Invoke-DocsAnalyzerPythonApi.returns elements in ordinal path order for inputs in reverse path order | the elements follow the input order (P1-T2) |
| `DocsAnalyzerPythonCli.Tests.ps1` | Invoke-DocsAnalyzerPythonCli.binds the first handoff in path order for inputs in reverse path order | the last caller in path order is bound (P1-T3) |
| `DocsAnalyzerArchitecture.Tests.ps1` | Invoke-DocsAnalyzerPythonArchitecture.returns elements in ordinal path order for inputs in reverse path order | the elements follow the input order (P1-T2) |
| `DocsAnalyzerConfigFiles.Tests.ps1` | Invoke-DocsAnalyzerConfigFiles.returns elements in ordinal path order for inputs in reverse path order | the elements follow the input order (P1-T2) |
| `DocsAnalyzerRegistry.Tests.ps1` | Invoke-DocsAnalyzer.returns elements by element_id and diagnostics by id, each with its own fields | the elements come back in descending order (P1-T4) |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.keeps each item with its key in ordinal case order without changing its inputs | the function does not exist (P1-T1) |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.keeps the input order of items with equal keys | the function does not exist (P1-T1) |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.returns an array for an empty collection | the function does not exist (P1-T1) |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.returns an array for one item | the function does not exist (P1-T1) |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.returns an array for a null item | the function does not exist (P1-T1) |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.returns an array for an empty key | the function does not exist (P1-T1) |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.throws when the item and key counts differ | the function does not exist (P1-T1) |
