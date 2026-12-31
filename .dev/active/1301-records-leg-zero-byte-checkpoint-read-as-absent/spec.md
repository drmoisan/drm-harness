# records-leg-zero-byte-checkpoint-read-as-absent (Spec)

- **Issue:** #1301
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-30
- **Status:** Draft
- **Version:** 0.2
- **Work Mode:** full-bug

## Context

The records-only leg of the model-routing gate, added by #1296 (PR #1300), reads a zero-byte orchestration checkpoint as an absent one. The gate then allows delegations that it should deny.

Environment:
- OS/version: Windows 11; the cause is in PowerShell 7 and is not specific to one operating system
- Python version: not applicable
- Command/flags used: the `Agent` PreToolUse gate `.claude/hooks/enforce-model-routing-receipt.ps1`
- Data source or fixture: PR #1300 at head `9561e6358`, finding D1 of `.dev/active/1296-records-only-changes-blocked-by-gates/remediation-inputs.2026-12-10T21-47.md`

Impact / Severity:
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Repro & Evidence

Steps to Reproduce:
1. In a clone with no checkpoint, commit one file under `.dev/potential/` on the branch `records/probe`.
2. Create a zero-byte `artifacts/orchestration/orchestrator-state.json` at the worktree root.
3. Send the gate an `Agent` payload for `pr-author` with the lines `branch: records/probe` and `base: main`.

Expected:
The gate denies the delegation with `RECORDS_ONLY_DELEGATION_CHECKPOINT_PRESENT`, as it does when the checkpoint holds one space. A zero-byte checkpoint in another live worktree counts as open work and gives `RECORDS_ONLY_DELEGATION_FOLDER_OPEN`.

Actual:
- A zero-byte checkpoint at the worktree root: the gate allows `Agent(pr-author)`. The gate before PR #1300 denies it.
- A zero-byte checkpoint in another live worktree: it is skipped, so a follow-up in a finished folder is allowed. The preimplementation receipt leg gives `RECORDS_ONLY_FOLDER_OPEN` for the same state.

Confirmation evidence:
- The defect is confirmed. `evidence/regression-testing/zero-byte-reader-probe.2026-12-31T01-29.md` records a PowerShell 7.7.1 probe in which `Get-ModelRoutingRecordsOnlyFileText` on an existing zero-byte file returns `$null`, through the function call and through the default `-CheckpointTextReader` scriptblock form. `Get-Content -Raw` on that file emits nothing. A fail-before test row is therefore feasible, and no fail-before exception dossier is needed.

## Scope & Non-Goals

- In scope:
  - The reader `Get-ModelRoutingRecordsOnlyFileText` in `.claude/hooks/enforce-model-routing-receipt-records.ps1`, including its help text.
  - The byte-identical bundle copy at `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1`.
  - New and tightened test rows in `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1`.
  - Re-verification of #1296 AC-7 and AC-10 through the new rows.
- Out of scope / non-goals:
  - `hook-records-only-context.ps1` and `enforce-orchestration-preimplementation-gate-records.ps1`: checked for the same pattern and unchanged. The first is pure and performs no I/O; it treats empty or non-JSON checkpoint text as an open folder. The second reads through `Get-OrchestrationRecordsOnlyCheckpointText`, which returns an empty string for an existing empty file and `$null` only for an absent path, and declines the leg for a zero-byte root checkpoint. Neither reader has the defect, so neither is edited.
  - The gate's own checkpoint reader `Get-ModelRoutingCheckpoint` in `.claude/hooks/enforce-model-routing-receipt.ps1`: it returns `$null` for an unparseable file, which is the entry path to the records leg, and needs no change.
  - Marking AC-7 and AC-10 again in `.dev/active/1296-records-only-changes-blocked-by-gates/spec.md`: the 1296 folder belongs to a finished item, and this feature edits no file in it.
  - CR-5 documentation correction (R5 research notes in the orchestrator-state rule source, the execution-environment brief, and the pr-author delegation section): deferred to a separate follow-up. Reasons: it is Markdown-only and optional; it spans generator-owned and mirrored files across three surfaces and needs the generator and its repository gate; it brings in the process-reduction ledger entry 0017 and its chain tests; it adds no behavior.
  - Any change to callers of the reader, to `Get-RecordsOnlyFolderDecision`, or to the Codex surface (no Codex copy of the records leg exists).
