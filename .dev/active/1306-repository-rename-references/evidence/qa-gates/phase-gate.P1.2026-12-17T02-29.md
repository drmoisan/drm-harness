# Phase gate P1

Timestamp: 2026-12-17T02-29
Command: stages 1 to 5 of the toolchain loop (see the table); unit stage through the launcher suites jest-extension, pytest, and pester
EXIT_CODE: 0
Output Summary: one clean pass of every stage, no file rewritten, no restart. The gate measures no coverage.

Host and tools for this run (the original host was rebuilt, so the baselines of Phase 0 were taken on another host): Linux, Node 20.19.2, npm 9.2.0, Python 3.13.5, PowerShell 7.7.1, Poetry 2.5.1, Pester 6.2.0, PSScriptAnalyzer 1.25.0; actionlint is not installed.

| Stage | Command | Exit code | Finding count |
|---|---|---|---|
| 1 Format (TypeScript) | npx prettier --check src, test, *.json, *.cjs (extensions/drm-harness) | 0 | 0 |
| 1 Format (PowerShell) | PoshQC format over scripts/product-rename and tests/scripts/product-rename; git status --porcelain before and after | 0 | 0 tracked changes (porcelain empty) |
| 2 Lint (TypeScript) | npx eslint --no-error-on-unmatched-pattern src test | 0 | 0 |
| 2 Lint (PowerShell) | Invoke-ScriptAnalyzer with pssa.settings.psd1 over both product-rename folders | 0 | 0 |
| 3 Type check | npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit | 0 | 0 |
| 4 Architecture boundary | N/A: the repository holds no dependency-cruiser configuration | N/A | N/A |
| 6 Contract checks | Invoke-HarnessGeneration.ps1 -Check; Invoke-ProductRenameGuard.ps1 | 0 | no drift; 0 findings (PRODUCT_RENAME_GUARD_PASS) |
| Python | no Python file changed on the branch; no Python format, lint, or type step applies | N/A | N/A |

## Unit stage (stage 5): union of the P1-T3 to P1-T7 selections and the rule that produced it

Rule: the asserting tests named by each task plus every test that imports or names a changed symbol or file (search for CI_HARNESS_REPOSITORY, harness_repository, FROZEN_IDENTIFIER_EXEMPTIONS, LEGACY_SCAN_EXEMPTIONS, legacyTokenPattern, and the helper integration-test-helpers); every hit lies under test/lib/push-down, test/lib/push-down-integration, or the two top-level push-down-integration tool tests, so one pattern covers the union.

| Suite | Selection | Result |
|---|---|---|
| jest-extension | --testPathPatterns=(push-down or legacy-name-mapping) | exit 0; 91 suites passed; 1372 passed, 1 skipped, 0 failed |
| pytest | test_push_down_claude_resource_contracts.py and test_push_down_codex_and_agents_resource_contracts.py | exit 0; 23 passed, 0 failed |
| pester | -TestPath tests/scripts/product-rename and HarnessGeneration.RepoGate.Tests.ps1 | exit 0; 482 tests, 0 failures |

Integration and golden lanes are not part of the selection (CI only).
