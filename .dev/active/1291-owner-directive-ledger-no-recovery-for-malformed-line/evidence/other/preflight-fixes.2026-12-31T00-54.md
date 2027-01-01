# Preflight Fixes

Timestamp: 2026-12-31T00-54
Plan: .dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/plan.2026-12-30T19-34.md

All fixes edit task text only; no task was added, removed, or reordered.

1. [P1-T1] | validator-blind evidence source | The fail-before JUnit result is read from the shard JUnit files under `artifacts/pester/parallel/shard-<i>/`, because a failing `Invoke-PoshQCParallelTest` run writes no merged `artifacts/pester/pester-junit.xml` (execution-environment brief, `## PowerShell Route and PoshQC MCP Limits`).
2. [P1-T2] | validator-blind evidence source | The expected failures of the phase gate are confirmed from the same shard JUnit files, for the same reason.
3. [P2-T1] | missing observation for a stated change (AC-8, AC-12) | Added two observations to the acceptance: `HOOK` holds zero matches of `Import-Module` (AC-8 "adds no module import"; the current file holds zero), and the `.PARAMETER Code` help of `New-OrchestratorOutputOwnerPassDownBlock` names `OWNER_DIRECTIVE_RELAY_MISSING` and not `OWNER_DIRECTIVE_LEDGER_INVALID` (AC-12; the existing zero-match check covered only the `.DESCRIPTION` sentence).
4. [P2-T1] | task-ordering clarification | The task-check evidence lists the three tests that [P2-T2] updates as expected failures of the P2-T1 task check, because the existing test file names `HOOK` and still asserts the blocking behavior until [P2-T2] runs. The task acceptance (eleven tests of `NEW-TESTS` pass) is unchanged.
5. [P2-T4] | missing observation for AC-10 | The merge-base diff check also names `tests/scripts/claude-hooks/enforce-owner-directive-pass-down.Tests.ps1` and `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.Tests.ps1`, which AC-10 requires to pass unmodified; no task edits them.
6. [P3-T1] | missing observation for AC-14 | Added the observation that `## Claude Pass-Down Hook` contains `stderr` (absent today).
7. [P3-T2] | ambiguous heading anchor and missing observation for AC-15 | The source holds two `## Enforcement` headings; the task now names the first (generator section `enforcement`, Claude target) and its bullet "Owner-directive pass-down (issue #1157)", states that `enforcement-2` (Codex target) is unchanged, and adds the observation that the bullet contains `non-blocking` (absent today).
