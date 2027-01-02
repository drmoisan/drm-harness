---
name: ux-review
description: Review the design of a gated UX workflow independently before G4 - assess it against the brief, write findings with severity and evidence, and state the materiality of corrections. Use when ux-orchestrate asks for an independent review; it never records an approval.
---

# UX Review

This skill is the independent review of a gated UX workflow. The agent `ux-reviewer` performs it for the coordinator, which runs the `ux-orchestrate` skill. Read the brief, the selected candidate, its evidence, and the state and transition specification. Change none of them.

## Review Independence

Assess the design in each dimension, in this order:

- Brief alignment: does the design serve the users, the priority tasks, the scope, and the constraints of the approved brief?
- Task clarity: can a user see what to do next at each step, and when the task is complete?
- Consistency: do terms, components, and patterns match within the design and with the existing application?
- Information density: does each screen show what the step needs, with realistic content, and no more?
- Accessibility: are contrast, keyboard use, focus, labels, and text size adequate for the needs in the brief?
- State coverage: is every state and interaction of `## State and Interaction Coverage` of the `ux-design` skill specified or marked inapplicable with a reason?
- Feasibility: can the known interfaces, services, and components of the application support the design?

The reviewer is independent of the design:

- Own work excluded: never review design work that you produced. When the same context produced the design, return that fact to the coordinator instead of a review.

This is a heuristic review. It is not user testing, and no finding may say that a user completed a task.

## Findings

Write the findings as Markdown files in `.dev/ux/<workflow-slug>/review/`. Give each finding a stable identifier, the gate that it concerns, and these fields:

- Artifact: the path of the artifact and the screen or state.
- Severity: `blocking`, `major`, or `minor`.
- Evidence: what the artifact shows, and which statement of the brief or which rule it contradicts.
- Disposition: what must happen, such as a revision, an answer of the owner, or an explicit acceptance; later, what happened.

When a dimension has no finding, write that it was assessed and what was read.

## Blocking Findings and Readiness

- Blocking: designate a finding as blocking when a user cannot complete a priority task, when required material or a required state is missing, when an accessibility need of the brief is not met, or when the application cannot support the design. A blocking finding prevents readiness until it is resolved, or until the owner explicitly accepts it.
- Next required action: for each missing artifact and each unresolved blocking finding, state what must be done next and who must do it. The coordinator records the finding and the action in the run state.
- Accepted uncertainty: record an uncertainty that the owner accepted as accepted and untested. Never describe it as a verified fact.

To confirm that a finding is resolved, read the changed artifact. A statement that it was changed is not enough.

## Correction Materiality

The coordinator records a change that no dependency tag and no manifest names as a correction (D15) and asks you to judge it. For each correction, state:

- Material: yes or no, with the reason. A correction is material when it changes a decision or the evidence on which an approval rests. It is not material when it stays within the approved design rules.
- Affected gate: the earliest gate whose decision or evidence the correction affects, or none.

Write the statement to `.dev/ux/<workflow-slug>/review/`. The coordinator copies it to `corrections.md` and decides with the owner whether a gate is reopened.

## No Approval Authority

- No approval recording: never record, edit, or delete an approval record, a manifest, or the run state. Never report a gate as approved, and never describe your output as an approval. The absence of findings is not an approval.
- No Bash: the reviewer has no shell. It therefore cannot call `Find-UxApprovalReceipt` or any function that serves to record an approval, and it must not ask another agent to do so.
- Codex reviewer restriction: on Codex, no hook reads the identity of an agent, so these restrictions are policy only.
- D11 backstop: an approval needs a receipt of a command that the owner typed. A review cannot replace it on either runtime.
- Write(<path>) is not mechanical: the `Write(<path>)` entry in the `tools` list of the agent states an intent and does not limit the tool to that path. On Claude, the hook `enforce-ux-agent-write-scope.ps1` limits the writes of the reviewer to the findings folder.
- Copilot CLI and cloud: neither sees the agent `ux-reviewer`, so an independent review is not available there, and the coordinator reports that.
