# Research: owner-directive ledger has no recovery for a malformed line (Issue #1291)

- Issue: #1291
- Work mode: full-bug
- Research root: `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/research/`
- Tree read: the agent worktree whose HEAD equals `origin/main` (commit identity to be confirmed by the orchestrator; this agent has no `git`).
- Tools used: Read, Grep, Glob only. No command was run, no test was run.

## Already-Fixed Determination

The defect is present on this tree. It is not fixed, in whole or in part.

Evidence (all verified by reading the files named):

- `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`, function `Get-OrchestratorOutputOwnerPassDownItemDecision`: after `Select-OwnerDirectivePassDown`, it collects `Get-OrchestratorOutputOwnerPassDownLedgerError -Selection $selection` and, when the list is non-empty, returns `New-OrchestratorOutputOwnerPassDownBlock -Code 'OWNER_DIRECTIVE_LEDGER_INVALID'` before any coverage check. The same early block exists in `Get-OrchestratorOutputOwnerPassDownParentDecision` for epic and parallel parents.
- `Get-OrchestratorOutputOwnerPassDownLedgerError` returns every `Selection.Errors` element matching `'*-ledger: *'`. `Select-OwnerDirectivePassDown` (in `.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveSelection.psm1`) adds one error per invalid line of each ledger, prefixed with the source name (`item-ledger: ` or `parent-ledger: `), and these errors are derived from the full ledger text every time.
- `New-OrchestratorOutputOwnerPassDownBlock` returns `@{ Ok = $false; Repairable = $true; Message = 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: ...' }`. `.claude/hooks/validate-orchestrator-output.ps1`, function `Get-OrchestratorOutputBlockDecision`, returns that decision unchanged (`if ($null -ne $passDown) { return $passDown }`), and the entry point calls `Exit-SubagentStopBlock` (exit 2).
- Because the ledger is append-only (`Test-OwnerDirectiveLedgerAppend` in `.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.psm1` denies any write that changes or removes an existing line), the invalid line persists and every later stop re-derives the same error. Appending a corrected line does not remove the error. The block is labelled repairable, but no permitted repair exists.

## Current State Analysis

### Shared validity engine

`Get-OrchestratorStateOwnerDirectiveValidEntry` in `.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectives.psm1` reads ledger text line by line. For each non-blank line it either adds a valid entry to `Entries` or adds errors (`Ledger line #N is not a JSON object.`, or the B2-B8 messages prefixed `Ledger line #N`) and records the line in `InvalidNumber`. It never throws. Invalid lines are never placed in `Entries`, so they are never selected by any caller. This is the mechanical form of the skill's "is never selected" sentence, and it already holds.

B4 detail: `Get-OwnerDirectiveEntryError` calls `$SeenIds.Add($id)` for every non-blank id, including the id of a line that fails another rule. A later line that reuses that id is therefore a B4 duplicate and is also invalid. For the issue's ids (`OD-PDF-1`, `OD-PDF-2`) this has no effect on corrected lines `OD-1` and `OD-2`. For a malformed line whose id is well-formed (for example `OD-3` with a wrong `text_sha256`), a corrected line must use a new id.

### Stop hook (Claude SubagentStop)

- `.claude/hooks/validate-orchestrator-output.ps1` imports `OrchestratorStateOwnerDirectives.psm1`, `OrchestratorStateOwnerDirectiveSelection.psm1`, `OrchestratorStateOwnerDirectiveDecision.psm1`, and dot-sources `validate-orchestrator-output-owner-pass-down.ps1`, all through guarded loads.
- In `Get-OrchestratorOutputBlockDecision`, the issue #1139 check (`Get-OrchestratorStateOwnerDirectiveError`, B1-B8 and R1-R10 over the checkpoint's own `owner_directives`) runs first and blocks with `OWNER_DIRECTIVE_BLOCKED`. That check covers the checkpoint only, which is mutable, so blocking there is recoverable and is out of scope.
- The issue #1157 relay check `Get-OrchestratorOutputOwnerPassDownDecision` follows. It reads the worktree ledger through `Get-OrchestratorOutputOwnerPassDownSourceText` (file seam `Get-CheckpointFileContent`) and routes to the item or parent decision. Both decisions block on any ledger error before checking coverage (see the determination above).
- On allow, `Invoke-OrchestratorOutputValidation` returns `@{ Ok = $true; Message = $null; Note = $note }`, and the entry point calls `Write-OrchestratorOutputAllowNote` (in `validate-orchestrator-output-target.ps1`), which writes a non-empty `Note` to stderr with exit 0. This is the existing non-blocking stderr channel (used today only for `ORCHESTRATOR_CHECKPOINT_FALLBACK:`).