- Explicitly excluded systems, integrations, or datasets: none touched.

## Root Cause Analysis

`Get-ModelRoutingRecordsOnlyFileText` in `.claude/hooks/enforce-model-routing-receipt-records.ps1` uses `Get-Content -Raw`, which emits nothing for a zero-byte file. The `[string]` cast of that empty result gives `$null` when returned from the function (confirmed by the probe evidence above). The function documents `$null` as "does not exist", and both callers rely on that meaning:

- Root check in `Get-ModelRoutingRecordsOnlyDecision`: `$null -ne $checkpointText` gives `CHECKPOINT_PRESENT`; a `$null` result continues to the diff checks.
- Other-worktree scan in `Get-RecordsOnlyFolderDecision`: `$null` is skipped with `continue`; a string (including an empty string) reaches `Test-RecordsOnlyFolderOpen`, which holds the folder open.

The finding was blocking in the #1296 review. The owner chose to merge PR #1300 and to correct this in a follow-up.

## Proposed Fix

### Design summary (what changes where)

In `Get-ModelRoutingRecordsOnlyFileText`, keep the `Test-Path -LiteralPath $Path -PathType Leaf` guard that returns `$null`. Replace the last line with an explicit read into a variable, return an empty string when the read result is `$null`, and otherwise return the text as a string. Keep `-ErrorAction Stop`. This follows the repository idiom of `Get-CheckpointFileContent` in `.claude/hooks/enforce-completion-consistency.ps1` and does not rely on cast behavior. Update the function help text. Copy the file byte-identically to the bundle path.

### Boundaries and invariants to preserve

- Both callers keep their `$null` checks unchanged.
- Decision ordering is unchanged: the root check precedes the diff checks, and the other-worktree scan runs only for follow-up folder candidates.
- No new file and no new dependency, so pack manifests do not change.

### Dependencies or blocked work

None.

### Implementation strategy (what changes, not sequencing)

#### Files/modules to change

