Timestamp: 2027-01-01T21-51
Command: a SCRATCH comparison of the Should lines of each file at the merge base 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1 and now
EXIT_CODE: 0
Output Summary: 25 Should lines left the four source files and every one exists verbatim in a new integration file; no Should line was lost, changed, or added. The 33 Should lines of the epic-state Discovery suite are unchanged. [P3-T2] adds a second record for the guards and the twins.

## Moved blocks (R6, R7)

### `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1` to `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Integration.Tests.ps1`

Merge base: 35 `Should` lines; kept: 33; moved: 2. Every removed line exists verbatim in the new file, and no line was added: yes. CI jobs of the moved blocks: `poshqc / PowerShell QC integration lane`.

Moved blocks and cases:

- Describe 'Invoke-HookDispatchRunner (per-process)'
- It 'starts pwsh -NoProfile -File with the payload on stdin through the default process seam'

Each removed line, and the identical line in the new file:

- 1 x `$result.ExitCode | Should -Be 2`
- 1 x `$result.Stdout.Trim() | Should -Be '15'` 

### `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` to `tests/scripts/codex-hooks/hook-dispatch.Integration.Tests.ps1`

Merge base: 60 `Should` lines; kept: 58; moved: 2. Every removed line exists verbatim in the new file, and no line was added: yes. CI jobs of the moved blocks: `poshqc / PowerShell QC integration lane` and `poshqc / PowerShell hook suites (Linux)`.

Moved blocks and cases:

- Describe 'Invoke-CodexHookDispatchRunner'
- It 'starts pwsh -NoProfile -File with the payload on stdin through the default process seam'

Each removed line, and the identical line in the new file:

- 1 x `$result.ExitCode | Should -Be 0`
- 1 x `$result.Stdout.Trim() | Should -Be '1'` 

### `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1` to `tests/scripts/dev-tools/Measure-HookProcessCost.Integration.Tests.ps1`

Merge base: 22 `Should` lines; kept: 14; moved: 8. Every removed line exists verbatim in the new file, and no line was added: yes. CI jobs of the moved blocks: `poshqc / PowerShell QC integration lane`.

Moved blocks and cases:

- Describe 'Invoke-HookCostProcessSet'
- It 'starts every hook concurrently with the payload on stdin and reports count, CPU, wall and max exit code'
- It 'returns zero processes for a scenario without hooks'

Each removed line, and the identical line in the new file:

- 1 x `$allowResult.ProcessCount | Should -Be 2`
- 1 x `$allowResult.ExitCode | Should -Be 0`
- 1 x `$allowResult.CpuSeconds | Should -BeGreaterThan 0`
- 1 x `$allowResult.EndTicks | Should -BeGreaterThan $allowResult.StartTicks`
- 1 x `$denyResult.ProcessCount | Should -Be 1`
- 1 x `$denyResult.ExitCode | Should -Be 2`
- 1 x `$result.ProcessCount | Should -Be 0`
- 1 x `$result.CpuSeconds | Should -Be 0` 

### `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` to `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1`

Merge base: 35 `Should` lines; kept: 22; moved: 13. Every removed line exists verbatim in the new file, and no line was added: yes. CI jobs of the moved blocks: `poshqc / PowerShell QC integration lane` and `poshqc / PowerShell hook suites (Linux)`.

Moved blocks and cases:

- Describe 'PreToolUse dispatcher per-hook parity (issue #1159)'
- It '<Runtime> envelope <Key> yields the same per-hook and combined decisions in both modes'
- Context '<Runtime> registry envelopes'
- It 'has parity envelopes for <Leaf>'
- Describe 'PreToolUse dispatcher module loading (issue #1159)'
- It 'loads each stateless shared module once per call'

Each removed line, and the identical line in the new file:

