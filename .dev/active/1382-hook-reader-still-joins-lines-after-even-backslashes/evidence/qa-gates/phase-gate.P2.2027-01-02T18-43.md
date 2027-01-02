Timestamp: 2027-01-02T18-43
Command: sh SCRATCH/exec/gate.sh p2 (static stages, contract checks, launcher pester suite, launcher pytest suite)
EXIT_CODE: 0
Output Summary:
Gate mode: inline. Commit under test: a1a84805d7d3d11c9d3f7ad27d0c9448e12b0f1d.
- Format: exit 0; 1355 PowerShell files read, 0 rewritten. Analyzer: exit 0, 0 findings. Leak scan: exit 0, 0 failures.
- Black: exit 0, 1099 files unchanged. Ruff: exit 0. Pyright: exit 0.
- Contract checks (stage 6): harness generator in check mode, no drift; Codex agent variants in check mode, exit 0; the push-down contract tests are in the pytest selection.
- Working tree before and after the static stages: equal.
- Union rule: the selections of [P2-T1] and [P2-T2], which are every test file that names a dispatcher, a hook-dispatch module or script, or the shell-reading helper, plus `HarnessHookParity.RepoGate` and `HarnessInventory`. The pytest files are the manifest closure and resource contract files. Integration lanes run in CI.
- Pester: exit 0; 27 files, 1402 passed, 0 failed, 2 skipped (runtime-specific rows that were skipped before).
- pytest: exit 0; 4 files, 47 passed, 0 failed.
One clean pass of every stage.
