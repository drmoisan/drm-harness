# 2026-12-10-owner-directive-ledger-no-recovery-for-malformed-line (Spec)

- **Issue:** #1291
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-30T19-34
- **Status:** Draft
- **Version:** 0.1

## Context
The owner-directive ledger `artifacts/orchestration/owner-directives.jsonl` is append-only, but the orchestrator stop hook rejects every malformed line, so a malformed line blocks the stop hook permanently. The append-only rule leaves no way to clear it.

Environment:
- OS/version: any
- Python version: not applicable
- Command/flags used: a coordinator recording owner directives during a parallel run, in a destination repository
- Data source or fixture: a ledger line whose id does not match `OD-<positive integer>`

Impact / Severity:
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

Severity rationale: one invalid ledger line blocks every later stop of every orchestrator whose sources include that ledger (the item itself, or every linked child of an epic or parallel parent). The block is labelled repairable, but the only available repair (rewriting the ledger) violates the append-only rule stated in the `owner-directives` skill.

Requirements source: `issue.md` in this folder. Research: `research/research.2026-12-31T00-36.md` in this folder. Work mode: `full-bug`; this `spec.md` is the sole acceptance-criteria source.

## Repro & Evidence
Steps to Reproduce:
1. Append ledger lines with ids `OD-PDF-1` and `OD-PDF-2`.
2. Append valid lines with ids `OD-1` and `OD-2`.
3. Let a child orchestrator stop.

Expected:
One of these:

- the stop hook ignores lines that fail entry rules B2-B8, consistent with the skill's statement that such a line "is never selected", and reports them as a warning;
- or a supported supersede or void record clears the malformed line.

This specification adopts the first option (research approach (a)).

Actual:
- The skill states that "an existing line is never edited or removed" and that a line failing entry rules B2-B8 "is never selected".
- The stop hook validates every line and reports `OWNER_DIRECTIVE_LEDGER_INVALID` for the malformed ones. Appending corrected entries does not clear the error.
- The child's stop hook kept failing. The only fix was to archive the ledger and rewrite it, which breaks the append-only rule.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: `OWNER_DIRECTIVE_LEDGER_INVALID` for ids `OD-PDF-1` and `OD-PDF-2`.

Code evidence (verified by the research record through file reads):
- `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`, functions `Get-OrchestratorOutputOwnerPassDownItemDecision` and `Get-OrchestratorOutputOwnerPassDownParentDecision`: after `Select-OwnerDirectivePassDown`, each collects `Get-OrchestratorOutputOwnerPassDownLedgerError -Selection $selection` and, when that list is non-empty, returns `New-OrchestratorOutputOwnerPassDownBlock -Code 'OWNER_DIRECTIVE_LEDGER_INVALID'` before any coverage check.
- `New-OrchestratorOutputOwnerPassDownBlock` returns a decision with `Ok = $false` and a message prefixed `OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID:`. `Get-OrchestratorOutputBlockDecision` in `.claude/hooks/validate-orchestrator-output.ps1` returns it unchanged, and the entry point exits through `Exit-SubagentStopBlock`.
- `Test-OwnerDirectiveLedgerAppend` in `.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.psm1` denies any write that changes or removes an existing ledger line, so the invalid line persists and every later stop re-derives the same error.

## Scope & Non-Goals
- In scope:
  - The Claude orchestrator stop hook sibling `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`: invalid ledger lines (lines that fail entry rules B2-B8, and lines that are not a JSON object) no longer block a stop; they are reported as a non-blocking stderr warning. This applies to the item ledger path and to the epic or parallel parent ledger path.
  - The bundle copy of that sibling under `extensions/drm-harness/resources/claude-customizations/`.
  - Documentation that states the old blocking behavior: the `owner-directives` skill, the `orchestrator-state` rule section `## Owner-Directive Scope and Backward Compatibility` and its `## Enforcement` sentence, and the execution-environment brief bullet "Owner-directive pass-down (#1157)", each changed through its generator source.
  - Pester tests that pin the new behavior and update the existing tests that assert the blocking behavior.
