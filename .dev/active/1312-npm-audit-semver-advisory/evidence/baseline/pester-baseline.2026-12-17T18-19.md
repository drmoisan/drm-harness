# Phase 0 baseline: Pester gate (P0-T2)

Timestamp: 2026-12-17T18-19
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (one `Invoke-PoshQCParallelTest` run, 4 workers) from a `sh` script under SCRATCH, with a process-local `python` link to `python3` prepended to PATH
EXIT_CODE: 0
Output Summary: 34447 tests, 0 failed, 0 errors, 18 skipped, 34429 passed (from artifacts/pester/pester-junit.xml). Repo-wide line coverage 97.07% (52015 covered, 1571 missed; artifacts/pester/powershell-coverage.xml). scripts/ci/NpmAuditGate.psm1: 100.00% (161/161). scripts/ci/Invoke-NpmAuditGate.ps1: 90.91% (50/55). Wall-clock 531.23 s; duration 542 s.

Pass type: full
Tier: CURRENT

Host deviation: the host has `python3` and no `python` command, so `enforce-parallel-drift-gate-helpers.Tests.ps1` would fail in a full Pester run. A SCRATCH directory holding a `python` link to `python3` was prepended to PATH for that process only; nothing was installed on the host.
