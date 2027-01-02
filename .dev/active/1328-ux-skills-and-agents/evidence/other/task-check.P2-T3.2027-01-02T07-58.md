# Task check P2-T3

Timestamp: 2027-01-02T07-58
Command: sh SCRATCH/gen.sh; Pester suite launcher over tests/scripts/claude-hooks, tests/scripts/codex-hooks, tests/scripts/claude-runtime, tests/scripts/harness, tests/scripts/harness-generation, and tests/scripts/claude-lib; Python suite launcher over eight contract files; jest-extension launcher suite over the manifest and write-scope files
EXIT_CODE: 1
Output Summary: every test that the task names passes; one unrelated test failed for a reason of the host.

- Pester, 18 shards: 1 failed. `binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation` in `enforce-parallel-drift-gate-helpers.Tests.ps1` needs a Python interpreter on PATH; this run was started without the worktree `.venv/bin`, and the host has no `python` command. The phase gate runs it with that folder on PATH.
- `enforce-ux-agent-write-scope.Tests.ps1` passes with both registration cases. Python: 158 passed. Jest: 91 passed.
- The two registry copies are byte-identical, the PreToolUse group count is 8 as in [P0-T1], no matrix entry of the merge base changed (30 added in this branch), the four brief copies have one hash, and the generator -Check run exits 0.
- Two runs before this one ended with exit 75 (queue timeout: another worktree held the machine test lock) and ran no test.
- The integration-lane file `PreToolUseDispatch.Parity.Integration.Tests.ps1` runs in CI only; its corpus entry was added.
