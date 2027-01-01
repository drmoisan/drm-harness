# Phase 2 gate (P2-T3)

Timestamp: 2026-12-31T21-59
Command: env XDG_STATE_HOME=W/artifacts/test-state sh W/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the 111 files listed below>
EXIT_CODE: 0
Output Summary: PASS. Pester unit stage: 111 files, 3025 passed, 0 failed, 0 skipped. Pytest unit and contract stage: 34 passed, 0 failed. Static stages: 1139 PowerShell files, 0 format differences, 0 PSScriptAnalyzer findings, 0 leak-scan failures.

| Stage | Command | Exit code | Result |
|---|---|---|---|
| 1 Format (repository) | `sh SCRATCH/issue-1230-staticrepo.sh` (Invoke-Formatter, check form, repository settings) | 0 | 1139 files, 0 differences |
| 2 Lint (repository) | same script (Invoke-ScriptAnalyzer, repository settings; Invoke-PoshQCLeakScan) | 0 | 0 findings; leak scan 0 failures |
| 3 Type check | none | n/a | not applicable to PowerShell |
| 4 Architecture boundary | none | n/a | the repository defines no PowerShell architecture check |
| 5 Unit, Pester | the command above | 0 | 3025 passed |
| 5 and 6 Unit pytest and contract | launcher `pytest` suite over the three push-down contract test files | 0 | 34 passed |

Union rule: P2-T1 selects the mirrored test file and every `*.Tests.ps1` file that names `DocsFinding`, less the integration-lane file `DocsCompleteIntegration.Tests.ps1` (see `evidence/other/integration-lane-deviation.*.md`); P2-T2 selects the three push-down contract tests. No Jest file is selected.

## Pester union

