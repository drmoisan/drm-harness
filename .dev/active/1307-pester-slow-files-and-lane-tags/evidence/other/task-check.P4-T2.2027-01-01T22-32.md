Timestamp: 2027-01-01T22-32
Command: the launcher pester run over every docs suite outside the integration lane and every blast-radius suite
EXIT_CODE: 0
Output Summary: 3757 cases, 0 failed, 2 skipped, including DSC-SAME-TEXT and MPM-SECOND-CALL. Each copy pair is byte-identical. Static stages clean; the analyzer retried two transient engine errors and reported no finding.

## Static stages

```text
FORMAT tree unchanged: True
Transient ScriptAnalyzer engine error (NullReferenceException) on extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1; retrying (1/5). PSScriptAnalyzer=1.25.0 PS=7.7.1
Transient ScriptAnalyzer engine error (NullReferenceException) on scripts/harness-generation/HarnessGeneration.psm1; retrying (1/5). PSScriptAnalyzer=1.25.0 PS=7.7.1
PSScriptAnalyzer passed: no findings under .
ANALYZE exit 0
Leak scan: 1058 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures.
LEAKSCAN exit 0
== exit 0: pwsh -NoProfile -File SCRATCH/x-static.ps1
All done!
1086 files would be left unchanged.
== exit 0: env -u VIRTUAL_ENV poetry run black --check .
All checks passed!
== exit 0: env -u VIRTUAL_ENV poetry run ruff check .
== exit 0: env -u VIRTUAL_ENV poetry run pyright
harness-generation: no drift
== exit 0: pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
== exit 0: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
2027-01-01T22-29
```

## Selection (testsuite: cases, failures, seconds)

