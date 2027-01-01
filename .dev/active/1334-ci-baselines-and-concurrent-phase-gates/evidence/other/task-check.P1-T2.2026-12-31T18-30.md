Timestamp: 2026-12-31T18-30
Command: launcher pester (runtime-tier-ledger, Invoke-PhaseGate, ProcessReductionChain.Ledger, ProcessReductionLedger.Index, HarnessGeneration.RepoGate, FileSizePolicy.RepoGate); launcher jest-extension (push-down-shared-layer, push-down-bundle-manifest-completeness, push-down-harness.real-bundle, claude-pack-manifest-completeness); launcher pytest (test_push_down_claude_resource_contracts, test_push_down_codex_and_agents_resource_contracts, test_push_down_claude_pack_manifest_completeness, test_push_down_codex_and_agents_pack_manifest_completeness, test_push_down_pack_manifest_dependency_closure); Invoke-HarnessGeneration.ps1 -Check
EXIT_CODE: 0
Output Summary:
- Pester: 115 passed, 0 failed, 0 skipped. Invoke-PhaseGate.Tests.ps1: 21 passed (19 IPG-CHECK, IPG-NO-SEAM-VARIABLE, IPG-HOOK-CLEAN).
- Jest: 4 suites and 53 tests passed, 0 failed.
- pytest: 45 passed, 0 failed.
- Generator check: no drift. Format and analyzer on the script and its test: 0 findings.
- Machine lock: queue timeouts (exit 75) before the runs: Pester 3, Jest 27, pytest more than 10. No suite result came from a timed-out attempt.
Duration seconds: Pester 102, Jest 3, pytest 1 (suite time without queue wait)