- Out of scope / non-goals:
  - A supersede or void ledger record grammar (issue option (b)); rejected by the research as adding a record type and cross-line references that are unnecessary once invalid lines are non-blocking.
  - A Bash-append guard for the ledger (validation of lines appended outside the `Write` tool). This is a follow-up item only.
  - A helper or MCP tool that appends ledger entries (issue checklist item 3). Follow-up only.
  - Any change to the issue #1139 checkpoint check (`Get-OrchestratorStateOwnerDirectiveError`, rules B1-B8 and R1-R10), which keeps blocking because the checkpoint is editable.
  - Any change to the PreToolUse hook `.claude/hooks/enforce-owner-directive-pass-down.ps1`, to `Test-OwnerDirectiveLedgerAppend`, or to the selection logic in `Select-OwnerDirectivePassDown` and `Get-OrchestratorStateOwnerDirectiveValidEntry`.
- Explicitly excluded systems, integrations, or datasets:
  - Python and TypeScript orchestrator-state validators (`scripts/dev_tools/validate_orchestrator_state.py` and the TypeScript validator); they do not read the ledger.
  - Codex and Copilot runtimes; there is no Codex or Copilot twin of either owner-directive hook.
  - Destination repositories; the fix reaches them through the normal push-down of the bundle.

## Root Cause Analysis
The skill's selection rule and the stop hook's validation rule disagree about lines that fail the entry rules. The skill, `Get-OrchestratorStateOwnerDirectiveValidEntry`, `Select-OwnerDirectivePassDown`, and the PreToolUse hook all treat an invalid ledger line as a line-local effect: the line produces no entry and is never selected. Only the stop hook sibling treats a ledger error as a whole-ledger blocking error. Combined with the append-only rule, one invalid line produces a permanent block with no permitted repair.

The issue also states that nothing validates the id format at write time. The research found that `Get-OwnerDirectivePassDownLedgerDecision` already denies a new invalid line written with the `Write` tool (`OWNER_DIRECTIVE_LEDGER_WRITE_DENIED`), so the statement holds only for writes outside the `Write` tool (for example a Bash append) or for repositories that had not yet received the hook. Which path produced the `OD-PDF-*` lines is unknown.

## Proposed Fix

### Design summary (what changes where):
The stop hook sibling keeps computing ledger errors through `Get-OrchestratorOutputOwnerPassDownLedgerError` but no longer returns a block for them. It writes them as one non-blocking stderr warning line and continues to the coverage checks, which already run over valid (selected) entries only. Documentation is updated through generator sources to state the non-blocking behavior and the recovery procedure (append a corrected line with a new `id`).

### Boundaries and invariants to preserve:
- Invalid ledger lines are never selected (unchanged).
- The ledger stays append-only; `Test-OwnerDirectiveLedgerAppend` and the PreToolUse ledger guard are unchanged and still deny a new invalid line written with `Write`.
- Checkpoint errors (`item-checkpoint: ` and `parent-checkpoint: ` prefixes) are not matched by the ledger filter and stay governed by the issue #1139 check, which blocks with `OWNER_DIRECTIVE_BLOCKED`.
- Coverage gaps, cross-source same-id conflicts, and running-child gaps keep blocking with `OWNER_DIRECTIVE_RELAY_MISSING`.
- B4 duplicate semantics are unchanged: an id seen on an invalid line still counts, so a corrected entry for a malformed line whose id is well-formed must use a new id.
- No hook gains a directive-based allow path.

### Dependencies or blocked work:
None. The change is self-contained repository file edits plus a generator run.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:
Production files (from the research Requirements Mapping):
1. `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`.
2. `extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` (byte-identical copy of item 1).

