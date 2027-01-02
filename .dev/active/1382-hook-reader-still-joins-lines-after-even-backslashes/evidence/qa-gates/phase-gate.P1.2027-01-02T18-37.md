Timestamp: 2027-01-02T18-37
Command: sh SCRATCH/exec/gate.sh p1 (static stages, contract checks, launcher pester suite, launcher pytest suite)
EXIT_CODE: 0
Output Summary:
Gate mode: inline. Commit under test: b2ac2ef68954501b75d716eeb4e3bfc97eafe0fd.
- Format: exit 0; 1353 PowerShell files read, 0 rewritten. Analyzer: exit 0, 0 findings. Leak scan: exit 0, 0 failures.
- Black: exit 0, 1099 files unchanged. Ruff: exit 0. Pyright: exit 0.
- Contract checks (stage 6): harness generator in check mode, no drift; Codex agent variants in check mode, exit 0; the push-down contract tests are in the pytest selection.
- Working tree before and after the static stages: equal.
- Union rule: the selections of [P1-T1] to [P1-T3]. These are the mirrored files and every test file that names the shell-reading helper, the allowlist hook, `pack-manifests`, or `core.json`, plus the two dependency-failure files, `HarnessHookParity.RepoGate`, `HarnessInventory`, and `enforcement-hooks-no-python-invocation`. Integration lanes run in CI.
- Pester: exit 0; 48 files, 1744 passed, 0 failed.
- pytest: exit 0; 18 files, 219 passed, 0 failed.
- Jest bundle files: exit 0; 134 passed ([P1-T2]); the bundles of that run differ from this commit only in the content of the allowlist hook copy.
One clean pass of every stage.
