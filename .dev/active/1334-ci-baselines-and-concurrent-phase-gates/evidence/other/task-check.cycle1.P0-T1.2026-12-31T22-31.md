Timestamp: 2026-12-31T22-14
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the six files listed below>
EXIT_CODE: 0
Output Summary:
- Scope: light remediation cycle 1, finding F1. Changed: the default `ListResult` of Invoke-PhaseGate.ps1 (one line), its three copies, and Invoke-PhaseGate.Tests.ps1.
- Fix: the default listing pipes the files to `ForEach-Object { $_.Name }`, so an empty folder gives no name. A name without a phase still blocks `check`.
- Selection rule: the mirrored test file, the tests that read the script, and the parity and size tests of the changed paths.
- Pester: exit 0; 282 passed, 0 failed, 0 skipped; 155 s. Invoke-PhaseGate 85, ci-baseline-gate-wording 81, runtime-tier-ledger 66, cross-tree-helper-identity 42, FileSizePolicy.RepoGate 5, HarnessGeneration.RepoGate 3.
- pytest: exit 0; 45 passed, 0 failed (the two resource-contract files, the two pack-manifest files, and the dependency-closure file).
- Jest (jest-extension): exit 0; 4 suites and 53 tests passed, 0 failed (push-down-shared-layer, push-down-bundle-manifest-completeness, push-down-harness.real-bundle, claude-pack-manifest-completeness).
- Format: exit 0, no file rewritten. Analyzer: 0 findings. Leak scan: 0 failures. These ran over the whole repository.
- Invoke-HarnessGeneration.ps1 -Check: exit 0, no drift. generate_codex_agent_variants --check: exit 0. check_quality_tiers: exit 0.
- Copies: the four copies of Invoke-PhaseGate.ps1 have the same SHA-256, df97e91e5ba8dd0571b7430598ff62c1958c7ecc6970e15c7bcd69c806384682.
- Line coverage of Invoke-PhaseGate.ps1 in this selection: 173 of 190 lines (91.05%), above the 85% threshold.
- Size: Invoke-PhaseGate.ps1 500 lines; Invoke-PhaseGate.Tests.ps1 748 lines (689 before). The test file is above the 700-line advisory tier and below the 800-line limit.
- Real folder: `Invoke-PhaseGate.ps1 check` in the item worktree exits 0; P1 and P2 passed.
- The existing fake listing: it already returned nothing for an empty folder, which is the required behavior, while the default listing returned one null. That difference hid the defect. The fake is unchanged; the new test runs `check` with the fake and with the default listing over the same files and requires the same exit code and text, so a later difference fails.
- Fail-before and pass-after: `evidence/regression-testing/f1-default-listing.fail-before.*.md` and `f1-default-listing.pass-after.*.md`.
- Interrupted run: one Pester run was started before the memory wait had reported room. It was stopped after about 10 seconds, gave no result, and was run again after the wait exited 0.
