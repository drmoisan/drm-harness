Timestamp: 2027-01-01T22-23
Command: a SCRATCH comparison of the Should lines of each file at the merge base 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1 and now
EXIT_CODE: 0
Output Summary: every Should line of the five guard files and of both direct-planner twins is unchanged: none removed, none added. This record extends the record of [P3-T1].

In the twins, the two aggregate cases keep their Should lines. The direct gh assertion now sees only calls made in the case itself, so the gh count of each recorded row is added to the reported findings that the unchanged assertion requires to be empty. All per-row cases, which assert the decision of each row, are unchanged, so no denied case is lost.
## Shared-scan guards (R9, R19) and direct-planner twins (R20)

### `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1`

`Should` lines at the merge base: 10; now: 10; removed: 0; added: 0. CI jobs: `poshqc / PowerShell QC shard <n>`.

### `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`

`Should` lines at the merge base: 28; now: 28; removed: 0; added: 0. CI jobs: `poshqc / PowerShell QC shard <n>`.

### `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1`

`Should` lines at the merge base: 8; now: 8; removed: 0; added: 0. CI jobs: `poshqc / PowerShell QC shard <n>`.

### `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`

`Should` lines at the merge base: 66; now: 66; removed: 0; added: 0. CI jobs: `poshqc / PowerShell QC shard <n>`.

### `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1`

`Should` lines at the merge base: 16; now: 16; removed: 0; added: 0. CI jobs: `poshqc / PowerShell QC shard <n>`.

### `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`

`Should` lines at the merge base: 7; now: 7; removed: 0; added: 0. CI jobs: `poshqc / PowerShell QC shard <n>` and `poshqc / PowerShell hook suites (Linux)`.

### `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`

`Should` lines at the merge base: 7; now: 7; removed: 0; added: 0. CI jobs: `poshqc / PowerShell QC shard <n>` and `poshqc / PowerShell hook suites (Linux)`.


Removed assertion lines without an identical line: 0
