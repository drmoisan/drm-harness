Timestamp: 2027-01-02T18-34
Command: the launcher pester suite with -TestPath <43 files>; the launcher pytest suite <18 files>; the launcher jest-extension suite <4 files>; pwsh -NoProfile -File SCRATCH/exec/check-files.ps1 <the two changed test files>
EXIT_CODE: 0
Output Summary:
- Changed files: the two bundle copies of `hook-command-shell-reading.ps1`, `pack-manifests/core.json` of both bundles, `cross-tree-helper-identity.Tests.ps1`, and `legacy-codex-hook-contracts.Tests.ps1`.
- All four helper copies have SHA-256 fd456c0bd524e72b01dfef749b54ce0b1c8ad566b6843d2b2861c2ed64c7adcc.
- Selection rule: every test file that names the helper, `pack-manifests`, or `core.json`, the two changed test files, `HarnessHookParity.RepoGate`, `HarnessInventory`, and `enforcement-hooks-no-python-invocation`. Integration and golden files are left to CI. The four Jest files are those that read the bundles ([P5-T3] names them).
- Format and analyzer: no formatter change, 0 findings.
- Pester: exit 0, 1313 passed, 0 failed.
- pytest: exit 0, 219 passed, 0 failed.
- Jest: exit 0, 134 passed, 0 failed, after two launcher queue timeouts (exit 75).
