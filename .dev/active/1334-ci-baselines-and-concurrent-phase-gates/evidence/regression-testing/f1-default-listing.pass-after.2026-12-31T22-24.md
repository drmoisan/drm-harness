Timestamp: 2026-12-31T22-14
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1 tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1 tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1 tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1 tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1 tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1
EXIT_CODE: 0
Output Summary:
- 282 passed, 0 failed, 0 skipped. Invoke-PhaseGate.Tests.ps1: 85 passed, including all four IPG-DEFAULT-LISTING cases.
- The tests are the ones that ran in the fail-before artifact, without a change. The only change in between is the default `ListResult` of Invoke-PhaseGate.ps1 and its three copies.
- Real folder after the fix: `Invoke-PhaseGate.ps1 check` in the item worktree exits 0 and reports P1 and P2 as passed.
