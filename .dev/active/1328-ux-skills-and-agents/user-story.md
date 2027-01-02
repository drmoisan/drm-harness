# ux-skills-and-agents (Issue #1328) — User Story

- Issue: #1328
- Parent: epic ux-gated-workflow (#1325), wave-2 child
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-12-31
- Work Mode: full-feature
- Spec: `.dev/active/1328-ux-skills-and-agents/spec.md`

## Story Statement

- As a repository owner running a UX workflow in a consuming application, I want one coordinating entry point (`ux-orchestrate`) that starts, resumes, reports status, revises a decision, selects an alternative, records a gate approval only from my own typed receipt, and requests the handoff, so that each of G1 to G4 is decided by me on concrete, hashed review material.
- As a repository owner, I want a brief interview that audits the application first, asks small batches of questions with concrete options and design consequences, and labels facts and assumptions, so that the brief I approve at G1 reflects the application and my decisions rather than invented findings.
- As a repository owner, I want structural and visual alternatives rendered as inspectable evidence, with revised or combined candidates rendered before I approve them, so that I compare real material and no earlier approval transfers to a changed candidate.
- As a repository owner, I want an independent reviewer that records findings with severity, evidence, and disposition and that cannot record an approval, so that blocking findings prevent readiness and review is never mistaken for consent.
- As a harness maintainer, I want the skills and agents generated from one source for Claude and Codex, consumed by Copilot through the parity matrix, and model-routed like existing workers, so that the three surfaces stay in parity and generated files are never hand-edited.

## Problem / Why

The ux-gated-workflow epic (#1325) adds a gated UX workflow to drm-harness. Waves 0 and 1 provide the run state, approval manifest, approval receipt capture, write-boundary hook, and visual evidence tools. No skill or agent yet drives a run through the four gates (G1 brief, G2 structure, G3 visual direction, G4 interaction and readiness). This child adds the coordinating skill, the three phase skills, the three specialist agents, their model routing, and a Claude hook that restricts the agents' write scope.

## Personas & Scenarios

- Persona: Repository owner (product decision maker)
  - Owns the consuming application and decides each UX gate.
  - Cares that approvals are bound to the material actually reviewed and cannot be fabricated by an agent.
  - Constraint: limited time per gate; needs a recommendation, tradeoffs, uncertainties, and the next permitted scope in one presentation.
  - Frustration: generic questionnaires, prose in place of visual evidence, and approvals that silently carry over to changed designs.
- Persona: Harness maintainer
  - Maintains drm-harness across Claude, Codex, and Copilot.
  - Cares that new skills and agents are generated from sources, listed in the parity matrix, routed through existing model-routing policy, and covered by repository gates.
  - Constraint: generated files change only through `Invoke-HarnessGeneration.ps1`; tests use synthetic fixtures only.

- Scenario: Start and brief (UX-01)
  - The owner runs `/ux-orchestrate start checkout-flow` in a synthetic `electron-react-sidecar` fixture.
  - `ux-orchestrate` creates the run state and delegates to `ux-brief-facilitator` with a routed model.
  - The facilitator audits the fixture, records which behavior uses HTTP, IPC, or events, and returns the first small batch of questions with concrete options; the coordinator relays the batch to the owner.
  - After the interview, the coordinator presents G1 with the brief and its SHA-256, a recommendation, tradeoffs, uncertainties labeled as facts or assumptions, and the next permitted scope.
  - The owner types `/ux-approve G1 brief`; the coordinator consumes the matching unexpired receipt and records the approval.
- Scenario: Alternatives and a combined candidate (UX-03, UX-04)
  - At G2 the designer produces two structurally different alternatives with equivalent tasks and content, captured as PNG evidence.
  - The owner asks for the layout of option A with the navigation of option B. The designer renders the combined candidate and captures its evidence; the coordinator presents it with a new manifest. The earlier selection of option A is not an approval of the combined candidate.
- Scenario: Blocked readiness (UX-10)
  - At G4 the reviewer records a blocking accessibility finding. The coordinator does not claim readiness and states that the finding must be resolved or dispositioned before G4 can be presented for approval.
- Scenario: Reviewer attempts to write outside its scope
  - `ux-reviewer` attempts to write `artifacts/orchestration/ux-state.json`. The Claude hook denies the call with `UX_AGENT_WRITE_SCOPE_BLOCKED:`. On Codex the restriction is policy-only, and the receipt requirement prevents any recorded approval without the owner's typed receipt.
- Scenario: Shared visual foundation (UX-15)
  - The owner starts a second workflow and names the approved visual foundation of the first. The coordinator records the reference with its manifest hash and `depends_on` tags, verifies that it is not stale, and routes new workflow-specific decisions through their gates.

## Acceptance Criteria

- [x] UX-01: `ux-orchestrate` provides the operations Start, Resume, Status, Revise, Select, Approve, and Handoff Request as `###` subsections of `## Operations` on every surface copy, verified by a heading-structure test.
- [x] UX-01: `ux-orchestrate` runs in the main session (Claude copy has `argument-hint` and `$ARGUMENTS`, no `context` or `agent` key), verified by a frontmatter parse test.
- [x] UX-01: `ux-brief` requires an application audit before questions, small interview batches, fact and assumption labels, the ten brief areas of handoff section 3, and no invented findings, verified by heading and table-row tests.
- [x] Gate order G1, G2, G3, G4 is stated in `ux-orchestrate` `## Gate Order` with the rule that a gate is presented only after every earlier gate is approved and not stale, verified by a table-order test.
- [x] Every gate presentation lists review material with hashes, recommendation, tradeoffs, uncertainties, and next permitted scope, verified by a label-order test.
- [x] An approval is recorded only after the coordinator consumes a receipt with gate match, option match, scope match, unexpired status, and manifest hash match; `## Not Consent` lists recommendation, planning directive, owner-directive block, validator success, hash existence, approval of a different candidate, and reviewer output, verified by label tests.
- [x] UX-03: `ux-design` requires two or three structurally different alternatives with equivalent tasks and content, visual alternatives on the selected structure, and rendered evidence through the wave-1 capture command, verified by heading and cross-reference tests.
- [x] UX-04: `ux-design` requires revised and combined candidates to be rendered and captured before presentation, with no transfer of a previous approval, verified by heading tests.
- [x] UX-10: `ux-orchestrate` `## Readiness` and `ux-review` `## Blocking Findings and Readiness` prevent a readiness claim when material is missing or a blocking finding is unresolved and state the next required action, verified by heading tests.
- [x] UX-15: shared visual foundation reuse is explicit, by approval reference and `depends_on` tags, with new workflow-specific decisions reviewed, verified by heading and cross-reference tests.
- [x] The agents `ux-brief-facilitator`, `ux-designer`, and `ux-reviewer` exist on Claude and Codex (base alias and the variants `-c1`, `-c2`, `-c3`, `-c3-elevated`, `-c4`), each preloading its phase skill, verified by frontmatter tests and the variant generator `--check`.
- [x] The three agents resolve through Codex model routing in Python, PowerShell, and TypeScript and through Claude model routing with no configuration change, verified by extended routing tests and the family parity tests.
- [x] `ux-reviewer` has no Bash, Edit, MultiEdit, NotebookEdit, or MCP tool and one `Write(...)` entry under `.dev/ux/`, verified by a frontmatter parse test.
- [x] The Claude hook `enforce-ux-agent-write-scope.ps1` passes through non-UX payloads, denies reviewer Bash and reviewer writes outside `.dev/ux/<workflow-slug>/review/`, and denies all three agents writes to approval records, `ux-state.json`, and the receipt store, verified by Pester with synthetic in-memory payloads at no less than 85% line coverage.
- [x] The Codex policy-only reviewer restriction and the Copilot CLI and cloud agent gap are disclosed in the skills, verified by heading and label tests.
- [x] `Invoke-HarnessGeneration.ps1 -Check` is clean, the parity-matrix gate passes with the new entries, and the push-down resource, completeness, and dependency-closure tests pass with this child's files in the pack manifests.
- [x] Phase 0 records each upstream Planned Contract Name as resolved on `origin/epic/ux-gated-workflow-integration` or `BLOCKED`.
- [x] The Linux hook-suite job passes the new hook tests on the integration branch (pending integration CI).
- [x] `CI Required Gate` is green on the integration pull request into `main` (pending integration CI).

## Non-Goals

- `ux-implementation-handoff`, the handoff writer, distribution completeness beyond this child's own pack-manifest entries, the Codex-only install test, and the end-to-end UX-01 to UX-16 suite (wave 3).
- Run state, approval manifest, invalidation, and profiles (wave 0); receipt capture, `/ux-approve`, and the write-boundary hook (wave 1); evidence capture, Penpot, and preview templates (wave 1).
- Native Copilot agent, prompt, or skill files.
- A Codex hook keyed on agent identity.
- Product-specific UX discovery and cryptographic authentication of approvals.
