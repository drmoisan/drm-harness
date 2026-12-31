# Preflight Fixes (revision of [P3-T5])

Timestamp: 2026-12-31T17-06
Plan: .dev/active/1288-blast-radius-counts-read-only-citations/plan.2026-12-30T19-33.md

## Fixes

1. [P3-T5] | incomplete list of asserting tests | The list of existing tests that read the templates omitted `ProcessReductionChain.Ledger.Tests.ps1`, case RTL-BLOCK-ORDER of `runtime-tier-ledger.Tests.ps1`, and the sweep of `policy-toolchain-naming.Tests.ps1`. They are now named, each unchanged. The acceptance condition is unchanged.
2. [P3-T6] | incomplete list of asserting tests | The Pester union now names the same three suites. The stated rule (every test file that reads a changed path) already covered them, but `ProcessReductionChain.Ledger.Tests.ps1` obtains the paths from the ledger entries, so a path search does not find it. The acceptance condition is unchanged.

## Basis

A script under SCRATCH called `Invoke-ProcessReductionChain` over in-memory text; no test suite ran and the script wrote no file.

- Uncommitted worktree templates (section directly before `## Pre-Mortem`): 3 errors, one per template, each reporting that the recorded text of entry 0016 was not found.
- Placement stated by the revised [P3-T5]: 0 errors in the full chain and in each of the six partial chains.