Documentation sources (edited, then `scripts/harness-generation/Invoke-HarnessGeneration.ps1` is run to regenerate targets and bundle copies):
3. `.agents/skills/owner-directives/SKILL.md` (regenerates `.claude/skills/owner-directives/SKILL.md` and the bundle copies).
4. `scripts/harness-generation/sources/rules/orchestrator-state.md` (regenerates `.claude/rules/orchestrator-state.md` and its bundle copy).
5. `.agents/skills/execution-environment/SKILL.md` (regenerates `.claude/skills/execution-environment/SKILL.md` and the bundle copies).

Test file: `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`, or a new sibling file `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1` if the existing file would exceed the 500-line guidance tier.

Verified unchanged: `.claude/hooks/validate-orchestrator-output.ps1`, `.claude/hooks/validate-orchestrator-output-target.ps1`, `.claude/hooks/enforce-owner-directive-pass-down.ps1`, `.claude/hooks/owner-directive-pass-down-target.ps1`, the `.claude/lib/orchestrator-state/OrchestratorStateOwnerDirective*.psm1` modules, and their bundle copies.

#### Functions/classes/CLI commands impacted:
- New: `Write-OrchestratorOutputOwnerPassDownWarning -Message <string>` with an optional `[System.IO.TextWriter] $Writer` parameter that defaults to `[Console]::Error`, following the `Write-OrchestratorOutputAllowNote` pattern. It adds no module import.
- Changed: `Get-OrchestratorOutputOwnerPassDownItemDecision` and `Get-OrchestratorOutputOwnerPassDownParentDecision` call the warning writer instead of returning the `OWNER_DIRECTIVE_LEDGER_INVALID` block, then return the coverage decision or `$null`.
- Changed help text: the file `.DESCRIPTION` sentence that says a failing line blocks, and the `New-OrchestratorOutputOwnerPassDownBlock` `.PARAMETER Code` help, which names only `OWNER_DIRECTIVE_RELAY_MISSING` after the change.

#### Data flow and validation changes:
Clock read, then `Select-OwnerDirectivePassDown`, then ledger errors are collected; when non-empty, the warning is written; then the coverage check runs over `Selected`. The warning is therefore written both when the stop is later allowed and when a coverage gap still blocks it. For a parent, `Get-OwnerDirectiveRunningChildGap` is unchanged and continues to use only `Selected`.

#### Error handling and logging updates:
The ledger error is downgraded from a blocking decision to a stderr warning. No error is swallowed: every ledger error string is included in the warning text.

#### Rollback/feature-flag considerations (if applicable):
No feature flag. Rollback is a revert of the hook pair and the documentation sources followed by a generator run.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:
- Warning token (pinned): `OWNER_DIRECTIVE_LEDGER_INVALID:` without the `OWNER_DIRECTIVE_BLOCKED:` prefix. Keeping the existing token preserves searchability; dropping the `BLOCKED` prefix makes the non-blocking status explicit.
- Warning line format: `OWNER_DIRECTIVE_LEDGER_INVALID: <ledger errors joined by '; '>; the listed ledger lines are never selected and are ignored.` Each ledger error keeps its source prefix (`item-ledger: ` or `parent-ledger: `) and its `Ledger line #N` text.
- Stop-hook exit codes: unchanged for every other path; an allowed stop exits 0, a block exits 2.

#### Required configuration keys and defaults:
None. The ledger path and checkpoint keys are unchanged.

#### Backward-compatibility expectations:
A ledger with only valid lines behaves exactly as before and writes no warning. A ledger with invalid lines changes from block to allow-with-warning, except where a coverage gap or conflict still blocks with `OWNER_DIRECTIVE_RELAY_MISSING`. Checkpoints without `owner_directives` or `owner_directive_records` validate as before.