### PreToolUse hook

- `.claude/hooks/enforce-owner-directive-pass-down.ps1`: acknowledgement mode (`Resolve-OwnerDirectivePassDownAck`), relay mode (`Resolve-OwnerDirectivePassDownRelay`), and the coordinator prompt check (`Resolve-OwnerDirectivePassDownCoordinator`) all read only `.Selected` of `Select-OwnerDirectivePassDown`; they ignore `.Errors`. Sources are read by `Get-OwnerDirectiveSourceSet` and `Get-OwnerDirectiveItemContext` in `.claude/hooks/owner-directive-pass-down-target.ps1`, which do no validation. So the PreToolUse hook already treats a malformed ledger line as never selected and never denies because of one.
- Ledger guard: a `Write`, `Edit`, `MultiEdit`, or `NotebookEdit` whose path ends in `artifacts/orchestration/owner-directives.jsonl` goes to `Get-OwnerDirectivePassDownLedgerDecision`, which denies with `OWNER_DIRECTIVE_LEDGER_WRITE_DENIED` for a subagent caller, a tool other than `Write`, or any error from `Test-OwnerDirectiveLedgerAppend`. That function reports only errors whose line number exceeds the existing line count, so it already tolerates pre-existing invalid lines and already rejects a new invalid line written with `Write`.
- Gap (not the reported defect): the guard sees only file tools. A ledger line appended through Bash (for example `>>`) is not validated. The issue's statement "Nothing validates the id format at write time" is therefore true only for writes outside the `Write` tool, or for repositories that had not yet received the hook. Which path produced the `OD-PDF-*` lines in the destination repository is unknown.

## Owner-Directives Skill Text and the Contradiction

The skill exists in four byte-identical copies: `.agents/skills/owner-directives/SKILL.md` (source), `.claude/skills/owner-directives/SKILL.md` (generated from the `.agents` source per `config/harness-parity-matrix.json` entry `claude:skill:owner-directives`, generator `harness-generation/skills`), `extensions/drm-harness/resources/claude-customizations/.claude/skills/owner-directives/SKILL.md`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/owner-directives/SKILL.md`.

Section `## Coordinator Ledger` states:

> The ledger holds one directive object per line, in the same shape as an `owner_directives` entry. Each line must pass the same entry rules (B2-B8) as a checkpoint entry; a line that fails them is never selected.

> Only the coordinator main session writes the ledger, and only by appending: every existing line stays an unchanged prefix. A subagent never writes it, and an existing line is never edited or removed.

Section `## Coordinator Procedure (Record Before Relay)`, item 4:

> Never edit or remove a recorded entry to change its meaning; a changed instruction is a new entry with a new `id`.

Contradiction: the skill defines the consequence of an invalid ledger line as non-selection (a line-local effect), and forbids removing it. The stop hook instead treats an invalid line as a whole-ledger blocking error. Combining the two rules, a single invalid line makes every later stop of every orchestrator whose sources include that ledger (the item itself, or every linked child of an epic or parallel parent) block permanently, and the only exit is the forbidden edit. The selection code and the PreToolUse hook already follow the skill; only the stop hook departs from it.

