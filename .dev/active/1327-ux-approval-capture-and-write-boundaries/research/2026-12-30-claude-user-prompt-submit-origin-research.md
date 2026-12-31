# Claude UserPromptSubmit Origin, Unknown Slash Commands, and Tool Path Fields (Issue #1327) — Research

- Issue: #1327
- Feature folder: `.dev/active/1327-ux-approval-capture-and-write-boundaries`
- Scope: documentation check that closes OQ-2, OQ-3, and OQ-11 of `research/2026-12-30-ux-approval-capture-and-write-boundaries-research.md`. It does not repeat that research.
- Method: the official Claude Code documentation was read on 2026-12-30 through WebFetch (page reads and the documentation site's search endpoint). No live session probe was run; this agent has no shell and runs in an isolated worktree.
- Version note: the documentation describes the current release. The repository pins Claude Code 2.1.318 (`execution-environment` skill, `## Development Toolchain Baseline`). Version qualifiers stated by the documentation are repeated below where they matter.

## Summary

1. OQ-2: the hooks reference documents no `UserPromptSubmit` input field that states the origin of a prompt. The reference lists the non-typed triggers and gives no way to separate them. Origin by a documented field is UNCONFIRMED. One undocumented-in-the-reference hint exists: the Code Mode page names a `source` input field with the value `poll_event` for one injected case. Whether `source` is present, and with which values, for scheduled tasks, background subagent reports, and cross-session messages is not documented.
2. OQ-3: in an interactive terminal session, a submitted `/` name that matches no command is answered with `Unknown command` and nothing runs (CONFIRMED). Whether `UserPromptSubmit` runs before that answer is not documented (UNCONFIRMED). For an existing skill or custom command, `UserPromptSubmit` receives the line as typed (CONFIRMED), and `UserPromptExpansion` fires for the user-typed command path and carries `command_name` and `command_args` (CONFIRMED).
3. OQ-11: `Write` and `Edit` carry the target in `tool_input.file_path`, always absolute (CONFIRMED, hooks reference). `NotebookEdit` carries it in `notebook_path`, not `file_path` (CONFIRMED, Agent SDK tool reference; the hooks reference has no NotebookEdit input table). `MultiEdit` is not a current tool; the permissions page calls it "legacy `MultiEdit`", and no input schema for it was found (UNCONFIRMED field).
4. Subagent attribution: PreToolUse input carries `agent_id` and `agent_type` when a subagent issues the call (CONFIRMED). `agent_id` is the discriminator, because `agent_type` is also present in a main session started with `--agent`.

## Answer 1 — OQ-2: origin of a UserPromptSubmit prompt

Status: UNCONFIRMED that any documented field distinguishes a typed prompt from (a) a scheduled task, (b) a background subagent report, or (c) a cross-session message.

### What the reference states about when the event runs

Source: https://code.claude.com/docs/en/hooks#userpromptsubmit

> "`UserPromptSubmit` hooks don't fire only on prompts you type. Claude Code also runs them on:"
> - "A session-scoped scheduled task firing, including a `/loop` iteration"
> - "A background subagent reporting back to the session that started it"
> - "A message another session sends to your main conversation"
> - "Before v2.1.328, the output of code that Claude runs in a Code Mode session, for `command`, `http`, and `mcp_tool` hooks, when code can run in the background"

The section contains no sentence that says how a hook separates these turns from a typed prompt.

### Every field documented for the event

Event-specific fields (https://code.claude.com/docs/en/hooks#userpromptsubmit):

| Field | Stated meaning |
|---|---|
| `prompt` | "UserPromptSubmit hooks receive the `prompt` field containing the submitted text. Pasted content that collapsed to a `[Pasted text #N]` placeholder arrives expanded in place." |
| `session_title` | Received "when the session has a custom title, with the same meaning as the SessionStart `session_title` field." |
| `attachments` | "On v2.1.348 or later, they receive an `attachments` array for images and documents sent with the prompt." Not present at the pinned 2.1.318. |

The JSON example in the section shows `session_id`, `transcript_path`, `cwd`, `permission_mode`, `hook_event_name`, and `prompt`.

Common input fields (https://code.claude.com/docs/en/hooks#common-input-fields):

| Field | Stated meaning | Origin signal |
|---|---|---|
| `session_id` | "Current session identifier" | No |
| `prompt_id` | "UUID identifying the user prompt currently being processed. ... Absent until the first user input" | No. It identifies a prompt for telemetry correlation; the reference does not say it differs by origin. |
| `transcript_path` | "Path to conversation JSON. The transcript file is written asynchronously and may lag the in-memory conversation" | No |
| `cwd` | "Current working directory when the hook is invoked" | No |
| `scratchpad_dir` | Session scratchpad path; "Requires Claude Code v2.1.257 or later" | No |
| `permission_mode` | Current permission mode; "Not all events receive this field." | No. It describes the session, not the submitter. |
| `effort`, `model`, `context_window` | Documented as present for tool-use-context events such as `PreToolUse` and `Stop`; `model` and `context_window` require v2.1.345 or later | No |
| `hook_event_name` | "Name of the event that fired" | No |
| `agent_id` | "Unique identifier for the subagent or in-process teammate the hook fires in." | Not for this purpose. It identifies where the hook fires, not who wrote the prompt. A background subagent report is delivered to the session that started it, so the hook fires in that session. |
| `agent_type` | "Present when the session uses `--agent` or the hook fires inside a subagent." | Same limit as `agent_id`. |

No field named `origin`, `source`, or similar is listed for `UserPromptSubmit` in the hooks reference or in the Agent SDK type `UserPromptSubmitHookInput` (`prompt`, `session_title?`, `attachments?`; https://code.claude.com/docs/en/agent-sdk/typescript#userpromptsubmithookinput).

### The `source` hint outside the reference

Source: https://code.claude.com/docs/en/code-mode#code-output-withheld-by-a-hook

> "Stay on your version: change the hook so that it doesn't block when `source` in its input is `poll_event`"

This is the only documented statement found that a `UserPromptSubmit` input can carry a `source` field. It covers Code Mode output before v2.1.328. Code Mode requires v2.1.323 or later, so this case does not occur at the pinned 2.1.318. The documentation does not list other `source` values and does not say that typed prompts, scheduled tasks, subagent reports, or cross-session messages carry the field. It is a candidate to observe in a live probe, not a basis for the design.

### Whether the event fires inside subagents

Status: UNCONFIRMED. The reference states that settings hooks run inside subagents for tool events:

> "Hooks from settings files, managed policy settings, and plugins also run inside subagents. When a subagent calls a tool, tool events such as `PreToolUse` and `PostToolUse` fire the same configured hooks as in the main conversation, and the input carries the `agent_id` and `agent_type` common input fields that identify the subagent." (https://code.claude.com/docs/en/hooks)

No sentence was found that says `UserPromptSubmit` fires, or does not fire, for the prompt a subagent receives at launch. The documented subagent-related trigger is the report-back into the launching session.

### Related documented facts about cross-session messages

Source: https://code.claude.com/docs/en/cross-session-messaging

- "Commands don't run: a command in the message's text, such as `/compact`, arrives as plain text. Claude Code never executes it."
- "It can't approve anything: a message from another session never counts as your consent, so it can't answer a pending permission prompt on your behalf."
- "A message from another session arrives as plain text."
- "Stop receiving: set `crossSessionInbound` to `refuse`, and Claude Code drops inbound peer messages without delivering them. From project or local settings, `refuse` applies over every other source".
- The feature "requires Claude Code v2.1.224 or later on macOS and Linux", so it is present at the pinned version.
- The page also documents that a hook or Bash child process can post into its own session's inbox socket (`CLAUDE_CODE_MESSAGING_SOCKET`), and that such an own-child message is delivered when no `crossSessionInbound` value applies.

Searched for this answer: the hooks reference (common input fields, UserPromptSubmit, UserPromptExpansion, hook locations), the hooks guide, the Agent SDK TypeScript and Python hook input types, the cross-session messaging page, the Code Mode page, and the site search for `UserPromptSubmit hook subagent agent_id main session only`. The final part of the hooks reference page (after SessionEnd, prompt-based, agent-based, and async hook sections) was read only for mentions of the two events and contained none beyond event lists.

## Answer 2 — OQ-3: slash lines and UserPromptExpansion

### A typed line that names no existing command or skill

Status: CONFIRMED that the interactive terminal answers with an error and runs nothing; UNCONFIRMED whether `UserPromptSubmit` runs first.

Source: https://code.claude.com/docs/en/errors#unknown-command

> "In an interactive terminal session, you submitted a `/` name that doesn't match any command in this session, so Claude Code reports the name instead of running anything:"
>
> "Claude Code answers an unmatched `/` name this way only in an interactive terminal session. In every other session, it sends the prompt to Claude as a normal message instead, with a note that the command didn't run."

The "every other session" list names `-p` runs, Agent SDK applications, the Desktop app Code tab, the VS Code chat panel, and cloud sessions, and the page adds: "Before v2.1.274, only cloud sessions and cloud scheduled tasks sent an unmatched name to Claude." The pinned 2.1.318 is later than 2.1.274, so the current wording applies.

Source: https://code.claude.com/docs/en/commands#how-the-command-menu-matches-what-you-type

> "After a typo: Claude Code highlights nothing. The close matches stay listed, and you can pick one with `Tab` or the arrow keys, but `Enter` submits your text as typed and reports Unknown command."

No page states whether `UserPromptSubmit` hooks run before the `Unknown command` answer in an interactive terminal. The documented behavior ("reports the name instead of running anything") is consistent with rejection before prompt processing, but the hook order is not stated. The design must not depend on an unmatched `/ux-approve` line reaching the hook in a terminal session, and it must expect that the same line is sent to the model as a normal message, with a note, in the non-terminal surfaces listed above.

Also documented on the errors page: "Claude Code doesn't treat every prompt that starts with `/` as a command. It sends the prompt to Claude as a normal message when the first word after the `/` starts with punctuation, ... or is a path such as `/var/log/syslog`."

### A typed line that names an existing skill or custom command

Status: CONFIRMED.

Source: https://code.claude.com/docs/en/hooks#userpromptsubmit

> "When the prompt is a skill or custom command you typed, such as `/deploy staging`, the hook receives that line as you typed it rather than the expanded skill content. In the VS Code extension, the `prompt` field can include your open file's path or selected text before the command, so a hook checking the start can miss it. To match on the command's name or arguments instead, use UserPromptExpansion."
>
> "If the hook blocks the prompt, the command doesn't run, so shell commands the skill injects with `` !`<command>` `` don't run either."

Related: "A command is only recognized at the start of your message. Text that follows the command name becomes its arguments." (https://code.claude.com/docs/en/commands)

### UserPromptExpansion

Status: CONFIRMED for input fields, matcher, and the user-typed path. The statement that it does not fire for model-invoked skills is supported by the quoted contrast with `PreToolUse` on the `Skill` tool; the reference does not state the negative in a separate sentence.

Source: https://code.claude.com/docs/en/hooks#userpromptexpansion

> "Runs when a user-typed command expands into a prompt before reaching Claude. Use this to block specific commands from direct invocation, inject context for a particular skill, or log which commands users invoke."
>
> "This event covers the path `PreToolUse` doesn't: a `PreToolUse` hook matching the `Skill` tool fires only when Claude calls the tool, but typing `/skillname` directly bypasses `PreToolUse`. `UserPromptExpansion` fires on that direct path."
>
> "Matches on `command_name`. Leave the matcher empty to fire on every prompt-type command."
>
> "In addition to the common input fields, UserPromptExpansion hooks receive `expansion_type`, `command_name`, `command_args`, `command_source`, and the `prompt` string. The `expansion_type` field is `slash_command` for skill and custom commands, or `mcp_prompt` for MCP server prompts."

The JSON example shows `"expansion_type": "slash_command"`, `"command_name": "my-plugin:example-skill"`, `"command_args": "arg1 arg2"`, `"command_source": "plugin"`, and `"prompt": "/my-plugin:example-skill arg1 arg2"`. The values of `command_source` for a project skill are not listed in the part read. The event supports all five hook types, has matcher support (command name), and "Can block the expansion" (lifecycle table, https://code.claude.com/docs/en/hooks-guide).

Not documented: whether a scheduled task or `/loop` iteration whose text is a slash command fires `UserPromptExpansion`. Documented: a cross-session message does not, because its commands never execute (Answer 1).

Skill frontmatter relevant to a shipped `ux-approve` skill (https://code.claude.com/docs/en/skills): "`disable-model-invocation: true`: Claude can't invoke the skill on its own." and, for a blocked model attempt, "If Claude tries when your message doesn't include `/deploy` as a separate word with no punctuation attached, Claude Code blocks the call."

## Answer 3 — OQ-11: target-path field per tool

| Tool | Field | Status | Evidence |
|---|---|---|---|
| `Write` | `tool_input.file_path` | CONFIRMED | Hooks reference, PreToolUse input: `file_path`, string, "Absolute path to the file to write"; `content`, "Content to write to the file". |
| `Edit` | `tool_input.file_path` | CONFIRMED | Hooks reference, PreToolUse input: `file_path`, "Absolute path to the file to edit"; `old_string`; `new_string`; `replace_all`. |
| `NotebookEdit` | `tool_input.notebook_path` | CONFIRMED from the Agent SDK tool reference; not in the hooks reference | `type NotebookEditInput = { notebook_path: string; cell_id?: string; new_source: string; cell_type?: "code" \| "markdown"; edit_mode?: "replace" \| "insert" \| "delete"; }` (https://code.claude.com/docs/en/agent-sdk/typescript#notebookedit). The Python reference annotates `notebook_path` as "Absolute path to the Jupyter notebook". |
| `MultiEdit` | none documented | UNCONFIRMED | Not in the tools reference table, and no input schema found. The permissions page names it only as legacy: "`Write`, `NotebookEdit`, or legacy `MultiEdit`: use `Edit(docs/**)` in place of `Write(docs/**)`." (https://code.claude.com/docs/en/permissions#path-rules-that-never-match) |

Path normalization (https://code.claude.com/docs/en/hooks#pretooluse-input):

> "For the file tools `Write`, `Edit`, and `Read`, `tool_input.file_path` is always absolute: Claude Code expands `~` and relative paths before hooks run, so a hook that matches on paths can't be bypassed via `~` or a relative spelling of the same path"
>
> "On Windows, the path arrives with backslash separators, even when your hook runs under Git Bash where `$PWD` looks like `/c/project`"

That guarantee names `Write`, `Edit`, and `Read` only. It is not stated for `NotebookEdit`; the SDK comment calls `notebook_path` absolute but the hooks reference does not promise expansion before hooks run.

The PreToolUse input section has per-tool subsections for Bash, PowerShell, Write, Edit, Read, Glob, Grep, WebFetch, WebSearch, Agent, AskUserQuestion, and ExitPlanMode. It has none for NotebookEdit or MultiEdit. `NotebookEdit` is a valid matcher name: "`Edit.*` matches both `Edit` and `NotebookEdit`" (https://code.claude.com/docs/en/hooks#matcher-patterns).

The first research artifact's OQ-11 assumption that both tools "carry a `file_path`" is therefore wrong for `NotebookEdit` and unverifiable for `MultiEdit`.

## Answer 4 — subagent attribution in PreToolUse input

Status: CONFIRMED. Fields: `agent_id` and `agent_type`.

Source: https://code.claude.com/docs/en/hooks#common-input-fields and the hook locations section of the same page

> "`agent_id` and `agent_type` tell your script which agent a hook fired in, such as a subagent, an in-process teammate, or the agent you chose with `--agent`"
>
> `agent_id`: "Unique identifier for the subagent or in-process teammate the hook fires in."
>
> `agent_type`: "Agent name (for example, `"Explore"` or `"security-reviewer"`). Present when the session uses `--agent` or the hook fires inside a subagent. For subagents, the subagent's type takes precedence over the session's `--agent` value."
>
> "When a subagent calls a tool, tool events such as `PreToolUse` and `PostToolUse` fire the same configured hooks as in the main conversation, and the input carries the `agent_id` and `agent_type` common input fields that identify the subagent."

Consequences for recording:

- Use presence of `agent_id` to classify a call as issued by a subagent or in-process teammate. Do not use `agent_type` alone, because a main session started with `--agent` also carries it.
- The reference does not state in one sentence that `agent_id` is absent in the main session; the field description (an identifier "for the subagent or in-process teammate") implies it. The repository already relies on that reading: the `execution-environment` skill describes the bound-child step-aside (#1274) as applying "when the call carries an `agent_id`".
- `PreToolUse` input also carries `tool_name`, `tool_input`, and `tool_use_id`.

## Design Consequences for issue #1327

No documented `UserPromptSubmit` field proves that the owner typed a prompt, so a receipt minted on `UserPromptSubmit` alone would also be minted by a scheduled task, a background subagent report, or a cross-session message whose whole text is the approval form; the spec must state this limit if it keeps that event. The documentation supports the first artifact's Option 3 as the stronger Claude capture point: ship a `ux-approve` skill (with `disable-model-invocation: true`) and mint the receipt in a `UserPromptExpansion` hook matched on `ux-approve`, reading the gate and option from `command_args`. That event is documented as the user-typed command path, a cross-session message cannot reach it because its commands never execute, and a model `Skill` call does not reach it; whether a scheduled task or `/loop` iteration that contains the command reaches it is not documented and remains a disclosed residual. A command or skill named `ux-approve` must exist in the session regardless of the event chosen, because an unmatched `/ux-approve` line in an interactive terminal is answered with `Unknown command` and in other surfaces is forwarded to the model as ordinary text; the spec must therefore name the child that ships it. The write-boundary hook must read `tool_input.file_path` for `Write` and `Edit` and `tool_input.notebook_path` for `NotebookEdit`, must deny a matched call whose path field is absent or empty (which also covers legacy `MultiEdit` and any future shape), and must normalize backslash separators before comparison. Records of tool calls should store `agent_id` and `agent_type` when present and treat the presence of `agent_id` as the subagent marker.

## Pre-Mortem

- Review checklists: a reviewer could reject a spec that claims owner-origin proof on Claude. Mitigation: the spec states that origin is not provable from documented `UserPromptSubmit` fields, names the capture event chosen, and lists the scheduled-task residual as a disclosed limit.
- Coverage: the path-field selection (`file_path`, `notebook_path`, absent field) and the `agent_id` presence branch add branches to PowerShell hook code. Mitigation: the plan lists one Pester case per tool name and per absent, empty, and backslash path, so the 85% line threshold holds for each new hook file; PowerShell has no branch gate.
- Mirror parity: a new `UserPromptExpansion` or `UserPromptSubmit` registration in `.claude/settings.json`, a new hook script, and a new skill each have bundle copies and pack-manifest entries. Mitigation: the plan names the bundle copy, the `core.json` or pack listing, and the contract tests in `## Contract Tests That Pin Mirrored Files` of the `execution-environment` skill for every added file, and adds a brief-update task in all four copies if a hook fact stated there changes.
- File size: not applicable to this research artifact (Markdown is exempt); for implementation, new hook logic goes in new files and is not appended to the PreToolUse gate files that are near the 500-line and 700-line tiers.
- Test isolation: hook tests that feed envelopes must not write transcript or receipt files. Mitigation: envelope JSON and receipt writes go through injected seams with in-memory content, and no environment variable or global is left set (`Invoke-PoshQCLeakScan`).
- CI-only behavior: hook suites under `tests/scripts/claude-hooks` run on Linux with a case-sensitive file system, while the documentation states that Windows paths arrive with backslashes. Mitigation: path fixtures are built with `Join-Path` or as explicit literal strings for the backslash case, with no drive-letter assumption in path joins.
- Evidence: an acceptance condition that needs a live typed `/ux-approve` cannot be met by an isolated subagent, because isolated subagents run the default branch's hook copies. Mitigation: hook behavior is proven by Pester suites, and the live check is recorded as unverified until an owner run in a non-isolated main session after merge.

## Automation Feasibility

- The documentation check in this artifact is complete without owner input.
- A live probe of the `UserPromptSubmit` and `UserPromptExpansion` envelopes (to observe whether `source`, `agent_id`, or `prompt_id` differ between a typed prompt, a scheduled task, a background subagent report, and a cross-session message, and whether an unmatched `/` line reaches `UserPromptSubmit`) needs a non-isolated main session with a temporary logging hook registered in that session's settings. This agent cannot run it: it has no shell, and hooks for an isolated subagent run the default branch's copies.
- The probe is not required for implementation. The design in `## Design Consequences for issue #1327` relies only on documented behavior and treats every undocumented point as a disclosed limit or a fail-closed branch. A probe result could only narrow the disclosed residual (scheduled-task origin) and would describe one pinned version, not a documented contract.
- Items for the orchestrator to confirm, if wanted: the pinned Claude Code version in the devcontainer at execution time, since `attachments` (v2.1.348), `model` and `context_window` (v2.1.345), and the removal of Code Mode output from `UserPromptSubmit` (v2.1.328) are later than 2.1.318.

## Sources

All read on 2026-12-30.

- Hooks reference: https://code.claude.com/docs/en/hooks (sections: hook locations, matcher patterns, common input fields, UserPromptSubmit, UserPromptExpansion, PreToolUse input). The page exceeds one fetch window; it was read in three offset windows, and the PreToolUse input section was also retrieved in full through the site search endpoint.
- Hooks guide: https://code.claude.com/docs/en/hooks-guide (lifecycle table, matcher table, input description).
- Error reference, Unknown command: https://code.claude.com/docs/en/errors#unknown-command
- Commands reference: https://code.claude.com/docs/en/commands (command recognition, command menu matching).
- Skills: https://code.claude.com/docs/en/skills (invocation control, arguments). https://code.claude.com/docs/en/slash-commands serves the same skills page.
- Tools reference: https://code.claude.com/docs/en/tools-reference (tool table, NotebookEdit tool behavior; no `MultiEdit` entry).
- Permissions, path rules that never match: https://code.claude.com/docs/en/permissions#path-rules-that-never-match ("legacy `MultiEdit`").
- Agent SDK TypeScript reference: https://code.claude.com/docs/en/agent-sdk/typescript (`UserPromptSubmitHookInput`, `NotebookEditInput`).
- Agent SDK Python reference: https://code.claude.com/docs/en/agent-sdk/python (`NotebookEdit` input, `Edit` input).
- Cross-session messaging: https://code.claude.com/docs/en/cross-session-messaging
- Code Mode: https://code.claude.com/docs/en/code-mode#code-output-withheld-by-a-hook
- Repository: `.claude/skills/execution-environment/SKILL.md` (`## Development Toolchain Baseline`, `## Hook Execution Context`); first research artifact `research/2026-12-30-ux-approval-capture-and-write-boundaries-research.md` (Summary, Finding B, Open Questions).