#### Performance constraints (latency/throughput/memory):
No new file reads or process starts. The change removes an early return and adds one stderr write.

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access): the research read a tree equal to `origin/main`; the orchestrator confirms the HEAD. The repro is reproduced in Pester with in-memory ledger text through the `Get-CheckpointFileContent` seam, not through a live subagent stop, because hooks for isolated subagents run the default branch's copy.
- Constraints (budget, performance, compatibility): tests must pass on the case-sensitive Linux hook-suite job (`poshqc / PowerShell hook suites (Linux)`); use `Join-Path` and the existing `/synthetic-worktrees/` forward-slash fixture keys. No temporary files in tests. The sibling and test files stay under the 500-line guidance tier where feasible and never exceed the 800-line hard limit. New test helpers must not leak global state (`Invoke-PoshQCLeakScan`).
- External dependencies (services, libraries, releases): none.

## Data / API / Config Impact
- User-facing or API changes: the stop hook no longer blocks with `OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID:`; it writes an `OWNER_DIRECTIVE_LEDGER_INVALID:` warning to stderr instead.
- Data or migration considerations: none. Existing ledgers with invalid lines need no rewrite; the recovery procedure is to append a corrected line with a new `id`.
- Logging/telemetry updates (if any): the new stderr warning line.
- Compatibility notes (CLI flags, config schemas, versioning): no schema change. Bundle copies are refreshed for push-down.

## Test Strategy
Seeded from issue (dispositions):

- Make the stop hook skip, and warn about, lines that fail the entry rules; or add a supersede or void record. Disposition: in scope as the skip-and-warn option.
- Validate the id format at write time. Disposition: already enforced for `Write`-tool appends by the PreToolUse ledger guard; regression-tested only. A Bash-append guard is a follow-up.
- Add a helper or MCP tool that appends ledger entries, so a malformed id cannot be written. Disposition: out of scope; follow-up.

- Regression tests to add or update: in `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`, update `reports an invalid parent ledger line as OWNER_DIRECTIVE_LEDGER_INVALID`, `reports an invalid item ledger line as OWNER_DIRECTIVE_LEDGER_INVALID`, and `reports a non-ASCII ledger line with a mismatched digest as OWNER_DIRECTIVE_LEDGER_INVALID` to assert a `$null` decision and a warning. Add the repro test, the missing-entry test, the parent-ledger test, the reused-id test, the valid-only test, and a default-writer test using a `StringWriter`.
- Unit tests (Pester) for the fixed behavior and boundaries: the hook suite above plus the owner-directive module suites under `tests/scripts/claude-lib/orchestrator-state/` and `tests/scripts/claude-hooks/enforce-owner-directive-pass-down*.Tests.ps1` as regression.
- Edge cases and negative scenarios: a ledger whose every line is invalid with no other source (warning written, decision `$null`); a corrected line that reuses a well-formed id of an invalid line (B4 duplicate, both warned, nothing selected); a non-JSON-object line; non-ASCII text with a mismatched digest.
- Error handling and logging verification: the warning seam is mocked or given a `StringWriter`; it is never invoked unmocked against `[Console]::Error` in tests.
- Coverage impact and targets for changed lines/modules: per-file line coverage of `validate-orchestrator-output-owner-pass-down.ps1` from `artifacts/pester/powershell-coverage.xml` at or above 85% with no drop against the Phase 0 baseline; the warning function and both changed branches are exercised. Pester measures no branch coverage, so no branch gate applies.
- Toolchain commands to run (format, lint, type-check, test): PowerShell `Invoke-Formatter`, PSScriptAnalyzer, Pester through the test-execution launcher; pytest contract tests under `tests/scripts/dev_tools/`; `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`.
- Contract and parity tests: `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1`, `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`, `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`, the `## Hook Execution Context` section-token suites named in the research, `tests/scripts/dev_tools/test_claude_rules_frontmatter.py`, and `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`.
- Manual validation steps (if required): none.
- Evidence: written under `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/evidence/<kind>/` per the `evidence-and-timestamp-conventions` skill.