The `.claude/rules/orchestrator-state.md` section `## Owner-Directive Scope and Backward Compatibility` documents the stop-hook behavior ("`OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: <details>` when a ledger line fails B2-B8"), and the execution-environment brief (`## Hook Execution Context`, bullet "Owner-directive pass-down (#1157)") states "The stop hook adds the key-gated coverage check `OWNER_DIRECTIVE_RELAY_MISSING` (and `OWNER_DIRECTIVE_LEDGER_INVALID`)". Both describe the defective behavior and must change with the fix.

## Candidate Approaches

### (a) Stop hook ignores invalid ledger lines and warns on stderr (recommended)

The stop hook keeps computing the ledger errors but no longer blocks on them. Invalid lines are already excluded from `Selected`, so the coverage checks (`OWNER_DIRECTIVE_RELAY_MISSING`, conflicts, running-child gaps) run over the valid entries only. The errors are written as a non-blocking warning to stderr.

- Advantages: aligns the one divergent component with the skill text, the selection module, and the PreToolUse hook; no new record type, schema, or grammar; changes one production hook file (plus its bundle copy); the PreToolUse write guard keeps rejecting new invalid appends, so the ledger cannot gain new bad lines through `Write`.
- Limitations: the warning repeats on every stop for the life of the ledger; SubagentStop stderr on exit 0 is informational and may not be prominent. An invalid line is a lost directive; the coordinator must append a corrected line with a new id where the old id is well-formed.

### (b) Supersede or void record line

Add a ledger line type (for example `{"void": "<line ref or id>", ...}`) that marks an earlier line as cleared, and make the stop hook skip voided lines.

- Limitations: needs a new record grammar, a way to reference a line whose id may be missing or malformed (line number references are fragile), new validation rules in `Get-OrchestratorStateOwnerDirectiveValidEntry`, `Test-OwnerDirectiveLedgerAppend`, selection, the stop hook, the skill, and the rule; and the stop hook still needs a policy for an invalid line that is not voided, which is approach (a) anyway. It changes more files across the selection module, decision module, both hooks, and documentation.

### Recommendation

Approach (a). Simplicity first: it removes the contradiction by making the stop hook follow the rule that the rest of the system already implements, and adds no concept. Approach (b) is rejected: it adds a record grammar and cross-line references to solve a problem that disappears once invalid lines are non-blocking.

Also rejected as out of scope for this bug: an MCP tool or helper that appends ledger entries (issue checklist item 3). The `Write`-tool guard already validates appends; a Bash-append guard is a separate enhancement and should be a follow-up item rather than part of this fix.

## Behavior Semantics (Recommended Design)

