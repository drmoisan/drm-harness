# Gold Standard: ux-implementation-handoff

## Objective

Hand one bounded slice of an approved UX workflow to the existing engineering orchestration as a potential entry that cites each approved artifact by its hash, and refuse when the approvals do not hold. This standard states the behavior that every expression of the skill must show, independent of the tool that runs it; where a tool uses a different mechanism, only the mechanism differs.

## Observable Behaviors

- **OB-1** Handoff Input: The content that the approval records do not hold is written to one input file with every required member, taken from the approved material.
- **OB-2** Run the Writer: The entry and the citation list come only from the deterministic writer, and neither file is edited.
- **OB-3** Refusals: A refusal writes nothing, is reported with its code and detail, and leads to the action that removes its cause.
- **OB-4** After Success: The entry goes through promotion, the active feature folder, the spec and the user story, and then the existing orchestration entry point, in that order.
- **OB-5** Enforcement Boundary: What the writer checks, what remains agent policy, and which write paths are not judged are stated separately.

## Acceptance Checks

- **AC-1** (OB-1) An expression of the skill states the behavior described under Handoff Input, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-2** (OB-2) An expression of the skill states the behavior described under Run the Writer, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-3** (OB-3) An expression of the skill states the behavior described under Refusals, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-4** (OB-4) An expression of the skill states the behavior described under After Success, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-5** (OB-5) An expression of the skill states the behavior described under Enforcement Boundary, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-6** (OB-1, OB-2, OB-3, OB-4, OB-5) The expression states no rule that contradicts these behaviors, and differences between tools are limited to mechanism.
