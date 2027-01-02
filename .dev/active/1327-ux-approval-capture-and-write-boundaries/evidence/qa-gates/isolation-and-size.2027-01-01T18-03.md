# Isolation and size check (issue #1327, [P7-T9])

Timestamp: 2027-01-01T18-03
Command: `Invoke-PoshQCLeakScan` (repo-wide, in the third pass of the final QA loop) and `Get-PoshQCLeakFinding -Content <text> -Path <suite>` for each new suite; `python3 SCRATCH/issue-1327-p7t9.py` (logical line counts and the two searches of the new suites)
EXIT_CODE: 0
Output Summary: The leak scan reports 0 failures (1042 files, 81 findings, 79 exempt, 2 allowlisted), and the finding function returns 0 findings for each of the 22 new suite files. All 35 new PowerShell production and test files are below 500 logical lines (largest 494); none is at or above 700. Four suites were above 500 lines before this check and were split; the split points are recorded below and in the plan notes. The Claude gate file has 506 logical lines (below 700) and the Codex gate file has 500 physical lines in `.codex/hooks` and in its bundle copy. The search found no simulated approval without a fixture label and no read of a real profile path.

The plan names eighteen new suites; the split added four part files, so 22 suite files were checked.

## Leak findings per new suite

| Suite | Findings |
| --- | --- |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/enforce-ux-approve-typed-invocation.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/record-ux-approval.StateAndWorktree.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/record-ux-approval.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/ux-write-boundary-path-match.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/ux-write-boundary-policy.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` | 0 |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.ByHash.Tests.ps1` | 0 |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Lookup.Tests.ps1` | 0 |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Seam.Tests.ps1` | 0 |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Tests.ps1` | 0 |
| `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` | 0 |
| `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | 0 |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 0 |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | 0 |
| `tests/scripts/codex-hooks/record-ux-approval.StateAndWorktree.Tests.ps1` | 0 |
| `tests/scripts/codex-hooks/record-ux-approval.Tests.ps1` | 0 |

`Invoke-PoshQCLeakScan` takes a root and scan folders, not a file list, so the per-suite figures come from its finding function, which the scan calls for each file.

## Logical line counts

A trailing line terminator does not add a line.

| File | Logical lines | Tier |
| --- | --- | --- |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | 58 | below 500 |
| `.claude/hooks/enforce-ux-approve-typed-invocation.ps1` | 130 | below 500 |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 306 | below 500 |
| `.claude/hooks/record-ux-approval.ps1` | 200 | below 500 |
| `.claude/hooks/ux-write-boundary-command.ps1` | 312 | below 500 |
| `.claude/hooks/ux-write-boundary-policy.ps1` | 468 | below 500 |
| `.claude/lib/ux-approval/UxApprovalReceipt.psm1` | 301 | below 500 |
| `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | 444 | below 500 |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | 58 | below 500 |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 326 | below 500 |
| `.codex/hooks/record-ux-approval.ps1` | 217 | below 500 |
| `.codex/hooks/ux-write-boundary-command.ps1` | 312 | below 500 |
| `.codex/hooks/ux-write-boundary-policy.ps1` | 468 | below 500 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | 175 | below 500 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | 153 | below 500 |
| `tests/scripts/claude-hooks/enforce-ux-approve-typed-invocation.Tests.ps1` | 156 | below 500 |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 348 | below 500 |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | 386 | below 500 |
| `tests/scripts/claude-hooks/record-ux-approval.StateAndWorktree.Tests.ps1` | 311 | below 500 |
| `tests/scripts/claude-hooks/record-ux-approval.Tests.ps1` | 408 | below 500 |
| `tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1` | 227 | below 500 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` | 286 | below 500 |
| `tests/scripts/claude-hooks/ux-write-boundary-path-match.Tests.ps1` | 146 | below 500 |
| `tests/scripts/claude-hooks/ux-write-boundary-policy.Tests.ps1` | 366 | below 500 |
| `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` | 128 | below 500 |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.ByHash.Tests.ps1` | 391 | below 500 |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Lookup.Tests.ps1` | 481 | below 500 |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Seam.Tests.ps1` | 156 | below 500 |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Tests.ps1` | 494 | below 500 |
| `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` | 227 | below 500 |
| `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | 90 | below 500 |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 379 | below 500 |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | 402 | below 500 |
| `tests/scripts/codex-hooks/record-ux-approval.StateAndWorktree.Tests.ps1` | 341 | below 500 |
| `tests/scripts/codex-hooks/record-ux-approval.Tests.ps1` | 395 | below 500 |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` (existing, edited) | 506 | below 700 |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` (existing, edited) | 500 | 500 physical lines (bound: at most 500) |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` (bundle copy) | 500 | 500 physical lines (bound: at most 500) |

The bundle copies of the new production files are byte-identical to their sources (parity suites of P6-T9 and P6-T16) and have the same counts. The new skill and standard files are Markdown and are outside the size tiers.

## Split points (AC-57)

