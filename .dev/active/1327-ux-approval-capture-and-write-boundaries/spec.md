# 2026-12-30-ux-approval-capture-and-write-boundaries — Spec

- **Issue:** #1327
- **Parent (optional):** epic `ux-gated-workflow` (epic issue #1325), wave 1
- **Depends on:** `ux-run-state-and-approval-manifest` (issue #1326, wave 0, prepared concurrently, not merged)
- **Owner:** drmoisan
- **Last Updated:** 2026-12-30T20-18
- **Status:** Draft
- **Version:** 0.5
- **Work Mode:** full-feature
- **Research:** `research/2026-12-30-ux-approval-capture-and-write-boundaries-research.md` (cited below as "research") and `research/2026-12-30-claude-user-prompt-submit-origin-research.md` (cited below as "origin research"; it supersedes OQ-2, OQ-3, and OQ-11 of the first)

## Overview

The gated UX workflow (epic #1325) records a human decision at each of four gates (G1 brief, G2 structure, G3 visual direction, G4 interaction and readiness). Two controls are missing:

1. Approval capture (decision D11). Nothing distinguishes an approval the owner typed from one an agent asserted. An agent recommendation, a planning directive, validator success, or a hash alone must never constitute consent.
2. Write boundaries (decision D14). Nothing mechanically prevents prototype or production writes in a consuming application before the gate that permits them.

This feature adds:

- a shared receipt library and one thin capture hook per runtime that mint an approval receipt outside the workspace when the owner types `/ux-approve <gate> <option>`;
- a receipt lookup function that the `ux-orchestrate` coordinator (wave 2) calls before it records an approval;
- a minimal `ux-approve` command skill, so that the typed command exists on Claude and on Codex;
- one Claude PreToolUse hook that denies a model-initiated `Skill` call of `ux-approve`, so that the command is reachable only through the typed path (DD-13);
- one write-boundary policy with one registered PreToolUse hook name per runtime, which denies preview and production writes before the gate that permits them and denies visible agent writes to the receipt store.

Source records: `.dev/epics/ux-gated-workflow/epic.md`, `.dev/epics/ux-gated-workflow/intake/drm-harness-ux-handoff.md`, and `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (D1 to D16 take precedence over the handoff). Environment facts are in `.claude/skills/execution-environment/SKILL.md`; this spec cites that brief by heading and does not restate it.

The controls are policy-level. `## Enforcement Limits` states what is mechanically enforced and what is not.

## Design Decisions

Each decision is binding for the plan. The identifiers are used by the acceptance criteria.

### DD-1 Approval capture architecture

One shared receipt library, `.claude/lib/ux-approval/` (module `UxApprovalReceipt.psm1`: parser, receipt builder, store root, writer, lookup), with one thin capture hook per runtime: `.claude/hooks/record-ux-approval.ps1` and the sibling `.codex/hooks/record-ux-approval.ps1`. The files `.codex/hooks/authorize-root-epic-invocation.ps1` and `.codex/hooks/codex-authority-store.ps1` are not edited.

Rationale (research Finding A and Option 1): the tests of the existing Codex hook pin its exit-2 behavior and its looser prompt grammar; the epic receipt is single-use and keyed by turn, while a UX receipt is looked up by gate and scope; and the authority store hard-codes the epic-entry path segment and reason prefix. A shared library gives both runtimes one parser, one receipt shape, and one lookup.

### DD-2 Claude capture event

On Claude the receipt is minted in a `UserPromptExpansion` hook whose matcher is the command name `ux-approve`. This feature ships a minimal `ux-approve` command skill with `disable-model-invocation: true`. On Codex the receipt is minted in a `UserPromptSubmit` hook.

Rationale (origin research, Answers 1 and 2): the documentation states that Claude `UserPromptSubmit` also runs for scheduled tasks, background subagent reports, and cross-session messages, and documents no origin field. A receipt minted on `UserPromptSubmit` could therefore be produced by an agent-authored report, which is the fabrication D11 exists to prevent. `UserPromptExpansion` is documented as the user-typed command path; a cross-session message does not reach it because its commands never execute, and a model `Skill` call does not reach it. An unmatched `/ux-approve` line is answered with `Unknown command` in an interactive terminal session, so a command of that name must exist.

This deviates from the literal event name in D11 ("a new Claude UserPromptSubmit hook") and keeps its stated validity rule (the hook sees the owner's own typed message). It is listed in `## Deviations Requiring Owner Confirmation`.

The receipt records `capture_event`. The accepted capture event per runtime is one named constant in the library (Claude `UserPromptExpansion`; Codex `UserPromptSubmit`), so a fallback to another event is a registration change plus a constant change.

Handler-side check (hooks documentation check of 2026-12-31). The `UserPromptExpansion` payload carries `expansion_type` (`slash_command` or `mcp_prompt`), `command_name`, `command_args`, `command_source`, and `prompt`. The registration matcher matches `command_name`, and the documentation does not state whether that match is exact or a regular expression. The Claude capture hook therefore does not rely on the matcher: the handler itself requires `expansion_type` equal to `slash_command` and `command_name` equal to `ux-approve`, both by ordinal, case-sensitive comparison of the whole value. An envelope with `expansion_type` `mcp_prompt`, with an absent `expansion_type` or `command_name`, or with a `command_name` that only contains `ux-approve` (for example a plugin-qualified name or a name with a prefix or suffix) writes no receipt and produces no output. The hook does not read `command_source`.

Disclosed residuals:

- Whether a scheduled task or a `/loop` iteration whose text is the command reaches `UserPromptExpansion` is not documented.
- No `UserPromptExpansion` payload field proves that a human typed the command. The receipt rests on the documented statement that the event fires for a user-typed command, not on a field.
- Availability of `UserPromptExpansion` at the pinned Claude Code version (`## Development Toolchain Baseline` of the brief) is unverified. It is confirmed only by the live-session verification of DD-13, which is recorded as unverified until it is run and is not a completion condition of this feature.

### DD-3 Sources, generation, and registration

The `ux-approve` skill is authored at its harness source and rendered by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`. No generated file is hand-edited.

Hook registrations are native sources per `config/harness-parity-matrix.json` (research Finding B): `.claude/settings.json`, `.codex/config.toml`, `.claude/hooks/pretooluse-dispatch.json`, and `.codex/hooks/pretooluse-dispatch.json`. They are edited directly, with equal bundle copies and parity-matrix entries. `Invoke-HarnessGeneration.ps1 -Check` reports no drift after the change.

Each runtime keeps one PreToolUse registration, the dispatcher. A new PreToolUse hook is registered in its runtime's registry file and never beside the dispatcher registration (`## Hook Execution Context` of the brief). The DD-13 hook is registered in `.claude/hooks/pretooluse-dispatch.json` in a new last group whose matcher is `Skill`. Because the dispatcher runs only for tool names its own matcher admits, the matcher of the dispatcher registration in `.claude/settings.json` gains `Skill`, and the parity-matrix entry of that registration, whose `id` and `name` carry the matcher, is updated with it.

This replaces the draft criterion "the registration is generated from the harness sources" (research OQ-1). It is listed in `## Deviations Requiring Owner Confirmation`.

The skill body is a short command stub. It states that a receipt was recorded only when the hook's context text in the same turn names a gate, an option, and a `receipt_sha256`; that otherwise no receipt was recorded; and that only the `ux-orchestrate` coordinator records an approval, after a lookup. The full workflow skills remain owned by `ux-skills-and-agents`.

Rationale: the generator renders skills, rules, MCP configuration, agents, and instructions only; no source describes a hook registration.

### DD-4 Fixed form and prompt hash

- Codex: after trailing whitespace is removed, the whole `prompt` must match `/ux-approve <gate> <option>` or `$ux-approve <gate> <option>`. The `$` prefix is accepted because Codex invokes skills with `$`.
- Claude: `expansion_type` is `slash_command`, `command_name` equals `ux-approve` exactly, and the text `/` + `command_name` + one space + `command_args`, after trailing whitespace is removed, must match `/ux-approve <gate> <option>`. Both field checks are made by the handler (DD-2). The matched text is built from `command_name` and `command_args` only, so text that the `prompt` field carries before the command does not affect the match; an empty `command_args` and a `command_args` that starts with a space do not match.
- `<gate>` is one of `G1`, `G2`, `G3`, `G4`. `<option>` matches `^[a-z0-9][a-z0-9-]{0,63}$`. The separators are single spaces.
- The match is anchored to the whole text, single line, and case-sensitive. There is no natural-language variant, no leading whitespace, and no text before or after the form.
- `prompt_sha256` is the lowercase hexadecimal SHA-256 of the UTF-8 bytes of the `prompt` string exactly as delivered, with no trimming.

Rationale: D11 fixes the form; research Finding A shows that the existing Codex grammar (any line, case-insensitive, natural language) is looser than D11 permits; research Finding H item 10 requires the hash input to be defined in bytes.

### DD-5 Receipt store and receipt shape

- Location: `<user profile>/.drm-harness/ux-approval/<repository key>/<workflow slug>/<gate>.<receipt id>.json`. One store serves both runtimes.
- `<repository key>` is the SHA-256 of the canonical repository root (the rule of `Get-CodexAuthorityRepositoryKey`), and equals the receipt field `repository_sha256`. The repository root is the root of the worktree whose `artifacts/orchestration/ux-state.json` the capture hook resolved.
- `<receipt id>` equals `receipt_sha256` (this spec fixes the identifier that DD-5 of the delegation left open).
- A receipt is never overwritten: the file is opened create-new. The store root is asserted to lie outside the repository. Production code has no environment override for the store location.
- Fields: `schema_version`, `gate`, `option`, `repository_root`, `repository_sha256`, `workflow`, `prompt_sha256`, `session_id`, `runtime` (`claude` or `codex`), `capture_event`, `prompt_id` or `turn_id` when the envelope carries it, `created_at`, `expires_at`. Instants are ISO 8601 UTC. `expires_at` is `created_at` plus the receipt lifetime.
- `receipt_sha256`, the value an approval record stores, is the lowercase hexadecimal SHA-256 of the receipt file bytes as written. It is not a field inside the file. Phase 0 of the plan reconciles this definition with the upstream spec.
- All file access, the user-profile lookup, and the clock are injected seams, so tests create no file and read no real profile.

Rationale (research Findings D and H): the Codex authority store is the precedent for state outside the workspace; reusing `CODEX_HOME` would make the Claude hook write into another tool's home; an environment override would let any process that launches the lookup redirect it.

### DD-6 Capture hook outcome

The capture hook never blocks the prompt or the command expansion: it exits 0 in every case and never emits a block decision.

| Case | Receipt | Output |
| --- | --- | --- |
| No match of the fixed form, or an event other than the accepted capture event | none | none |
| Match, and no `artifacts/orchestration/ux-state.json` in the resolved worktree | none | context text stating that no receipt was written because no UX run is active |
| Match and write | one | context text naming the gate, the option, and `receipt_sha256`; the store path is not included |
| Internal failure (unparseable envelope, unreadable or invalid state, store assertion failure, write failure, create-new collision) | none | context text stating that no receipt was written |

The worktree is the registered worktree that encloses the envelope `cwd`, and otherwise the session root. The Codex hook follows this table and not the exit-2 rule of the epic hook.

Rationale: blocking the owner's prompt serves no purpose, and a silent failure would leave the coordinator and the owner without a reason.

### DD-7 Lookup

`Find-UxApprovalReceipt` in the receipt library.

- Inputs: gate, option, repository root, workflow, `-Now`, optional `-NotBefore` instant, optional `-UsedReceiptSha256` list, the read and list seams, and a store-root parameter whose default is derived from the profile seam.
- Result: an object with `Status`, `Receipt`, and `Reason`. `Status` is one of `Found`, `Missing`, `Expired`, `UnrelatedScope`, `Malformed`, `Replayed`. `Receipt` is the parsed receipt with its `receipt_sha256` when `Status` is `Found` and is null when `Status` is `Missing`. `Reason` is non-empty for every status other than `Found` and names the failing field or condition.
- Candidates are the files `<gate>.*.json` in the store directory of the requested repository key and workflow. A candidate whose `option` differs from the requested option is not a match and does not change the result.
- Candidate classification:
  - `Malformed`: unparseable text; a missing or wrongly typed required field; an unsupported `schema_version`; a file name whose receipt id differs from the SHA-256 of the file bytes; a `capture_event` that is not the accepted event for the receipt's `runtime`; or a `created_at` later than `-Now`.
  - `UnrelatedScope`: the receipt's `gate`, `repository_sha256`, `repository_root`, or `workflow` differs from the request.
  - `Replayed`: `receipt_sha256` is in `-UsedReceiptSha256`, or `created_at` is earlier than `-NotBefore`. A `created_at` equal to `-NotBefore` is not replayed.
  - `Expired`: `-Now` is at or after the effective expiry, which is the earlier of `expires_at` and `created_at` plus the receipt lifetime. One tick before the effective expiry is not expired.
  - `Found`: none of the above.
- Selection: when at least one candidate is `Found`, the result is the `Found` candidate with the latest `created_at`. Otherwise the result is the first status, in the order `Replayed`, `Expired`, `UnrelatedScope`, `Malformed`, that any candidate has, and `Missing` when no candidate has any of them.
- The receipt lifetime is one named constant with the default 60 minutes.
- The lookup never writes the store. It does not mark a receipt consumed.

Rationale (research Finding H items 6, 7, and 9): replay is handled by the not-before instant and the used-hash list because an agent-run lookup must not write a store that the boundary hook denies agents from writing; recomputing the expiry from `created_at` means that editing one field does not extend a receipt.

### DD-8 Write boundary

Research Option A: one policy and one registered hook name per runtime, `enforce-ux-write-boundary.ps1`. The pure policy file `ux-write-boundary-policy.ps1` and the pure Bash write-target file `ux-write-boundary-command.ps1` are byte-identical in `.claude/hooks`, `.codex/hooks`, and both bundles.

Rules, applied to every target of a call:

| State of the resolved target worktree | Preview path | Production path | Other path |
| --- | --- | --- | --- |
| No `artifacts/orchestration/ux-state.json` | no output | no output | no output |
| Run active, G3 not approved | deny | deny | no output |
| G3 approved, G4 not approved | allow | deny | no output |
| G4 approved | allow | allow | no output |
| `ux-state.json` unreadable or invalid, or an internal error while a run is active | deny | deny | no output |

- A path in both classes is a production path.
- A multi-target call is denied when any target is denied, and the reason lists every denied path with its reason code (UX-06).
- When `ux-state.json` is unreadable or invalid, the deny reason names the file. When the profile cannot be read, so that no path can be classified, every target inside the resolved worktree is denied with the same reason code.
- An internal error with no `ux-state.json` present produces no output.
- Gate state and path classes are read through the upstream library (`## Upstream Contracts Consumed`). The target worktree is resolved by `Resolve-HookTargetWorktree` (`## Batch Budget` of the brief describes its rule). Backslash separators are converted to forward slashes before classification.
- Receipt-store protection leg: a visible agent write whose target resolves under the receipt store root is denied at all times, including when no `ux-state.json` exists. A leading `~/` in a Bash operand is expanded through the profile seam for this test.

Deny text starts with `UX_WRITE_BOUNDARY_BLOCKED:` followed by a reason code. The first code is that of the first denied target in call order.

| Reason code | Condition |
| --- | --- |
| `UX_BOUNDARY_PREVIEW_BEFORE_G3` | Preview path, G3 not approved. |
| `UX_BOUNDARY_PRODUCTION_BEFORE_G4` | Production path, G4 not approved. |
| `UX_BOUNDARY_STATE_UNREADABLE` | `ux-state.json` or the profile is unreadable or invalid. |
| `UX_BOUNDARY_INTERNAL_ERROR` | Internal error while a run is active. |
| `UX_BOUNDARY_PATH_FIELD_MISSING` | A matched file tool whose path field is absent or empty while a run is active. |
| `UX_BOUNDARY_TARGET_NOT_DERIVABLE` | An unresolvable operand on a modelled Bash write command while a run is active. |
| `UX_BOUNDARY_RECEIPT_STORE_WRITE` | Target under the receipt store root. |

Tools:

- Claude: `Write` and `Edit` (`tool_input.file_path`); `NotebookEdit` (`tool_input.notebook_path`); a matched tool whose path field is absent or empty is denied while a run is active in the session-root worktree, which covers legacy `MultiEdit` (origin research, Answer 3).
- Codex: `apply_patch` (every touched file, and both sides of a rename), `Edit`, and `Write`, through `ConvertTo-CodexFileEditInput`.
- Bash on both runtimes, for modelled write commands with literal operands. The modelled set is: output redirection (`>` and `>>`), `cp` (destination), `mv` (source and destination), `tee`, `sed -i`, `touch`, `mkdir`, and `rm`. The planner may refine the set. A relative operand resolves against the envelope `cwd`. An operand that holds a variable, a substitution, or a glob, and a relative operand after a `cd` in the same command, are unresolvable; an unresolvable operand on a modelled write command is denied while a run is active in the session-root worktree.
- Exit conventions follow each runtime's dispatcher contract (research Finding C): the Claude entry emits a deny decision; the Codex entry follows the Codex convention.

Rationale: D14 requires one hook for Claude and Codex over Edit, Write, `apply_patch`, and Bash with a visible target; a dispatcher hook that throws is treated as no decision (research Finding H item 8), so the hook must convert errors to a deny while a run is active and stay silent otherwise.

### DD-9 Option B out of scope

Research Option B (the boundary hook treats a gate as approved only when a receipt matching the approval record exists) is out of scope and is a follow-up. Disclosed limit: editing `ux-state.json` alone can open a boundary.

Rationale: Option B depends on the approval record being reachable from the state (Phase 0 item 5), which is not known while upstream is unmerged.

### DD-10 Uncovered paths

- The uncovered classes are documented in a section of the `ux-approve` skill text and in the help blocks of the boundary hook files.
- Cross-child contract: `ux-skills-and-agents` carries that text into the `ux-orchestrate` skill, and the coordinator (wave 2) records uncovered events in the run record. This feature writes no per-run record.
- While a run is active, the hook emits context text that starts with `UX_WRITE_BOUNDARY_UNCOVERED:` for a recognized uncovered Bash form and writes no state. The recognized forms are: a script file run by a shell or an interpreter, an interpreter with an inline program, `xargs`, `find -exec`, `git checkout` and `git apply`, a package script, and a formatter with a write option. The planner may refine the set.

Rationale: D14 requires uncovered paths to be documented in the skill and recorded per run; the hook is a PreToolUse decision point and must not become a state writer (research OQ-9).

### DD-11 Distribution

`core.json` of both bundles owns the hooks, the library, and the skill; the DD-13 hook is a Claude file and is owned by the Claude `core.json` only. The Codex library is published through the existing virtual resource directory mechanism (`VIRTUAL_RESOURCE_DIRECTORIES`) for `ux-approval`. The execution-environment brief is updated in each of its byte-identical copies named in `## Purpose and Maintenance` of the brief.

Rationale (research Finding E): no optional capability pack exists, the registration files are in `core`, and the dispatcher denies every tool call when a registry hook file is missing. The hooks are inert without `ux-state.json`, without a receipt-store target, and without the `ux-approve` command.

### DD-12 Limit statement

The hook help blocks, the `ux-approve` skill text, and the brief state all of the following: the receipt prevents fabrication by assertion; it is not cryptographic authentication; a process that writes the store directly is not prevented; the controls are policy-level.

The help block of the DD-13 hook carries the same four statements.

Rationale: D11 and section 7 of the handoff require the documentation to state the limit and forbid a claim of complete write prevention.

### DD-13 Model invocation denial and live-session verification

Facts recorded from the hooks documentation check of 2026-12-31: a typed `/skillname` bypasses PreToolUse and fires `UserPromptExpansion`; a PreToolUse hook matched on the `Skill` tool fires only when the model calls the tool.

Hook: `.claude/hooks/enforce-ux-approve-typed-invocation.ps1`, a Claude PreToolUse hook registered in the registry group with matcher `Skill` (DD-3).

Rules:

- The skill name is read from `tool_input.skill`. It is normalized by removing surrounding whitespace, then one leading `/`, then every character up to and including the last `:` (a plugin qualifier). The call is denied when `tool_name` is `Skill` and the normalized name equals `ux-approve` by ordinal comparison that ignores case. The capture side is case-sensitive and this deny side ignores case, so each side errs toward no receipt.
- The deny applies at all times: with or without `artifacts/orchestration/ux-state.json`, in the main session and in a subagent (with or without `agent_id`), and with or without `tool_input.args`.
- Deny text starts with `UX_APPROVE_MODEL_INVOCATION_BLOCKED:` and states that only the owner can run the command by typing `/ux-approve <gate> <option>`. The deny is the Claude deny decision with exit 0.
- No output and exit 0 in every other case: another skill name (including a name that only contains `ux-approve`), a `tool_name` other than `Skill`, an absent `tool_input`, and a `skill` field that is absent, empty, or not a string. A run-time error after a clean load also produces no output and does not surface as a terminating error.
- A dependency that fails to load denies, with the same prefix, in the hook dependency guard shape that every registry hook follows.
- The hook reads no file and no environment variable, and writes nothing.

Reason for no output on an absent `skill` field: the field name is taken from the input shape of the `Skill` tool and is not among the facts recorded from the hooks documentation, so it is unverified at the pinned version. A deny on an absent field would deny every skill call in every destination if the name were different. The frontmatter key `disable-model-invocation: true` (DD-2) remains the first control, and this hook is the second.

Codex twin: none. Reasons, read from this tree: on Codex the receipt is minted on `UserPromptSubmit` (DD-2), which a model-initiated skill use does not pass through; the matcher of the Codex PreToolUse dispatcher registration in `.codex/config.toml` and the groups of `.codex/hooks/pretooluse-dispatch.json` admit no skill tool name, so no Codex tool event exists for such a hook to match. The parity-matrix entry of the Claude hook records the gap class `GAP:NOT-APPLICABLE:` with this reason (rule H1 of `scripts/harness/HarnessHookParity.psm1`).

Live-session verification. Two checks can only be made in a live, non-isolated Claude Code session, because isolated subagents run the default branch's hook copies:

1. A typed `/ux-approve <gate> <option>` with a UX run active fires the `UserPromptExpansion` hook: the turn carries the hook context text and one receipt file exists in the store.
2. A model `Skill` call of `ux-approve` is denied with `UX_APPROVE_MODEL_INVOCATION_BLOCKED:`.

The plan writes a verification record under `evidence/other/` that states each check, its steps, and its expected observation, with the result `UNVERIFIED` for each. The record is unverified evidence until the owner runs the checks. It is not a halt, a phase-gate condition, a completion condition, or an acceptance criterion.

Rationale: the receipt is meant to be reachable only through the typed path. `disable-model-invocation` is a runtime setting that this repository cannot test; a hook is testable in Pester and is distributed with the skill.

## Behavior

Approval capture:

1. The owner types `/ux-approve G2 option-b` (Claude or Codex) or `$ux-approve G2 option-b` (Codex).
2. The runtime's capture hook parses the envelope, checks the accepted capture event, and applies the fixed form (DD-4).
3. On a match the hook resolves the worktree, reads the workflow slug from `ux-state.json` through the upstream library, builds the receipt, and writes it create-new to the store (DD-5).
4. The hook emits context text per DD-6 and exits 0.
5. The coordinator calls `Find-UxApprovalReceipt` (DD-7). It records an approval only on `Found`, and stores `receipt_sha256` in the approval record. Recording is owned by `ux-skills-and-agents`.

Write boundary:

1. The dispatcher runs `enforce-ux-write-boundary.ps1` for the matched tools.
2. The entry file extracts every target (file tools, `apply_patch` records, modelled Bash operands), resolves the target worktree, and reads the state and the profile.
3. The policy file classifies each path and returns a decision (DD-8). The entry file emits one decision for the call.
4. With no `ux-state.json` in the resolved worktree and no receipt-store target, the hook emits nothing.

Model invocation denial (Claude):

1. The model calls the `Skill` tool. The dispatcher runs `enforce-ux-approve-typed-invocation.ps1` for the `Skill` group.
2. The hook normalizes `tool_input.skill` and denies the call when the name is `ux-approve` (DD-13). Every other call produces no output.
3. No `UserPromptExpansion` event occurs for a model call, so no receipt is written on that path.

## Inputs / Outputs

- Inputs:
  - Claude `UserPromptExpansion` envelope: `hook_event_name`, `expansion_type`, `command_name`, `command_args`, `prompt`, `session_id`, `cwd`, and `prompt_id` when present. `command_source` is delivered and not read.
  - Claude PreToolUse envelope of the `Skill` tool: `tool_name` and `tool_input.skill` (DD-13).
  - Codex `UserPromptSubmit` envelope: `prompt`, `session_id`, `turn_id`, and the working directory field of the Codex envelope.
  - PreToolUse envelopes of each runtime for the tools in DD-8.
  - `artifacts/orchestration/ux-state.json` and the application profile of the resolved worktree, read through the upstream library.
- Outputs:
  - One receipt file per captured approval, outside the workspace.
  - Context text from the capture hook (DD-6).
  - A deny decision, context text for an uncovered form, or no output from the boundary hook (DD-8, DD-10).
  - A deny decision or no output from the model-invocation hook (DD-13).
- Config keys and defaults: none. The receipt lifetime (60 minutes) and the accepted capture events are named constants in the library. There is no environment variable and no settings key.
- Versioning: the receipt carries `schema_version` 1. The lookup rejects an unsupported version as `Malformed`.

## API / CLI Surface

Library `.claude/lib/ux-approval/UxApprovalReceipt.psm1` (Codex publication `.codex/lib/ux-approval/`):

| Function | Purpose |
| --- | --- |
| `ConvertFrom-UxApprovalPrompt` | Fixed-form parser; returns gate and option, or no match. |
| `New-UxApprovalReceipt` | Pure receipt builder from parsed form, scope, session, runtime, capture event, and `-Now`. |
| `Get-UxApprovalReceiptStoreRoot` | Store root from the profile seam, with the outside-repository assertion. |
| `Write-UxApprovalReceipt` | Create-new write through the directory and file seams; returns `receipt_sha256`. |
| `Find-UxApprovalReceipt` | Lookup per DD-7. |

Synthetic examples (fixtures, not real approvals):

- Claude envelope fixture: `{"hook_event_name":"UserPromptExpansion","expansion_type":"slash_command","command_name":"ux-approve","command_args":"G2 fixture-option-b","prompt":"/ux-approve G2 fixture-option-b","session_id":"fixture-session-1","cwd":"<fixture worktree>"}`. Expected: one receipt with `gate` `G2`, `option` `fixture-option-b`, `runtime` `claude`, `capture_event` `UserPromptExpansion`; context text naming `G2`, `fixture-option-b`, and the hash.
- Codex envelope fixture: `{"prompt":"$ux-approve G3 fixture-option-a","session_id":"fixture-session-2","turn_id":"fixture-turn-1"}`. Expected: one receipt with `runtime` `codex`, `capture_event` `UserPromptSubmit`, and `turn_id` `fixture-turn-1`.
- Boundary fixture: a Claude `Edit` of a declared production path while the fixture state records G3 approved and G4 not approved. Expected: deny text starting `UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4`.
- Model invocation fixture: `{"hook_event_name":"PreToolUse","tool_name":"Skill","tool_input":{"skill":"ux-approve","args":"G2 fixture-option-b"}}`. Expected: deny text starting `UX_APPROVE_MODEL_INVOCATION_BLOCKED:`, and no receipt.
- Rejected Claude envelope fixture: the Claude envelope fixture above with `"expansion_type":"mcp_prompt"`. Expected: no receipt and no output.

## Data & State

- The receipt store is the only state this feature writes. It is outside every repository, is never committed, and is append-only by construction (create-new files, no in-place update).
- The boundary hook, the model-invocation hook, and the lookup write no state.
- Invariants: `repository_sha256` equals the repository key in the path; the receipt id in the file name equals the SHA-256 of the file bytes; `expires_at` equals `created_at` plus the lifetime.
- Migration: none. No existing artifact changes shape.

## Upstream Contracts Consumed

The names below are the planned names from `## Planned Contract Names` of the epic manifest. They are owned by `ux-run-state-and-approval-manifest` (issue #1326) and are absent from this branch until that child merges into `epic/ux-gated-workflow-integration`.

| Contract | Planned name | Use in this feature |
| --- | --- | --- |
| Run-state artifact | `artifact_type: "ux-state"`, `artifacts/orchestration/ux-state.json` | Its presence in the resolved worktree switches the capture hook and the boundary rules on. It holds the gate state and, by assumption, the workflow slug and the profile reference. |
| Shared library | `.claude/lib/ux-workflow/UxWorkflow.psm1`: gate-state query, application-profile read | Called by the boundary hook (gate state, path classes) and by the capture hook (workflow slug). |
| Application profile | `production_paths`, `preview_paths`; shipped profiles `electron-react-sidecar` and `web-react` | Path classification; the synthetic fixture for UX-05 and UX-06. |
| Approval record | `receipt_sha256`, session, time, gate, repository and workflow scope, option | The receipt supplies these values; the lookup result is what the coordinator copies into the record. |
| Durable record layout | `.dev/ux/<workflow-slug>/` | The workflow slug is the workflow scope of a receipt and a store path segment. |

Phase 0 of the plan verifies the following on the integration branch `epic/ux-gated-workflow-integration`, writes a contract-verification artifact under `evidence/other/` that lists each verified name with the file and symbol it was read from, and records BLOCKED when any item is absent:

1. `.claude/lib/ux-workflow/UxWorkflow.psm1` exists, and the exported function names for the gate-state query and the application-profile read are recorded with their parameters and return shapes.
2. Those functions are pure or seam-driven (a state-text or reader parameter), so hook tests need no file.
3. The `ux-state` path constant, and the state fields that carry the workflow slug, the per-gate status values (the literal that means approved), and the profile reference.
4. The profile property names `production_paths` and `preview_paths`, the pattern syntax (glob or prefix), and whether paths are repository-relative with forward slashes.
5. The approval record field names, including `receipt_sha256`, and whether the record or the state exposes the pending approval-manifest hash for a gate.
6. Whether `.codex/lib/ux-workflow` is published (the `VIRTUAL_RESOURCE_DIRECTORIES` entry, `resources/lib/ux-workflow/`, and the Codex `core.json`).
7. Any `## Contract Changes` section in the upstream spec (issue #1326), reconciled name by name against this spec.
8. Whether upstream added `artifacts/orchestration/ux-state.json` to `$script:CheckpointPaths` of the preimplementation gate (D13), because that changes which gate legs run beside the boundary hook.

## Contract Changes

Changes and additions relative to the Planned Contract Names table and the intake records. Downstream children reconcile against this section in their own Phase 0.

| Item | Planned or intake wording | This spec |
| --- | --- | --- |
| Claude capture event | "Claude UserPromptSubmit hook" (D11, Planned Contract Names) | `UserPromptExpansion` hook matched on `ux-approve` (DD-2). Codex stays on `UserPromptSubmit`. |
| `ux-approve` skill | Not in the planned skill list | A minimal `ux-approve` command skill ships in this feature with `disable-model-invocation: true` (DD-2, DD-3). `ux-skills-and-agents` does not create a skill of that name and may only extend this one through its source. |
| Codex hook | "extending the `authorize-root-epic-invocation.ps1` pattern" | A sibling hook that follows the pattern; the existing hook and store file are unchanged (DD-1). |
| Codex command prefix | `/ux-approve` only | `$ux-approve` is also accepted on Codex (DD-4). |
| `receipt_sha256` | Named, not defined | SHA-256 of the receipt file bytes as written; also the receipt id in the file name (DD-5). Upstream must not define it as `prompt_sha256`. |
| `.codex/lib/ux-workflow` | Not stated | Required: upstream (wave 0) or the distribution child must publish `.codex/lib/ux-workflow` for Codex consumers, because the Codex capture and boundary hooks import the gate-state query. Phase 0 item 6 verifies it; when it is absent, the Codex hooks are BLOCKED for destination use and the plan records the owner of the publication. |
| Lookup result | "matching, unexpired receipt or a specific rejection (missing, expired, unrelated scope, malformed)" | Function `Find-UxApprovalReceipt`; `Status` vocabulary `Found`, `Missing`, `Expired`, `UnrelatedScope`, `Malformed`, `Replayed`; inputs include `-NotBefore` and `-UsedReceiptSha256` (DD-7). The coordinator supplies the gate's last-opened instant and the hashes already recorded. |
| Receipt fields | gate, scope, option, text hash, session, time | Adds `schema_version`, `runtime`, `capture_event`, `repository_sha256`, `prompt_id` or `turn_id`, and `expires_at` (DD-5). |
| Deny reason codes | Not stated | Prefix `UX_WRITE_BOUNDARY_BLOCKED:` and the reason codes of DD-8; context prefix `UX_WRITE_BOUNDARY_UNCOVERED:` (DD-10). |
| Uncovered-path recording | "documented in the skill and recorded in each run" (D14) | Documented in the `ux-approve` skill and the hook help now; `ux-skills-and-agents` carries the text into `ux-orchestrate`, and the coordinator records per run (DD-10). |
| Model invocation of `ux-approve` | Not stated | A Claude PreToolUse hook on the `Skill` tool denies it with the prefix `UX_APPROVE_MODEL_INVOCATION_BLOCKED:` (DD-13). A downstream skill or agent must not instruct the model to call the `ux-approve` skill. There is no Codex twin. |
| Claude dispatcher matcher | `Bash`, the file tools, `Agent`, `Task`, `WebFetch`, `WebSearch`, and MCP tools | Also admits `Skill` (DD-3). A downstream child that reads the dispatcher parity-matrix entry by `id` uses the new matcher. |

## Deviations Requiring Owner Confirmation

1. Claude capture event (DD-2). D11 names "a new Claude UserPromptSubmit hook". This spec uses `UserPromptExpansion` matched on `ux-approve` and ships the `ux-approve` command skill. The validity rule of D11 (the hook sees the owner's own typed message) is kept and is the reason for the change. The fallback to `UserPromptSubmit` is a registration change plus a constant change.
2. Registration wording (DD-3). The intake criterion "the registration is generated from the harness sources" cannot be met, because hook registrations are native sources. Replacement: the skill is generated from its source; registrations are edited directly in the native files with equal bundle copies and parity-matrix entries; no generated file is hand-edited; `Invoke-HarnessGeneration.ps1 -Check` reports no drift.

Owner decision D3 (2026-12-31): the owner accepted deviations 1 and 2 (owner text "D3 yes", relayed by the coordinator). Claude approval capture uses a `UserPromptExpansion` hook matched on the `ux-approve` skill, Codex stays on `UserPromptSubmit`, and hook registrations are hand-written.

Plan adjustments after the D3 documentation check (2026-12-31). None is pending: each of the three adjustments is now design in this spec and is carried by plan Version 0.5 and later.

- Model invocation denial: DD-13, DD-3 (registration), DD-11, `## Behavior`, `## Enforcement Limits`, `## Proposed File Inventory`, and AC-63 to AC-65.
- Handler-side check of `command_name` and `expansion_type`: DD-2, DD-4, and AC-66.
- Live-session verification record: DD-13. It is unverified evidence and not a completion condition.

## Enforcement Limits

Per section 7 of the handoff and research Finding H.

Mechanically enforced by hook:

- A receipt is written only by a capture hook on its accepted capture event and only for the fixed form. On Claude the handler itself requires `expansion_type` `slash_command` and `command_name` `ux-approve`.
- On Claude, a model `Skill` call whose skill name normalizes to `ux-approve` is denied at all times (DD-13).
- Claude `Write`, `Edit`, and `NotebookEdit`, and Codex `apply_patch`, `Edit`, and `Write`, to declared preview and production paths are denied before the gate that permits them.
- Bash writes through the modelled commands with literal operands are denied on the same rules; an unresolvable operand on a modelled command is denied while a run is active.
- Visible agent writes to the receipt store through the same tools and modelled commands are denied at all times.

Agent policy only (not enforced):

- The coordinator calling the lookup and honoring its result. A lookup result is not itself enforcement.
- Editing `ux-state.json` alone can open a boundary (DD-9).
- Same-session receipt forgery: both runtimes run with unrestricted file access, so a process that writes the store directly, for example through a Bash command that builds the path at run time, is not prevented. The store location is not a write barrier.
- Bash targets not visible in command text: variables, substitutions, shell-expanded globs outside modelled commands, script files, interpreters with inline programs, `xargs`, `find -exec`, `git checkout` and `git apply`, package scripts, and formatters with a write option.
- Tools outside the hook surface: MCP tools that write files (including a Penpot adapter and `mcp__drm-harness__*` tools), subprocesses of allowed commands, a human editing outside the agent, and Copilot, which has no PreToolUse twin in this design.
- On Claude, a scheduled task or `/loop` iteration that contains the command (undocumented origin, DD-2).
- Human origin of a `UserPromptExpansion` event: no payload field proves that a human typed the command (DD-2).
- A model `Skill` call whose envelope does not carry the skill name in `tool_input.skill` is not denied by the DD-13 hook; `disable-model-invocation: true` is then the only control. The field name is unverified at the pinned version.
- On Codex, a model-initiated use of the `ux-approve` skill is not denied by a hook; it reaches no capture event and writes no receipt (DD-13).
- The live-session behavior of the capture hook and of the DD-13 hook is unverified until the owner runs the DD-13 verification record.
- Isolated subagents run the default branch's hook copies (`## Hook Execution Context` of the brief), so branch behavior is proven by Pester suites and not by a live subagent run.

The receipt prevents fabrication by assertion. It is not cryptographic authentication.

## Out of Scope

- The `ux-state` validator, the approval manifest, the invalidation function, and the `ux-workflow` library (upstream, issue #1326).
- Evidence capture and the Penpot adapter (`ux-visual-evidence-and-design-tools`).
- The workflow skills and agents other than the `ux-approve` command stub (`ux-skills-and-agents`), including recording an approval and recording uncovered events per run.
- The engineering handoff, the Codex-only install test, and the end-to-end UX-01 to UX-16 suite (`ux-engineering-handoff-and-distribution`).
- Research Option B, receipt-backed gate state in the boundary hook (follow-up).
- Binding the pending approval-manifest hash into the receipt (research OQ-12, follow-up).
- A Copilot twin of either hook.
- Running the live-session verification of DD-13 (a typed `/ux-approve` and a model `Skill` call). This feature writes the verification record with the result `UNVERIFIED`; the owner runs the checks after merge.
- A Codex twin of the DD-13 hook.

## Proposed File Inventory

Sizes are estimates in logical lines from the research inventory, adjusted for DD-2 and the skill. Tier: G is below the 500-line guidance tier. Every file is planned below 500 lines; the parity suite asserts a line bound for the twin files.

Production (source tree):

| File | Est. lines | Tier | Notes |
| --- | --- | --- | --- |
| `.claude/lib/ux-approval/UxApprovalReceipt.psm1` | 380 | G | Parser, builder, store root, writer, lookup. Split the lookup into `UxApprovalReceiptLookup.psm1` if the file would pass 500. |
| `.claude/hooks/record-ux-approval.ps1` | 150 | G | Claude `UserPromptExpansion` entry. |
| `.codex/hooks/record-ux-approval.ps1` | 170 | G | Codex `UserPromptSubmit` entry; published-or-self-hosted import form. |
| `.claude/hooks/ux-write-boundary-policy.ps1`, `.codex/hooks/ux-write-boundary-policy.ps1` | 220 each | G | Byte-identical twins. |
| `.claude/hooks/ux-write-boundary-command.ps1`, `.codex/hooks/ux-write-boundary-command.ps1` | 300 each | G | Byte-identical twins. |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 220 | G | Claude PreToolUse entry. |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 240 | G | Codex PreToolUse entry. |
| `.claude/hooks/enforce-ux-approve-typed-invocation.ps1` | 110 | G | Claude PreToolUse entry for the `Skill` tool (DD-13). No Codex twin. |
| `ux-approve` skill source and its rendered copies | 60 | Markdown, exempt | Authored at the harness skill source `.agents/skills/ux-approve/SKILL.md`, which is also the Codex skill location, with its contract reference `.agents/skills/ux-approve/references/standard.md`; rendered to `.claude/skills/ux-approve/SKILL.md` by the generator. |

Registration and distribution edits:

- `.claude/settings.json`: a `hooks.UserPromptExpansion` group with matcher `ux-approve`, and `Skill` added to the matcher of the one PreToolUse dispatcher registration.
- `.claude/hooks/pretooluse-dispatch.json`: a new last group with matcher `Skill` that holds `enforce-ux-approve-typed-invocation.ps1`.
- `.codex/config.toml`: a second `UserPromptSubmit` hook, and the dispatcher timeout raised to the sum of the registry hook timeouts (research Finding C: 720 today, 750 with one added hook of timeout 30).
- `.claude/hooks/pretooluse-dispatch.json` and `.codex/hooks/pretooluse-dispatch.json`: `enforce-ux-write-boundary.ps1` appended as the last hook of the group that admits the file tools and Bash.
- The bundle copy of each file above, and bundle copies of every new hook file and of the rendered skill: the new hook files under `extensions/drm-harness/resources/claude-customizations/.claude/hooks/` and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/`; the library module files under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-approval/`; the rendered skill at `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-approve/SKILL.md`; and the skill source folder (`SKILL.md` and `references/standard.md`) under `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-approve/`.
- `extensions/drm-harness/resources/lib/ux-approval/UxApprovalReceipt.psm1` (and `UxApprovalReceiptLookup.psm1` beside it when the split point is taken), and the `ux-approval` entry in `VIRTUAL_RESOURCE_DIRECTORIES` of `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` and its Python mirror `scripts/dev_tools/push_down_codex_and_agents_customizations.py`.
- Both `core.json` manifests: `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json`.
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/shared.json`: the `SKILL.md` and `references/standard.md` paths of the `ux-approve` skill, listed where the `owner-directives` skill is listed the same way.
- `config/harness-parity-matrix.json`: entries for the capture registrations sharing one parity group, entries for the boundary registry hooks, the skill entry, a Claude-only entry for the DD-13 hook with the gap class `GAP:NOT-APPLICABLE:`, and the dispatcher registration entry renamed for its new matcher.
- `tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Claude.ps1` and `tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Codex.ps1`: an allow envelope and a deny envelope for the boundary hook; in the Claude corpus also an allow envelope and a deny envelope for the DD-13 hook.
- `quality-tiers.yml`: one entry with path `.claude/lib/ux-approval`, tier `T3`, and a rationale in the form of the neighbouring `.claude/lib` entries. The file exists at the repository root, and discovery rule R4 of `scripts/dev_tools/quality_tiers_contract.py` reports QT008 for a `.claude/lib/<name>` folder that holds a tracked file and has no entry. The module-form check `scripts.dev_tools.check_quality_tiers` exits 0 with the entry and the tracked library file present.
- The live-session verification record under `evidence/other/` (DD-13).
- The execution-environment brief, in each of its byte-identical copies (`.agents/skills/execution-environment/SKILL.md`, `.claude/skills/execution-environment/SKILL.md`, and the copy of each under `extensions/drm-harness/resources/codex-and-agents-customizations/` and `extensions/drm-harness/resources/claude-customizations/`): new items under `## Hook Execution Context` for the capture hooks and the boundary hook, and one line per new parity suite under `## Contract Tests That Pin Mirrored Files` (research Finding I).

Records committed by the promotion step (edited by no task):

- `.dev/potential/promoted/2026-12-30-ux-approval-capture-and-write-boundaries.md`: the promotion record of this feature. The promotion step committed it on this branch before planning. It is outside the feature folder, it is part of the branch diff against the integration branch, and no plan task creates, edits, or removes it.

Batch budget: the PowerShell production files exceed the direct-mode cap (`## Batch Budget` of the brief), so the item checkpoint selects the `large` route before the first production edit.

Tests (mirrored under `tests/`):

| Test file | Covers |
| --- | --- |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Tests.ps1` | Parser table (fixed form, near misses, multi-line, case, option length bounds, `$` prefix), builder fields, hash bytes, store root and outside-repository assertion, writer seams, create-new refusal. |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Lookup.Tests.ps1` | Each `Status` value, selection order, boundary instants, capture-event check; UX-07 receipt side. |
| `tests/scripts/claude-hooks/record-ux-approval.Tests.ps1` | Claude `UserPromptExpansion` envelope fixtures; no match; wrong event; no active run; write; internal failure; never blocks. |
| `tests/scripts/codex-hooks/record-ux-approval.Tests.ps1` | Codex envelope fixtures; same outcomes; `$` prefix; import form; existing epic hook unchanged. |
| `tests/scripts/claude-hooks/ux-write-boundary-policy.Tests.ps1` | Gate state by path class truth table; overlap rule; receipt-store class; reason codes. Runs against both twin copies. |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` | Modelled write commands, redirections, unresolvable operands, uncovered forms. Runs against both twin copies. |
| `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` | Byte identity of the twin files in every location, `core.json` listings, line bounds, brief wording in every copy. |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | Claude `Write`, `Edit`, `NotebookEdit`, absent path field, Bash; no `ux-state.json`; invalid state; internal error; sibling worktree target; receipt-store leg; UX-05 and UX-06 against the synthetic `electron-react-sidecar` fixture. |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | Codex `apply_patch` add, update, delete, rename, multi-file; `Edit`; `Write`; Bash; exit conventions; UX-05 and UX-06. |
| `tests/scripts/claude-hooks/enforce-ux-approve-typed-invocation.Tests.ps1` | DD-13: deny for each normalized form of the name; no output for another skill, another tool, an absent or malformed `skill` field, and a run-time error; deny shape; no state and no environment read. |
| `tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1` | Registration of the capture, boundary, and model-invocation hooks in settings, config, registries, and bundle copies; the dispatcher matcher; no Codex twin of the DD-13 hook; Codex timeout sum; parity-matrix entries. |
| `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` | `ux-approve` skill frontmatter and text (limit statement, uncovered-path section, coordinator-only recording) in every copy; limit statement in the hook help blocks. |

Existing test files edited (each is in this inventory; the edit is the one its plan task states):

| Test file | Edit |
| --- | --- |
| `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` | Two `$script:ReasonPrefix` rows, one for the boundary entry and one for the DD-13 hook. |
| `tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1` | One `$script:ReasonPrefix` row for the Codex boundary entry. |
| `tests/scripts/claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1` | One `$script:ExemptHook` row for `enforce-ux-write-boundary.ps1`; no row for the DD-13 hook. |
| `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` | The two twin file names added to `$script:IdenticalHelpers`. |
| `tests/scripts/claude-runtime/docs-authoring-roles.Registration.Tests.ps1` | The PreToolUse write-scope test no longer requires `enforce-docs-role-write-scope.ps1` to be the only hook of its group, because the boundary hook joins that group. |
| `extensions/drm-harness/test/lib/push-down/codex-agents-customizations.test.ts` | One test that the published paths contain the `ux-approval` library module. |
| `tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py` | Two tests of the `ux-approval` virtual resource directory. |

Existing suites updated or re-run: the two parity corpus files, `HarnessHookParity.RepoGate.Tests.ps1`, `HarnessParityMatrix.RepoGate.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, `codex-epic-runtime-contracts.Tests.ps1`, `authorize-root-epic-invocation.Tests.ps1` (unchanged, must still pass), `ClaudeLibModuleConvention.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, `hook-dependency-failure.Claude.Tests.ps1` (a reason-prefix row for each new Claude registry hook), `claude-settings.Tests.ps1` (unchanged; its dispatcher-matcher test requires the `Skill` addition), the push-down contract tests named in `## Contract Tests That Pin Mirrored Files` of the brief, the TypeScript and Python tests of `VIRTUAL_RESOURCE_DIRECTORIES`, and the Codex generator check.

## Constraints & Risks

- Synthetic fixtures only; every simulated approval prompt, receipt, state, and profile is labeled as a fixture in its data and in the test name or a comment.
- Receipts are never committed and live outside the workspace.
- Generated harness files change only through their sources and `Invoke-HarnessGeneration.ps1`; conflicts in generated files are resolved by regenerating (D3).
- Upstream contracts are prepared concurrently and are not merged; Phase 0 verifies them and records BLOCKED otherwise.
- Tests create no file, read no real profile, and leave no environment variable, global, or location change (`## Test Isolation Checks` of the brief). Fixture paths are forward-slash relative strings with no drive letter (`## CI-Only Failure Classes`).
- Line coverage of at least 85% on each new PowerShell file, with no branch gate; files stay within the 500/700/800 line tiers.
- Fast mode: this child opens no pull request and merges directly into the integration branch; criteria that depend on CI are marked `(pending integration CI)`.
- Risks carried from the research Pre-Mortem: an entry file below the coverage threshold because its entry section runs only as a process (mitigation: logic in functions, entry sections of a few lines); a missed mirror, manifest line, parity entry, corpus envelope, or timeout sum (mitigation: one plan task per mirror set); a Phase 0 pass against names that change upstream later (mitigation: the contract-verification artifact).

Open items for the planner to confirm by reading (none changes a design decision):

- The harness source location of the `ux-approve` skill, and that the generator carries the Claude frontmatter key `disable-model-invocation` into the rendered Claude skill. If it does not, the plan records BLOCKED for that task and reports it, because the rendered file may not be hand-edited.
- Whether rules H1 and H2 of `HarnessHookParity.psm1` accept one parity group whose Claude member is a `UserPromptExpansion` registration and whose Codex member is a `UserPromptSubmit` registration.
- How `Get-HarnessTomlFeature` inventories a second hook under one Codex event (research Finding A), how the dispatcher registries are regenerated, and whether the Codex `core.json` generator discovers new hook files (research OQ-7).
- The supported non-blocking context output of a Codex PreToolUse hook for the `UX_WRITE_BOUNDARY_UNCOVERED:` text.
- Treatment of a Bash directory operand that contains governed paths, and path case sensitivity, both of which depend on the pattern syntax of Phase 0 item 4.
- Whether the glob matcher under `.claude/lib/blast-radius/` fits the profile path patterns (research Finding D).

## Implementation Strategy

- Implementation scope: the library, the capture hooks, the boundary policy, command, and entry files, the `ux-approve` skill source, the registrations, the bundle and manifest entries, the parity matrix, the corpus files, and the brief. No change to the existing Codex epic hook or authority store.
- New functions: those in `## API / CLI Surface`, `Get-UxWriteBoundaryPathClass` and `Get-UxWriteBoundaryDecision` in the policy file, a write-target function in the command file built on the shared command scanner, and one `Invoke-...Hook` function per entry file, including the DD-13 hook.
- Reused code (research Finding D): `HookPayload.psm1`, `ConvertTo-CodexFileEditInput`, the command scanner files, `Resolve-HookTargetWorktree`, and the seam style of `Write-RootEpicInvocationReceipt`.
- Dependency changes: none. No package is added.
- Logging: none beyond the hook context and deny text.
- Rollout: the hooks are inert without `ux-state.json`, a receipt-store target, or the `ux-approve` command. Destination repositories receive them through a push-down refresh after the extension release that carries them. Fallback for the capture event is described in DD-2.

## Acceptance Criteria

Approval capture and fixed form:

- [ ] AC-01 (DD-1, DD-5) A fixture Claude `UserPromptExpansion` envelope for `/ux-approve G2 fixture-option-b`, with a fixture `ux-state.json` present, writes exactly one receipt through the write seam at `<store root>/<repository key>/<workflow slug>/G2.<receipt id>.json`, and the receipt holds every field listed in DD-5 with `runtime` `claude` and `capture_event` `UserPromptExpansion`.
- [ ] AC-02 (DD-1, DD-5) A fixture Codex `UserPromptSubmit` envelope for the same form writes a receipt with the same field set, `runtime` `codex`, `capture_event` `UserPromptSubmit`, and the fixture `turn_id`, through the same library functions.
- [ ] AC-03 (DD-4) The parser accepts each of `G1`, `G2`, `G3`, and `G4`, and rejects `G0`, `G5`, `g2`, a missing gate, a missing option, a doubled space, a leading space, text before the form, text after the option, a second line, and `/UX-APPROVE`; trailing whitespace after the option is accepted.
- [ ] AC-04 (DD-4) The parser accepts an option of 1 character and of 64 characters, and rejects an option of 65 characters, an option that starts with `-`, and an option that holds an uppercase letter, an underscore, or a space.
- [ ] AC-05 (DD-4) On Codex the `$ux-approve` prefix is accepted and any other prefix character is rejected; on Claude an envelope whose `command_name` is not exactly `ux-approve`, or whose `expansion_type` is not `slash_command`, writes no receipt.
- [ ] AC-06 (DD-4) `prompt_sha256` equals the SHA-256 of the UTF-8 bytes of the delivered `prompt` string with no trimming: a fixture prompt with trailing whitespace and the same prompt without it produce different `prompt_sha256` values and both match the form.
- [ ] AC-07 (DD-2) An envelope whose `hook_event_name` is not the accepted capture event of its runtime writes no receipt and produces no output, and each runtime's accepted event is read from one named constant in the library (a test that changes the constant changes the accepted event).
- [ ] AC-08 (DD-5) `receipt_sha256` returned by the writer equals the SHA-256 of the bytes passed to the file seam, equals the receipt id in the file name, and is not a field of the receipt.
- [ ] AC-09 (DD-5) The writer opens the file create-new: when the file seam reports that the file exists, no bytes are written and the hook reports that no receipt was written.
- [ ] AC-10 (DD-5) The store root is `<user profile>/.drm-harness/ux-approval` from the profile seam; a store root that resolves inside the repository root fails the outside-repository assertion and no receipt is written; the library and the hooks read no environment variable for the store location.
- [ ] AC-11 (DD-5) `repository_sha256` equals the SHA-256 of the canonical root of the worktree whose `ux-state.json` was resolved and equals the repository key path segment; `expires_at` equals `created_at` plus 60 minutes, with `created_at` taken from the injected clock.
- [ ] AC-12 (DD-6) The capture hook on each runtime exits 0 and emits no block decision for a non-matching prompt, a matching prompt, an unparseable envelope, an invalid `ux-state.json`, and a write failure.
- [ ] AC-13 (DD-6) A non-matching prompt produces no output; a match with no `artifacts/orchestration/ux-state.json` in the resolved worktree writes no receipt and emits context text that states that no UX run is active; an internal failure writes no receipt and emits context text that states that no receipt was written.
- [ ] AC-14 (DD-6) After a write, the context text names the gate, the option, and `receipt_sha256`, and does not contain the store root or the receipt path.
- [ ] AC-15 (DD-1) `.codex/hooks/authorize-root-epic-invocation.ps1` and `.codex/hooks/codex-authority-store.ps1` are unchanged, and `tests/scripts/codex-hooks/authorize-root-epic-invocation.Tests.ps1` passes without edits.

Lookup (UX-07, receipt side):

- [ ] AC-16 (DD-7, UX-07 receipt side) `Find-UxApprovalReceipt` returns `Found` with the parsed receipt and its `receipt_sha256` for a fixture receipt that matches gate, option, repository root, and workflow and is unexpired.
- [ ] AC-17 (DD-7, UX-07 receipt side) The lookup returns `Missing` with a null `Receipt` when the store directory is empty or absent, and when the only candidates carry a different option.
- [ ] AC-18 (DD-7, UX-07 receipt side) The lookup returns `Expired` when `-Now` equals the effective expiry and `Found` one tick earlier; a fixture receipt whose `expires_at` was edited to a later instant is still `Expired` at `created_at` plus 60 minutes.
- [ ] AC-19 (DD-7, UX-07 receipt side) The lookup returns `UnrelatedScope` for a fixture receipt whose `gate`, `repository_sha256`, `repository_root`, or `workflow` differs from the request, with one test case per field.
- [ ] AC-20 (DD-7, UX-07 receipt side) The lookup returns `Malformed` for unparseable text, a missing required field, an unsupported `schema_version`, a receipt id that differs from the hash of the file bytes, a `capture_event` that is not the accepted event for the receipt's `runtime`, and a `created_at` later than `-Now`, with one test case per condition.
- [ ] AC-21 (DD-7, UX-07 receipt side) The lookup returns `Replayed` when the receipt's hash is in `-UsedReceiptSha256` and when `created_at` is earlier than `-NotBefore`; a `created_at` equal to `-NotBefore` is not `Replayed`.
- [ ] AC-22 (DD-7) With several fixture candidates, a `Found` candidate with the latest `created_at` is returned; with no `Found` candidate the status follows the order `Replayed`, `Expired`, `UnrelatedScope`, `Malformed`, then `Missing`; `Reason` is non-empty for every status other than `Found`.
- [ ] AC-23 (DD-7) The lookup calls only the read and list seams and never a write or directory-creation seam, in every status case.
- [ ] AC-24 (UX-07 receipt side) No function of the library returns `Found` or writes a receipt from an input that is an agent statement, a directive, or a hash alone: the only writer entry point is the capture hook on its accepted event, and the lookup takes no parameter that supplies a receipt by value.

Write boundary (UX-05, UX-06):

- [ ] AC-25 (DD-8, UX-05) Against the synthetic `electron-react-sidecar` fixture with G3 not approved, a write to a declared preview path is denied with `UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PREVIEW_BEFORE_G3` and a write to a declared production path is denied with `UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4`, on Claude and on Codex.
- [ ] AC-26 (DD-8, UX-05) With G3 approved and G4 not approved, a preview write is not denied and a production write is denied; with G4 approved, neither is denied; on Claude and on Codex.
- [ ] AC-27 (DD-8, UX-06) With G3 approved and G4 not approved, a call that targets a preview path and a production path (a Codex `apply_patch` over both, and a Bash command with both operands) is denied, and the deny text lists the production path with its reason code and does not list the preview path.
- [ ] AC-28 (DD-8) A path that matches both a preview pattern and a production pattern is classified as production.
- [ ] AC-29 (DD-8) With no `artifacts/orchestration/ux-state.json` in the resolved target worktree and no receipt-store target, the boundary hook produces no output and exit 0 for every covered tool, including when the profile or the upstream library call would fail.
- [ ] AC-30 (DD-8) With an unreadable or invalid fixture `ux-state.json`, a preview write and a production write are denied with `UX_BOUNDARY_STATE_UNREADABLE` and the deny text names `artifacts/orchestration/ux-state.json`; a path in neither class is not denied.
- [ ] AC-31 (DD-8) An injected internal error while a run is active denies with `UX_BOUNDARY_INTERNAL_ERROR` and does not surface as a terminating error to the dispatcher.
- [ ] AC-32 (DD-8) Claude `Write` and `Edit` read `tool_input.file_path` and `NotebookEdit` reads `tool_input.notebook_path`; a matched tool whose path field is absent or empty is denied with `UX_BOUNDARY_PATH_FIELD_MISSING` while a run is active and produces no output when no run is active.
- [ ] AC-33 (DD-8) A Claude path with backslash separators is classified the same as its forward-slash form.
- [ ] AC-34 (DD-8) Codex `apply_patch` is evaluated for every touched file across add, update, delete, and multi-file patches, and a rename is denied when either its source or its destination is denied; Codex `Edit` and `Write` are evaluated on their file path.
- [ ] AC-35 (DD-8) For each modelled Bash write command (`>` and `>>` redirection, `cp`, `mv`, `tee`, `sed -i`, `touch`, `mkdir`, `rm`), a literal operand on a governed path is denied on the rules of AC-25 and AC-26, and the same command on an ungoverned path is not denied; `sed` without `-i` and a read-only command naming a governed path are not denied.
- [ ] AC-36 (DD-8) A modelled Bash write command whose operand holds a variable, a substitution, or a glob, or a relative operand after a `cd` in the same command, is denied with `UX_BOUNDARY_TARGET_NOT_DERIVABLE` while a run is active and produces no output when no run is active.
- [ ] AC-37 (DD-8) The target worktree is resolved from the target path: an edit made from a session root into a sibling fixture worktree is evaluated against the sibling worktree's `ux-state.json`.
- [ ] AC-38 (DD-8) A target under the receipt store root is denied with `UX_BOUNDARY_RECEIPT_STORE_WRITE` for Claude `Write` and `Edit`, Codex `apply_patch`, and a modelled Bash command with a literal or `~/` operand, both with and without a `ux-state.json` in the worktree.
- [ ] AC-39 (DD-8) Every deny text starts with `UX_WRITE_BOUNDARY_BLOCKED:` followed by a reason code from the DD-8 table, and the first code is that of the first denied target in call order.
- [ ] AC-40 (DD-10) While a run is active, a Bash command in a recognized uncovered form (for example `sh fixture-build.sh`) is not denied, produces context text starting with `UX_WRITE_BOUNDARY_UNCOVERED:`, and causes no write; with no run active it produces no output.
- [ ] AC-41 (DD-8) The policy file and the Bash write-target file are byte-identical across `.claude/hooks`, `.codex/hooks`, and both bundle hook folders, and `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` fails when any copy differs.

Skill, registration, and distribution:

- [ ] AC-42 (DD-2, DD-3) A `ux-approve` skill exists at its harness source and in its rendered Claude and Codex locations, the Claude copy carries `disable-model-invocation: true`, and `HarnessGeneration.RepoGate.Tests.ps1` passes with no generated file edited by hand.
- [ ] AC-43 (DD-3) The skill text states that a receipt was recorded only when the hook's context text names a `receipt_sha256`, and that only the `ux-orchestrate` coordinator records an approval after a lookup.
- [ ] AC-44 (DD-2, DD-3) `.claude/settings.json` registers `record-ux-approval.ps1` under `UserPromptExpansion` with the matcher `ux-approve` and registers no `UserPromptSubmit` hook for approval capture; `.codex/config.toml` registers `record-ux-approval.ps1` under `UserPromptSubmit` beside the existing epic hook; each bundle copy has equal text.
- [ ] AC-45 (DD-3, DD-8) `enforce-ux-write-boundary.ps1` is listed in `.claude/hooks/pretooluse-dispatch.json` and `.codex/hooks/pretooluse-dispatch.json` in a group that admits the DD-8 tools, each runtime still has one PreToolUse registration, the Codex dispatcher timeout equals the sum of the registry hook timeouts, and `PreToolUseDispatch.Parity.Tests.ps1` passes with an allow envelope and a deny envelope for the hook in each corpus file.
- [ ] AC-46 (DD-3) `config/harness-parity-matrix.json` holds an entry for each new registration and for the skill, `HarnessHookParity.RepoGate.Tests.ps1` and `HarnessParityMatrix.RepoGate.Tests.ps1` pass, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift.
- [ ] AC-47 (DD-11) Both `core.json` manifests list the capture hooks, the boundary hook files, the library, and the skill; the pack-manifest completeness, resource-contract, and dependency-closure tests named in `## Contract Tests That Pin Mirrored Files` of the brief pass; and the Codex generator check passes.
- [ ] AC-48 (DD-11) `ux-approval` is an entry of `VIRTUAL_RESOURCE_DIRECTORIES` in the TypeScript source and its Python mirror, the library is stored under `extensions/drm-harness/resources/lib/ux-approval/`, and the Codex hooks import it through the published-or-self-hosted form that the dependency-closure test recognizes.
- [ ] AC-49 (DD-11) The execution-environment brief carries the new `## Hook Execution Context` items and the new parity-suite lines, its copies named in `## Purpose and Maintenance` are byte-identical, and the existing wording suites of the brief pass.

Documentation and limits:

- [ ] AC-50 (DD-12) The help blocks of the capture hooks and the boundary hook files, the `ux-approve` skill text, and the brief each state that the receipt prevents fabrication by assertion, that it is not cryptographic authentication, that a process that writes the store directly is not prevented, and that the controls are policy-level; `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` fails when any statement is absent from any location.
- [ ] AC-51 (DD-10, UX-05) The uncovered path classes of `## Enforcement Limits` are listed in a section of the `ux-approve` skill text and in the boundary hook help blocks, separately from the covered tools, and the skill text states that `ux-orchestrate` carries the list and that the coordinator records uncovered events per run.
- [ ] AC-52 (DD-9) The skill text and the boundary hook help state that editing `ux-state.json` alone can open a boundary and that receipt-backed gate state is not implemented.

Upstream contracts, fixtures, and quality gates:

- [ ] AC-53 Phase 0 writes a contract-verification artifact under `evidence/other/` that records, for every item of the Phase 0 list in `## Upstream Contracts Consumed`, the file and symbol it was read from on `epic/ux-gated-workflow-integration`, or BLOCKED when the item is absent, and reconciles any `## Contract Changes` section of the upstream spec (issue #1326) name by name; no production edit starts while an item is BLOCKED.
- [ ] AC-54 Every simulated approval prompt, receipt, state, and profile in the tests carries the word `fixture` in its data and in the test name or a comment, and no test writes or reads a receipt under a real user profile.
- [ ] AC-55 The new suites create no file, pass file content, directory listings, the profile path, and the clock through seams, and `Invoke-PoshQCLeakScan` reports no finding for them.
- [ ] AC-56 Each new PowerShell production file under `.claude/hooks`, `.claude/lib`, and `.codex/hooks` has at least 85% line coverage in the local launcher `pester` gate of the final QA loop, read from `artifacts/pester/powershell-coverage.xml`; no file is excluded from measurement.
- [ ] AC-57 Each new production and test file is below 500 logical lines, or the plan records the split point taken; no file is at or above 700 logical lines.
- [ ] AC-58 New library modules pass `ClaudeLibModuleConvention.Tests.ps1`, and new hook files pass `hook-dependency-guard-completeness.Tests.ps1`.
- [ ] AC-59 The new suites under `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks` pass in the job `poshqc / PowerShell hook suites (Linux)` on a case-sensitive file system (pending integration CI)
- [ ] AC-60 The new suites pass in the Windows PowerShell QC shard jobs, the aggregator `poshqc / PowerShell QC` reports each new production file at or above 85% line coverage, and `poshqc / PowerShell QC static` reports no leak-scan finding (pending integration CI)
- [ ] AC-61 The extension tests that cover `VIRTUAL_RESOURCE_DIRECTORIES` pass on `ubuntu-latest` and `windows-latest`, and the Python contract tests pass in the `quality-checks7` jobs (pending integration CI)
- [ ] AC-62 `CI Required Gate` is green on the integration branch head that contains this feature (pending integration CI)

Model invocation denial and handler-side check:

- [ ] AC-63 (DD-13) A fixture Claude PreToolUse envelope with `tool_name` `Skill` is denied, with deny text starting `UX_APPROVE_MODEL_INVOCATION_BLOCKED:` and the Claude deny decision at exit 0, when `tool_input.skill` is `ux-approve`, `/ux-approve`, a plugin-qualified `fixture-plugin:ux-approve`, `UX-APPROVE`, or `ux-approve` with surrounding whitespace; the deny holds with and without `tool_input.args`, with and without `agent_id`, and with and without a fixture `ux-state.json`.
- [ ] AC-64 (DD-13) The same hook produces no output and exit 0 for another skill name, for a name that only contains `ux-approve` (`ux-approve-fixture`, `fixture-ux-approve`), for a `tool_name` other than `Skill`, for an absent `tool_input`, for a `skill` field that is absent, empty, or not a string, and for an injected run-time error, which does not surface as a terminating error; the hook reads no environment variable and writes nothing.
- [ ] AC-65 (DD-3, DD-11, DD-13) `enforce-ux-approve-typed-invocation.ps1` is listed in `.claude/hooks/pretooluse-dispatch.json` in a group whose matcher is `Skill`; the dispatcher matcher in `.claude/settings.json` admits `Skill` and `.claude/settings.json` still holds one PreToolUse registration; each file equals its bundle copy; the Claude `core.json` lists the hook; no file of that name exists under `.codex/hooks`; the parity matrix holds a Claude-only entry for the hook with the gap class `GAP:NOT-APPLICABLE:` and the renamed dispatcher entry; `PreToolUseDispatch.Parity.Tests.ps1` passes with an allow envelope and a deny envelope for the hook in the Claude corpus; and `hook-dependency-failure.Claude.Tests.ps1` passes with a reason-prefix row for the hook.
- [ ] AC-66 (DD-2, DD-4) The Claude capture hook itself rejects, with no receipt and no output, an envelope whose `expansion_type` is `mcp_prompt` or absent, and an envelope whose `command_name` is absent or is `fixture-plugin:ux-approve`, `ux-approve-fixture`, `fixture-ux-approve`, or `UX-APPROVE`, in each case with every other field of a matching envelope; the matched text is built from `command_name` and `command_args`, so a `prompt` that carries text before the command still matches, and an empty `command_args` does not.

Not a completion condition and not an acceptance criterion: the live-session verification of DD-13 (a typed `/ux-approve` fires the capture hook on Claude at the pinned version, and a model `Skill` call is denied). The plan writes the verification record with the result `UNVERIFIED`; the owner runs the checks in a non-isolated session after merge.

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tests or demos
- [ ] Behavior matches acceptance criteria in all documented environments
- [ ] Tests updated/added (unit/integration as applicable)
- [ ] Edge cases and error handling covered by tests
- [ ] Docs updated (README, .dev/active/... links)
- [ ] Telemetry/logging added or updated (if applicable)
- [ ] Toolchain pass completed (format → lint → type-check → test)

## Seeded Test Conditions (from potential)
- [ ] Unit coverage areas: prompt-form parser, receipt writer and lookup with injected clock and file seams, boundary decision by gate state and path class, Bash target extraction.
- [ ] Integration scenarios: UX-05, UX-06, and UX-07 (receipt side) against a synthetic `electron-react-sidecar` fixture.
- [ ] CLI/API examples: hook envelopes for Claude and Codex.
