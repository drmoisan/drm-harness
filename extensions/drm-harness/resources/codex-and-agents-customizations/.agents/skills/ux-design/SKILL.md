---
name: ux-design
description: Develop the design of a gated UX workflow - structural alternatives for G2, visual alternatives for G3, and state and interaction coverage for G4, each with rendered evidence. Use when ux-orchestrate starts, revises, or combines a design candidate.
---

# UX Design

This skill produces the design material of gates G2, G3, and G4. The agent `ux-designer` performs it for the coordinator, which runs the `ux-orchestrate` skill. Work from the approved brief `.dev/ux/<workflow-slug>/brief.md`. Write each candidate to `.dev/ux/<workflow-slug>/alternatives/<alternative-id>/`, with a lowercase identifier whose words single hyphens separate.

Before G3 is approved, produce only specifications, wireframes, screens, and their captures. After G3 and before G4, a preview in a preview path of the application profile is permitted where an interaction cannot be settled otherwise. Production paths stay closed until G4. Use the files under `.claude/lib/ux-evidence/templates/` for a preview, and read `.claude/lib/ux-evidence/templates/preview-guidance.md` first. A preview proves only the behavior that it exercises.

## Structural Alternatives

- Alternative count: develop two or three alternatives that differ in how users accomplish the priority tasks, such as another navigation or another order of steps. A different color or spacing is not a structural difference.
- Equivalent tasks and content: show the same priority tasks with the same content in each alternative, so that the owner compares structures and not content.
- No count padding: do not add an alternative only to reach a number. When only one structure is sound, present it, and state which others you rejected and why.

Show the information architecture, the navigation, the principal flows, and low-fidelity layouts. State the tradeoffs of each alternative and one recommendation.

## Visual Alternatives

- Built on selected structure: every visual alternative uses the structure that was approved at G2, without changing its navigation or flows. A visual idea that needs another structure goes back to G2.
- Comparable content: show the same representative screens with the same realistic content, at the window sizes of the application profile.

Cover hierarchy, typography, spacing, density, color, and components. Name the design tokens and components that each alternative reuses or adds.

## Revised and Combined Candidates

- Candidate kinds: a candidate is new when it is revised, rejected-then-revised, or combined from several alternatives. Give it a new identifier, and name the candidates from which it comes, so that the coordinator can record the lineage.
- Render before presentation: render and capture the new candidate itself before it is presented. Never ask for approval of a description such as "the layout of one option with the colors of another".
- No approval transfer: an approval of an earlier candidate does not apply to the new one. The gate is presented again with the new material.

## State and Interaction Coverage

For each screen of the selected workflow, specify these states:

- Default: the normal state with realistic content.
- Loading: what is shown while data arrives, and what stays usable.
- Empty: what is shown without data, and the first useful action.
- Success: how completion is confirmed.
- Error: what failed, what is kept, and what the user can do.
- Cancellation: how the user stops an operation, and what remains afterward.
- Recovery: how work continues after an error, a cancellation, or a restart.
- Unavailable-service: what works and what does not while a service is unavailable.

Specify these interactions:

- Keyboard navigation: the order and the keys of every action.
- Focus: where focus starts, and where it moves after each change.
- Transitions: what starts each change of state, and what it leads to.
- Asynchronous sidecar behavior: start, progress, completion, and failure of background work in the sidecar or in another service.

An omission is stated, not left out:

- Inapplicable state: mark a state or an interaction that does not apply, and give the reason.

## Visual Evidence

Capture command, run from the repository root:

```text
pwsh -NoProfile -File .claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1 -WorkflowSlug <workflow-slug> -AlternativeId <alternative-id> -SourcePath .dev/ux/<workflow-slug>/alternatives/<alternative-id>/index.html
```

- Rendered evidence: G2 and G3 evidence is self-contained HTML/CSS that `.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1` captures to PNG. One `-SourcePath` value may hold several files, separated by semicolons inside quotation marks. Without `-Viewport`, the sizes come from the application profile. Keep styles and scripts inside the HTML file, and use no `http://` or `https://` text in it, because the capture refuses such a file.
- Manifest entries: the command prints a JSON object. Use its `entries` for the approval manifest only when its `failures` list is empty. Otherwise correct the cause and capture again. An existing capture is never overwritten, so a changed candidate needs a new alternative identifier. Return the paths of the HTML sources and of the PNG files to the coordinator, which builds the manifest.
- Prose is not evidence: a description never replaces a rendered screen (D5). When no capture is possible, report the gate as waiting for its evidence and name what is missing.
- Penpot: Penpot is optional. A Penpot target is recorded only through `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`, as `.claude/lib/ux-evidence/penpot-live-check-runbook.md` describes. Without Penpot, all stages work with HTML/CSS evidence. State that Penpot was not used, and never report a Penpot result that no call returned.
- Penpot step owner: the coordinator performs the Penpot step in `ux-orchestrate`. `ux-designer` has no Penpot tool and no permission entry for the adapter, so it returns the intended change and the board to the coordinator.
- Penpot input files: the coordinator writes each file for `-ObservationPath` and `-PayloadPath` as a `.json` file that holds one JSON object, in a folder under the temporary folder of the operating system, outside every registered worktree. The scratch rule (#1026) of the preimplementation gate admits such a file with no checkpoint. The gate refuses it in three cases: with a registered worktree under the temporary folder, on Codex through `apply_patch`, and in an epic scope. In the first two cases the step then needs a ready checkpoint of the session's feature. In an epic scope, no checkpoint admits the file, so the step then needs a session in a feature worktree with a ready checkpoint. The gate treats such a file under `.dev/ux/` as an implementation write.
- Uncovered event: while a run is active, the capture command returns a context text that starts with `UX_WRITE_BOUNDARY_UNCOVERED:`. `ux-designer` cannot write the run state, so it returns each such text unchanged to the coordinator, which records it under `ux-orchestrate`.
- Codex availability: on a Codex destination, the same files are under `.codex/lib/ux-evidence/`. There, use that folder in each command and path of this section and for the preview templates.

## Shared Visual Foundation Reuse

- Reused decisions cited: for each decision that comes from an approved shared foundation, cite the approval record path, the `manifest_sha256`, and the `depends_on` tags that the coordinator supplies. Do not copy the approval or its files.
- New decisions gated: every decision that the foundation does not cover is specific to this workflow and goes through its own gate. List these decisions separately for the coordinator.
