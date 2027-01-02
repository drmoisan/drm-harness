---
name: ux-implementation-handoff
description: Hand one bounded slice of an approved UX workflow to the existing engineering orchestration. Use when ux-orchestrate reports that G4 is approved and current and the owner asks for the handoff; the handoff writer checks the approvals and writes a potential entry that cites each approved artifact by SHA-256.
---

# UX Implementation Handoff

This skill turns the G4-approved scope of a gated UX workflow into one potential entry for the existing engineering path. The coordinator, which runs the `ux-orchestrate` skill, performs it in the root session. A deterministic writer checks the approvals and writes the entry. The writer starts no engineering run, and this skill adds no scheduler of its own.

## Preconditions

- Handoff permitted: every condition of `### Handoff Request` of the `ux-orchestrate` skill holds. The writer checks them again and refuses when one does not.
- One slice: the owner agreed to one bounded slice and its exclusions. Number the slices of a workflow from 1.
- Same checkout: run the writer in the worktree in which the UX run started, because the receipts belong to that worktree.

## Handoff Input

Write `.dev/ux/<workflow-slug>/handoff/handoff-input.json` with the content that the approval records do not hold. Take each value from the approved material, and do not add scope. Every member is required and not empty:

```json
{
  "workflow_slug": "<workflow-slug>",
  "slice_number": 1,
  "screen_state_transition_mapping": [{ "screen": "<screen>", "states": ["<state>"], "transitions": ["<from> to <to> on <event>"] }],
  "components_styles_tokens_assets": ["<component, style, token, or asset>"],
  "platform_boundaries": {
    "electron_main": "<contract to keep>",
    "electron_preload": "<contract to keep>",
    "electron_renderer": "<contract to keep>",
    "react": "<contract to keep>",
    "sidecar_http_ipc": "<contract to keep>"
  },
  "acceptance_criteria": [{ "criterion": "<criterion>", "evidence": ["<required evidence>"] }],
  "first_slice": "<the bounded slice>",
  "exclusions": ["<what the slice leaves out>"]
}
```

- Inapplicable platform: when the application has no such part, state that in the member. Do not leave it out.
- Approval values: the approved scope, the revisions, the accepted uncertainties, and the return-to-design conditions come from the approval records. Do not repeat them in this file.
- Denied write: the preimplementation gate admits a file-tool write of `.dev/ux/<workflow-slug>/handoff/handoff-input.json` without a ready orchestration checkpoint. It does not admit another JSON file of that folder. `git add` and `git commit` of the file still need a ready checkpoint. When a write is denied, report the denial to the owner. Do not write the file in another way.

## Run the Writer

Run this command from the repository root:

```text
pwsh -NoProfile -File .claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1 -WorkflowSlug <workflow-slug> -SliceNumber <n>
```

- Exit 0: the output is `Created: <path>` or `Unchanged: <path>`. The path names the potential entry. The citation list is `.dev/ux/<workflow-slug>/handoff/handoff-citations.json`. Edit neither file.
- Exit 1: the error output is `UX_HANDOFF_REFUSED: <CODE>: <detail>`, and nothing was written. Continue with `## Refusals`.
- Exit 2: an argument is missing or invalid. Correct the command.
- Capture date: the name of the entry holds the UTC date. A rerun on a later date writes a further entry, so do not run the writer again for a slice that already has one.

## Refusals

The writer reports the first failing check. Report the code and the detail to the owner, perform the next action, and do not work around a refusal.

| Code | Next action |
| --- | --- |
| `STATE_MISSING` | Correct the run state, or run in the worktree of the UX run |
| `G4_NOT_APPROVED` | Present G4 under `ux-orchestrate` |
| `APPROVAL_RECORD_INVALID` | Present G4 again; the owner types the approval |
| `UPSTREAM_GATE_NOT_CURRENT` | Present the named gate again, and then each gate that depends on it |
| `MANIFEST_HASH_MISMATCH` | Return to the gate of the named artifact; the approval does not cover the changed file |
| `BLOCKING_FINDING_OPEN` | Resolve the finding, or ask the owner for a disposition |
| `HANDOFF_INPUT_INCOMPLETE` | Complete the named member from the approved material |
| `TARGET_EXISTS_DIFFERENT` | Compare the named file with the approved scope, and ask the owner before you replace an earlier handoff |

## After Success

Continue on the existing path, in this order:

1. Promote the entry with `mcp__drm-harness__potential_to_issue` and the work mode `full-feature`. The issue body carries each section and citation of the entry.
2. Create the feature folder with `mcp__drm-harness__new_active_feature_folder`.
3. Delegate the spec and the user story of the active folder to the `prd-feature` agent.
4. Start `/orchestrate` for the feature, or `/epic-plan` when the slice exceeds one feature.

- Later design change: a change of an approved decision goes back to `ux-orchestrate`. The entry lists the gate that each tagged input reopens. An entry with a stale approval is not a basis for further work.
- Uncommitted records: report the entry, the handoff input, and the citation list as uncommitted records, as `ux-orchestrate` does for the files under `.dev/ux/`.

## Enforcement Boundary

- Checked by the writer: the run state, the approvals of G1 to G4, each manifest hash, the open blocking findings, the handoff input, and the existing targets. The hash check is a policy-level integrity check. It is not a cryptographic control.
- Agent policy: this procedure, the choice of the slice, the content of the handoff input, and the promotion steps. No hook checks that the entry was promoted or that the implementation matches the approved artifacts.
- Uncovered paths: the write boundary does not judge the following, which `## Uncovered Paths` of the `ux-approve` skill also lists:
  - Shell targets not visible in command text: variables, substitutions, and shell-expanded globs outside modelled commands.
  - Script files, interpreters with inline programs, `xargs`, `find -exec`, `git checkout` and `git apply`, package scripts, and formatters with a write option.
  - Tools outside the hook surface: MCP tools that write files, subprocesses of allowed commands, a human edit outside the agent, and Copilot, which has no PreToolUse twin.
- Further reading: `docs/ux-gated-workflow.md` of the harness source repository states what is enforced and what is policy for the whole workflow.
