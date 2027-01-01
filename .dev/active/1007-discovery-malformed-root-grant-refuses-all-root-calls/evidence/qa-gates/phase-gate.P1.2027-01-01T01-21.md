# Phase gate P1 (P1-T3, #1007)

Timestamp: 2027-01-01T01-18
Command: sh SCRATCH/issue-1007-gate.sh; then run-test-suite.sh jest-extension test/discovery-root-grant.scan.test.ts test/repo-automation-service-discovery.doctor.test.ts
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: every static stage exits 0 with no file changed; the unit stage runs 8 tests, 6 passed and 2 failed, and the two failures are exactly the `[expect-fail]` tests of P1-T1 and P1-T2.

Union: `extensions/drm-harness/test/discovery-root-grant.scan.test.ts` and `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts`. Rule: union of the test selections of P1-T1 and P1-T2, each a changed test file that nothing imports. Pester: no selected tests. pytest: no selected tests.

Expected failures, by name:

- `consumeRootGrant tolerant scan › admits its own grant beside an undecodable neighbour and latches it`
- `discovery request composition › doctor capability projection › reports the verified capability and one skip warning beside a malformed unrelated grant`

| Stage | Command | Exit code |
|---|---|---|
| Format | `Invoke-PoshQCFormat -Root` (1140 files, 0 rewritten); `black --check .`; `npm run format:check`; `prettier --check` in `extensions/drm-harness` | 0; 0; 0; 0 |
| Lint | `Invoke-PoshQCAnalyze -Root`; `ruff check .`; `npm run lint` (root and extension) | 0; 0; 0; 0 |
| Type check | `pyright`; `npm run typecheck` (root and extension) | 0; 0; 0 |
| Architecture boundary | no dependency-cruiser configuration exists in the repository; `check_quality_tiers` | 0 |
| Contract checks | `Invoke-HarnessGeneration.ps1 -Check`; `generate_codex_agent_variants --check`; `Invoke-PoshQCLeakScan -Root` | 0; 0; 0 |
| Unit (jest-extension) | the union above | 1 (expected) |