- `.claude/hooks/enforce-model-routing-receipt-records.ps1`
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1`
- `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1`

#### Functions/classes/CLI commands impacted

`Get-ModelRoutingRecordsOnlyFileText` (changed). `Get-ModelRoutingRecordsOnlyDecision` and `Get-RecordsOnlyFolderDecision` (behavior changes only through the reader result for a zero-byte file; no edit).

#### Data flow and validation changes

Reader result for a zero-byte file changes from `$null` to an empty string.

#### Error handling and logging updates

A read error still throws. The decision function still maps a reader exception to `RECORDS_ONLY_DELEGATION_FOLDER_UNRESOLVED`. No logging change.

#### Rollback/feature-flag considerations

None; a revert of the reader line restores the previous behavior.

### Technical specifications (interfaces/contracts)

#### Inputs/outputs and formats

Reader contract for `Get-ModelRoutingRecordsOnlyFileText -Path <string>`:

| State of the path | Result |
|---|---|
| absent leaf | `$null` |
| existing empty file | empty string (`[string]`, length zero, not `$null`) |
| non-empty file | its text |
| read error | throws |

Decision outcomes (suffix text ` Records-only delegation leg not applied: RECORDS_ONLY_DELEGATION_<CODE>: <detail>`):

| Case | Code |
|---|---|
| zero-byte root checkpoint | `CHECKPOINT_PRESENT` |
| zero-byte checkpoint in another live worktree that holds a touched finished folder | `FOLDER_OPEN` |
| absent checkpoint | unchanged |
| non-empty checkpoint | unchanged |

#### Required configuration keys and defaults

None.

#### Backward-compatibility expectations

Absent-path and non-empty-file results are unchanged. The bundle copy stays byte-identical to the source copy.

#### Performance constraints (latency/throughput/memory)

None; one added `$null` comparison.

## Assumptions, Constraints, Dependencies

- Assumptions: PowerShell 7+; Pester 5+ cmdlet mocks with `-ParameterFilter` fall through to the real cmdlets for unmatched calls.
- Constraints: tests create no temporary file; tests use Linux-safe synthetic paths (forward slashes, no drive letters); the Linux hook-suite CI job must pass.
- External dependencies: none.

## Data / API / Config Impact

- User-facing or API changes: none beyond the reader contract above.
- Data or migration considerations: none.
- Logging/telemetry updates: none.
- Compatibility notes: no CLI flag, schema, or version change.

## Test Strategy

Tests live in `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1`, in a Describe that does not register the `Get-ModelRoutingRecordsOnlyFileText` mock (Pester cannot un-mock it inside the existing mocked Describe). The rows exercise the real reader through `Mock Test-Path` and `Mock Get-Content`, each with a `-ParameterFilter` on a synthetic path, so unmatched calls reach the real cmdlets.

- Regression tests to add or update: reader rows (empty read, absent, non-empty, throwing read); root row; other-worktree row; tightened absent-path assertion.
- Fail-before: the empty-read reader row, the root row, and the other-worktree row fail on the tree before the fix and pass after it.
- Edge cases and negative scenarios: absent leaf, non-empty text, throwing read.
- Error handling verification: the throwing `Get-Content` mock proves `-ErrorAction Stop` behavior is preserved.
- Coverage: each reader row executes a distinct line of the function; line coverage stays at or above 85% (no PowerShell branch gate).
- Toolchain commands: format, analyze, then Pester via the PoshQC MCP tools; then the parity and Python push-down contract suites named below.

## Acceptance Criteria

- [x] AC-1: `Get-ModelRoutingRecordsOnlyFileText` in `.claude/hooks/enforce-model-routing-receipt-records.ps1` returns `$null` for an absent leaf, an empty string for an existing empty file, the file text for a non-empty file, and throws on a read error (`-ErrorAction Stop` retained). Verified by the reader rows of AC-3.
- [x] AC-2: The help text of `Get-ModelRoutingRecordsOnlyFileText` states that `$null` is returned only when the file does not exist and that an existing empty file gives an empty string. Verified by reading the function help in the committed file.
- [x] AC-3: `enforce-model-routing-receipt.RecordsLeg.Tests.ps1` contains reader rows that call the real `Get-ModelRoutingRecordsOnlyFileText` with `Mock Test-Path` and `Mock Get-Content` using parameter filters on a synthetic Linux-safe path, and no temporary file is created: (a) a present file whose `Get-Content` mock emits nothing gives a non-`$null` `[string]` of length zero (asserted with `($null -eq $result) | Should -BeFalse`, `($result -is [string]) | Should -BeTrue`, and `$result.Length | Should -Be 0`, not `-BeNullOrEmpty`); (b) an absent leaf gives `$null`; (c) a non-empty read gives the text; (d) a throwing `Get-Content` mock makes the reader throw. A row that only injects an empty string through a `Get-ModelRoutingRecordsOnlyFileText` mock or a `-CheckpointTextReader` scriptblock does not satisfy this criterion.
- [x] AC-4: A root-checkpoint row calls `Get-ModelRoutingRecordsOnlyDecision` with the default `-CheckpointTextReader` against the mocked cmdlets (a zero-byte root `artifacts/orchestration/orchestrator-state.json`) and asserts `DenySuffix` is like `* RECORDS_ONLY_DELEGATION_CHECKPOINT_PRESENT: *`. The row fails on the tree before the reader fix and passes after it.
- [x] AC-5: An other-worktree row calls `Get-ModelRoutingRecordsOnlyDecision` with the default reader, a `-WorktreeListReader` listing another live worktree, and a `-GitInvoker` returning a finished folder from `ls-tree` and an added path under that folder in the diff, with a zero-byte `artifacts/orchestration/orchestrator-state.json` in the other worktree only, and asserts `DenySuffix` is like `* RECORDS_ONLY_DELEGATION_FOLDER_OPEN: *`. The row fails on the tree before the reader fix and passes after it.
- [x] AC-6: The existing absent-path assertion in the `model-routing records-only file-text seam (#1296)` Describe is tightened from `-BeNullOrEmpty` to an explicit `$null` check (`($null -eq $missing) | Should -BeTrue`).
- [x] AC-7: Behavior for an absent checkpoint and for a non-empty checkpoint is unchanged: the existing rows of `enforce-model-routing-receipt.RecordsLeg.Tests.ps1`, including the `a checkpoint at the root` row with code `CHECKPOINT_PRESENT` and the `denies a follow-up in an open folder with FOLDER_OPEN` row, pass without a change to their expected results.
- [x] AC-8: `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1` is byte-identical to `.claude/hooks/enforce-model-routing-receipt-records.ps1`. Verified by the `Leaf = 'enforce-model-routing-receipt-records.ps1'` row of `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1`, which passes.
- [x] AC-9: The Python push-down resource contract tests `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py`, and `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py` pass, and no pack manifest changes.
- [x] AC-10: `hook-records-only-context.ps1` and `enforce-orchestration-preimplementation-gate-records.ps1` (and their mirrors) are unchanged on the branch diff, and the Non-Goals section records why each reader does not have the defect.
- [x] AC-11: Re-verification of #1296 AC-7 ("A folder held by a live non-prunable item, epic, or parallel checkpoint that is not terminal, or by an unparseable live checkpoint, is denied with `RECORDS_ONLY_FOLDER_OPEN` by the preimplementation and model-routing legs.") by the AC-5 row, and of #1296 AC-10 ("When a checkpoint file exists at the resolved root, the records legs do not decide, and the existing allow or deny outcome and text are unchanged.") by the AC-4 row, together with the existing records suites (`enforce-model-routing-receipt.RecordsLeg.Tests.ps1` and the parity suite) passing. The branch diff does not edit `.dev/active/1296-records-only-changes-blocked-by-gates/spec.md`.
- [x] AC-12: The CR-5 documentation correction is not part of this change: the branch diff contains no edit to the orchestrator-state rule source, the execution-environment brief, the pr-author skill, or any generated copy of them.
- [x] AC-13: Full toolchain pass completed in order (format, analyze, test) with one clean pass, line coverage of the changed reader at or above 85%, and no coverage regression on changed lines.

## Risks & Mitigations

- Technical or operational risks:
  - A `Mock Test-Path` or `Mock Get-Content` could intercept Pester helper calls or leak across tests.
  - The bundle copy could drift from the source copy.
  - Added reader lines could go uncovered if a mock is not matched.
- Mitigations and rollbacks:
  - Use `-ParameterFilter` on the synthetic path, register mocks inside the Describe or `It`, and use no global state.
  - Edit the source, copy to the bundle in the same step, and run the parity and push-down contract suites.
  - The four reader rows each execute a distinct reader line; read per-file coverage from the Pester coverage output.
  - Rollback is a revert of the reader line and its tests.

## Rollout & Follow-up

- Release/rollout steps: ordinary pull request; the bundle copy ships with the next extension push-down.
- Post-fix monitoring or clean-up tasks: open a follow-up for the CR-5 documentation correction; the 1296 spec AC-7 and AC-10 marks are not edited here.
- Links: issue #1301, PR #1300 (#1296), `.dev/active/1296-records-only-changes-blocked-by-gates/remediation-inputs.2026-12-10T21-47.md`, `research/research.2026-12-31T01-24.md`, `evidence/regression-testing/zero-byte-reader-probe.2026-12-31T01-29.md`.
