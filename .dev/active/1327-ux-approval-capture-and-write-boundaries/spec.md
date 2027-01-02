# 2026-12-30-ux-approval-capture-and-write-boundaries — Spec

- **Issue:** #1327
- **Parent (optional):** epic `ux-gated-workflow` (epic issue #1325), wave 1
- **Depends on:** `ux-run-state-and-approval-manifest` (issue #1326, wave 0, merged into `epic/ux-gated-workflow-integration`)
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 0.10 (Revision 0.10, 2027-01-02, #1386: AC-36 and the statements that depend on it take the exception for four approved and current gates, which the repository owner confirmed; no criterion is added or renumbered. Revision 0.9: `## Proposed File Inventory` names the four part files that execution split from their parent suites under AC-57 and notes that the promotion record is on the integration base; no acceptance criterion is added or changed. Revision 0.8: the DD-14 suite in `## Proposed File Inventory` is named `UxApprovalReceipt.Seam.Tests.ps1`, and DD-14 records the optional `-ProfileResolver` parameter of the two by-hash lookup functions; no acceptance criterion is added or changed. Version 0.7 aligns the spec with the revised plan: the read-only accessor `Get-UxApprovalReceiptPolicy` in DD-14 and `## API / CLI Surface`, the line bound of the Codex gate file in DD-15, and one existing gate suite added to `## Proposed File Inventory`; no acceptance criterion is added or changed and no identifier is renumbered. Version 0.6 added coordinator decisions CD-1 and CD-2, DD-14 to DD-16, and AC-67 to AC-86)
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
- one write-boundary policy with one registered PreToolUse hook name per runtime, which denies preview and production writes before the gate that permits them and denies visible agent writes to the receipt store;
- a second, additive lookup by receipt hash and session that satisfies the `-ReceiptLookup` seam of the merged `ux-workflow` library (CD-1, DD-14);
- a path classification in the preimplementation gate for the JSON record files that the upstream spec defines under `.dev/ux/` (CD-2, DD-15).

Source records: `.dev/epics/ux-gated-workflow/epic.md`, `.dev/epics/ux-gated-workflow/intake/drm-harness-ux-handoff.md`, and `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (D1 to D16 take precedence over the handoff). Environment facts are in `.claude/skills/execution-environment/SKILL.md`; this spec cites that brief by heading and does not restate it.

The controls are policy-level. `## Enforcement Limits` states what is mechanically enforced and what is not.

## Coordinator Decisions

The epic coordinator settled two scope questions that the repeat preflight of 2027-01-01 raised (`evidence/other/repeat-preflight-return.2027-01-01T09-14.md`, defects 1 and 2). Both are coordinator decisions taken from contracts that were already approved. They are not owner approvals and not owner directives, and they grant no permission. The design that carries each decision is in DD-14 and DD-15.

| Id | Question | Decision | Basis in approved contracts |
| --- | --- | --- | --- |
| CD-1 | Which child delivers the real lookup behind the `-ReceiptLookup` seam of `Test-UxApprovalRecord` and `Get-UxResumptionReport` | This feature delivers it as an additive function. The stored receipt of DD-5 and `Find-UxApprovalReceipt` of DD-7 are unchanged, and the `ux-workflow` library is not edited. | `## Planned Contract Names` of `.dev/epics/ux-gated-workflow/epic.md` assigns the receipt store and "a receipt lookup function consumed by the coordinator" to this child. Schema S3 and `## Cross-Child Dependencies` (item `Receipt lookup`) of the issue #1326 spec state that the real lookup is supplied by this child. |
| CD-2 | Which child adds the preimplementation-gate classification of `.dev/ux/` record writes | This feature adds it, limited to the JSON record paths that schemas S2 and S6 of the issue #1326 spec name. It adds no staging or commit exemption (DD-15, `Staging decision`). | `## Orchestrator Decisions` item 1, `## Cross-Child Dependencies` (item `.dev/ux/ write classification`), and `## Non-Goals` of the issue #1326 spec defer the classification to this child. Owner decision D13 of `intake/aligned-design-decisions.md` places durable records in `.dev/ux/<workflow-slug>/`. |

Defect 3 of the same preflight record (upstream accessors) needs no scope decision. DD-16 states the accessors, the existence seam, and the path-matching rule.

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
| `UX_BOUNDARY_TARGET_NOT_DERIVABLE` | An unresolvable operand on a modelled Bash write command while a run is active, until G1 to G4 are all approved and current (AC-36). |
| `UX_BOUNDARY_RECEIPT_STORE_WRITE` | Target under the receipt store root. |

Tools:

- Claude: `Write` and `Edit` (`tool_input.file_path`); `NotebookEdit` (`tool_input.notebook_path`); a matched tool whose path field is absent or empty is denied while a run is active in the session-root worktree, which covers legacy `MultiEdit` (origin research, Answer 3).
- Codex: `apply_patch` (every touched file, and both sides of a rename), `Edit`, and `Write`, through `ConvertTo-CodexFileEditInput`.
- Bash on both runtimes, for modelled write commands with literal operands. The modelled set is: output redirection (`>` and `>>`), `cp` (destination), `mv` (source and destination), `tee`, `sed -i`, `touch`, `mkdir`, and `rm`. The planner may refine the set. A relative operand resolves against the envelope `cwd`. An operand that holds a variable, a substitution, or a glob, and a relative operand after a `cd` in the same command, are unresolvable; an unresolvable operand on a modelled write command is denied while a run is active in the session-root worktree, until G1 to G4 are all approved and current (AC-36).
- Exit conventions follow each runtime's dispatcher contract (research Finding C): the Claude entry emits a deny decision; the Codex entry follows the Codex convention.

Plain forms of the Bash reader: a Bash command text is read exactly only when every character of it is accounted for by the plain forms below, which `ux-write-boundary-command-structure.ps1` (`Read-UxWriteBoundaryCommandStructure`) decides by its own reading of the characters. "Live" means outside a single-quoted span, a double-quoted span, a comment, and a heredoc body.

1. `characters`: tab, line feed, and printable ASCII. A character from U+0080 upward is plain only inside a quoted span, a comment, or a heredoc body. Every other control character and U+007F are plain nowhere.
2. `word`: live printable ASCII other than blank, `;`, `&`, a pipe, `<`, `>`, `(`, `)`, `{`, `}`, `'`, `"`, a backtick, `$`, a backslash, and `#`. A live `[` directly after a letter, a digit, or `_` (a subscript) and the live word `=~` are outside the list.
3. `operator`: a maximal live run of `;`, `&`, a pipe, `<`, and `>` that is exactly one of `;`, `&`, `&&`, a pipe, `||`, `>`, `>>`, `<`, `<>`, `<<<`, `>&`, `<&`, `&>`, `&>>`, and the heredoc operators of item 10. Descriptor digits before an operator are word characters. `;;`, `|&`, and `>|` are not in the list.
4. `comment`: a live `#` at the start of the text, directly after a live line feed, or directly after a live space or tab that is not the second character of a backslash pair, to the next line feed. Every other live `#` is outside the list.
5. `single-quoted`: `'` to the next `'`.
6. `double-quoted`: `"` to the next `"` that is not the second character of a backslash pair. It holds the characters of item 1, a backslash with any following character other than a line feed and `"`, and the `$` forms of item 7. A backtick and an escaped `"` are outside the list.
7. `dollar`: `$NAME` and `${NAME}`; `$?`, `$$`, `$!`, `$@`, `$*`, and `$0` to `$9`; a `$` directly before a blank, a tab, a line feed, or the end of the text; in a double-quoted span, a `$` directly before the closing `"` or a pipe; and the live `$(` of item 9. A word that holds one of these forms other than `$(` where a command word can stand is outside the list, because Bash runs what the variable holds. An assignment word and the operand of a redirection stay plain.
8. `backslash-pair`: a live backslash with a following space or tab, when the character directly after the pair is a `word` character that is not a digit. Every other live backslash, a line continuation included, is outside the list.
9. `parentheses`: a live `(` directly after the start of the text, a blank, a tab, a line feed, `;`, `&`, or a pipe, and not directly before `(`; and a live `$(` not directly before `(`; each with its matching live `)`. The text between them is plain and holds no heredoc operator.
10. `heredoc`: outside parentheses, at most one on a line: `<<` or `<<-`, optional blanks, and a delimiter word of letters, digits, and `_` written bare or between single quotes, followed by a blank or a line feed. Every quoted span and parenthesis that opens on the header line closes on it. The body ends at the first line equal to the delimiter word, which must exist. With a bare delimiter the body holds no backtick, no `$` directly before `(`, `{`, or `[`, and no backslash directly before a line feed.
11. `message-heredoc`: a double-quoted span whose whole content is `$(cat <<'WORD'`, a line feed, body lines of which none equals WORD, a line equal to WORD, a line feed, and `)`. The reader writes the span as one quoted word. It assumes the recursive parse of Bash 4.4 or later.

Unresolvable rule: every other text is unresolvable with the one shape `outside-plain-forms`, and so is a plain text on which the readings disagree (the lexical pass returns a body, the shared scanner returns a record that is not balanced, or a command word holds a `$`). An unresolvable text returns no target.

Rule Q (quote-blind read): the records of an unresolvable text come only from three blind texts that hold no quote character, no heredoc operator, no backtick, and no bracket. Each is read with every unit opaque, so each modelled write word that Bash could run as a command and each output operator gives an unresolvable record, whatever the quote state, and the call is denied while a run is active, until G1 to G4 are all approved and current (AC-36). A text in which the blind read finds no modelled write word and no output operator returns no record, so a read-only command is not denied.

Rule S (receipt-store operand): the entry file resolves the operand of each unresolvable record, and each word of the blind texts, against the envelope cwd and the profile path. A path under the receipt store root is denied with `UX_BOUNDARY_RECEIPT_STORE_WRITE` with and without a run (AC-38).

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

### DD-14 Receipt lookup by hash for the upstream seam (CD-1)

Seam facts, read from the merged library on this branch:

- `Test-UxApprovalRecord` (`.claude/lib/ux-workflow/UxApprovalRecord.psm1`) declares `-ReceiptLookup` as a mandatory `[scriptblock]`. `Get-UxResumptionReport` (`UxResumption.psm1`) declares the same parameter and passes it through unchanged. A function name is not accepted; the value is a scriptblock.
- `Resolve-UxApprovalRecordRejection` invokes it as `& $ReceiptLookup <receipt.receipt_sha256> <receipt.session>`: two positional arguments in that order, and no named argument.
- A `$null` result is `RECEIPT_NOT_FOUND`. An exception raised by the scriptblock is not caught by the library.
- `Get-UxReceiptMismatch` reads the result through `Get-UxField`, so the result is a dictionary or a `PSCustomObject` and field names are matched case-sensitively. Each of `gate`, `option`, `repository`, `workflow_slug`, `receipt_sha256`, and `session` must be a `[string]` and must equal, by ordinal case-sensitive comparison, the record's `gate`, `option`, `scope.repository`, `scope.workflow_slug`, `receipt.receipt_sha256`, and `receipt.session`. `recorded_at` and `expires_at` are converted by `ConvertTo-UxInstant` (a string in the form `yyyy-MM-ddTHH:mm:ss`, an optional fraction, and `Z`, or a UTC `DateTime`) and compared as instants with the record's `receipt.recorded_at` and `receipt.expires_at`. The first field that differs gives `RECEIPT_MISMATCH`.
- `Get-UxResumptionReport` passes the `repository` and `workflow_slug` values of `ux-state.json` as the expected repository and workflow.

Functions, added to the receipt library. They are additive: the stored receipt of DD-5 and the contract of `Find-UxApprovalReceipt` (DD-7) are unchanged, and no file of `.claude/lib/ux-workflow/` or of its copies is edited.

```text
Get-UxApprovalRepositoryKey -RepositoryRoot <string>
    returns [string]: the repository key of DD-5 (64 lowercase hexadecimal characters)

Get-UxApprovalReceiptByHash -ReceiptSha256 <string> -Session <string> -RepositoryRoot <string>
    -Repository <string> -WorkflowSlug <string> -ByteReader <scriptblock> [-StoreRoot <string>]
    [-ProfileResolver <scriptblock>]
    returns [pscustomobject] or $null

Get-UxApprovalReceiptLookup -RepositoryRoot <string> -Repository <string> -WorkflowSlug <string>
    -ByteReader <scriptblock> [-StoreRoot <string>] [-ProfileResolver <scriptblock>]
    returns [scriptblock] with param($ReceiptSha256, $Session)
```

- `-ProfileResolver` is optional and additive. It takes no argument and returns the user profile path, and it is passed to `Get-UxApprovalReceiptStoreRoot` for the default store root when `-StoreRoot` is not supplied, so that the default comes from the profile seam and no environment variable is read. A call that omits it gives the same result as before, and the scriptblock of `Get-UxApprovalReceiptLookup` still takes exactly two positional arguments.

- `-ByteReader` has the byte-reader contract of the upstream library: it takes one path and returns the raw bytes, or `$null` when the file is absent or unreadable. `-StoreRoot` has the default rule of the store-root parameter of DD-7. The plan gives the read seam and the store-root parameter of `Find-UxApprovalReceipt` the same names.
- `Get-UxApprovalReceiptLookup` returns a scriptblock that calls `Get-UxApprovalReceiptByHash` with its two positional arguments as `-ReceiptSha256` and `-Session` and with the bound values of the other parameters. That scriptblock is the value a caller passes as `-ReceiptLookup`.
- `Get-UxApprovalRepositoryKey` is the one function that computes the repository key. The writer, `Find-UxApprovalReceipt`, and `Get-UxApprovalReceiptByHash` call it.

Policy accessor. The receipt library is two module files (`## Proposed File Inventory`): `UxApprovalReceipt.psm1` holds the named constants, and `UxApprovalReceiptLookup.psm1` holds the lookups that apply them. One exported, read-only accessor in `UxApprovalReceipt.psm1` gives the lookup module those values, so that no constant is declared in both files:

```text
Get-UxApprovalReceiptPolicy
    no parameters
    returns one object that holds the receipt lifetime (DD-5, DD-7), the supported schema_version
    (DD-5), and the accepted capture event for each runtime, claude and codex (DD-2)
```

- The values are read from the module constants of `UxApprovalReceipt.psm1` at call time. `UxApprovalReceiptLookup.psm1` reads the receipt lifetime, the supported `schema_version`, and the accepted capture events through this accessor only and declares no copy of them.
- The accessor is pure and read-only: it takes no input, and it reads no file, environment variable, profile, or clock. It writes nothing and calls no seam.
- It changes no stored field of DD-5, no classification or selection rule of DD-7, and no signature or result of another function of the library. The receipt lifetime stays the one named constant of DD-7, and the accepted capture event stays the one library constant of DD-2.
- The plan names the properties of the returned object.

`Get-UxApprovalReceiptByHash` rules:

1. Request check. The result is `$null` when `-ReceiptSha256` does not match `^[0-9a-f]{64}\z`, when `-Session` is empty, when `-WorkflowSlug` does not match `^[a-z0-9]+(?:-[a-z0-9]+)*\z`, or when `-Repository` differs, by ordinal comparison, from the repository key of `-RepositoryRoot`.
2. Candidates. The function reads `<store root>/<repository key>/<WorkflowSlug>/<gate>.<ReceiptSha256>.json` for each gate `G1` to `G4`, in that order, through `-ByteReader`. It reads no other path, lists no directory, and calls no write or directory-creation seam.
3. Candidate check. A readable candidate is returned only when all of the following hold; otherwise the next candidate is read:
   - the SHA-256 of the bytes read equals `-ReceiptSha256`;
   - no `Malformed` condition of DD-7 applies, other than the comparison of `created_at` with `-Now`, which this function does not make because it has no clock;
   - `created_at` and `expires_at` are strings in the form that `ConvertTo-UxInstant` accepts;
   - the `gate` field equals the gate of the file name;
   - `repository_sha256` equals the repository key of `-RepositoryRoot`, and `repository_root` equals the canonical form of `-RepositoryRoot`;
   - `workflow` equals `-WorkflowSlug`;
   - `session_id` equals `-Session`.
   Every comparison is ordinal and case-sensitive.
4. The result is `$null` when no candidate passes. The function raises no terminating error: an error from the reader or the parser gives `$null`.

Returned object. It has exactly these properties, each a `[string]`:

| Returned property (S3 name) | Source in the stored receipt (DD-5) |
| --- | --- |
| `gate` | `gate` |
| `option` | `option` |
| `repository` | `repository_sha256` (the repository key) |
| `workflow_slug` | `workflow` |
| `receipt_sha256` | not a stored field: the SHA-256 of the file bytes as read, lowercase hexadecimal |
| `session` | `session_id` |
| `recorded_at` | `created_at`, unchanged |
| `expires_at` | the effective expiry of DD-7: the earlier of the stored `expires_at` and `created_at` plus the receipt lifetime, rendered in the form `yyyy-MM-ddTHH:mm:ss.fffffffZ` |

`repository_root`, `prompt_sha256`, `runtime`, `capture_event`, `prompt_id`, `turn_id`, and `schema_version` are not returned.

Repository value. The merged library constrains the repository value only as a non-empty string (schema S1, `Get-UxStateFieldDefect`) that is equal by ordinal comparison in three places: the `repository` field of `ux-state.json`, `scope.repository` of the approval record (`SCOPE_MISMATCH`), and `repository` of the lookup result (`Get-UxReceiptMismatch`). The library writes no state and no record. This spec fixes the value as the repository key of DD-5:

- the capture hook writes it as `repository_sha256` (DD-5, unchanged) and does not read the `repository` field of `ux-state.json`;
- the lookup returns it as `repository`;
- the coordinator (`ux-skills-and-agents`) writes the value of `Get-UxApprovalRepositoryKey` for the worktree root to the `repository` field of `ux-state.json` and to `scope.repository` of each approval record. This is a cross-child requirement recorded in `## Contract Changes`.

The key is used and not `repository_root`, because the approval record is committed (D13) and `repository_root` is an absolute local path. A `ux-state.json` whose `repository` holds another value, for example the `fixture-owner/fixture-app` form of the wave-0 fixtures, receives `$null` from the lookup under rule 1, and the record is rejected with `RECEIPT_NOT_FOUND`.

Checks this function does not make, and where they are made:

- Expiry at the current time, `-NotBefore`, and `-UsedReceiptSha256` are not applied. The seam is also called at resumption for approvals that were consumed earlier, and schema S3 keeps such an approval valid after its receipt expires. `Test-UxApprovalRecord` applies expiry from the record's `approved_at` and `receipt.expires_at`, and with `-AtRecordTime` from the clock; because the returned `expires_at` is the effective expiry, a record that carries a later `receipt.expires_at` is `RECEIPT_MISMATCH`.
- Replay is detected by `Find-UxApprovalReceipt` when the coordinator records an approval (DD-7). The coordinator calls `Find-UxApprovalReceipt` first and copies the receipt reference (`receipt_sha256`, `session`, `recorded_at`, `expires_at`) from the result of `Get-UxApprovalReceiptByHash` for the found hash.

A hash alone is not consent: the function returns a receipt only when a receipt file with those bytes exists in the store for the requested repository, workflow, and session, and the only writer of the store is the capture hook on its accepted event (AC-24).

Disclosed limit: the repository key is derived from one worktree root, and the store is under one user profile. An approval record therefore validates only in the worktree root and under the user profile in which the owner typed the approval. In another clone, another worktree, or under another profile, the lookup returns `$null`.

Rationale: the upstream seam looks a receipt up by hash and session and compares eight named fields; DD-7 looks a receipt up by gate, option, and scope and returns stored names. An additive function with a fixed mapping satisfies the seam without a change to the stored receipt, to DD-7, or to the upstream library.

### DD-15 `.dev/ux/` record classification in the preimplementation gate (CD-2)

Current behavior, read from this branch: `Test-ImplementationPath` in `enforce-orchestration-preimplementation-gate.ps1` classifies every path that ends in `.json` as an implementation path unless it is a feature document path or a checkpoint literal. The Claude gate applies it to `tool_input.file_path`; the Codex gate also applies it to each path of an `apply_patch` file marker. A coordinator in a consuming repository therefore cannot write an approval record, an approval manifest, or `application-profile.json` through the gate without a ready `orchestrator-state.json`.

Exempt paths. Only the JSON record files that schemas S2 and S6 of the issue #1326 spec name are exempt:

| Record | Path form | Upstream schema |
| --- | --- | --- |
| Profile selection | `.dev/ux/application-profile.json` | S6 |
| Approval record | `.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json` | S2, S3 |
| Approval manifest | `.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.manifest.json` | S2, S4 |

The other S2 entries (`brief.md`, `corrections.md`, `handoff.md`, `alternatives/`, and `evidence/`) are not in the list. A Markdown file is not an implementation path today. A file under `alternatives/` or `evidence/` keeps its current classification by extension, so a `.json`, `.js`, or `.ts` file there stays an implementation path. The `.dev/ux/` tree as a whole is not exempt, and no code extension is exempt.

Match rule. The gate normalizes backslashes to forward slashes before classification. A normalized path is exempt only when both of the following hold:

1. No segment of the path, split on `/`, equals `..`.
2. The path matches this pattern with the case-sensitive operator `-cmatch`:

```text
(?:^|/)\.dev/ux/(?:application-profile\.json|[a-z0-9]+(?:-[a-z0-9]+)*/approvals/G[1-4]-[1-9][0-9]*(?:\.manifest)?\.json)\z
```

- End anchor: `\z`, so a trailing newline and any suffix do not match.
- Start anchor: the start of the string or a `/`, so `.dev` is a whole segment. The absolute spelling that the Write tool supplies matches as its repository-relative spelling does. The pattern is not anchored to a resolved worktree root, for the reason `Test-ImplementationPath` states for the checkpoint literals. Accepted widening, the same as for those literals: a path whose tail has this form below a nested folder or outside the workspace also matches.
- Slug: `[a-z0-9]+(?:-[a-z0-9]+)*`, the kebab-case rule of `Test-UxPattern -Form Slug`. Gate: `G1` to `G4`. Sequence: a positive integer with no leading zero, the rule `Resolve-UxApprovalRecordRejection` applies to the manifest file name.
- One slug segment and the literal `approvals` segment; no further nesting.

Location of the leg:

- New file `enforce-orchestration-preimplementation-gate-ux-records.ps1`, a pure dot-sourced helper with one function, `Test-OrchestrationGateUxRecordPath -NormalizedPath <string>`, returning `[bool]`. It reads no file, environment variable, or clock. It is byte-identical in `.claude/hooks/`, `.codex/hooks/`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/`, and stays at or below 500 lines. Both `core.json` manifests list it.
- `enforce-orchestration-preimplementation-gate.ps1`, in the Claude copy, the Codex copy, and the bundle copy of each: one guarded dot-source line in the form of the neighbouring siblings, and one call in `Test-ImplementationPath` after the checkpoint loop and before the extension test, which returns `$false` for an exempt path. No other statement of either gate changes. The Codex `apply_patch` marker scan calls `Test-ImplementationPath`, so it needs no second edit. Each gate file stays below the 700-line advisory tier and below the 800-line hard limit; the pattern and the rule are in the helper so that the gate files grow by these lines only.
- The bundle copy of each gate file equals its source copy.
- Line bound of the Codex gate file, read from this branch: `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` has 500 physical lines, and the test `parse-checks each root and bundled hook and keeps every file within 500 lines` of `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` requires that file and its bundle copy to have at most 500 physical lines. In the Codex gate file and its bundle copy, the dot-source line and the call are therefore added while an equal number of lines that hold no statement (blank separator lines or comment lines) are removed, so that the file stays at or below 500 physical lines. This removes no statement and changes no other statement. The bound of that suite is not edited. The suite does not cover the Claude gate file, which takes the added lines without a removal.

Scope of the exemption:

- It changes the path classification of the preimplementation gate only. A write to an exempt path is treated as the gate treats any path that is not an implementation path.
- It gives no approval authority. An approval record is valid only when `Test-UxApprovalRecord` confirms a matching owner receipt (DD-14); a record written without one is rejected with `RECEIPT_NOT_FOUND`.
- The write-boundary hook of DD-8, the receipt-store protection leg, and every other registry hook still evaluate the call. The helper file is referenced by the gate files only.

Staging decision: `git add` and `git commit` are not exempted. Reasons, read from the gate:

- `Test-ImplementationCommand` classifies every `git add` and `git commit` as an implementation command unless `Test-ExemptOrchestrationStagingCommand` accepts every pathspec operand. That predicate accepts directory-prefix trees only (`Get-OrchestrationBookkeepingTree` and the declared `bookkeeping_roots`); its contract admits no literal-file entry.
- D13 requires the durable records to be committed: the brief, alternatives, evidence, approval records, and handoff. A staging command for them names Markdown, image, and HTML files and folders, and a pathless commit is judged on the whole staged index. The path list above covers none of those. A staging exemption that met D13 would need more than these paths.
- A consuming repository already has an owner-controlled route: a `bookkeeping_roots` entry in its `config/preimplementation-gate.json` (the bookkeeping leg). That entry is a directory prefix and covers code files below it, so this feature does not add it as a default.

Limitation recorded: in a consuming repository, staging and committing `.dev/ux/` records stays an implementation command. It is admitted when `orchestrator-state.json` is ready or when the repository declares a bookkeeping root. The child that implements the commit step of the coordinator reconciles against this limitation in its Phase 0.

Brief: the execution-environment brief gains one item under `## Hook Execution Context` that names the helper file, the exempt path forms, the `..` rule, the statement that the exemption gives no approval authority, and the statement that staging is not exempted. The item is added to each byte-identical copy named in `## Purpose and Maintenance` of the brief, and one line per new parity suite is added under `## Contract Tests That Pin Mirrored Files`.

Rationale: the upstream spec defers the classification to this child, and a coordinator that cannot write the record files cannot record an approval. A closed list of record file names keeps code files under `.dev/ux/` inside the gate.

### DD-16 Upstream accessors, state existence seam, and path matching

Facts read from the merged library: `UxWorkflow.psm1` exports no function that returns the content of `ux-state.json`. `Read-UxStateDocument -StatePath <string> -ByteReader <scriptblock>`, exported by `UxGateState.psm1`, is the only accessor that returns it; the result is an object with `State` (a case-sensitive hashtable, or `$null`), `ReasonCode` (`STATE_MISSING`, `STATE_MALFORMED`, or `$null`), and `Detail`. It checks `artifact_type` and the `gates` object and no other field. `Read-UxGateState` returns `STATE_MISSING` both for an absent file and for a file the byte reader cannot read. The library exports no path-matching function, and the upstream spec defines no semantics for `*` and `**`.

Workflow slug and gate state:

- The capture hooks and the boundary hooks import `UxGateState.psm1` directly, in the import form each runtime uses for `UxWorkflow.psm1`, and call `Read-UxStateDocument` once per resolved worktree.
- The workflow slug is `State['workflow_slug']`. The hook accepts it only when it is a string that matches `^[a-z0-9]+(?:-[a-z0-9]+)*\z`, because it becomes a store path segment; any other value is an invalid state (DD-6 internal failure; DD-8 `UX_BOUNDARY_STATE_UNREADABLE`).
- The boundary hook passes the same `State` to `Get-UxGateState -State` for the permitted scope, so the file is read once. It does not call `Read-UxGateState`.
- The upstream library is not edited. The direct import of `UxGateState.psm1` and the use of `Read-UxStateDocument` are recorded in `## Contract Changes` as a dependency of this feature.

State existence seam. DD-6 and DD-8 distinguish an absent `ux-state.json` from an unreadable one, which the upstream accessors do not. Each entry function takes a `-StateExists` scriptblock seam: it takes the state path and returns `$true` when a file exists at that path and `$false` otherwise. The production default tests for a leaf file at the literal path. The hook calls it before `Read-UxStateDocument`:

| `-StateExists` result | `Read-UxStateDocument` result | Meaning | DD-6 (capture) | DD-8 (boundary) |
| --- | --- | --- | --- | --- |
| `$false` | not called | no run active | row "no `ux-state.json`" | row "No `ux-state.json`" |
| `$true` | `State` returned, valid slug | run active | write | rules by gate state |
| `$true` | `STATE_MISSING` or `STATE_MALFORMED`, or an invalid slug | state unreadable or invalid | internal failure | `UX_BOUNDARY_STATE_UNREADABLE` |
| throws | called as for `$true` | presence unknown, treated as present | as the state read decides | as the state read decides |

A directory at the state path is not a file, so it is the first row.

Path matching. The policy file holds one pure function, `Test-UxWriteBoundaryPathMatch -Path <string> -Pattern <string>`, returning `[bool]`. `Get-UxWriteBoundaryPathClass` uses it for every `production_paths` and `preview_paths` entry.

- Normalization. Backslashes become forward slashes in the path and in the pattern. The entry file collapses `.` and `..` segments of a target lexically, with no file-system access, and makes the target relative to the resolved worktree root before classification; a target outside that root is an other path. A pattern that ends in `/` is read as that pattern followed by `**`.
- Segments. Path and pattern are split on `/`. The match is anchored: the whole path matches the whole pattern.
- `**` as a whole pattern segment matches zero or more whole path segments.
- `*` inside a segment matches zero or more characters of that one segment and never a `/`. Adjacent `*` characters inside a segment that is not exactly `**` act as one `*`.
- Every other character is literal, including `?`, `[`, `]`, `{`, and `}`. A leading `.` in a segment is not special.
- Comparison is ordinal and case-sensitive on every platform.
- A path that is empty, or that holds an empty, `.`, or `..` segment when it reaches the function, matches no pattern.
- Malformed pattern: an empty pattern, a pattern that starts with `/` or a drive prefix, and a pattern with an empty, `.`, or `..` segment. A profile that holds a malformed pattern is treated as an unreadable profile (DD-8, `UX_BOUNDARY_STATE_UNREADABLE`), so a malformed pattern does not open a boundary.

Boundary cases that the tests cover:

| Pattern | Matches | Does not match |
| --- | --- | --- |
| `src/**` | `src`, `src/a.ts`, `src/a/b/c.ts` | `srcx/a.ts`, `lib/src/a.ts`, `SRC/a.ts` |
| `src/*` | `src/a.ts`, `src/.env` | `src`, `src/a/b.ts` |
| `src` | `src` | `src/a.ts` |
| `**/fixture.ts` | `fixture.ts`, `a/fixture.ts`, `a/b/fixture.ts` | `a/fixture.tsx` |
| `a/**/b` | `a/b`, `a/x/b`, `a/x/y/b` | `a/xb`, `a/b/c` |
| `**` | every non-empty normalized path | the empty path |
| `src/*.ts` | `src/a.ts`, `src/.ts` | `src/a.tsx`, `src/a/b.ts` |
| `src/a*b*.ts` | `src/ab.ts`, `src/axbx.ts` | `src/a/b.ts` |
| `.storybook/**` | `.storybook/main.js` | `storybook/main.js` |
| `previews/` | `previews`, `previews/a.html` | `previews-old/a.html` |
| `src/[ab].ts` | `src/[ab].ts` | `src/a.ts` |
| `src/**` (path passed to the function uncollapsed) | none of the paths in the next column | `src/../lib/a.ts`, `src/./a.ts`, `src//a.ts` |

A target written as `src/../src/main/a.ts` is collapsed to `src/main/a.ts` by the entry file and is then classified by the patterns. A path in backslash form is classified as its forward-slash form (AC-33).

Disclosed limit: on a file system that ignores case, a path spelled in another case reaches the same file and is not matched; it is listed in `## Enforcement Limits`.

The planner may reuse the glob matcher under `.claude/lib/blast-radius/` only when it meets every row of the table and the malformed-pattern rule; otherwise the policy file implements the rule.

Rationale: the shipped profiles use `<folder>/**` patterns, the entry and policy files must agree on one rule, and an unanchored or case-insensitive rule would classify paths the profile author did not name.

## Behavior

Approval capture:

1. The owner types `/ux-approve G2 option-b` (Claude or Codex) or `$ux-approve G2 option-b` (Codex).
2. The runtime's capture hook parses the envelope, checks the accepted capture event, and applies the fixed form (DD-4).
3. On a match the hook resolves the worktree, tests for the state file through the existence seam, reads the workflow slug from `ux-state.json` through `Read-UxStateDocument` (DD-16), builds the receipt, and writes it create-new to the store (DD-5).
4. The hook emits context text per DD-6 and exits 0.
5. The coordinator calls `Find-UxApprovalReceipt` (DD-7). It records an approval only on `Found`, and stores `receipt_sha256` in the approval record. Recording is owned by `ux-skills-and-agents`.
6. When the coordinator validates a record with `Test-UxApprovalRecord`, and when it resumes a run with `Get-UxResumptionReport`, it passes the scriptblock of `Get-UxApprovalReceiptLookup` as `-ReceiptLookup` (DD-14).

`.dev/ux/` record writes:

1. The coordinator writes `.dev/ux/application-profile.json`, an approval record, or an approval manifest with a file tool.
2. `Test-ImplementationPath` of the preimplementation gate calls `Test-OrchestrationGateUxRecordPath` and classifies an exempt path as not an implementation path (DD-15). Any other path under `.dev/ux/` keeps its classification.
3. A `git add` or `git commit` of those files is classified as before (DD-15, `Staging decision`).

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
| `Get-UxApprovalRepositoryKey` | Repository key of DD-5 for a repository root; the `repository` value of DD-14. |
| `Get-UxApprovalReceiptByHash` | Lookup by receipt hash and session per DD-14; returns the S3-named receipt object or `$null`. |
| `Get-UxApprovalReceiptLookup` | Returns the scriptblock that is passed as `-ReceiptLookup` to `Test-UxApprovalRecord` and `Get-UxResumptionReport` (DD-14). |
| `Get-UxApprovalReceiptPolicy` | Read-only accessor with no parameters (DD-14); returns one object that holds the receipt lifetime, the supported `schema_version`, and the accepted capture event for each runtime, read from the module constants at call time. |

`Get-UxApprovalReceiptPolicy` is exported from `UxApprovalReceipt.psm1` so that `UxApprovalReceiptLookup.psm1` reads those constants from one place. The functions listed above it are unchanged in name, signature, and purpose.

Signatures of the DD-14 functions are stated in DD-14. Call shape of the seam: the upstream library invokes the scriptblock with `receipt_sha256` and `session` as two positional arguments.

Hook helper functions added by DD-15 and DD-16:

| Function | File | Purpose |
| --- | --- | --- |
| `Test-OrchestrationGateUxRecordPath -NormalizedPath <string>` | `enforce-orchestration-preimplementation-gate-ux-records.ps1` | Returns `$true` for an exempt `.dev/ux/` record path (DD-15). |
| `Test-UxWriteBoundaryPathMatch -Path <string> -Pattern <string>` | `ux-write-boundary-policy.ps1` | Path matching of DD-16. |

Synthetic examples (fixtures, not real approvals):

- Claude envelope fixture: `{"hook_event_name":"UserPromptExpansion","expansion_type":"slash_command","command_name":"ux-approve","command_args":"G2 fixture-option-b","prompt":"/ux-approve G2 fixture-option-b","session_id":"fixture-session-1","cwd":"<fixture worktree>"}`. Expected: one receipt with `gate` `G2`, `option` `fixture-option-b`, `runtime` `claude`, `capture_event` `UserPromptExpansion`; context text naming `G2`, `fixture-option-b`, and the hash.
- Codex envelope fixture: `{"prompt":"$ux-approve G3 fixture-option-a","session_id":"fixture-session-2","turn_id":"fixture-turn-1"}`. Expected: one receipt with `runtime` `codex`, `capture_event` `UserPromptSubmit`, and `turn_id` `fixture-turn-1`.
- Boundary fixture: a Claude `Edit` of a declared production path while the fixture state records G3 approved and G4 not approved. Expected: deny text starting `UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4`.
- Model invocation fixture: `{"hook_event_name":"PreToolUse","tool_name":"Skill","tool_input":{"skill":"ux-approve","args":"G2 fixture-option-b"}}`. Expected: deny text starting `UX_APPROVE_MODEL_INVOCATION_BLOCKED:`, and no receipt.
- Rejected Claude envelope fixture: the Claude envelope fixture above with `"expansion_type":"mcp_prompt"`. Expected: no receipt and no output.
- Lookup-by-hash fixture: a fixture receipt with `gate` `G2`, `option` `fixture-option-b`, `workflow` `fixture-flow`, `session_id` `fixture-session-1`, `created_at` `2027-01-01T10:00:00Z`, and `expires_at` `2027-01-01T11:00:00Z`, served by a fixture byte reader at `<fixture store root>/<fixture repository key>/fixture-flow/G2.<hash of the fixture bytes>.json`. Expected result of `Get-UxApprovalReceiptByHash` for that hash and `fixture-session-1`: `gate` `G2`, `option` `fixture-option-b`, `repository` equal to the fixture repository key, `workflow_slug` `fixture-flow`, `session` `fixture-session-1`, `recorded_at` `2027-01-01T10:00:00Z`, and `expires_at` the instant `2027-01-01T11:00:00Z`. The same call with `fixture-session-2` returns `$null`.
- Gate classification fixtures: `.dev/ux/fixture-flow/approvals/G2-1.json` and `.dev/ux/fixture-flow/approvals/G2-1.manifest.json` are not implementation paths; `.dev/ux/fixture-flow/approvals/G2-1.ps1`, `.dev/ux/fixture-flow/notes.json`, and `.dev/ux/../ux/application-profile.json` are implementation paths.

## Data & State

- The receipt store is the only state this feature writes. It is outside every repository, is never committed, and is append-only by construction (create-new files, no in-place update).
- The boundary hook, the model-invocation hook, both lookups (DD-7 and DD-14), and the gate helper of DD-15 write no state.
- The `repository` value of a UX run is the repository key (DD-14). It is the same value in `repository_sha256` of the receipt, in the `repository` field of `ux-state.json`, and in `scope.repository` of the approval record.
- Invariants: `repository_sha256` equals the repository key in the path; the receipt id in the file name equals the SHA-256 of the file bytes; `expires_at` equals `created_at` plus the lifetime.
- Migration: none. No existing artifact changes shape.

## Upstream Contracts Consumed

The names below are the planned names from `## Planned Contract Names` of the epic manifest. They are owned by `ux-run-state-and-approval-manifest` (issue #1326). That child is merged into `epic/ux-gated-workflow-integration`; the function names, call shapes, and accessors this feature uses are stated in DD-14 and DD-16 as read from the merged library.

| Contract | Planned name | Use in this feature |
| --- | --- | --- |
| Run-state artifact | `artifact_type: "ux-state"`, `artifacts/orchestration/ux-state.json` | Its presence in the resolved worktree switches the capture hook and the boundary rules on. It holds the gate state and, by assumption, the workflow slug and the profile reference. |
| Shared library | `.claude/lib/ux-workflow/UxWorkflow.psm1`: gate-state query (`Get-UxGateState`), application-profile read (`Get-UxApplicationProfile`); `.claude/lib/ux-workflow/UxGateState.psm1`: `Read-UxStateDocument` | Called by the boundary hook (gate state, path classes) and, for the state content and the workflow slug, by the boundary and capture hooks through `Read-UxStateDocument` (DD-16). |
| Receipt lookup seam | `-ReceiptLookup` of `Test-UxApprovalRecord` and `Get-UxResumptionReport` | Satisfied by the scriptblock of `Get-UxApprovalReceiptLookup` (DD-14). |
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
9. The `-ReceiptLookup` call shape in `Resolve-UxApprovalRecordRejection` and the field comparisons of `Get-UxReceiptMismatch`, against the seam facts of DD-14.
10. `Read-UxStateDocument` in the export list of `UxGateState.psm1`, with its parameters and result shape, against DD-16.
11. `Test-ImplementationPath` in the Claude and Codex gate files, the call site of the Codex `apply_patch` marker scan, and the rows of `enforce-orchestration-preimplementation-gate.Parity.Cases.ps1` and of the gate suites that name a `.dev/ux/` path, against DD-15.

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
| Receipt lookup for the upstream seam (CD-1, coordinator decision) | "a receipt lookup function consumed by the coordinator" (Planned Contract Names); "The real lookup is supplied by `ux-approval-capture-and-write-boundaries`" (issue #1326 spec, S3) | `Get-UxApprovalReceiptByHash` and `Get-UxApprovalReceiptLookup` (DD-14), additive to `Find-UxApprovalReceipt`. Field mapping: `repository_sha256` to `repository`, `workflow` to `workflow_slug`, `session_id` to `session`, `created_at` to `recorded_at`, the effective expiry to `expires_at`, and the hash of the file bytes to `receipt_sha256`. The coordinator passes the scriptblock of `Get-UxApprovalReceiptLookup` as `-ReceiptLookup`. |
| Repository value of a UX run | `repository`: non-empty string (issue #1326 spec, S1 and S3) | The repository key of DD-5, returned by `Get-UxApprovalRepositoryKey`. The coordinator (`ux-skills-and-agents`) writes it to the `repository` field of `ux-state.json` and to `scope.repository` of each approval record. Any other value makes the lookup return `$null` (DD-14). |
| `.dev/ux/` write classification (CD-2, coordinator decision) | Deferred to this child (issue #1326 spec, Orchestrator Decisions item 1) | The preimplementation gate classifies `.dev/ux/application-profile.json` and `.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json` and `.manifest.json` as not implementation paths (DD-15). No other `.dev/ux/` path changes, and `git add` and `git commit` are not exempted. A child whose coordinator commits `.dev/ux/` records reconciles against the DD-15 limitation. |
| State accessor | "gate-state query" in `UxWorkflow.psm1` | This feature also imports `UxGateState.psm1` directly and calls `Read-UxStateDocument` (DD-16). The upstream library is not edited. A change to that export is a contract change for this feature. |
| Profile path pattern semantics | "repository-relative glob patterns" (issue #1326 spec, S5) | The matching rule of DD-16. A child that writes or documents profile patterns uses that rule. |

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
- Bash writes through the modelled commands with literal operands are denied on the same rules; an unresolvable operand on a modelled command is denied while a run is active, until G1 to G4 are all approved and current (AC-36).
- Visible agent writes to the receipt store through the same tools and modelled commands are denied at all times.
- `Test-UxApprovalRecord` rejects a record for which the DD-14 lookup returns `$null` or a receipt that differs in any compared field. This holds wherever the coordinator passes the DD-14 scriptblock as `-ReceiptLookup`.

Changed by DD-15 (a classification, not an enforcement): the preimplementation gate no longer requires a ready `orchestrator-state.json` for a file-tool write to an exempt `.dev/ux/` record path. The exemption gives no approval authority.

Agent policy only (not enforced):

- The coordinator passing the DD-14 scriptblock, and not another scriptblock, as `-ReceiptLookup`.
- Replay at resumption: `Get-UxApprovalReceiptByHash` applies no `-NotBefore` and no used-hash list. Replay is detected by `Find-UxApprovalReceipt` when an approval is recorded.
- Approval validation in another clone, another worktree, or under another user profile: the lookup returns `$null` there, so a committed record does not validate outside the worktree root and profile in which the approval was typed (DD-14).
- Staging and committing `.dev/ux/` records: not exempted from the preimplementation gate (DD-15).
- A path below a nested folder, or outside the workspace, whose tail has an exempt `.dev/ux/` record form is also classified as exempt (DD-15, accepted widening).
- On a file system that ignores case, a preview or production path spelled in another case is not matched by the profile patterns (DD-16).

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
- A preimplementation-gate exemption for `git add` and `git commit` of `.dev/ux/` records, and any exemption for a `.dev/ux/` path other than the record forms of DD-15.
- Any edit to `.claude/lib/ux-workflow/` or its copies (DD-14, DD-16).
- Writing `ux-state.json` or an approval record. The coordinator (`ux-skills-and-agents`) writes the `repository` value that DD-14 fixes.

## Proposed File Inventory

Sizes are estimates in logical lines from the research inventory, adjusted for DD-2, the skill, and DD-14 to DD-16. Tier: G is below the 500-line guidance tier. Every new file is planned below 500 lines; the parity suites assert a line bound for the twin files. The two existing gate files that DD-15 edits stay below the 700-line advisory tier: the Claude gate file is above 500 lines today, and the Codex gate file has 500 physical lines today and keeps that bound (DD-15).

Production (source tree):

| File | Est. lines | Tier | Notes |
| --- | --- | --- | --- |
| `.claude/lib/ux-approval/UxApprovalReceipt.psm1` | 300 | G | Parser, builder, repository key, store root, writer, and the read-only accessor `Get-UxApprovalReceiptPolicy` (DD-14). |
| `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | 320 | G | `Find-UxApprovalReceipt` (DD-7), `Get-UxApprovalReceiptByHash`, and `Get-UxApprovalReceiptLookup` (DD-14). With DD-14 the split that Version 0.5 left conditional is taken. |
| `enforce-orchestration-preimplementation-gate-ux-records.ps1` in `.claude/hooks/` and `.codex/hooks/` | 70 each | G | Byte-identical twins (DD-15). Pure; one function. |
| `enforce-orchestration-preimplementation-gate.ps1` in `.claude/hooks/` and `.codex/hooks/` (existing, edited) | a few lines added to the Claude file; no net change in the Codex file | Claude file above G and below the 700-line tier; Codex file at 500 physical lines | One guarded dot-source line and one call in `Test-ImplementationPath` (DD-15). In the Codex file and its bundle copy, an equal number of lines that hold no statement are removed, because `legacy-codex-hook-contracts.Tests.ps1` bounds that file at 500 physical lines. |
| `.claude/hooks/record-ux-approval.ps1` | 150 | G | Claude `UserPromptExpansion` entry. |
| `.codex/hooks/record-ux-approval.ps1` | 170 | G | Codex `UserPromptSubmit` entry; published-or-self-hosted import form. |
| `.claude/hooks/ux-write-boundary-policy.ps1`, `.codex/hooks/ux-write-boundary-policy.ps1` | 290 each | G | Byte-identical twins. Includes `Test-UxWriteBoundaryPathMatch` (DD-16). |
| `.claude/hooks/ux-write-boundary-command.ps1`, `.codex/hooks/ux-write-boundary-command.ps1` | 300 each | G | Byte-identical twins. |
| `.claude/hooks/ux-write-boundary-command-scan.ps1`, `.codex/hooks/ux-write-boundary-command-scan.ps1` | 300 each | G | Byte-identical twins, loaded by the entry hooks before the Bash write-target file. Pure lexical helpers of that file: the operator scan and the lexical pass over the command text. |
| `.claude/hooks/ux-write-boundary-command-structure.ps1`, `.codex/hooks/ux-write-boundary-command-structure.ps1` | 340 each | G | Byte-identical twins, loaded by the entry hooks before the Bash write-target file. Pure structure reader of that file: `Read-UxWriteBoundaryCommandStructure` decides whether a command text holds plain forms only, and `ConvertTo-UxWriteBoundaryCommandBlindText` writes the three quote-blind texts of a text that does not. |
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
- The bundle copies of `enforce-orchestration-preimplementation-gate-ux-records.ps1` and of each edited gate file under `extensions/drm-harness/resources/claude-customizations/.claude/hooks/` and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/`, and the helper file in both `core.json` manifests (DD-15). If a suite pins the declared function list or the dot-source list of the gate files, its list gains the new entry.
- `extensions/drm-harness/resources/lib/ux-approval/UxApprovalReceipt.psm1` and `UxApprovalReceiptLookup.psm1` beside it, and the `ux-approval` entry in `VIRTUAL_RESOURCE_DIRECTORIES` of `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` and its Python mirror `scripts/dev_tools/push_down_codex_and_agents_customizations.py`.
- Both `core.json` manifests: `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json`.
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/shared.json`: the `SKILL.md` and `references/standard.md` paths of the `ux-approve` skill, listed where the `owner-directives` skill is listed the same way.
- `config/harness-parity-matrix.json`: entries for the capture registrations sharing one parity group, entries for the boundary registry hooks, the skill entry, a Claude-only entry for the DD-13 hook with the gap class `GAP:NOT-APPLICABLE:`, and the dispatcher registration entry renamed for its new matcher.
- `tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Claude.ps1` and `tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Codex.ps1`: an allow envelope and a deny envelope for the boundary hook; in the Claude corpus also an allow envelope and a deny envelope for the DD-13 hook.
- `quality-tiers.yml`: one entry with path `.claude/lib/ux-approval`, tier `T3`, and a rationale in the form of the neighbouring `.claude/lib` entries. The file exists at the repository root, and discovery rule R4 of `scripts/dev_tools/quality_tiers_contract.py` reports QT008 for a `.claude/lib/<name>` folder that holds a tracked file and has no entry. The module-form check `scripts.dev_tools.check_quality_tiers` exits 0 with the entry and the tracked library file present.
- The live-session verification record under `evidence/other/` (DD-13).
- The execution-environment brief, in each of its byte-identical copies (`.agents/skills/execution-environment/SKILL.md`, `.claude/skills/execution-environment/SKILL.md`, and the copy of each under `extensions/drm-harness/resources/codex-and-agents-customizations/` and `extensions/drm-harness/resources/claude-customizations/`): new items under `## Hook Execution Context` for the capture hooks, the boundary hook, and the `.dev/ux/` record leg of the preimplementation gate (DD-15), and one line per new parity suite under `## Contract Tests That Pin Mirrored Files` (research Finding I).

Records committed by the promotion step (edited by no task):

- `.dev/potential/promoted/2026-12-30-ux-approval-capture-and-write-boundaries.md`: the promotion record of this feature. The promotion step committed it on this branch before planning. It is outside the feature folder, it is part of the branch diff against the integration branch, and no plan task creates, edits, or removes it. Revision 0.9 correction: the record is already on the integration base, so it does not appear in the branch diff against the integration branch, and its absence from that diff is expected.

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
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.ByHash.Tests.ps1` | DD-14: returned property set and mapping; hash from the bytes read; effective expiry; each `$null` condition; read-only seam use; no clock, no used-hash list; repository key. |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Seam.Tests.ps1` | DD-14: the scriptblock of `Get-UxApprovalReceiptLookup` passed as `-ReceiptLookup` to the merged `Test-UxApprovalRecord` and `Get-UxResumptionReport`, with fixture records, manifests, state, and receipts served by a fixture byte reader. |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | DD-15: the exempt forms in repository-relative, absolute, and backslash-normalized spelling; negative rows for code files under `.dev/ux/`, unknown JSON names, look-alike folders, traversal, slug, gate, sequence, nesting, case, and suffix; gate decision rows for Claude `Write` and `Edit`; staging commands still classified. |
| `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | DD-15 on the Codex gate: `apply_patch` add, update, and move-to markers for exempt and non-exempt paths, a mixed patch, and staging commands. |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | DD-15: byte identity and line bound of the helper in every location, `core.json` listings, the guarded dot-source in both gates, gate bundle equality, and the brief item in every copy. |
| `tests/scripts/claude-hooks/ux-write-boundary-path-match.Tests.ps1` | DD-16: the boundary-case table, malformed patterns, and uncollapsed dot segments. Runs against both twin copies of the policy file. |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | Part file split from the parent suite `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` at a `Describe` boundary under AC-57. It holds cases that this inventory assigns to the parent: file tool path fields, Bash write commands, and the receipt store and reason codes. |
| `tests/scripts/claude-hooks/record-ux-approval.StateAndWorktree.Tests.ps1` | Part file split from the parent suite `tests/scripts/claude-hooks/record-ux-approval.Tests.ps1` at a `Describe` boundary under AC-57. It holds cases that this inventory assigns to the parent: the state existence seam and state read, the worktree rule of DD-6, and the store location. |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | Part file split from the parent suite `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` at a `Describe` boundary under AC-57. It holds cases that this inventory assigns to the parent: `apply_patch`, `Edit`, and `Write` targets, shell write commands, and the receipt store, reason codes, and transport. |
| `tests/scripts/codex-hooks/record-ux-approval.StateAndWorktree.Tests.ps1` | Part file split from the parent suite `tests/scripts/codex-hooks/record-ux-approval.Tests.ps1` at a `Describe` boundary under AC-57. It holds cases that this inventory assigns to the parent: the state existence seam and state read, the worktree rule of DD-6, the store location, and the library imports. |
| `tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1` | The lexical pass and the operator scan of `ux-write-boundary-command-scan.ps1`: comments, quoted substitution bodies, expanded heredoc bodies, backtick text, bodies without a closer, the descriptor-join operator before a substitution, and an operand with an escaped blank. Runs against both twin copies. |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` | Part file of `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` under AC-57. It holds cases that this inventory assigns to the parent: each modelled write command in each command position of the generated probe table, and the stated results for substitution bodies. Runs against both twin copies. |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1` | Case helper of the probe table part file (functions only): the write command, read-only command, and wrapper lists, the row builder with the expected result of each row, the row comparer, and the regression id list. |
| `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` | The structure reader of `ux-write-boundary-command-structure.ps1`: each plain form, each form outside the plain forms with its reason, the structure fields, the blind texts, and the help block statements. Runs against both twin copies. |
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | Part file of `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` under AC-57. It holds cases that this inventory assigns to the parent: the generated plain rows and excluded rows, the texts of the review findings F16 to F20, the texts of the preflight records, and the fail-closed read of a plain text on which the readings disagree. Runs against both twin copies. |

Existing test files edited (each is in this inventory; the edit is the one its plan task states):

| Test file | Edit |
| --- | --- |
| `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` | Two `$script:ReasonPrefix` rows, one for the boundary entry and one for the DD-13 hook. |
| `tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1` | One `$script:ReasonPrefix` row for the Codex boundary entry. |
| `tests/scripts/claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1` | One `$script:ExemptHook` row for `enforce-ux-write-boundary.ps1`; no row for the DD-13 hook. |
| `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` | The three twin file names added to `$script:IdenticalHelpers`. |
| `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` | `ux-write-boundary-command-scan.ps1` added to the twin rows, to the `core.json` rows of both manifests, and as one brief line row. |
| `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` | The `.claude/hooks` and `.codex/hooks` paths of `ux-write-boundary-command-scan.ps1` added to the boundary help block locations. |
| `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` | `ux-write-boundary-command-structure.ps1` added to the twin rows, to the `core.json` rows of both manifests, and as one brief line row. |
| `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` | `ux-write-boundary-command-structure.ps1` added to `$script:IdenticalHelpers`. |
| `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` | The `.claude/hooks` and `.codex/hooks` paths of `ux-write-boundary-command-structure.ps1` added to the boundary help block locations. |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1` | Path rows for the exempt forms and for the negative classes of DD-15, and command rows for `git add` and `git commit` of an exempt path, shared by the Claude and Codex runs of the behavioral parity suite. |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1` | Only the test `denies a .json write under .dev/ux/ with no ready checkpoint` changes. Its fixture path, `.dev/ux/fixture-checkout/approvals/G1-1.json`, has the approval-record form that DD-15 exempts, so the gate no longer denies it. The updated test names a `.dev/ux/` JSON path that is not an exempt record form and keeps both deny assertions (the `deny` decision and the `PREIMPLEMENTATION_GATE_BLOCKED` reason), so the deny behavior for a non-exempt `.dev/ux/` JSON path stays covered. No other test of the file changes. |
| `tests/scripts/claude-runtime/docs-authoring-roles.Registration.Tests.ps1` | The PreToolUse write-scope test no longer requires `enforce-docs-role-write-scope.ps1` to be the only hook of its group, because the boundary hook joins that group. |
| `extensions/drm-harness/test/lib/push-down/codex-agents-customizations.test.ts` | One test that the published paths contain the `ux-approval` library module. |
| `tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py` | Two tests of the `ux-approval` virtual resource directory. |

Existing suites updated or re-run: the two parity corpus files, `HarnessHookParity.RepoGate.Tests.ps1`, `HarnessParityMatrix.RepoGate.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, `codex-epic-runtime-contracts.Tests.ps1`, `authorize-root-epic-invocation.Tests.ps1` (unchanged, must still pass), `ClaudeLibModuleConvention.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, `hook-dependency-failure.Claude.Tests.ps1` (a reason-prefix row for each new Claude registry hook), `claude-settings.Tests.ps1` (unchanged; its dispatcher-matcher test requires the `Skill` addition), the push-down contract tests named in `## Contract Tests That Pin Mirrored Files` of the brief, the TypeScript and Python tests of `VIRTUAL_RESOURCE_DIRECTORIES`, and the Codex generator check.

## Constraints & Risks

- Synthetic fixtures only; every simulated approval prompt, receipt, state, and profile is labeled as a fixture in its data and in the test name or a comment.
- Receipts are never committed and live outside the workspace.
- Generated harness files change only through their sources and `Invoke-HarnessGeneration.ps1`; conflicts in generated files are resolved by regenerating (D3).
- Upstream contracts (issue #1326) are merged into the integration branch; Phase 0 verifies them there and records BLOCKED when an item is absent.
- The `ux-workflow` library and its copies are not edited by this feature. The four copies of each preimplementation gate helper and the copies of the brief stay in step; one plan task edits every copy of a mirror set.
- New risk (DD-15): a gate suite that pins `.dev/ux/` JSON paths as implementation paths would fail. Mitigation: Phase 0 item 11 lists such rows before the gate edit.
- New risk (DD-14): a coordinator that writes another `repository` value receives `RECEIPT_NOT_FOUND` for every record. Mitigation: the `## Contract Changes` row and `Get-UxApprovalRepositoryKey`.
- Tests create no file, read no real profile, and leave no environment variable, global, or location change (`## Test Isolation Checks` of the brief). Fixture paths are forward-slash relative strings with no drive letter (`## CI-Only Failure Classes`).
- Line coverage of at least 85% on each new PowerShell file, with no branch gate; files stay within the 500/700/800 line tiers.
- Fast mode: this child opens no pull request and merges directly into the integration branch; criteria that depend on CI are marked `(pending integration CI)`.
- Risks carried from the research Pre-Mortem: an entry file below the coverage threshold because its entry section runs only as a process (mitigation: logic in functions, entry sections of a few lines); a missed mirror, manifest line, parity entry, corpus envelope, or timeout sum (mitigation: one plan task per mirror set); a Phase 0 pass against names that change upstream later (mitigation: the contract-verification artifact).

Open items for the planner to confirm by reading (none changes a design decision):

- The harness source location of the `ux-approve` skill, and that the generator carries the Claude frontmatter key `disable-model-invocation` into the rendered Claude skill. If it does not, the plan records BLOCKED for that task and reports it, because the rendered file may not be hand-edited.
- Whether rules H1 and H2 of `HarnessHookParity.psm1` accept one parity group whose Claude member is a `UserPromptExpansion` registration and whose Codex member is a `UserPromptSubmit` registration.
- How `Get-HarnessTomlFeature` inventories a second hook under one Codex event (research Finding A), how the dispatcher registries are regenerated, and whether the Codex `core.json` generator discovers new hook files (research OQ-7).
- The supported non-blocking context output of a Codex PreToolUse hook for the `UX_WRITE_BOUNDARY_UNCOVERED:` text.
- Treatment of a Bash directory operand that contains governed paths, on the basis of the DD-16 rule (under it, `<folder>/**` matches `<folder>` itself). Path case sensitivity is settled by DD-16.
- Whether the glob matcher under `.claude/lib/blast-radius/` meets every boundary case of DD-16 (research Finding D); DD-16 states the condition for reuse.
- Whether a suite pins the declared function list or the dot-source list of the two preimplementation gate files, and which existing gate suites hold a row for a `.dev/ux/` path (Phase 0 item 11).
- The canonical form of `-RepositoryRoot` that `Get-UxApprovalRepositoryKey` hashes, which is the DD-5 rule and is shared by the writer and both lookups.

## Implementation Strategy

- Implementation scope: the library, the capture hooks, the boundary policy, command, and entry files, the `ux-approve` skill source, the registrations, the bundle and manifest entries, the parity matrix, the corpus files, and the brief. No change to the existing Codex epic hook or authority store.
- Added by Version 0.6: the DD-14 lookup functions in the receipt library, the DD-15 helper file with its call in both preimplementation gate files and their bundle copies, and the DD-16 accessors, existence seam, and path matcher. The `ux-workflow` library is not edited.
- New functions: those in `## API / CLI Surface`, `Get-UxWriteBoundaryPathClass` and `Get-UxWriteBoundaryDecision` in the policy file, a write-target function in the command file built on the shared command scanner, and one `Invoke-...Hook` function per entry file, including the DD-13 hook.
- Reused code (research Finding D): `HookPayload.psm1`, `ConvertTo-CodexFileEditInput`, the command scanner files, `Resolve-HookTargetWorktree`, and the seam style of `Write-RootEpicInvocationReceipt`.
- Dependency changes: none. No package is added.
- Logging: none beyond the hook context and deny text.
- Rollout: the hooks are inert without `ux-state.json`, a receipt-store target, or the `ux-approve` command. Destination repositories receive them through a push-down refresh after the extension release that carries them. Fallback for the capture event is described in DD-2.

## Acceptance Criteria

Approval capture and fixed form:

- [x] AC-01 (DD-1, DD-5) A fixture Claude `UserPromptExpansion` envelope for `/ux-approve G2 fixture-option-b`, with a fixture `ux-state.json` present, writes exactly one receipt through the write seam at `<store root>/<repository key>/<workflow slug>/G2.<receipt id>.json`, and the receipt holds every field listed in DD-5 with `runtime` `claude` and `capture_event` `UserPromptExpansion`.
- [x] AC-02 (DD-1, DD-5) A fixture Codex `UserPromptSubmit` envelope for the same form writes a receipt with the same field set, `runtime` `codex`, `capture_event` `UserPromptSubmit`, and the fixture `turn_id`, through the same library functions.
- [x] AC-03 (DD-4) The parser accepts each of `G1`, `G2`, `G3`, and `G4`, and rejects `G0`, `G5`, `g2`, a missing gate, a missing option, a doubled space, a leading space, text before the form, text after the option, a second line, and `/UX-APPROVE`; trailing whitespace after the option is accepted.
- [x] AC-04 (DD-4) The parser accepts an option of 1 character and of 64 characters, and rejects an option of 65 characters, an option that starts with `-`, and an option that holds an uppercase letter, an underscore, or a space.
- [x] AC-05 (DD-4) On Codex the `$ux-approve` prefix is accepted and any other prefix character is rejected; on Claude an envelope whose `command_name` is not exactly `ux-approve`, or whose `expansion_type` is not `slash_command`, writes no receipt.
- [x] AC-06 (DD-4) `prompt_sha256` equals the SHA-256 of the UTF-8 bytes of the delivered `prompt` string with no trimming: a fixture prompt with trailing whitespace and the same prompt without it produce different `prompt_sha256` values and both match the form.
- [x] AC-07 (DD-2) An envelope whose `hook_event_name` is not the accepted capture event of its runtime writes no receipt and produces no output, and each runtime's accepted event is read from one named constant in the library (a test that changes the constant changes the accepted event).
- [x] AC-08 (DD-5) `receipt_sha256` returned by the writer equals the SHA-256 of the bytes passed to the file seam, equals the receipt id in the file name, and is not a field of the receipt.
- [x] AC-09 (DD-5) The writer opens the file create-new: when the file seam reports that the file exists, no bytes are written and the hook reports that no receipt was written.
- [x] AC-10 (DD-5) The store root is `<user profile>/.drm-harness/ux-approval` from the profile seam; a store root that resolves inside the repository root fails the outside-repository assertion and no receipt is written; the library and the hooks read no environment variable for the store location.
- [x] AC-11 (DD-5) `repository_sha256` equals the SHA-256 of the canonical root of the worktree whose `ux-state.json` was resolved and equals the repository key path segment; `expires_at` equals `created_at` plus 60 minutes, with `created_at` taken from the injected clock.
- [x] AC-12 (DD-6) The capture hook on each runtime exits 0 and emits no block decision for a non-matching prompt, a matching prompt, an unparseable envelope, an invalid `ux-state.json`, and a write failure.
- [x] AC-13 (DD-6) A non-matching prompt produces no output; a match with no `artifacts/orchestration/ux-state.json` in the resolved worktree writes no receipt and emits context text that states that no UX run is active; an internal failure writes no receipt and emits context text that states that no receipt was written.
- [x] AC-14 (DD-6) After a write, the context text names the gate, the option, and `receipt_sha256`, and does not contain the store root or the receipt path.
- [x] AC-15 (DD-1) `.codex/hooks/authorize-root-epic-invocation.ps1` and `.codex/hooks/codex-authority-store.ps1` are unchanged, and `tests/scripts/codex-hooks/authorize-root-epic-invocation.Tests.ps1` passes without edits.

Lookup (UX-07, receipt side):

- [x] AC-16 (DD-7, UX-07 receipt side) `Find-UxApprovalReceipt` returns `Found` with the parsed receipt and its `receipt_sha256` for a fixture receipt that matches gate, option, repository root, and workflow and is unexpired.
- [x] AC-17 (DD-7, UX-07 receipt side) The lookup returns `Missing` with a null `Receipt` when the store directory is empty or absent, and when the only candidates carry a different option.
- [x] AC-18 (DD-7, UX-07 receipt side) The lookup returns `Expired` when `-Now` equals the effective expiry and `Found` one tick earlier; a fixture receipt whose `expires_at` was edited to a later instant is still `Expired` at `created_at` plus 60 minutes.
- [x] AC-19 (DD-7, UX-07 receipt side) The lookup returns `UnrelatedScope` for a fixture receipt whose `gate`, `repository_sha256`, `repository_root`, or `workflow` differs from the request, with one test case per field.
- [x] AC-20 (DD-7, UX-07 receipt side) The lookup returns `Malformed` for unparseable text, a missing required field, an unsupported `schema_version`, a receipt id that differs from the hash of the file bytes, a `capture_event` that is not the accepted event for the receipt's `runtime`, and a `created_at` later than `-Now`, with one test case per condition.
- [x] AC-21 (DD-7, UX-07 receipt side) The lookup returns `Replayed` when the receipt's hash is in `-UsedReceiptSha256` and when `created_at` is earlier than `-NotBefore`; a `created_at` equal to `-NotBefore` is not `Replayed`.
- [x] AC-22 (DD-7) With several fixture candidates, a `Found` candidate with the latest `created_at` is returned; with no `Found` candidate the status follows the order `Replayed`, `Expired`, `UnrelatedScope`, `Malformed`, then `Missing`; `Reason` is non-empty for every status other than `Found`.
- [x] AC-23 (DD-7) The lookup calls only the read and list seams and never a write or directory-creation seam, in every status case.
- [x] AC-24 (UX-07 receipt side) No function of the library returns `Found` or writes a receipt from an input that is an agent statement, a directive, or a hash alone: the only writer entry point is the capture hook on its accepted event, and the lookup takes no parameter that supplies a receipt by value.

Write boundary (UX-05, UX-06):

- [x] AC-25 (DD-8, UX-05) Against the synthetic `electron-react-sidecar` fixture with G3 not approved, a write to a declared preview path is denied with `UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PREVIEW_BEFORE_G3` and a write to a declared production path is denied with `UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4`, on Claude and on Codex.
- [x] AC-26 (DD-8, UX-05) With G3 approved and G4 not approved, a preview write is not denied and a production write is denied; with G4 approved, neither is denied; on Claude and on Codex.
- [x] AC-27 (DD-8, UX-06) With G3 approved and G4 not approved, a call that targets a preview path and a production path (a Codex `apply_patch` over both, and a Bash command with both operands) is denied, and the deny text lists the production path with its reason code and does not list the preview path.
- [x] AC-28 (DD-8) A path that matches both a preview pattern and a production pattern is classified as production.
- [x] AC-29 (DD-8) With no `artifacts/orchestration/ux-state.json` in the resolved target worktree and no receipt-store target, the boundary hook produces no output and exit 0 for every covered tool, including when the profile or the upstream library call would fail.
- [x] AC-30 (DD-8) With an unreadable or invalid fixture `ux-state.json`, a preview write and a production write are denied with `UX_BOUNDARY_STATE_UNREADABLE` and the deny text names `artifacts/orchestration/ux-state.json`; a path in neither class is not denied.
- [x] AC-31 (DD-8) An injected internal error while a run is active denies with `UX_BOUNDARY_INTERNAL_ERROR` and does not surface as a terminating error to the dispatcher.
- [x] AC-32 (DD-8) Claude `Write` and `Edit` read `tool_input.file_path` and `NotebookEdit` reads `tool_input.notebook_path`; a matched tool whose path field is absent or empty is denied with `UX_BOUNDARY_PATH_FIELD_MISSING` while a run is active and produces no output when no run is active.
- [x] AC-33 (DD-8) A Claude path with backslash separators is classified the same as its forward-slash form.
- [x] AC-34 (DD-8) Codex `apply_patch` is evaluated for every touched file across add, update, delete, and multi-file patches, and a rename is denied when either its source or its destination is denied; Codex `Edit` and `Write` are evaluated on their file path.
- [x] AC-35 (DD-8) For each modelled Bash write command (`>` and `>>` redirection, `cp`, `mv`, `tee`, `sed -i`, `touch`, `mkdir`, `rm`), a literal operand on a governed path is denied on the rules of AC-25 and AC-26, and the same command on an ungoverned path is not denied; `sed` without `-i` and a read-only command naming a governed path are not denied.
- [x] AC-36 (DD-8) A modelled Bash write command whose operand holds a variable, a substitution, or a glob, or a relative operand after a `cd` in the same command, is denied with `UX_BOUNDARY_TARGET_NOT_DERIVABLE` while a run is active and not all of G1 to G4 are approved and current. It is not denied with this code once G1 to G4 are all approved and current, and the denial returns when one of them has the recorded status `stale` or `reopened`. It produces no output when no run is active. A write to the approval receipt store stays denied in every state, within the limits stated in the spec of #1386 and in `docs/ux-gated-workflow.md`. (Changed on 2027-01-02 through #1386; the repository owner confirmed the change on that date.)
- [x] AC-37 (DD-8) The target worktree is resolved from the target path: an edit made from a session root into a sibling fixture worktree is evaluated against the sibling worktree's `ux-state.json`.
- [x] AC-38 (DD-8) A target under the receipt store root is denied with `UX_BOUNDARY_RECEIPT_STORE_WRITE` for Claude `Write` and `Edit`, Codex `apply_patch`, and a modelled Bash command with a literal or `~/` operand, both with and without a `ux-state.json` in the worktree.
- [x] AC-39 (DD-8) Every deny text starts with `UX_WRITE_BOUNDARY_BLOCKED:` followed by a reason code from the DD-8 table, and the first code is that of the first denied target in call order.
- [x] AC-40 (DD-10) While a run is active, a Bash command in a recognized uncovered form (for example `sh fixture-build.sh`) is not denied, produces context text starting with `UX_WRITE_BOUNDARY_UNCOVERED:`, and causes no write; with no run active it produces no output.
- [x] AC-41 (DD-8) The policy file and the Bash write-target file are byte-identical across `.claude/hooks`, `.codex/hooks`, and both bundle hook folders, and `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` fails when any copy differs.

Skill, registration, and distribution:

- [x] AC-42 (DD-2, DD-3) A `ux-approve` skill exists at its harness source and in its rendered Claude and Codex locations, the Claude copy carries `disable-model-invocation: true`, and `HarnessGeneration.RepoGate.Tests.ps1` passes with no generated file edited by hand.
- [x] AC-43 (DD-3) The skill text states that a receipt was recorded only when the hook's context text names a `receipt_sha256`, and that only the `ux-orchestrate` coordinator records an approval after a lookup.
- [x] AC-44 (DD-2, DD-3) `.claude/settings.json` registers `record-ux-approval.ps1` under `UserPromptExpansion` with the matcher `ux-approve` and registers no `UserPromptSubmit` hook for approval capture; `.codex/config.toml` registers `record-ux-approval.ps1` under `UserPromptSubmit` beside the existing epic hook; each bundle copy has equal text.
- [x] AC-45 (DD-3, DD-8) `enforce-ux-write-boundary.ps1` is listed in `.claude/hooks/pretooluse-dispatch.json` and `.codex/hooks/pretooluse-dispatch.json` in a group that admits the DD-8 tools, each runtime still has one PreToolUse registration, the Codex dispatcher timeout equals the sum of the registry hook timeouts, and `PreToolUseDispatch.Parity.Tests.ps1` passes with an allow envelope and a deny envelope for the hook in each corpus file.
- [x] AC-46 (DD-3) `config/harness-parity-matrix.json` holds an entry for each new registration and for the skill, `HarnessHookParity.RepoGate.Tests.ps1` and `HarnessParityMatrix.RepoGate.Tests.ps1` pass, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift.
- [x] AC-47 (DD-11) Both `core.json` manifests list the capture hooks, the boundary hook files, the library, and the skill; the pack-manifest completeness, resource-contract, and dependency-closure tests named in `## Contract Tests That Pin Mirrored Files` of the brief pass; and the Codex generator check passes.
- [x] AC-48 (DD-11) `ux-approval` is an entry of `VIRTUAL_RESOURCE_DIRECTORIES` in the TypeScript source and its Python mirror, the library is stored under `extensions/drm-harness/resources/lib/ux-approval/`, and the Codex hooks import it through the published-or-self-hosted form that the dependency-closure test recognizes.
- [x] AC-49 (DD-11) The execution-environment brief carries the new `## Hook Execution Context` items and the new parity-suite lines, its copies named in `## Purpose and Maintenance` are byte-identical, and the existing wording suites of the brief pass.

Documentation and limits:

- [x] AC-50 (DD-12) The help blocks of the capture hooks and the boundary hook files, the `ux-approve` skill text, and the brief each state that the receipt prevents fabrication by assertion, that it is not cryptographic authentication, that a process that writes the store directly is not prevented, and that the controls are policy-level; `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` fails when any statement is absent from any location.
- [x] AC-51 (DD-10, UX-05) The uncovered path classes of `## Enforcement Limits` are listed in a section of the `ux-approve` skill text and in the boundary hook help blocks, separately from the covered tools, and the skill text states that `ux-orchestrate` carries the list and that the coordinator records uncovered events per run.
- [x] AC-52 (DD-9) The skill text and the boundary hook help state that editing `ux-state.json` alone can open a boundary and that receipt-backed gate state is not implemented.

Upstream contracts, fixtures, and quality gates:

- [x] AC-53 Phase 0 writes a contract-verification artifact under `evidence/other/` that records, for every item of the Phase 0 list in `## Upstream Contracts Consumed`, the file and symbol it was read from on `epic/ux-gated-workflow-integration`, or BLOCKED when the item is absent, and reconciles any `## Contract Changes` section of the upstream spec (issue #1326) name by name; no production edit starts while an item is BLOCKED.
- [x] AC-54 Every simulated approval prompt, receipt, state, and profile in the tests carries the word `fixture` in its data and in the test name or a comment, and no test writes or reads a receipt under a real user profile.
- [x] AC-55 The new suites create no file, pass file content, directory listings, the profile path, and the clock through seams, and `Invoke-PoshQCLeakScan` reports no finding for them.
- [x] AC-56 Each new PowerShell production file under `.claude/hooks`, `.claude/lib`, and `.codex/hooks` has at least 85% line coverage in the local launcher `pester` gate of the final QA loop, read from `artifacts/pester/powershell-coverage.xml`; no file is excluded from measurement.
- [x] AC-57 Each new production and test file is below 500 logical lines, or the plan records the split point taken; no file is at or above 700 logical lines.
- [x] AC-58 New library modules pass `ClaudeLibModuleConvention.Tests.ps1`, and new hook files pass `hook-dependency-guard-completeness.Tests.ps1`.
- [ ] AC-59 The new suites under `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks` pass in the job `poshqc / PowerShell hook suites (Linux)` on a case-sensitive file system (pending integration CI)
- [ ] AC-60 The new suites pass in the Windows PowerShell QC shard jobs, the aggregator `poshqc / PowerShell QC` reports each new production file at or above 85% line coverage, and `poshqc / PowerShell QC static` reports no leak-scan finding (pending integration CI)
- [ ] AC-61 The extension tests that cover `VIRTUAL_RESOURCE_DIRECTORIES` pass on `ubuntu-latest` and `windows-latest`, and the Python contract tests pass in the `quality-checks7` jobs (pending integration CI)
- [ ] AC-62 `CI Required Gate` is green on the integration branch head that contains this feature (pending integration CI)

Model invocation denial and handler-side check:

- [x] AC-63 (DD-13) A fixture Claude PreToolUse envelope with `tool_name` `Skill` is denied, with deny text starting `UX_APPROVE_MODEL_INVOCATION_BLOCKED:` and the Claude deny decision at exit 0, when `tool_input.skill` is `ux-approve`, `/ux-approve`, a plugin-qualified `fixture-plugin:ux-approve`, `UX-APPROVE`, or `ux-approve` with surrounding whitespace; the deny holds with and without `tool_input.args`, with and without `agent_id`, and with and without a fixture `ux-state.json`.
- [x] AC-64 (DD-13) The same hook produces no output and exit 0 for another skill name, for a name that only contains `ux-approve` (`ux-approve-fixture`, `fixture-ux-approve`), for a `tool_name` other than `Skill`, for an absent `tool_input`, for a `skill` field that is absent, empty, or not a string, and for an injected run-time error, which does not surface as a terminating error; the hook reads no environment variable and writes nothing.
- [x] AC-65 (DD-3, DD-11, DD-13) `enforce-ux-approve-typed-invocation.ps1` is listed in `.claude/hooks/pretooluse-dispatch.json` in a group whose matcher is `Skill`; the dispatcher matcher in `.claude/settings.json` admits `Skill` and `.claude/settings.json` still holds one PreToolUse registration; each file equals its bundle copy; the Claude `core.json` lists the hook; no file of that name exists under `.codex/hooks`; the parity matrix holds a Claude-only entry for the hook with the gap class `GAP:NOT-APPLICABLE:` and the renamed dispatcher entry; `PreToolUseDispatch.Parity.Tests.ps1` passes with an allow envelope and a deny envelope for the hook in the Claude corpus; and `hook-dependency-failure.Claude.Tests.ps1` passes with a reason-prefix row for the hook.
- [x] AC-66 (DD-2, DD-4) The Claude capture hook itself rejects, with no receipt and no output, an envelope whose `expansion_type` is `mcp_prompt` or absent, and an envelope whose `command_name` is absent or is `fixture-plugin:ux-approve`, `ux-approve-fixture`, `fixture-ux-approve`, or `UX-APPROVE`, in each case with every other field of a matching envelope; the matched text is built from `command_name` and `command_args`, so a `prompt` that carries text before the command still matches, and an empty `command_args` does not.

Receipt lookup by hash (CD-1, DD-14):

- [x] AC-67 (DD-14) For a fixture receipt served by a fixture byte reader, `Get-UxApprovalReceiptByHash` returns an object whose properties are exactly `gate`, `option`, `repository`, `workflow_slug`, `receipt_sha256`, `session`, `recorded_at`, and `expires_at`, each a string, with the values of the DD-14 mapping table: `repository` equals the stored `repository_sha256`, `workflow_slug` the stored `workflow`, `session` the stored `session_id`, and `recorded_at` the stored `created_at`.
- [x] AC-68 (DD-14, DD-5) The returned `receipt_sha256` equals the SHA-256 of the bytes the reader supplied and equals the requested hash; the fixture receipt file holds no `receipt_sha256` field, and a fixture file that holds such a field with another value does not change the returned value.
- [x] AC-69 (DD-14, DD-7) The returned `expires_at` is the effective expiry: for a fixture receipt whose stored `expires_at` was edited to a later instant it equals `created_at` plus the receipt lifetime, and for a fixture receipt whose stored `expires_at` is earlier than that it equals the stored value.
- [x] AC-70 (DD-14) `Get-UxApprovalReceiptByHash` returns `$null`, and raises no terminating error, in each of these cases, with one test case per condition: no file at any candidate path; unparseable bytes; a missing required field; an unsupported `schema_version`; a `capture_event` that is not the accepted event for the receipt's `runtime`; a `created_at` or `expires_at` that is not in the accepted form; bytes whose hash differs from `-ReceiptSha256`; a `session_id` that differs from `-Session`; a `workflow` that differs from `-WorkflowSlug`; a `repository_sha256` or a `repository_root` that differs from the request; a receipt stored under another repository key; a `gate` field that differs from the gate of the file name; a `-Repository` that differs from the repository key of `-RepositoryRoot`; a `-ReceiptSha256` that is not 64 lowercase hexadecimal characters; an empty `-Session`; a `-WorkflowSlug` that is not kebab-case; and a byte reader that throws.
- [x] AC-71 (DD-14) `Get-UxApprovalReceiptByHash` calls the byte reader only for the candidate paths of DD-14 rule 2 and calls no list, write, or directory-creation seam; it takes no clock, not-before, or used-hash parameter, and it returns a fixture receipt whose `created_at` and effective expiry are instants of a past year.
- [x] AC-72 (DD-14) The scriptblock returned by `Get-UxApprovalReceiptLookup`, invoked with two positional arguments, returns the result of `Get-UxApprovalReceiptByHash` for those arguments; passed as `-ReceiptLookup` to the merged `Test-UxApprovalRecord` with a fixture record (`-AllowFixture`) whose `scope.repository` is the fixture repository key and whose receipt reference was copied from the lookup result, the result is `Valid` true.
- [x] AC-73 (DD-14, UX-07 receipt side) With the same scriptblock, the merged `Test-UxApprovalRecord` returns `RECEIPT_NOT_FOUND` for a fixture record whose `receipt.session` differs from the stored `session_id`, for a fixture record whose `receipt.receipt_sha256` names no stored file, and, with a scriptblock built with `-Repository fixture-owner/fixture-app`, for a fixture record and an expected repository of that value; and returns `RECEIPT_MISMATCH` for a fixture record whose `option` differs from the stored option (checked with that option as the expected option) and for a fixture record whose `receipt.expires_at` is later than the effective expiry.
- [x] AC-74 (DD-14) With the same scriptblock and a fixture `ux-state.json` whose `repository` is the fixture repository key, the merged `Get-UxResumptionReport` reports the approved fixture gate as a decision with `Valid` true; with a fixture state whose `repository` is another value the decision has `Valid` false.
- [x] AC-75 (DD-14, DD-5) `Get-UxApprovalRepositoryKey` returns, for a fixture repository root, the value that the writer stores as `repository_sha256` and uses as the repository key path segment, and the value that `Get-UxApprovalReceiptByHash` returns as `repository`.
- [x] AC-76 (DD-14, CD-1) The stored receipt holds the field set of DD-5 and no field named `receipt_sha256`, `repository`, `workflow_slug`, `session`, or `recorded_at`; AC-16 to AC-23 hold without a change to the `Find-UxApprovalReceipt` contract; and no file under `.claude/lib/ux-workflow/`, its Claude bundle copy, or `extensions/drm-harness/resources/lib/ux-workflow/` differs from the integration branch.

`.dev/ux/` record classification (CD-2, DD-15):

- [x] AC-77 (DD-15) In the Claude gate and in the Codex gate, `Test-ImplementationPath` returns false for `.dev/ux/application-profile.json`, `.dev/ux/fixture-flow/approvals/G1-1.json`, `.dev/ux/fixture-flow/approvals/G4-12.manifest.json`, and the absolute spelling of each; and the gate decision for the backslash spelling of each is the decision for its forward-slash spelling.
- [x] AC-78 (DD-15) In both gates, `Test-ImplementationPath` returns true for each negative row, with one row per condition: a code file under `.dev/ux/` (`.dev/ux/fixture-tool.ps1`, `.dev/ux/fixture-flow/approvals/G1-1.ps1`, `.dev/ux/fixture-flow/evidence/fixture-capture.js`); an unknown JSON name (`.dev/ux/fixture-other.json`, `.dev/ux/fixture-flow/fixture-notes.json`, `.dev/ux/fixture-flow/approvals/fixture-notes.json`, `.dev/ux/fixture-flow/evidence/fixture-data.json`); a look-alike folder (`.dev/uxx/application-profile.json`, `.dev/ux-old/application-profile.json`, `x.dev/ux/application-profile.json`, `dev/ux/application-profile.json`); a `..` segment before, inside, and after the `.dev/ux/` segments (`fixture/../.dev/ux/application-profile.json`, `.dev/ux/../ux/application-profile.json`, `.dev/ux/fixture-flow/approvals/../approvals/G1-1.json`); a slug segment that is not kebab-case (`Fixture-Flow`, `fixture_flow`, `fixture--flow`, `-fixture`, each in place of `fixture-flow`); a file name under `.dev/ux/fixture-flow/approvals/` whose gate or sequence is outside the rule (`G5-1.json`, `G1-0.json`, `G1-01.json`, `G1.json`); an extra folder level (`.dev/ux/fixture-flow/fixture-sub/approvals/G1-1.json`); a case variant (`.dev/UX/application-profile.json`, `.dev/ux/Application-Profile.json`); and a doubled suffix (`.dev/ux/fixture-flow/approvals/G1-1.manifest.manifest.json`).
- [x] AC-79 (DD-15) With no ready `orchestrator-state.json`, a fixture Claude `Write` and a fixture Claude `Edit` of an exempt path are not denied by the preimplementation gate, and a fixture Claude `Write` of `.dev/ux/fixture-flow/approvals/G1-1.ps1` is denied with `PREIMPLEMENTATION_GATE_BLOCKED:`; on Codex, an `apply_patch` whose add, update, or move-to marker names only exempt paths is not classified as an implementation command, and a patch that names an exempt path and `.dev/ux/fixture-tool.ps1` is classified as one.
- [x] AC-80 (DD-15, `Staging decision`) In both gates, with the default bookkeeping roots, `Test-ImplementationCommand` returns true for `git add .dev/ux/application-profile.json`, for `git add .dev/ux/fixture-flow/approvals/G1-1.json`, and for a `git commit` with a message and `-- .dev/ux/fixture-flow/approvals/G1-1.json`.
- [x] AC-81 (DD-15) `enforce-orchestration-preimplementation-gate-ux-records.ps1` is byte-identical in every location DD-15 names and stays at or below 500 lines; both gate files dot-source it through the hook dependency guard; each gate file equals its bundle copy and stays below 700 logical lines; both `core.json` manifests list the helper; `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` fails when any copy differs; and the behavioral parity suite `enforce-orchestration-preimplementation-gate.Parity.Tests.ps1`, the existing gate suites, and `hook-dependency-guard-completeness.Tests.ps1` pass.
- [x] AC-82 (DD-15) The help block of the helper file and the new `## Hook Execution Context` item of the execution-environment brief, in each copy named in `## Purpose and Maintenance` of the brief, name the helper file and the exempt path forms and state that a `..` segment is never exempt, that the exemption gives no approval authority, and that `git add` and `git commit` are not exempted; the copies of the brief are byte-identical, and the parity suite fails when a statement is absent from any copy.
- [x] AC-83 (DD-15) The helper file is referenced by the Claude gate file, the Codex gate file, and the bundle copy of each, and by no other production file: no file of the receipt library, the capture hooks, or the boundary hook files names it, and the boundary hook suites pass unchanged with the helper present.

Accessors, existence seam, and path matching (DD-16):

- [x] AC-84 (DD-16, DD-6) The capture hook on each runtime reads the state through `Read-UxStateDocument` of `UxGateState.psm1` and tests for the file through the `-StateExists` seam: with the seam returning false it follows the "no `ux-state.json`" row of DD-6 and does not call the byte reader; with the seam returning true and the byte reader returning `$null`, with a fixture state that `Read-UxStateDocument` refuses, and with a fixture state whose `workflow_slug` is absent or is not kebab-case, it writes no receipt and emits the internal-failure context text; with the seam throwing it behaves as for a seam result of true; and the workflow slug of the store path equals `workflow_slug` of the fixture state.
- [x] AC-85 (DD-16, DD-8) The boundary hook on each runtime uses the same accessor and seam: with the seam returning false it produces no output and does not call the byte reader; with the seam returning true and the byte reader returning `$null`, with a fixture state that `Read-UxStateDocument` refuses, and with a fixture state whose `workflow_slug` is absent or is not kebab-case, it denies a preview write and a production write with `UX_BOUNDARY_STATE_UNREADABLE`; with the seam throwing it behaves as for a seam result of true; and it reads the state once per resolved worktree in one call.
- [x] AC-86 (DD-16) `Test-UxWriteBoundaryPathMatch` returns the result of every row of the DD-16 boundary-case table in both twin copies of the policy file; a fixture profile that holds a malformed pattern (an empty pattern, a leading `/`, a `..` segment, or an empty segment) denies a write inside the resolved worktree with `UX_BOUNDARY_STATE_UNREADABLE`; and a fixture target written as `src/../src/main/fixture.ts` is classified as `src/main/fixture.ts` against the synthetic `electron-react-sidecar` fixture.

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
