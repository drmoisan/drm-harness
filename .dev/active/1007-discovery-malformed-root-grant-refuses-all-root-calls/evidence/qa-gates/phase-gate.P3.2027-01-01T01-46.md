# Phase gate P3 (P3-T3, #1007)

Timestamp: 2027-01-01T01-46
Command: sh SCRATCH/issue-1007-gate.sh; then run-test-suite.sh pester -TestPath <16 files>; then run-test-suite.sh pytest <6 files>; then run-test-suite.sh jest-extension test/packaging/discovery-resources.test.ts
EXIT_CODE: 0
Output Summary: the second pass is clean: Pester 1596 passed, pytest 76 passed, Jest 9 passed, 0 failed.

First pass: the Pester stage failed (exit 1) on the two tests that P3-T2 added, with "Multiple script or manifest modules named 'DiscoveryAuthorization' are currently loaded". The hook suites that run earlier in the same shard process leave `DiscoveryPlanning` loaded with its own nested `DiscoveryAuthorization`, and `Mock -ModuleName` needs one instance. The P3-T2 task check ran without those hook suites and did not show it. Fix: the `BeforeAll` of `DiscoveryAuthorization.Tests.ps1` now removes loaded copies of both modules before it imports them. No production file changed. Every stage was then run again.

Unions and their rule:

- Pester: every test file under `tests/` that names `DiscoveryRootGrant` or `DiscoveryAuthorization.psm1`, every test file that uses the support file `HookImportFailureExemptions.Helpers.ps1` (which names it), and the hook entry-point suites that reach `Get-DiscoveryDefaultStore`. Files under `tests/scripts/`: `claude-hooks/enforce-discovery-artifact-gate.HelperImportFailure`, `claude-hooks/discovery-entrypoints`, `claude-hooks/hook-dependency-failure.Claude`, `codex-hooks/hook-dependency-failure.Codex`, `codex-hooks/discovery-entrypoints`, `codex-hooks/discovery-pre-tool`, `copilot-hooks/discovery-entrypoints`, `claude-runtime/hook-dependency-guard-completeness`, `claude-runtime/hook-import-failure-exemptions.Guard`, `dev-tools/Test-DiscoveryHostCapability.Entry`, and in `claude-lib/discovery-validation/`: `DiscoveryAuthorization`, `DiscoveryRootGrant`, `DiscoveryValidation.Manifest`, `DiscoveryCapability`, `DiscoveryPlanning`, `DiscoveryStart` (each `.Tests.ps1`).
- pytest: the parity contract tests named under `## Conventions` of the plan (the six files listed in the P3-T1 task check).
- `jest-extension`: `test/packaging/discovery-resources.test.ts`.

| Stage | Command | Exit code |
|---|---|---|
| Format | `Invoke-PoshQCFormat -Root` (1140 files, 0 rewritten); `black --check .`; `npm run format:check`; `prettier --check` in `extensions/drm-harness` | 0; 0; 0; 0 |
| Lint | `Invoke-PoshQCAnalyze -Root`; `ruff check .`; `npm run lint` (root and extension) | 0; 0; 0; 0 |
| Type check | `pyright`; `npm run typecheck` (root and extension) | 0; 0; 0 |
| Architecture boundary | no dependency-cruiser configuration exists in the repository; `check_quality_tiers` | 0 |
| Contract checks | `Invoke-HarnessGeneration.ps1 -Check`; `generate_codex_agent_variants --check`; `Invoke-PoshQCLeakScan -Root` | 0; 0; 0 |
| Unit (Pester) | one `Invoke-PoshQCParallelTest` run, 1596 passed, 0 failed, 0 skipped | 0 |
| Unit (pytest) | 76 passed, 0 failed | 0 |
| Unit (jest-extension) | 9 passed, 0 failed | 0 |
