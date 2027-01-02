# Pass-after run (issue #1377)

Timestamp: 2027-01-02T18-10
Head: bfac823564780b7196dd979aa7a57a9b92782866
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/docs tests/scripts/claude-hooks/enforce-docs-complete-gate-compound.Tests.ps1 tests/scripts/claude-hooks/enforce-docs-complete-gate.ReceiptRevision.Tests.ps1 tests/scripts/claude-hooks/enforce-docs-complete-gate-target.Tests.ps1 tests/scripts/claude-hooks/enforce-docs-complete-gate.Tests.ps1 tests/scripts/claude-hooks/hook-docs-only-diff.InitWorkflowParity.Tests.ps1 tests/scripts/claude-lib/ux-workflow tests/scripts/ux-workflow/acceptance tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1 tests/scripts/product-rename`
EXIT_CODE: 0

Output Summary: the run of phase gate P2, after the fix. 4680 tests: 4680 passed, 0 failed, 0 skipped. Each of the 14 tests that the fail-before artifact names passes.

| Test file | Test | Status |
| --- | --- | --- |
| `DocsAnalyzerPythonHttp.Tests.ps1` | Invoke-DocsAnalyzerPythonHttp.mounts the first path of a shared dotted module for inputs in reverse path order | Passed |
| `UxHandoffDocument.Tests.ps1` | UxHandoffDocument.New-UxHandoffCitationList.sorts boards and a shared foundation with their own hash and approval | Passed |
| `DocsAnalyzerPythonApi.Tests.ps1` | Invoke-DocsAnalyzerPythonApi.returns elements in ordinal path order for inputs in reverse path order | Passed |
| `DocsAnalyzerPythonCli.Tests.ps1` | Invoke-DocsAnalyzerPythonCli.binds the first handoff in path order for inputs in reverse path order | Passed |
| `DocsAnalyzerArchitecture.Tests.ps1` | Invoke-DocsAnalyzerPythonArchitecture.returns elements in ordinal path order for inputs in reverse path order | Passed |
| `DocsAnalyzerConfigFiles.Tests.ps1` | Invoke-DocsAnalyzerConfigFiles.returns elements in ordinal path order for inputs in reverse path order | Passed |
| `DocsAnalyzerRegistry.Tests.ps1` | Invoke-DocsAnalyzer.returns elements by element_id and diagnostics by id, each with its own fields | Passed |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.keeps each item with its key in ordinal case order without changing its inputs | Passed |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.keeps the input order of items with equal keys | Passed |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.returns an array for an empty collection | Passed |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.returns an array for one item | Passed |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.returns an array for a null item | Passed |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.returns an array for an empty key | Passed |
| `DocsSurface.Tests.ps1` | Get-DocsOrdinalSortedItem.throws when the item and key counts differ | Passed |