- Scope of "invalid": every error that `Select-OwnerDirectivePassDown` reports for a ledger source, that is, every `Selection.Errors` element matching `'*-ledger: *'`: B2-B8 failures and `Ledger line #N is not a JSON object.` Both kinds already produce no entry. Treating the non-object case the same way avoids a second permanent-block path (the existing test `reports an invalid item ledger line as OWNER_DIRECTIVE_LEDGER_INVALID` uses exactly this case).
- Checkpoint errors are unchanged: `item-checkpoint: ` and `parent-checkpoint: ` errors are not matched by the ledger filter today and stay governed by the issue #1139 check, which keeps blocking with `OWNER_DIRECTIVE_BLOCKED` because the checkpoint is editable.
- Warning text: one stderr line `OWNER_DIRECTIVE_LEDGER_INVALID: <errors joined by '; '>; the listed ledger lines are never selected and are ignored.` without the `OWNER_DIRECTIVE_BLOCKED:` prefix. Keeping the existing token preserves searchability; dropping the `BLOCKED` prefix makes the non-blocking status explicit. (A distinct token such as `OWNER_DIRECTIVE_LEDGER_LINE_IGNORED:` is an acceptable planner choice; the plan must pick one and pin it in tests.)
- Ordering: the warning is emitted after the clock read and selection, before the coverage check, so it is written both when the stop is later allowed and when a coverage gap still blocks it. The decision value returned by the item and parent functions is then the coverage decision or `$null`.
- Warning channel: add a writer seam in the sibling, for example `Write-OrchestratorOutputOwnerPassDownWarning -Message <string>` with an optional `[System.IO.TextWriter] $Writer = [Console]::Error`, following the `Write-OrchestratorOutputAllowNote` pattern. Tests mock the function (or pass a `StringWriter`) and assert the text. This keeps `validate-orchestrator-output.ps1` unchanged. Alternative channel, if the planner prefers the existing `Note` path: return the warning in the decision and have `Get-OrchestratorOutputBlockDecision` and `Invoke-OrchestratorOutputValidation` merge it with the fallback note; this touches `validate-orchestrator-output.ps1` and its bundle copy, so it costs two more production files. The seam approach is preferred.
- Epic or parallel parent: `Get-OrchestratorOutputOwnerPassDownParentDecision` emits the warning for `parent-ledger` errors and continues to the running-child loop. `Get-OwnerDirectiveRunningChildGap` already calls `Select-OwnerDirectivePassDown` and uses only `Selected`, so no change there.
- Success conditions: the issue's repro (lines `OD-PDF-1`, `OD-PDF-2`, `OD-1`, `OD-2`; child checkpoint holding `OD-1` and `OD-2`) allows the child stop, with one stderr warning naming ledger lines #1 and #2. A child checkpoint lacking `OD-1` still blocks with `OWNER_DIRECTIVE_RELAY_MISSING` (warning also written).
- Edge cases: a ledger whose every line is invalid and no other source (item decision: active because the ledger text is non-empty; selection empty; warning written; returns `$null`). An invalid line whose well-formed id is reused by a corrected line: the corrected line is a B4 duplicate, is itself invalid, and is also warned; the write guard denies such an append through `Write`. Recovery is a new id, consistent with Coordinator Procedure item 4.

### Impacts

- PreToolUse write denial: unchanged. `Test-OwnerDirectiveLedgerAppend` still denies a new invalid line written with `Write` and still tolerates existing invalid lines. No code change.
- Selection: unchanged. `Select-OwnerDirectivePassDown` and `Get-OrchestratorStateOwnerDirectiveValidEntry` already exclude invalid lines.
- Duplicate ids: unchanged semantics. B4 across the whole ledger text still counts ids of invalid lines; the skill text should state that a corrected entry for a malformed line takes a new id. Cross-source same-id conflicts (`Selection.Conflicts`) keep blocking with `OWNER_DIRECTIVE_RELAY_MISSING`, which is recoverable by editing the item checkpoint.

## Requirements Mapping: Production File Changes