- tests/scripts/claude-hooks/enforce-docs-complete-gate-compound.Tests.ps1
- tests/scripts/claude-hooks/enforce-docs-complete-gate.ReceiptRevision.Tests.ps1
- tests/scripts/claude-hooks/enforce-docs-complete-gate-target.Tests.ps1
- tests/scripts/claude-hooks/enforce-docs-complete-gate.Tests.ps1
- tests/scripts/claude-hooks/hook-docs-only-diff.InitWorkflowParity.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerArchitecture.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerConfigFiles.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerDotnetApi.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerDotnetConfig.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerDotnetHttp.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerExtensionImport.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerPythonApi.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerPythonNative.Parity.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerPythonNative.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.TypeScriptDotnet.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerTypeScriptCli.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerTypeScriptExports.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAnalyzerTypeScriptHttp.Tests.ps1
- tests/scripts/claude-lib/docs/DocsAuthorPageTemplates.Acceptance.Tests.ps1
- tests/scripts/claude-lib/docs/DocsCompleteGate.Tests.ps1
- tests/scripts/claude-lib/docs/DocsCoverageReport.Families.Tests.ps1
- tests/scripts/claude-lib/docs/DocsCoverageReport.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsCoverageReport.Tests.ps1
- tests/scripts/claude-lib/docs/DocsCSharpMember.Tests.ps1
- tests/scripts/claude-lib/docs/DocsCSharpSyntax.Tests.ps1
- tests/scripts/claude-lib/docs/DocsEvidencePins.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsEvidencePins.Tests.ps1
- tests/scripts/claude-lib/docs/DocsExtensionShape.Tests.ps1
- tests/scripts/claude-lib/docs/DocsFamilyCheck.Tests.ps1
- tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1
- tests/scripts/claude-lib/docs/DocsHashLineEnding.Tests.ps1
- tests/scripts/claude-lib/docs/DocsInitTemplate.DocsWorkflow.Tests.ps1
- tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsInventory.PythonNative.Tests.ps1
- tests/scripts/claude-lib/docs/DocsInventorySnapshot.Tests.ps1
- tests/scripts/claude-lib/docs/DocsInventory.Tests.ps1
- tests/scripts/claude-lib/docs/DocsJsonSchemaKeys.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedgerBatch.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedgerBatch.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedgerBindRefs.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedgerCommands.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedgerCommands.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedgerMutation.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedgerMutation.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedger.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedgerRules.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedgerRules.Tests.ps1
- tests/scripts/claude-lib/docs/DocsLedger.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageCheck.LinkMap.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageCheck.MalformedLink.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageCheck.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageDiataxis.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageFrontMatter.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageImportIsolation.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageLinks.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageMetadata.ReviewDate.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageMetadataSchema.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageMetadata.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageOrphans.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageTemplates.Tests.ps1
- tests/scripts/claude-lib/docs/DocsParity.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsParity.Tests.ps1
- tests/scripts/claude-lib/docs/DocsProfileCommands.Tests.ps1
- tests/scripts/claude-lib/docs/DocsProfileFamilies.Schema.Tests.ps1
- tests/scripts/claude-lib/docs/DocsProfileFamilies.Tests.ps1
- tests/scripts/claude-lib/docs/DocsProfileSourceRoot.Tests.ps1
- tests/scripts/claude-lib/docs/DocsProfile.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPythonBindings.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPythonCliArgparse.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPythonCliClick.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPythonCliTyper.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPythonHttpSites.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPythonNativeProtocol.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPythonSyntax.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1
- tests/scripts/claude-lib/docs/DocsReceipt.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsReceipt.Tests.ps1
- tests/scripts/claude-lib/docs/DocsReferenceBoundary.Tests.ps1
- tests/scripts/claude-lib/docs/DocsReviewCadence.Tests.ps1
- tests/scripts/claude-lib/docs/DocsScannerCommon.Tests.ps1
- tests/scripts/claude-lib/docs/DocsScannerContract.Tests.ps1
- tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1
- tests/scripts/claude-lib/docs/DocsSchema.Tests.ps1
- tests/scripts/claude-lib/docs/DocsSchemaWalk.Tests.ps1
- tests/scripts/claude-lib/docs/DocsSourceText.Tests.ps1
- tests/scripts/claude-lib/docs/DocsStaleness.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsStaleness.Tests.ps1
- tests/scripts/claude-lib/docs/DocsSurfaceDeltaCommands.Tests.ps1
- tests/scripts/claude-lib/docs/DocsSurfaceDelta.Tests.ps1
- tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1
- tests/scripts/claude-lib/docs/DocsTomlKeys.Tests.ps1
- tests/scripts/claude-lib/docs/DocsTypeScriptCliSupport.Tests.ps1
- tests/scripts/claude-lib/docs/DocsTypeScriptHttpDeclaration.Tests.ps1
- tests/scripts/claude-lib/docs/DocsTypeScriptHttpSupport.Tests.ps1
- tests/scripts/claude-lib/docs/DocsTypeScriptSyntax.Tests.ps1
- tests/scripts/claude-lib/docs/DocsValidateCommands.Families.Tests.ps1
- tests/scripts/claude-lib/docs/DocsValidateCommands.ReviewCadence.Tests.ps1
- tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1
- tests/scripts/claude-lib/docs/DocsValidation.Families.Tests.ps1
- tests/scripts/claude-lib/docs/DocsValidation.Properties.Tests.ps1
- tests/scripts/claude-lib/docs/DocsValidation.ReviewCadence.Tests.ps1
- tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1
- tests/scripts/claude-lib/docs/DocsYamlKeys.Tests.ps1
- tests/scripts/claude-lib/docs/Invoke-DocsCommand.RevisionContext.Tests.ps1
- tests/scripts/claude-lib/docs/Invoke-DocsCommand.Tests.ps1
- tests/scripts/claude-runtime/docs-authoring-roles.FamilyTemplates.Tests.ps1
- tests/scripts/claude-runtime/docs-authoring-roles.Templates.Tests.ps1
