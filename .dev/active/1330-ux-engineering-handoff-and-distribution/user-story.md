# `2026-12-30-ux-engineering-handoff-and-distribution` — User Story

- Issue: #1330
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-12-31

## Story Statement

- As the owner of a consuming application repository, I want the UX workflow to hand the G4-approved scope to the existing engineering orchestration as a `.dev/potential/` entry that cites every approved artifact by SHA-256, so that production work starts from exactly what I approved and nothing else.
- As the owner, I want the handoff to refuse when G4 is not validly and currently approved, so that an agent recommendation, a stale approval, or changed evidence cannot start production work.
- As a harness maintainer, I want every file of the UX capability distributed to Claude, Codex and AGENTS, and Copilot through the pack manifests, including a Codex-only install, so that each supported surface receives a complete and working capability without affecting non-UX workflows.
- As a reviewer of the epic, I want an end-to-end acceptance suite over a synthetic fixture application with a traceability table for UX-01 to UX-16, and documentation that separates mechanical enforcement from agent policy, so that I can verify what the capability guarantees and what it does not.

## Problem / Why

The gated UX workflow of epic #1325 ends at gate G4 (interaction and readiness). Without a deterministic handoff, the approved UX scope does not reach the existing engineering orchestration in a bounded, verifiable form, and the approval binding established by G1 to G4 is lost at the point where production code changes start. The epic capability must also ship to every supported surface (Claude, Codex and AGENTS, Copilot) and be proven end to end against the acceptance scenarios UX-01 to UX-16 (owner decisions D1, D10, D16).

## Personas & Scenarios

- Persona: Repository owner running a UX workflow
  - Owns a consuming Electron, React, and sidecar application and approves each gate by typing `/ux-approve <gate> <option>`.
  - Cares that production code reflects the approved revisions and that approvals cannot be fabricated by an agent.
  - Constrained by review time; relies on the existing `/orchestrate` and `/epic-plan` path rather than a new scheduler.
  - Frustrated when approved design intent is lost or paraphrased between design and engineering.
- Persona: Engineering orchestrator and `prd-feature` agent
  - Consumes a promoted `issue.md` in an active feature folder.
  - Needs bounded scope, acceptance criteria with required evidence, platform boundaries to preserve, and return-to-design conditions in the issue body.
  - Cannot read approval receipts and must not re-run the UX gates.
- Persona: Harness maintainer
  - Distributes the harness to destination repositories, some of which use Codex only.
  - Needs pack manifests, the parity matrix, and generated files to stay complete and consistent, with checks that fail when a file is missing.
- Scenario: Handoff after G4
  - The owner approves G4 for workflow `sample`. The `ux-orchestrate` coordinator invokes the `ux-implementation-handoff` skill, which runs the writer.
  - The writer recomputes every approval-manifest hash, confirms G1 to G3 are current and no blocking finding is open, and writes `.dev/potential/<date>-ux-sample-slice-1.md` and the durable citation record.
  - The coordinator promotes the entry with `mcp__drm-harness__potential_to_issue`, creates the active folder with `mcp__drm-harness__new_active_feature_folder`, and starts `/orchestrate`. The owner expects the GitHub issue to carry every citation and acceptance criterion.
- Scenario: Evidence changed after approval
  - After G3 approval, an evidence PNG is regenerated. The coordinator attempts the handoff.
  - The writer refuses with `UX_HANDOFF_REFUSED: MANIFEST_HASH_MISMATCH` naming the changed path, and writes nothing. The owner returns to design review for the affected gate.
- Scenario: Codex-only installation
  - A maintainer installs the harness into a repository that uses Codex only. The destination receives `.agents/` and `.codex/` content and no `.claude/` tree.
  - The UX skills, agents, hooks, and library are present under Codex paths, every path named by the UX skill and hook text resolves, and the existing non-UX skills and hooks are still installed.

## Acceptance Criteria

- [x] After a fixture G4 approval, the handoff writer produces a `.dev/potential/` entry that contains the approved scope and exact revisions, every approved artifact with its SHA-256, the screen, state, and transition mapping, the components, styles, tokens, and assets, the Electron, React, and sidecar boundaries to preserve, the UX acceptance criteria with required evidence, the first bounded slice and its exclusions, and the return-to-design conditions.
- [x] The writer refuses, writes nothing, and reports a specific `UX_HANDOFF_REFUSED` code when the run state is missing, G4 is not approved, the G4 approval record is invalid, missing a receipt reference, expired, or unrelated to the run, an earlier gate is stale, an approved artifact's hash no longer matches, a blocking finding is open, a handoff element is missing, or the target exists with different content.
- [x] Running the writer twice with identical inputs produces byte-identical output and reports `Unchanged` on the second run.
- [x] The potential entry is consumed by the existing promotion path without code change: a test promotes the golden entry with the existing promotion function and finds every handoff subsection and every SHA-256 citation in the issue body.
- [x] The writer starts no second scheduler: it invokes no MCP tool, `gh`, or `git`, and the skill directs the coordinator to the existing `potential_to_issue`, `new_active_feature_folder`, `prd-feature`, and `/orchestrate` or `/epic-plan` path.
- [x] The `ux-implementation-handoff` skill is available on Claude through the harness generator and on Codex and Copilot through the shared `.agents/skills/` layer, with parity-matrix entries, and `Invoke-HarnessGeneration.ps1 -Check` exits 0.
- [x] Every skill, agent, hook, library, template, and profile file of the epic is listed in the applicable pack manifests or published through the Codex library virtual directory, and the completeness, dependency-closure, resource-contract, and skill-bundle tests pass.
- [x] A Codex-only install test shows that all UX files reach a Codex-only destination, no `.claude/` path is published, every referenced Codex path resolves, and pre-existing non-UX core files are still published.
- [x] Ordinary non-UX workflows are unaffected: the approval hook and write-boundary hook emit no decision for non-UX activity, and the full test suites show no new failure relative to the `Phase 0 baseline`.
- [x] A synthetic Electron, React, and sidecar fixture application and an end-to-end suite demonstrate UX-01 to UX-16, including the UX-02 flow through G1 to G4 on concrete fixture material and the UX-14 handoff, with a traceability table that maps each of the 16 scenarios to its tests across the epic.
- [x] Every simulated approval, receipt, and Penpot response is labeled as a fixture, and no receipt or credential is committed.
- [x] The UX-12 live Penpot check is reported as unverified pending owner sign-in, naming the missing prerequisite and the runbook; no fixture result is presented as a live result.
- [x] User documentation states what is mechanically enforced and what remains agent policy, lists the uncovered write paths, and states that the approval receipt prevents agent fabrication but is not cryptographic authentication.
- [ ] The acceptance suite and the distribution checks pass on the integration pull request (pending integration CI).

## Non-Goals

- Merging `main`, publishing packages, or creating a release (D4).
- Product-specific UX discovery for the motivating application.
- Adding npm dependencies to the harness or installing preview tooling into any application (D7).
- A second engineering scheduler, checkpoint system, or delivery system, or any change to `potential_to_issue`, `new_active_feature_folder`, or `prd-feature`.
- Cryptographic authentication of approvals (D11).
- A live Penpot check; it remains unverified until the owner authenticates (D6, D10).
- Committing credentials, Penpot tokens, or approval receipts.
- Creating or changing the upstream contracts owned by earlier waves, other than the Codex library route recorded under `## Contract Changes` in `spec.md`.
