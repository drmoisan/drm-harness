Timestamp: 2026-12-31T20-15
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath over the 44 files below
EXIT_CODE: 0
Output Summary:
- Supplement to sync-check.2026-12-31T19-56.md, which holds the static stages and the first selection.
- Reason: that selection finds tests by the name of a changed file. It missed suites that read a changed file through a folder listing, the ledger, or a generator, among them ProcessReductionChain.Ledger.Tests.ps1.
- Added: the repository-gate suites, the process-reduction suites, the harness-generation suites, the other suites of the blast-radius and parallel-admission modules, the test-name check, and the architecture-document check. Integration-lane files are left out.
- Result: 1071 passed, 0 failed, 1 skipped. The skipped test is the strictest-tolerance case of BlastRadius.Regression452.Tests.ps1, which the baseline also skips.
- The pytest suites with the same property, such as the push-down and pack-manifest contracts, ran in the full run of final-pytest.2026-12-31T20-07.md.

Files:
- tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1
- tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusAggregate.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusCombination.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusConflict.OverlappingPairs.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusConflict.PathOverlap.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.Conflict.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusConflict.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusExtraction.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusGenericContract.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusGlob.RegexCache.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusGlob.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.Manifest.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.Parity.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.Regression452.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.ContractWeight.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.PairCost.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusTokenShape.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.TruthTable.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.Validation.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusWriteIntent.Tests.ps1
- tests/scripts/claude-lib/parallel-admission/ParallelAdmissionJson.Tests.ps1
- tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Manifest.Tests.ps1
- tests/scripts/claude-lib/parallel-admission/ParallelAdmissionPrecedenceGate.Tests.ps1
- tests/scripts/claude-lib/parallel-admission/ParallelAdmissionPrecedence.Tests.ps1
- tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Tests.ps1
- tests/scripts/claude-runtime/claude-architecture-doc.Tests.ps1
- tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionLedger.Index.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionLedger.Replay.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionLedger.Tests.ps1
- tests/scripts/harness-generation/HarnessAgentGeneration.Tests.ps1
- tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1
- tests/scripts/harness-generation/HarnessGeneration.Tests.ps1
- tests/scripts/harness-generation/HarnessInstructions.Tests.ps1
- tests/scripts/harness-generation/HarnessRuleGeneration.Tests.ps1
- tests/scripts/harness-generation/HarnessSkillMirror.Tests.ps1
- tests/scripts/harness-generation/Invoke-HarnessGeneration.Tests.ps1
- tests/scripts/harness/HarnessHookParity.RepoGate.Tests.ps1
- tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1
- tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1
