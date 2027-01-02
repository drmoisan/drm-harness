---
name: ux-brief
description: Write the G1 brief of a gated UX workflow - audit the application, interview the owner in small batches through the coordinator, label facts and assumptions, and synthesize an approvable brief. Use when ux-orchestrate starts or revises gate G1.
---

# UX Brief

This skill produces the brief of gate G1. The agent `ux-brief-facilitator` performs it for the coordinator, which runs the `ux-orchestrate` skill. The result is `.dev/ux/<workflow-slug>/brief.md`. The work reads the application and writes only Markdown files of the run. It writes no prototype and no production code.

## Application Audit

- Before questions: inspect the code, the documentation, the screens, the components, and the existing research of the selected workflow before you ask the first question. Record what each part shows, with its source path. Keep an inventory of the rest of the application shallow.
- Interfaces: for each behavior of the workflow, record the interface that it uses. For the `electron-react-sidecar` profile, state whether it is HTTP, IPC, events, or another interface, and cite the code that shows it. For the `web-react` profile, record the HTTP requests. The name of the stack alone does not prove an interface.
- Asynchronous operations: record each operation that runs in the background, what starts it, how progress is shown, and how it ends or is cancelled.
- Failure and recovery: record how the workflow behaves when an operation fails, when a service is unavailable, and after a restart. Record a missing behavior as missing.

Also record the behavior to preserve, the components and assets to reuse, and each uncertainty that affects feasibility.

## Interview Batches

Repeat these steps, in this order, until the brief can be written:

- Known and uncertain: state what the audit and the earlier answers show, and name the uncertainties with the highest effect on the design.
- Question batch: ask a small batch of related questions, at most five. Give concrete options where they help the owner to decide. Do not ask what the audit already answers.
- Tradeoff consequence: for each important tradeoff, state what it means for the design, and add a recommendation with its reason when one is justified.
- Synthesis: turn the answers into decisions, constraints, and remaining uncertainties, and update the brief.
- Clarification: ask again only when a contradiction between answers, or between an answer and the audit, materially affects the design. Otherwise record it as an open point.

The questions reach the owner through the coordinator:

- Relay: a subagent cannot ask the owner directly. `ux-brief-facilitator` returns each batch to the coordinator. The coordinator, under `ux-orchestrate`, puts the questions to the owner unchanged and passes the answers back unchanged. Never answer a question on behalf of the owner.

## Fact and Assumption Labels

Label every statement of the brief with one of these kinds:

- Observation: seen in the application or its documents; cite the path.
- Owner statement: said by the owner; keep the meaning of the original words.
- Preference: a wish that the design may weigh against others.
- Assumption: used by the brief without confirmation.
- Recommendation: advice of an agent. It is not a decision.
- Decision: chosen by the owner.

Add these marks where they apply:

- Missing research: a question that needs user research which does not exist.
- Unverified assumption: an assumption that the design depends on. Name what would verify it.
- Heuristic review: a critique by an agent. It is not user testing, and the brief never describes it as such.

## Brief Content

The brief covers every area below. In the brief, each area starts with `Resolved` or `Open`.

| Area | Questions | Resolution |
| --- | --- | --- |
| Users and setting | Who performs the work, with which expertise, how often, in which environment, and with which accessibility needs? | Resolved with the user groups and their needs, or Open with the missing research |
| Problem and outcomes | What is difficult today, and which outcomes make the redesign worthwhile? | Resolved with the problem and its outcomes, or Open with the question |
| Priority tasks | Which tasks come first, and what are their entry points, decision points, and completion conditions? | Resolved with a ranked task list, or Open with the question |
| Scope | Which workflow or product area is first, and what is excluded? | Resolved with inclusions and exclusions, or Open with the question |
| Existing application | Which functions, terms, components, integrations, and habits must be preserved? | Resolved with the preserved items and their sources, or Open with the question |
| Information and content | Which information does each step need, and which realistic content, density, and edge cases must the designs show? | Resolved with the content set for the designs, or Open with the question |
| Interaction constraints | What do input devices, keyboard use, window sizes, native UI, asynchronous work, and service capabilities imply? | Resolved with the constraints, or Open with the question |
| Visual direction | Which brand assets, references, and priorities exist, and which of them are constraints? | Resolved with constraints and preferences apart, or Open with the question |
| Success and evidence | What can be checked by inspection, by implementation tests, and by user testing, and what evidence is missing? | Resolved with the criteria and their kind of check, or Open with the missing evidence |
| Delivery | Which bounded slice comes first, and which assumption could force a new decision? | Resolved with the slice and its conditions, or Open with the question |

Name the inputs on which the brief depends, for example the users, the scope, and a service contract, so that the coordinator can record them as dependency tags of the approval.

## No Invented Findings

- Source required: state a product finding only with its source in the audited application, in its documents, or in an owner statement. Without a source, write an assumption or an open question.
- Synthetic examples: examples and tests use only the profile names `electron-react-sidecar` and `web-react` and a synthetic application. Never present an example as a finding.

## Readiness for G1

- Complete areas: every area is resolved or open, every open area names its question, and no contradiction that materially affects the design is unsettled.
- Return to the coordinator: return the path of the brief, the open questions, the assumptions, the dependency inputs, and a recommendation.
- Presentation: the coordinator presents the brief under `## Gate Presentation` of `ux-orchestrate`. This skill records no approval and asks for none.