PowerShell (Claude only; there is no Codex twin of either owner-directive hook, per the brief bullet "Owner-directive pass-down (#1157)" and the skill's Known Limitations):

1. `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`: add the warning seam; in `Get-OrchestratorOutputOwnerPassDownItemDecision` and `Get-OrchestratorOutputOwnerPassDownParentDecision`, replace the `OWNER_DIRECTIVE_LEDGER_INVALID` block return with the warning call; update the `.DESCRIPTION` header sentence that says a failing line "blocks"; update the `New-OrchestratorOutputOwnerPassDownBlock` `.PARAMETER Code` help to name only `OWNER_DIRECTIVE_RELAY_MISSING`. Current length 416 lines; the change stays well under 500.
2. `extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`: byte-identical copy of item 1.

Unchanged production files (verified read, no change needed): `.claude/hooks/validate-orchestrator-output.ps1`, `.claude/hooks/validate-orchestrator-output-target.ps1`, `.claude/hooks/enforce-owner-directive-pass-down.ps1`, `.claude/hooks/owner-directive-pass-down-target.ps1`, and the three `.claude/lib/orchestrator-state/OrchestratorStateOwnerDirective*.psm1` modules and their bundle copies.

Documentation (generated surfaces edited through their sources, then `scripts/harness-generation/Invoke-HarnessGeneration.ps1` is run; `HarnessGeneration.psm1` maps `.claude/...` and `.agents/...` targets to their bundle paths, so bundle copies are written by the generator):

3. `.agents/skills/owner-directives/SKILL.md` (source), regenerating `.claude/skills/owner-directives/SKILL.md` and the two bundle copies: in `## Coordinator Ledger`, state that a line failing B2-B8 (or not a JSON object) is never selected, does not block the stop hook, and is reported as a non-blocking warning; that a corrected entry is appended as a new line with a new `id`; and that the ledger is appended with the `Write` tool, which the pass-down hook validates. In `## Claude Pass-Down Hook`, add one sentence that the stop hook reports invalid ledger lines as a stderr warning. The contract test `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1` requires the four copies byte-identical and the existing tokens to remain.
4. `scripts/harness-generation/sources/rules/orchestrator-state.md` (source of `.claude/rules/orchestrator-state.md` per `scripts/harness-generation/sources/rules/orchestrator-state.json`, section `owner-directive-scope-and-backward-compatibility`, Claude target only), regenerating `.claude/rules/orchestrator-state.md` and `extensions/drm-harness/resources/claude-customizations/.claude/rules/orchestrator-state.md`: replace the `OWNER_DIRECTIVE_LEDGER_INVALID` block bullet with the warning statement, and in `## Enforcement`, change "The stop-hook coverage check reports `OWNER_DIRECTIVE_RELAY_MISSING` and `OWNER_DIRECTIVE_LEDGER_INVALID`" to state that the latter is a non-blocking warning. The `.agents/skills/orchestrator-state/SKILL.md` target does not include this section, so it does not change.
5. `.agents/skills/execution-environment/SKILL.md` (source per parity entry with `generated_from: .agents/skills/execution-environment/SKILL.md`), regenerating `.claude/skills/execution-environment/SKILL.md` and both bundle copies: the `## Hook Execution Context` bullet "Owner-directive pass-down (#1157)" changes "(and `OWNER_DIRECTIVE_LEDGER_INVALID`)" to state that an invalid ledger line is a non-blocking stderr warning. Required by the brief's maintenance rule because a stated fact changes. Keep every other token of that section; several suites assert token presence in `## Hook Execution Context`.

No Python, TypeScript, workflow, settings, registry, or pack-manifest file changes. No new file is added, so `core.json` and the dependency-closure test are unaffected.

## Existing Tests and Dispositions

Search scope: `tests/` for `OWNER_DIRECTIVE_LEDGER_INVALID`, `owner-directives.jsonl`, the hook file names, `Get-OrchestratorOutputOwnerPassDown*`, `New-OrchestratorOutputOwnerPassDownBlock`, `Test-OwnerDirectiveLedgerAppend`, `Get-OrchestratorStateOwnerDirectiveValidEntry`, `Select-OwnerDirectivePassDown`, `Write-OrchestratorOutputAllowNote`, and `LEDGER_WRITE_DENIED`.

Must be updated (they assert the defective behavior), all in `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`:

- `reports an invalid parent ledger line as OWNER_DIRECTIVE_LEDGER_INVALID` (Describe `running-child compliance (AC-32)`): change to assert the decision is `$null` and the warning seam received text starting with the chosen token and containing `parent-ledger: Ledger line #1`.
- `reports an invalid item ledger line as OWNER_DIRECTIVE_LEDGER_INVALID` (Describe `item stop (AC-33)`): change to assert `$null` and a warning naming `item-ledger: Ledger line #1 is not a JSON object.`
- `reports a non-ASCII ledger line with a mismatched digest as OWNER_DIRECTIVE_LEDGER_INVALID` (Describe `non-ASCII directive text (issue #1187)`): change to assert `$null` and a warning containing `text_sha256`.

New tests to add in the same file (regression and edge cases): the issue repro (two `OD-PDF-*` lines then valid `OD-1`, `OD-2`; checkpoint holds both; allowed with a warning); the same ledger with a checkpoint lacking `OD-1` (blocks with `OWNER_DIRECTIVE_RELAY_MISSING` and the warning is still written); a parent ledger with one invalid line and one valid line and a running child lacking the valid entry (blocks with `OWNER_DIRECTIVE_RELAY_MISSING`); a corrected line reusing a well-formed malformed id (both lines warned, nothing selected); a valid-only ledger writes no warning; and a default-seam test that the writer writes one line to a supplied `StringWriter`. The suite mocks `Get-CheckpointFileContent` and the clock, so no temporary files are needed. Current length 369 lines; the additions stay under 500 if kept compact, otherwise put the new cases in a new file `validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1` in the same folder.

Unchanged, run as regression (they assert behavior the fix keeps):

- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.Tests.ps1`: `rejects an appended line that fails a B rule and ignores errors of existing lines`, `rejects an appended line that duplicates an existing id`, and the other ledger-append cases.
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectives.Entry.Tests.ps1`: `reports a ledger line that is not a JSON object and keeps the valid lines`, `<Rule> drops the violating ledger line and keeps the valid sibling`, and related cases.
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectiveSelection.Tests.ps1` and `OrchestratorStateOwnerDirectives.Tests.ps1`.
- `tests/scripts/claude-hooks/enforce-owner-directive-pass-down.Tests.ps1` and `enforce-owner-directive-pass-down.NonAscii.Tests.ps1` (`OWNER_DIRECTIVE_LEDGER_WRITE_DENIED` cases), and `tests/scripts/claude-hooks/owner-directive-pass-down-target.Tests.ps1`.
- `tests/scripts/claude-hooks/validate-orchestrator-output.TargetWorktree.Tests.ps1` (`H14 reads the owner-directive ledger beneath the item root through Get-CheckpointFileContent`): reads only; unaffected unless its fixture ledger is invalid, which the executor confirms during the task check.
- `tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1` (dot-sources the sibling) and `tests/scripts/claude-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1` (H10 load failure of the sibling): unaffected by the behavior change; the new warning function must not add a module import.
- `tests/scripts/claude-hooks/validate-orchestrator-output-target.Tests.ps1` (`Write-OrchestratorOutputAllowNote`): unaffected under the preferred seam design.
- `tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1`: core.json listing of the sibling; unaffected.

Contract and parity tests that pin the mirrored files (run after the edits):

- `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` and `test_push_down_codex_and_agents_resource_contracts.py` (bundle equality for the hook, the skills, and the rule).
- `tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py` (unchanged file set, expected to pass).
- `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` (generated skill and rule targets equal their sources' rendering).
- `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1` (byte identity of the four skill copies, required tokens, rule section tokens `OWNER_DIRECTIVE_BLOCKED`, `OWNER_DIRECTIVE_RELAY_MISSING`, the B and R table rows, and the limitation phrases).
- `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` (four brief copies byte-identical) and the section-token suites that read `## Hook Execution Context` (for example `records-only-route-skill-contract.Tests.ps1`, `regeneration-path-skill-contract.Tests.ps1`, `child-ci-opt-out-skill-contract.Tests.ps1`, `agent-memory-skill-contract.Tests.ps1`, `cleanup-merged-worktrees.SkillText.Tests.ps1`, the two `enforce-orchestration-preimplementation-gate-*.Parity.Tests.ps1`, `hook-release-allowance-context.Parity.Tests.ps1`, `docs-authoring-roles.WorkflowText.Tests.ps1`, `documentation-workflow.CommitStage.Tests.ps1`, `fast-mode-skill-contract.Tests.ps1`, `planning-contract-wording.Tests.ps1`, `validate-feature-review-coverage.RunScope.Tests.ps1`). These assert token presence; the edit removes no token they name.
- `tests/scripts/dev_tools/test_claude_rules_frontmatter.py` (rule frontmatter; unchanged frontmatter).
- `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1` (file-size gate).

## Languages, Suites, and CI Risks

- Languages: PowerShell (production hook and Pester tests) and Markdown (skills, rule, brief). Python and TypeScript production code are not touched.
- Suites: Pester (the hook suite and the module suites above) and pytest (the push-down and brief contract tests under `tests/scripts/dev_tools/`, which read committed text). Jest: not touched.
- CI-only risks: the changed and new tests live under `tests/scripts/claude-hooks`, which the job `poshqc / PowerShell hook suites (Linux)` runs on a case-sensitive Linux file system; use `Join-Path` and the existing `/synthetic-worktrees/` forward-slash fixture keys, no drive letters or backslash literals. A new test file is assigned to a Windows shard automatically. A writer seam that defaults to `[Console]::Error` must not be invoked unmocked in tests, or it writes to the test host's stderr. `Invoke-PoshQCLeakScan` flags any global function or variable a new test defines without a restore; follow the file's existing `BeforeAll` function pattern and its `AfterAll`.

## Automation Feasibility

Fully automatable with no human interaction. Every change is a repository file edit, a generator run (`scripts/harness-generation/Invoke-HarnessGeneration.ps1`), and local test execution through the test-execution launcher. No external service, credential, ruleset change, or owner decision is needed. The only choice left to the planner is the exact warning token, which this research resolves to `OWNER_DIRECTIVE_LEDGER_INVALID:` without the `OWNER_DIRECTIVE_BLOCKED:` prefix.

## Testing Implications

- Fail-before: the three existing assertions above currently pass against the blocking behavior; the new repro test (allowed stop with a warning) fails on the current tree because the decision is the block hashtable. That gives a direct fail-before run.
- Task check: run the Pester selection `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1` (and the new file if one is added) plus the owner-directive module suites through the launcher `pester` suite with `-TestPath`.
- Coverage: per-file line coverage of `validate-orchestrator-output-owner-pass-down.ps1` from `artifacts/pester/powershell-coverage.xml`; the new warning function and both changed branches must be exercised.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for an approved `spec.md` acceptance criterion. The current `spec.md` is an unfilled template with no numeric criterion, and this research proposes behavioral criteria only. File lists above are planning inputs, not acceptance-criterion counts; a planner that turns any of them into a numeric criterion must derive it with the two-strategy evidence this section requires.

## Pre-Mortem

- Review checklists: a reviewer may flag that the warning repeats on every stop or that the token still reads `INVALID`; the plan states the chosen token, the reason for keeping it, and that repetition is the accepted cost of an append-only ledger, and the skill text tells the coordinator how to supersede (new line, new id).
- Coverage: the new writer seam and both replaced branches could be left unexercised, lowering per-file line coverage of the sibling below 85%; the plan names a test for the item branch, the parent branch, and the default writer with a `StringWriter`.
- Mirror parity: the hook bundle copy, the two skill bundle copies, the rule bundle copy, and the brief's four copies can drift; the plan edits only sources and the hook pair, runs the harness generator, and runs the push-down resource contracts, `HarnessGeneration.RepoGate.Tests.ps1`, `owner-directives-skill-contract.Tests.ps1`, and `test_execution_environment_brief_contracts.py`. The brief-update task must be named in the plan's Mirror parity bullet.
- File size: the sibling (416 lines) and the test file (369 lines) could pass 500 lines; keep the sibling change small and move new tests to a new file if the existing one would exceed 500.
- Test isolation: a test that lets the default writer run writes to host stderr, and a new helper function in global scope trips `Invoke-PoshQCLeakScan`; mock the seam or pass a `StringWriter`, and define helpers in `BeforeAll` script scope as the file already does. No temporary files; ledgers are in-memory map values.
- CI-only behavior: the Linux hook-suite job is case-sensitive; keep the `/synthetic-worktrees/` keys and `Join-Path`. Hooks for isolated subagents run `main`'s copy, so the fix is proven by Pester, not by a live subagent stop, and no acceptance criterion may depend on a live run.
- Evidence: fail-before and gate evidence must go under `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/evidence/<kind>/` with clock-read UTC filenames and `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:`; PoshQC MCP results carry no counts, so counts come from `artifacts/pester/pester-junit.xml`.

## Items for the Orchestrator to Confirm

- The HEAD commit of the worktree and that it equals `origin/main` (this agent has no `git`).
- Whether the destination repository that produced `OD-PDF-*` lines had the pass-down hook installed at the time, and whether the lines were appended through Bash; this decides whether a Bash-append guard is filed as a follow-up item.