| Suite before the split | Lines before | Kept in the suite | Moved to the new part |
| --- | --- | --- | --- |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | 597 | gate state by path class; no run, unreadable state, and errors; state existence seam and state read | `enforce-ux-write-boundary.Targets.Tests.ps1`: file tool path fields; Bash write commands; receipt store and reason codes |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | 632 | the same three groups | `enforce-ux-write-boundary.Targets.Tests.ps1`: apply_patch, Edit, and Write targets; shell write commands; receipt store, reason codes, and transport |
| `tests/scripts/claude-hooks/record-ux-approval.Tests.ps1` | 578 | receipt of a matching envelope; handler-side check; accepted capture event; outcome table of DD-6 | `record-ux-approval.StateAndWorktree.Tests.ps1`: state existence seam and state read; worktree rule of DD-6; store location |
| `tests/scripts/codex-hooks/record-ux-approval.Tests.ps1` | 594 | receipt of a matching envelope; prompt form; accepted capture event; outcome table of DD-6 | `record-ux-approval.StateAndWorktree.Tests.ps1`: state existence seam and state read; worktree rule of DD-6; store location; library imports |

The split was made in the final QA loop, not in the phase that wrote each suite; Phases 2 and 4 did not measure the files. The plan records the split points in `## Open Questions / Notes`.

## Fixture labels

- 21 of the 22 suite files contain the word `fixture`. `tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1` does not: it reads the committed registration files and holds no simulated approval prompt, receipt, state, or profile.
- Search for an approval prompt literal (`/ux-approve <gate> <option>`) or a `receipt_sha256` literal on a line without the word `fixture`: two lines, both in `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Tests.ps1` (lines 129 and 142), of the form `"/ux-approve G2 $Option"`. The option values come from the `-ForEach` tables directly above them, and each value carries the word `fixture` except the one-character boundary value `f`, which cannot hold it; the file header comment labels every prompt of the file as a synthetic fixture. No unlabeled fixture.

## Real-profile and file-creation search

Search of the 22 suites for `$HOME`, `$env:HOME`, `$env:USERPROFILE`, `GetFolderPath`, temporary-file calls, `TestDrive`, file-writing cmdlets and methods, clock reads, `Start-Sleep`, and `~/.drm-harness`. Every hit is one of three kinds, and none reads a real profile or creates a file:

- a list of forbidden tokens in a test that asserts the production file does not contain them;
- a `Mock` of `New-Item` or `Set-Content` that throws, with a `Should -Invoke ... -Times 0` assertion;
- fixture command text passed as data to the hook under test (for example `touch ~/.drm-harness/ux-approval/fixture.json`), where the profile path comes from a seam that returns a synthetic path.

```text
  enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1:92: foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes', 'Import-Module', 'Get-Content', 'ReadAllText') {
  enforce-ux-approve-typed-invocation.Tests.ps1:144: foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes') {
  enforce-ux-write-boundary.Targets.Tests.ps1:274: @{ Tool = 'Bash with a ~/ operand'; StateCase = 'with a run'; NoRun = $false; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'echo fixture > ~/.drm-harness/u
  enforce-ux-write-boundary.Targets.Tests.ps1:275: @{ Tool = 'Bash with a ~/ operand'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'touch ~/.drm-harness/ux-approva
  enforce-ux-write-boundary.Targets.Tests.ps1:327: foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes') {
  ux-write-boundary-command.Tests.ps1:179: $result = Get-FixtureWriteTarget -Command 'touch ~/.drm-harness/ux-approval/fixture.json && rm -r ~'
  ux-write-boundary-command.Tests.ps1:229: 'pwsh -Command "Set-Content fixture"' = 'inline-program'
  ux-write-boundary-command.Tests.ps1:266: foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes', 'Import-Module', 'Get-Content', 'ReadAllText') {
  ux-write-boundary-policy.Tests.ps1:346: foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes', 'Import-Module', 'Get-Content', 'ReadAllText') {
  UxApprovalReceipt.Lookup.Tests.ps1:468: Mock -ModuleName UxApprovalReceiptLookup -CommandName New-Item -MockWith { throw 'fixture: the lookup must not create a directory' }
  UxApprovalReceipt.Lookup.Tests.ps1:469: Mock -ModuleName UxApprovalReceiptLookup -CommandName Set-Content -MockWith { throw 'fixture: the lookup must not write a file' }
  UxApprovalReceipt.Lookup.Tests.ps1:477: Should -Invoke -ModuleName UxApprovalReceiptLookup -CommandName New-Item -Times 0 -Exactly
  UxApprovalReceipt.Lookup.Tests.ps1:478: Should -Invoke -ModuleName UxApprovalReceiptLookup -CommandName Set-Content -Times 0 -Exactly
  enforce-ux-write-boundary.Targets.Tests.ps1:274: @{ Tool = 'Bash with a ~/ operand'; StateCase = 'with a run'; NoRun = $false; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'echo fixture > ~/.drm-harness/u
  enforce-ux-write-boundary.Targets.Tests.ps1:275: @{ Tool = 'Bash with a ~/ operand'; StateCase = 'with no run'; NoRun = $true; Envelope = @{ tool_name = 'Bash'; tool_input = @{ command = 'touch ~/.drm-harness/ux-approva
  enforce-ux-write-boundary.Targets.Tests.ps1:334: foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes') {
```