## Acceptance Criteria
- [x] Issue repro, item path: with an item ledger containing lines with ids `OD-PDF-1` and `OD-PDF-2` followed by valid lines `OD-1` and `OD-2`, and a child checkpoint whose `owner_directives` holds `OD-1` and `OD-2`, `Get-OrchestratorOutputOwnerPassDownItemDecision` returns `$null` (the stop is allowed), and the warning writer receives a warning line that names `item-ledger: Ledger line #1` and `item-ledger: Ledger line #2`.
- [x] Missing valid entry still blocks: with the same ledger and a child checkpoint lacking `OD-1`, the item decision blocks with a message containing `OWNER_DIRECTIVE_RELAY_MISSING`, and the ledger warning is still written before the block is returned.
- [x] Parent path parity: for an epic or parallel parent whose ledger contains an invalid line and a valid line, `Get-OrchestratorOutputOwnerPassDownParentDecision` writes the warning naming `parent-ledger: Ledger line #1` and does not block on it; when a running child lacks the valid entry, the decision blocks with `OWNER_DIRECTIVE_RELAY_MISSING`, and when every running child holds it, the decision is `$null`.
- [x] Non-object lines: a ledger line that is not a JSON object (`Ledger line #N is not a JSON object.`) is treated the same as a B2-B8 failure: it is not selected, it does not block the stop, and it is named in the warning.
- [x] Reused id: a corrected line that reuses the well-formed id of an earlier invalid line is reported as a B4 duplicate in the warning, is not selected, and does not block the stop by itself.
- [x] Valid-only ledger: a ledger whose lines all pass B2-B8 causes no call to the warning writer, and the item and parent decisions are identical to the pre-change behavior.
- [x] Pinned warning token: the warning line begins with `OWNER_DIRECTIVE_LEDGER_INVALID:`, does not contain `OWNER_DIRECTIVE_BLOCKED:`, joins the ledger errors with `'; '`, and ends with `the listed ledger lines are never selected and are ignored.`; a test asserts this text.
- [x] Warning writer seam: `Write-OrchestratorOutputOwnerPassDownWarning` writes the message as one line to a supplied `[System.IO.TextWriter]`, defaults to `[Console]::Error`, adds no module import, and a test exercises it with a `StringWriter`.
- [ ] Checkpoint errors still block: a checkpoint that violates the issue #1139 B or R rules (`Get-OrchestratorStateOwnerDirectiveError`) still blocks the stop with `OWNER_DIRECTIVE_BLOCKED`, and `item-checkpoint: ` or `parent-checkpoint: ` errors are not routed to the ledger warning.
- [ ] PreToolUse guard unchanged: a `Write` that appends a new line failing B2-B8 to `artifacts/orchestration/owner-directives.jsonl` is still denied with `OWNER_DIRECTIVE_LEDGER_WRITE_DENIED`, a pre-existing invalid line is still tolerated, and `.claude/hooks/enforce-owner-directive-pass-down.ps1` and `Test-OwnerDirectiveLedgerAppend` have no code change; the existing suites `tests/scripts/claude-hooks/enforce-owner-directive-pass-down.Tests.ps1` and `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.Tests.ps1` pass unmodified.
- [ ] Existing tests updated: no test in `tests/scripts/claude-hooks/` asserts that an invalid ledger line produces an `OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID:` block; each test that asserted it (including `reports an invalid item ledger line as OWNER_DIRECTIVE_LEDGER_INVALID`) asserts a `$null` decision and the warning text instead, and the new repro test fails on the pre-change tree (fail-before evidence recorded under the feature `evidence/` folder).
- [x] Hook help text: the `.DESCRIPTION` of `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` no longer states that a failing ledger line blocks, and the `New-OrchestratorOutputOwnerPassDownBlock` `.PARAMETER Code` help names only `OWNER_DIRECTIVE_RELAY_MISSING`.
- [ ] Bundle parity: `extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` is byte-identical to `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`, and `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` passes.
- [ ] Owner-directives skill updated through its source: `.agents/skills/owner-directives/SKILL.md` states in `## Coordinator Ledger` that a line failing B2-B8 or not a JSON object is never selected, does not block the stop hook, and is reported as a non-blocking warning, and that a corrected entry is appended as a new line with a new `id` using the `Write` tool; `## Claude Pass-Down Hook` states that the stop hook reports invalid ledger lines as a stderr warning; the generated copies are produced by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, and `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1` passes.
- [ ] Orchestrator-state rule updated through its source: `scripts/harness-generation/sources/rules/orchestrator-state.md` replaces the `OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: <details>` bullet with the non-blocking warning statement and the `## Enforcement` sentence states that `OWNER_DIRECTIVE_LEDGER_INVALID` is a non-blocking warning; `.claude/rules/orchestrator-state.md` and its bundle copy are regenerated, not hand-edited.
- [ ] Execution-environment brief updated through its source: in `.agents/skills/execution-environment/SKILL.md`, the `## Hook Execution Context` bullet "Owner-directive pass-down (#1157)" states that an invalid ledger line is a non-blocking stderr warning, every other token of that section is kept, the generated copies are regenerated, and `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` and the `## Hook Execution Context` section-token suites pass.
- [ ] Generator and parity checks pass: `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` reports no drift, and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` and `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` pass.
- [ ] Test isolation: the new and changed tests create no temporary files (ledger and checkpoint text are supplied in memory through the `Get-CheckpointFileContent` mock), never invoke the warning writer unmocked against `[Console]::Error`, and leave no global function or variable behind (`Invoke-PoshQCLeakScan` clean).
- [ ] Linux compatibility: the changed and new tests pass on the case-sensitive Linux job `poshqc / PowerShell hook suites (Linux)`, using `Join-Path` and the `/synthetic-worktrees/` fixture keys with no drive letters or backslash path literals.
- [ ] Coverage: per-file line coverage of `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` in `artifacts/pester/powershell-coverage.xml` is at or above 85% and does not drop against the Phase 0 baseline recorded under the feature `evidence/baseline/` folder, with the warning function and both changed branches covered.
- [ ] Full toolchain pass: PowerShell formatting, PSScriptAnalyzer linting, Pester, the pytest contract tests, and `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1` complete in a single clean pass, and no production or test file changed by this fix exceeds the 800-line hard limit.

## Risks & Mitigations
- Technical or operational risks:
  - The warning repeats on every stop for the life of the ledger, and SubagentStop stderr on exit 0 may not be prominent.
  - An invalid ledger line is a lost directive; a coordinator may not notice it.
  - Coverage of the sibling could drop if the warning function or a changed branch is left unexercised.
  - Mirror drift between the hook pair, the skill copies, the rule copies, and the brief copies.
  - Bash appends to the ledger remain unvalidated.
- Mitigations and rollbacks:
  - Repetition is the accepted cost of an append-only ledger; the skill text tells the coordinator to append a corrected line with a new `id`, and the warning names each invalid line.
  - Tests are named for the item branch, the parent branch, and the default writer.
  - Only sources and the hook pair are edited; the generator is run; parity and contract tests are run.
  - The Bash-append guard is filed as a follow-up item.
  - Rollback is a revert of the hook pair and the documentation sources followed by a generator run.

## Rollout & Follow-up
- Release/rollout steps: merge to `main`; the change applies to isolated subagent stops after merge because hooks for isolated subagents run the default branch's copy. Destination repositories receive the hook and documentation through the next push-down.
- Post-fix monitoring or clean-up tasks: file follow-up items for a Bash-append guard on the ledger and for a ledger-append helper or MCP tool. Confirm with the destination repository owner whether the `OD-PDF-*` lines were appended through Bash.
- Links: issue #1291 (https://github.com/drmoisan/drm-copilot/issues/1291); research `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/research/research.2026-12-31T00-36.md`; related issues #1139 (checkpoint owner-directive check) and #1157 (owner-directive pass-down).