```text
exit=0
Wrote the merged JUnit report under W/artifacts/pester.
Invoke-PoshQCParallelTest: workers=4; wall-clock=148.35s; exit code=0
12 0 37.505 claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1
26 0 0.949 claude-lib/blast-radius/BlastRadius.Regression452.Tests.ps1
51 0 0.637 claude-lib/blast-radius/BlastRadius.Tests.ps1
31 0 2.122 claude-lib/blast-radius/BlastRadiusSpeedFirst.Tests.ps1
63 0 0.243 claude-lib/blast-radius/BlastRadiusTokenShape.Tests.ps1
9 0 5.305 claude-lib/docs/DocsAnalyzerArchitecture.Tests.ps1
16 0 4.422 claude-lib/docs/DocsAnalyzerConfigFiles.Tests.ps1
14 0 3.540 claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1
32 0 0.317 claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1
13 0 0.658 claude-lib/docs/DocsAnalyzerTypeScriptExports.Tests.ps1
12 0 0.903 claude-lib/docs/DocsAnalyzerTypeScriptHttp.Tests.ps1
5 0 0.394 claude-lib/docs/DocsCSharpMember.Tests.ps1
41 0 0.340 claude-lib/docs/DocsFinding.Tests.ps1
11 0 1.495 claude-lib/docs/DocsLedger.TestSupport.Tests.ps1
6 0 9.516 claude-lib/docs/DocsLedgerBatch.Properties.Tests.ps1
9 0 3.754 claude-lib/docs/DocsLedgerBindRefs.Tests.ps1
2 0 0.656 claude-lib/docs/DocsLedgerRules.Properties.Tests.ps1
13 0 1.287 claude-lib/docs/DocsLedgerRules.Tests.ps1
31 0 0.184 claude-lib/docs/DocsPageMarkdown.Tests.ps1
11 0 1.393 claude-lib/docs/DocsPageMetadata.ReviewDate.Tests.ps1
22 0 1.320 claude-lib/docs/DocsPageTemplates.Tests.ps1
18 0 1.096 claude-lib/docs/DocsParity.Tests.ps1
27 0 0.223 claude-lib/docs/DocsProfileFamilies.Tests.ps1
13 0 0.563 claude-lib/docs/DocsPythonCliTyper.Tests.ps1
26 0 0.964 claude-lib/docs/DocsPythonNativeProtocol.Tests.ps1
1 0 0.336 claude-lib/docs/DocsReceiptRevision.Properties.Tests.ps1
18 0 0.077 claude-lib/docs/DocsReceiptRevision.Tests.ps1
35 0 8.187 claude-lib/docs/DocsReferenceMarkers.Properties.Tests.ps1
7 0 0.180 claude-lib/docs/DocsReferenceSplit.Tests.ps1
3 0 4.052 claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1
39 0 1.309 claude-lib/docs/DocsSchema.Tests.ps1
51 0 5.525 claude-lib/docs/DocsSchemaContract.Tests.ps1
12 0 0.123 claude-lib/docs/DocsSchemaWalk.Tests.ps1
19 0 2.668 claude-lib/docs/DocsSourceText.Tests.ps1
3 0 0.228 claude-lib/docs/DocsStaleness.Properties.Tests.ps1
4 0 0.185 claude-lib/docs/DocsTypeScriptHttpDeclaration.Tests.ps1
6 0 6.837 claude-lib/docs/DocsValidateCommands.Families.Tests.ps1
15 0 22.870 claude-lib/docs/DocsValidation.Tests.ps1
19 0 0.138 claude-lib/docs/DocumentationEstateEpicTemplate.Tests.ps1
1 0 1.384 claude-lib/docs/Invoke-DocsCommand.InventoryParity.Tests.ps1
50 0 1.942 claude-lib/docs/Invoke-DocsCommand.Tests.ps1
32 0 1.292 claude-lib/blast-radius/BlastRadius.Conflict.Tests.ps1
82 0 3.941 claude-lib/blast-radius/BlastRadius.Parity.Tests.ps1
22 0 1.498 claude-lib/blast-radius/BlastRadiusCombination.Tests.ps1
49 0 0.340 claude-lib/blast-radius/BlastRadiusConfig.Tests.ps1
10 0 0.483 claude-lib/blast-radius/BlastRadiusConflict.OverlappingPairs.Tests.ps1
7 0 0.212 claude-lib/blast-radius/BlastRadiusScheduling.PairCost.Tests.ps1
93 0 23.286 claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1
29 0 1.289 claude-lib/blast-radius/BlastRadiusWriteIntent.Tests.ps1
9 0 1.075 claude-lib/docs/DocsAnalyzerDotnetApi.Tests.ps1
12 0 2.297 claude-lib/docs/DocsAnalyzerPythonApi.Tests.ps1
11 0 2.457 claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1
9 0 1.322 claude-lib/docs/DocsCoverageReport.Families.Tests.ps1
2 0 0.399 claude-lib/docs/DocsCoverageReport.Properties.Tests.ps1
7 0 6.025 claude-lib/docs/DocsHashLineEnding.Tests.ps1
8 0 27.815 claude-lib/docs/DocsInventoryProperties.Tests.ps1
28 0 10.506 claude-lib/docs/DocsInventorySnapshot.Tests.ps1
15 0 1.431 claude-lib/docs/DocsLedger.Tests.ps1
40 0 11.605 claude-lib/docs/DocsLedgerBatch.Tests.ps1
1 0 0.054 claude-lib/docs/DocsLedgerMutation.Properties.Tests.ps1
139 0 4.507 claude-lib/docs/DocsNeutrality.Tests.ps1
2 0 0.834 claude-lib/docs/DocsPageCheck.MalformedLink.Tests.ps1
13 0 0.615 claude-lib/docs/DocsPageImportIsolation.Tests.ps1
46 0 0.386 claude-lib/docs/DocsPageLinks.Tests.ps1
26 0 0.578 claude-lib/docs/DocsPageMetadata.Tests.ps1
15 0 0.160 claude-lib/docs/DocsPageMetadataSchema.Tests.ps1
9 0 0.101 claude-lib/docs/DocsPageOrphans.Tests.ps1
5 0 0.984 claude-lib/docs/DocsProfile.ReviewCadence.Tests.ps1
27 0 0.303 claude-lib/docs/DocsReferenceBoundary.Tests.ps1
31 0 0.190 claude-lib/docs/DocsReferenceMarkers.Tests.ps1
28 0 7.865 claude-lib/docs/DocsReferencePlan.Properties.Tests.ps1
44 0 0.823 claude-lib/docs/DocsReferencePlan.Tests.ps1
31 0 3.146 claude-lib/docs/DocsReferenceWriter.Errors.Tests.ps1
58 0 0.479 claude-lib/docs/DocsReviewCadence.Tests.ps1
26 0 0.399 claude-lib/docs/DocsScannerCommon.Tests.ps1
55 0 5.894 claude-lib/docs/DocsScannerContract.Tests.ps1
17 0 0.178 claude-lib/docs/DocsSurfaceDelta.Tests.ps1
18 0 0.535 claude-lib/docs/DocsTomlKeys.Tests.ps1
7 0 0.264 claude-lib/docs/DocsTypeScriptCliSupport.Tests.ps1
21 0 0.174 claude-lib/docs/DocsTypeScriptTokens.Tests.ps1
11 0 7.898 claude-lib/docs/DocsValidation.Families.Tests.ps1
4 0 5.943 claude-lib/docs/DocsValidation.Properties.Tests.ps1
4 0 0.039 claude-lib/docs/Invoke-DocsCommand.Stdin.Tests.ps1
23 0 1.065 claude-lib/blast-radius/BlastRadius.TruthTable.Tests.ps1
31 0 0.892 claude-lib/blast-radius/BlastRadius.Validation.Tests.ps1
60 0 0.633 claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1
3 0 0.897 claude-lib/blast-radius/BlastRadiusAccess.WriteSetReproduction.Tests.ps1
21 0 1.571 claude-lib/blast-radius/BlastRadiusAggregate.Tests.ps1
21 0 0.141 claude-lib/blast-radius/BlastRadiusExtraction.Tests.ps1
12 0 0.118 claude-lib/blast-radius/BlastRadiusGlob.RegexCache.Tests.ps1
49 0 0.279 claude-lib/blast-radius/BlastRadiusGlob.Tests.ps1
33 0 10.039 claude-lib/blast-radius/BlastRadiusScheduling.ContractWeight.Tests.ps1
61 0 2.897 claude-lib/docs/DocsAnalyzerExtensionImport.Tests.ps1
6 0 3.796 claude-lib/docs/DocsAnalyzerPythonNative.Parity.Tests.ps1
21 0 1.351 claude-lib/docs/DocsAnalyzerPythonNative.Tests.ps1
12 0 0.821 claude-lib/docs/DocsAnalyzerTypeScriptCli.Tests.ps1
27 0 2.089 claude-lib/docs/DocsAuthorPageTemplates.Acceptance.Tests.ps1
41 0 0.193 claude-lib/docs/DocsCompleteGate.Tests.ps1
3 0 0.262 claude-lib/docs/DocsCoverageReport.Tests.ps1
11 0 0.536 claude-lib/docs/DocsCSharpSyntax.Tests.ps1
8 0 0.792 claude-lib/docs/DocsEvidencePins.Tests.ps1
38 0 0.452 claude-lib/docs/DocsExtensionShape.Tests.ps1
9 0 4.644 claude-lib/docs/DocsLedger.Properties.Tests.ps1
21 0 40.367 claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1
8 0 0.101 claude-lib/docs/DocsLedgerMutation.Tests.ps1
2 0 1.426 claude-lib/docs/DocsPageCheck.LinkMap.Tests.ps1
77 0 7.872 claude-lib/docs/DocsPageCheck.Tests.ps1
109 0 1.554 claude-lib/docs/DocsPageFrontMatter.Tests.ps1
27 0 0.147 claude-lib/docs/DocsPagePlaceholder.Tests.ps1
12 0 15.516 claude-lib/docs/DocsParity.Properties.Tests.ps1
20 0 2.257 claude-lib/docs/DocsPythonBindings.Tests.ps1
12 0 0.484 claude-lib/docs/DocsPythonCliClick.Tests.ps1
14 0 0.553 claude-lib/docs/DocsPythonTokens.NameWhitespacePosition.Tests.ps1
12 0 1.680 claude-lib/docs/DocsReceipt.Tests.ps1
6 0 0.610 claude-lib/docs/DocsReferenceSplit.Properties.Tests.ps1
25 0 5.099 claude-lib/docs/DocsReferenceWriter.Properties.Tests.ps1
12 0 4.103 claude-lib/docs/DocsReferenceWriter.Tests.ps1
6 0 0.142 claude-lib/docs/DocsStaleness.Tests.ps1
66 0 1.227 claude-lib/docs/DocsSurface.Tests.ps1
15 0 1.804 claude-lib/docs/DocsSurfaceDeltaCommands.Tests.ps1
15 0 0.299 claude-lib/docs/DocsTypeScriptSyntax.Tests.ps1
7 0 6.023 claude-lib/docs/DocsValidateCommands.ReviewCadence.Tests.ps1
26 0 21.530 claude-lib/docs/DocsValidateCommands.Tests.ps1
42 0 0.195 claude-lib/docs/Invoke-DocsCommand.RevisionContext.Tests.ps1
6 0 0.331 claude-lib/blast-radius/BlastRadius.KeyPartition.Tests.ps1
4 0 0.061 claude-lib/blast-radius/BlastRadius.Manifest.Tests.ps1
10 0 0.365 claude-lib/blast-radius/BlastRadiusConflict.MergeableMemo.Tests.ps1
21 0 0.691 claude-lib/blast-radius/BlastRadiusConflict.PathOverlap.Tests.ps1
13 0 0.592 claude-lib/blast-radius/BlastRadiusConflict.Tests.ps1
61 0 0.392 claude-lib/blast-radius/BlastRadiusExtraction.Path.Tests.ps1
23 0 1.076 claude-lib/blast-radius/BlastRadiusGenericContract.Tests.ps1
15 0 0.686 claude-lib/blast-radius/BlastRadiusNormalization.Tests.ps1
7 0 0.595 claude-lib/docs/Docs.Manifest.Tests.ps1
9 0 1.207 claude-lib/docs/DocsAnalyzerDotnetConfig.Tests.ps1
11 0 2.019 claude-lib/docs/DocsAnalyzerDotnetHttp.Tests.ps1
12 0 0.183 claude-lib/docs/DocsAnalyzerRegistry.TypeScriptDotnet.Tests.ps1
15 0 0.282 claude-lib/docs/DocsCSharpTokens.Tests.ps1
6 0 3.703 claude-lib/docs/DocsEvidencePins.Properties.Tests.ps1
28 0 0.445 claude-lib/docs/DocsFamilyCheck.Tests.ps1
28 0 2.824 claude-lib/docs/DocsInitTemplate.DocsWorkflow.Tests.ps1
11 0 10.658 claude-lib/docs/DocsInventory.PythonNative.Tests.ps1
13 0 9.432 claude-lib/docs/DocsInventory.Tests.ps1
29 0 0.173 claude-lib/docs/DocsJson.Tests.ps1
20 0 1.104 claude-lib/docs/DocsJsonSchemaKeys.Tests.ps1
2 0 0.316 claude-lib/docs/DocsLedgerCommands.Properties.Tests.ps1
26 0 10.783 claude-lib/docs/DocsLedgerCommands.Tests.ps1
28 0 0.449 claude-lib/docs/DocsPageDiataxis.Tests.ps1
33 0 2.510 claude-lib/docs/DocsProfile.Tests.ps1
28 0 3.986 claude-lib/docs/DocsProfileCommands.Tests.ps1
37 0 3.006 claude-lib/docs/DocsProfileFamilies.Schema.Tests.ps1
20 0 0.115 claude-lib/docs/DocsProfileSourceRoot.Tests.ps1
16 0 1.329 claude-lib/docs/DocsPythonCliArgparse.Tests.ps1
15 0 1.257 claude-lib/docs/DocsPythonHttpSites.Tests.ps1
35 0 2.871 claude-lib/docs/DocsPythonSyntax.Tests.ps1
58 0 8.457 claude-lib/docs/DocsPythonTokens.Tests.ps1
6 0 1.538 claude-lib/docs/DocsReceipt.Properties.Tests.ps1
20 0 5.481 claude-lib/docs/DocsReferenceFrontMatter.Properties.Tests.ps1
33 0 0.830 claude-lib/docs/DocsReferenceFrontMatter.Tests.ps1
53 0 4.301 claude-lib/docs/DocsReferenceRender.Tests.ps1
5 0 1.189 claude-lib/docs/DocsReferenceWriter.PathPrefix.Tests.ps1
7 0 0.131 claude-lib/docs/DocsSchema.Cache.Tests.ps1
4 0 0.519 claude-lib/docs/DocsTypeScriptHttpSupport.Tests.ps1
10 0 6.423 claude-lib/docs/DocsValidation.ReviewCadence.Tests.ps1
6 0 1.577 claude-lib/docs/DocsWriteBoundary.Tests.ps1
21 0 0.618 claude-lib/docs/DocsYamlKeys.Tests.ps1
18 0 0.315 claude-lib/docs/DocumentationEstateOnboarding.Tests.ps1
10 0 17.737 claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1
total 3757 failed 0 skipped 2

sha256 of the copy pairs:
67a673e17e07486c855960dc2ba4b3344438e5b926e6770da8d2cc347ad01611  .claude/lib/docs/DocsSchema.psm1
67a673e17e07486c855960dc2ba4b3344438e5b926e6770da8d2cc347ad01611  extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsSchema.psm1
0367067a5bd31d2ddcea67934acf446746dcfb4424eed50b250eecebf405cecc  .claude/lib/blast-radius/BlastRadiusConflict.psm1
0367067a5bd31d2ddcea67934acf446746dcfb4424eed50b250eecebf405cecc  extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusConflict.psm1
```
