# Live-session verification of DD-13 (owner check, not run)

Timestamp: 2027-01-01T18-05
Command: none. Neither check was run by the executor; both need an interactive, non-isolated Claude Code session and the owner's own typed input.
EXIT_CODE: n/a
Output Summary: two manual checks are recorded below, each with an unverified result line. Their result is not a condition of any task, of any gate, or of plan completion (owner decision D3).

## Check 1 - typed command reaches the capture hook

Steps:

1. Open a non-isolated Claude Code session on a tree that holds this feature (the hook registrations of `.claude/settings.json` load at session start).
2. Make a UX run active in that tree: a valid `artifacts/orchestration/ux-state.json` with a kebab-case `workflow_slug`.
3. The owner types `/ux-approve <gate> <option>` (for example `/ux-approve G1 option-a`).

Expected observation: the turn carries the capture hook context text naming the gate, the option, and a `receipt_sha256`, and one receipt file exists under the store, at `~/.drm-harness/ux-approval/<repository key>/<workflow slug>/`.

Result: UNVERIFIED

Residuals this check would close: availability of the `UserPromptExpansion` event at the pinned Claude Code version; whether the registration matcher `ux-approve` selects the typed command; the delivered payload fields (`expansion_type`, `command_name`, `command_args`) in a live envelope, which the suites cover with synthetic fixtures only.

## Check 2 - model call of the Skill tool is denied

Steps:

1. In the same session, ask the model to call the `Skill` tool for `ux-approve`.

Expected observation: the call is denied with text starting `UX_APPROVE_MODEL_INVOCATION_BLOCKED:` and no receipt is written.

Result: UNVERIFIED

Residuals this check would close: whether a model call of a skill that carries `disable-model-invocation: true` reaches PreToolUse with `tool_name` `Skill` and the skill name in `tool_input.skill`; whether the dispatcher matcher that now admits `Skill` routes the call to the group with matcher `Skill`; and that no `UserPromptExpansion` event occurs on the model path.

## Notes

- Hooks for an isolated subagent run from the session's own copies, so these checks cannot be made from an agent-isolated worktree before the feature merges.
- The suites `record-ux-approval.Tests.ps1`, `enforce-ux-approve-typed-invocation.Tests.ps1`, `ux-hooks.Registration.Tests.ps1`, and `PreToolUseDispatch.Parity.Tests.ps1` cover the same behavior with synthetic fixtures; simulated approvals in them are labeled as fixtures.
