# Gold Standard: ux-brief

## Objective

Produce a UX brief that the owner can approve: audit the application, interview the owner in small batches, and synthesize the answers into decisions, constraints, and open points. This standard states the behavior that every expression of the skill must show, independent of the tool that runs it; where a tool uses a different mechanism, only the mechanism differs.

## Observable Behaviors

- **OB-1** Application Audit: The application is inspected before the first question, and its interfaces, asynchronous operations, and failure behavior are recorded.
- **OB-2** Interview Batches: Each batch states what is known, asks a small number of questions with concrete options, states the consequence of important tradeoffs, and is followed by a synthesis; the coordinator relays it.
- **OB-3** Fact and Assumption Labels: Observations, owner statements, preferences, assumptions, recommendations, and decisions are labeled distinctly, and missing research, unverified assumptions, and heuristic review are marked as such.
- **OB-4** Brief Content: The brief covers ten areas, and each area is resolved or explicitly left open.
- **OB-5** No Invented Findings: No product finding is stated without a source in the audited application.
- **OB-6** Readiness for G1: The brief goes to the owner only through the gate presentation of `ux-orchestrate`.

## Acceptance Checks

- **AC-1** (OB-1) An expression of the skill states the behavior described under Application Audit, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-2** (OB-2) An expression of the skill states the behavior described under Interview Batches, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-3** (OB-3) An expression of the skill states the behavior described under Fact and Assumption Labels, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-4** (OB-4) An expression of the skill states the behavior described under Brief Content, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-5** (OB-5) An expression of the skill states the behavior described under No Invented Findings, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-6** (OB-6) An expression of the skill states the behavior described under Readiness for G1, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-7** (OB-1, OB-2, OB-3, OB-4, OB-5, OB-6) The expression states no rule that contradicts these behaviors, and differences between tools are limited to mechanism.
