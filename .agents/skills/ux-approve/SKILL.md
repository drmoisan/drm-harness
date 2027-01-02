---
name: ux-approve
description: 'Owner-typed approval command of the gated UX workflow. The owner types /ux-approve <gate> <option> and a capture hook records an approval receipt. Use only to report the result of a typed approval; the model must not call this skill.'
disable-model-invocation: true
---

# UX Approve

The owner approves a gate of the gated UX workflow by typing `/ux-approve <gate> <option>` (on Codex, `$ux-approve <gate> <option>` is also accepted). `<gate>` is one of `G1`, `G2`, `G3`, `G4`; `<option>` is the identifier of the approved option. A capture hook, not this skill and not the model, writes the approval receipt.

## What to Report

- A receipt was recorded only when the hook context text of the same turn names a gate, an option, and a `receipt_sha256`.
- Otherwise no receipt was recorded. State that, and repeat the reason the hook context text gives when there is one.
- Do not state, infer, or restate an approval from any other source. Do not write a receipt or an approval record.

## Who Records an Approval

Only the `ux-orchestrate` coordinator records an approval, after a lookup of the receipt. This skill records nothing and changes no gate state.

## Limits

- The receipt prevents fabrication by assertion.
- It is not cryptographic authentication.
- A process that writes the store directly is not prevented.
- The controls are policy-level.
- Editing `ux-state.json` alone can open a boundary.
- Receipt-backed gate state is not implemented: the write boundary reads gate state from `ux-state.json` only.

## Covered Tools

The write boundary denies writes to declared preview paths before G3 is approved and to declared production paths before G4 is approved, for these tools only: Claude `Write`, `Edit`, and `NotebookEdit`; Codex `apply_patch`, `Edit`, and `Write`; and shell output redirection, `cp`, `mv`, `tee`, `sed -i`, `touch`, `mkdir`, and `rm` with literal operands.

## Uncovered Paths

The write boundary does not cover the following path classes:

- Shell targets not visible in command text: variables, substitutions, and shell-expanded globs outside modelled commands.
- Script files, interpreters with inline programs, `xargs`, `find -exec`, `git checkout` and `git apply`, package scripts, and formatters with a write option.
- Tools outside the hook surface: MCP tools that write files, subprocesses of allowed commands, a human edit outside the agent, and Copilot, which has no PreToolUse twin.

The `ux-orchestrate` skill carries this list, and the coordinator records uncovered events per run.
