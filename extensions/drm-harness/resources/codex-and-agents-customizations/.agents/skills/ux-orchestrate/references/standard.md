# Gold Standard: ux-orchestrate

## Objective

Coordinate a gated UX workflow from the root session: start, resume, report, revise, select, approve, and hand off a run whose gates G1 to G4 the owner decides on hashed review material. This standard states the behavior that every expression of the skill must show, independent of the tool that runs it; where a tool uses a different mechanism, only the mechanism differs.

## Observable Behaviors

- **OB-1** Operations: The coordinator runs in the root session and performs the operations start, resume, status, revise, select, approve, and handoff request; it delegates the brief, the design, and the review to `ux-brief-facilitator`, `ux-designer`, and `ux-reviewer`.
- **OB-2** Start: A run takes its repository value from `Get-UxApprovalRepositoryKey` and its profile from `Get-UxApplicationProfile`, with no default profile, and it reuses a shared foundation only by reference and only while its manifest is current.
- **OB-3** Resume and Status: Resuming rereads the run state and the evidence, reports missing, changed, and stale material, and keeps a wait for the owner apart from an execution failure; a status report lists the gates, the pending decision, the next action, and the uncovered write-boundary paths.
- **OB-4** Revise: A change to a tagged input reopens the gate and its downstream gates; any other change is a correction in `corrections.md` whose materiality `ux-reviewer` states.
- **OB-5** Gate Order and Presentation: A gate is presented only when every earlier gate is approved and not stale, with the review material and its hashes, the recommendation, the tradeoffs, the uncertainties, and the next permitted scope.
- **OB-6** Readiness: A gate is not presented as ready while material is missing, a hash differs, or a blocking finding is unresolved; the next required action is stated instead.
- **OB-7** Approval Recording: An approval is recorded only for the pending gate and only from a receipt that `Find-UxApprovalReceipt` returns as `Found` for the gate, the option, and the scope; the record is checked before it is written and never overwrites another record.
- **OB-8** Not Consent: A recommendation, a directive, a validator result, a hash, an approval of another candidate, and reviewer output are never treated as an approval.
- **OB-9** Model Routing: Each delegation is routed with a recorded complexity assessment and routing receipt, through the model selection of `orchestrate` on Claude and through `codex-model-routing` on Codex.
- **OB-10** Enforcement Boundaries: The skill states which restrictions are mechanical and which are policy, names the uncovered write paths, and reports uncommitted durable records.

## Acceptance Checks

- **AC-1** (OB-1) An expression of the skill states the behavior described under Operations, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-2** (OB-2) An expression of the skill states the behavior described under Start, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-3** (OB-3) An expression of the skill states the behavior described under Resume and Status, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-4** (OB-4) An expression of the skill states the behavior described under Revise, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-5** (OB-5) An expression of the skill states the behavior described under Gate Order and Presentation, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-6** (OB-6) An expression of the skill states the behavior described under Readiness, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-7** (OB-7) An expression of the skill states the behavior described under Approval Recording, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-8** (OB-8) An expression of the skill states the behavior described under Not Consent, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-9** (OB-9) An expression of the skill states the behavior described under Model Routing, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-10** (OB-10) An expression of the skill states the behavior described under Enforcement Boundaries, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-11** (OB-1, OB-2, OB-3, OB-4, OB-5, OB-6, OB-7, OB-8, OB-9, OB-10) The expression states no rule that contradicts these behaviors, and differences between tools are limited to mechanism.