- 1 x `$dispatcher.ExitCode | Should -Be 0`
- 1 x `@($dispatcher.Trace | ForEach-Object { Split-Path -Path ([string]$_.hook) -Leaf }) | Should -Be @($Selected)`
- 1 x ``$mismatches -join "`n" | Should -BeNullOrEmpty``
- 1 x `$combinedText | Should -BeNullOrEmpty`
- 1 x `[string]$combined.permissionDecision | Should -Be $strongest`
- 1 x ``[string]$combined.permissionDecisionReason | Should -Be ($reasons -join "`n")``
- 1 x ``@([regex]::Matches([string]$combined.permissionDecisionReason, '[A-Z][A-Z_]+_(?:BLOCKED|REQUIRED)') | ForEach-Object Value) | Should -Be @([regex]::Matches(($reasons -join "`n"), '[A-Z][A-Z_]+_(?:BLOCKED|REQUIRED)') | ForEach-Object Value)``
- 1 x ``[string]$combined.additionalContext | Should -Be ($contexts -join "`n")``
- 1 x `foreach ($leaf in $Deny) { $perHook[[array]::IndexOf($Selected, $leaf)].Decision | Should -Be 'deny' -Because "$Runtime envelope $Key is the deny envelope of $leaf" }`
- 1 x `$HasAllow | Should -BeTrue`
- 1 x `$HasDeny | Should -BeTrue`
- 1 x `$dispatcher.Trace.Count | Should -BeGreaterThan 1 -Because "the $Runtime envelope $Key must dispatch several hooks"`
- 1 x ``$repeated -join "`n" | Should -BeNullOrEmpty`` 

## Restructured discovery suite ([P1-T1])

### `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`

`Should` lines at the merge base: 33; now: 33; removed: 0; added: 0. CI jobs: `poshqc / PowerShell QC shard <n>` and `poshqc / PowerShell hook suites (Linux)`.

The lines, all unchanged:

- 1 x `Describe 'fixture' { It 'does not call the seam' { $true | Should -BeTrue } }`
- 1 x `$suites.Count | Should -BeGreaterThan 0 -Because "the $Surface directory must hold at least one suite"`
- 10 x `$findings.Count | Should -Be 0 -Because ($findings -join '; ')`
- 3 x `$findings.Count | Should -Be 1`
- 1 x `$findings[0] | Should -BeLike '*never calls Invoke-EpicStateInterceptionProbe*'`
- 1 x `{ $script:ReportLine = @(& $collect) } | Should -Not -Throw`
- 1 x `$script:VariableLoadError[$Surface] | Should -BeNullOrEmpty -Because 'building the variable-built hook-load report for the surface must not throw'`
- 1 x `$lines.Count | Should -BeGreaterThan 0 -Because "the committed $Surface suites hold variable-built hook loads"`
- 1 x `$literals.Count | Should -Be 0 -Because ('suites are discovered by enumeration; found: ' + ($literals -join '; '))`
- 1 x `$literals.Count | Should -Be 0 -Because ('the fixed list belongs to the discovery guard; found: ' + ($literals -join '; '))`
- 1 x `$flat.Contains('decision D9') | Should -BeFalse -Because 'the known-limit note is obsolete once suites are discovered'`
- 1 x `@($closure | ForEach-Object { $_.Path }) | Should -Contain '.claude/lib/fixture/b.psm1'`
- 1 x `@($census | Where-Object { $_.Name -eq 'Get-FixtureCheckpointText' }).Count | Should -Be 1`
- 1 x `$findings.Count | Should -BeGreaterThan 0 -Because 'a closure that holds a seam needs the baseline mock whether or not a row reaches it'`
- 1 x `($findings -join '; ') | Should -BeLike '*seam Get-FixtureCheckpointContent*'`
- 1 x `$report.Count | Should -Be 1`
- 1 x `$report[0] | Should -BeLike '*launches x.ps1*'`
- 1 x `$findings[0] | Should -BeLike '*Missing.Tests.ps1*not found*'`
- 1 x `$findings[0] | Should -BeLike '*Broken.Tests.ps1: parse error:*'`
- 1 x `$findings.Count | Should -BeGreaterThan 0 -Because 'the required seam is not named by any statement'`
- 1 x ``"Describe 'seam under test' { It 'reads a synthetic path' { Get-FixtureCheckpointContent -Path '/synthetic-worktrees/item/state.json' | Should -Be '{}' } }`n"``
- 1 x `$findings.Count | Should -BeGreaterThan 0 -Because 'a variable that resolves to no constant contributes no seam'`

Removed assertion lines without an identical line: 0

## Parse check of the new files

- tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1: 0 parse errors
- tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Integration.Tests.ps1: 0 parse errors
- tests/scripts/codex-hooks/hook-dispatch.Integration.Tests.ps1: 0 parse errors
- tests/scripts/dev-tools/Measure-HookProcessCost.Integration.Tests.ps1: 0 parse errors
