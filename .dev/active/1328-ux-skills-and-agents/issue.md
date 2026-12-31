# ux-skills-and-agents (Issue #1328)

- Date captured: 2026-12-30
- Author: repository owner
- Status: Promoted -> .dev/active/1328-ux-skills-and-agents/ (Issue #1328)
- Epic: #1325 (ux-gated-workflow), wave 2 child
- Integration branch: `epic/ux-gated-workflow-integration`

- Issue: #1328
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1328
- Last Updated: 2026-12-31
- Work Mode: full-feature

## Problem / Why

The ux-gated-workflow epic (#1325) adds a gated UX workflow to drm-harness. Waves 0 and 1 provide the run state, approval manifest, approval receipt capture, write-boundary hook, and visual evidence tools. No skill or agent yet drives a run through the four gates (G1 brief, G2 structure, G3 visual direction, G4 interaction and readiness). This child adds the coordinating skill, the three phase skills, and the three specialist agents that use those contracts.

## Proposed Behavior

- Four skills, produced through the harness sources and `scripts/harness-generation/Invoke-HarnessGeneration.ps1` for Claude, Codex, and Copilot, with `config/harness-parity-matrix.json` entries:
  - `ux-orchestrate`: main-session coordinator (as `orchestrate` is). Start, resume, status, revise a decision, select an alternative, record an approval only after consuming a matching unexpired receipt, and request the handoff. Each gate presents actual review material, a recommendation, tradeoffs, uncertainties, and the next permitted scope.
  - `ux-brief`: application audit first, then a UX-specific interview in small batches with concrete options and design consequences; facts and assumptions labeled; an approvable brief covering the handoff section 3 table.
  - `ux-design`: two or three materially different structural alternatives with equivalent tasks and content, visual alternatives on the selected structure, combined candidates rendered before approval, and state and interaction coverage.
  - `ux-review`: independent review; findings with artifact, severity, evidence, and disposition; blocking findings prevent readiness; materiality statements for corrections (D15).
- Three agents: `ux-brief-facilitator`, `ux-designer`, `ux-reviewer`, each model-routed like existing workers through routing configuration entries. `ux-reviewer` is read-only except for writing its findings and can never record an approval (D9).
- The fifth skill, `ux-implementation-handoff`, and pack-manifest and distribution completeness belong to the wave-3 child; this child lists its new files in spec.md for that child.

## Acceptance Criteria (early draft)

- [ ] UX-01 (primary owner): coordinator flow covers start, resume, status, revision, alternative selection, receipt-gated approval, and handoff request.
- [ ] Skill side of UX-03, UX-04, UX-10, and UX-15 is covered by the skills.
- [ ] The three agents exist on all three surfaces with model-routing entries; `ux-reviewer` cannot record an approval.
- [ ] Generated files match their sources (generator `-Check` clean) and parity-matrix entries exist.
- [ ] CI-dependent criteria are pending integration CI (fast mode, `child_ci: integration_only`).

## Constraints & Risks

- Depends on ux-run-state-and-approval-manifest, ux-approval-capture-and-write-boundaries, and ux-visual-evidence-and-design-tools; those contracts are prepared concurrently and verified in Phase 0 against the integration branch.
- Generated files are never hand-edited; conflicts in generated files are resolved by regenerating (D3).
- Synthetic fixtures only; tests verify behavior and integration, not exact prompt wording.

## Test Conditions to Consider

- [ ] Contract tests over the generated skill and agent files on each surface.
- [ ] Routing configuration and model-routing resolution for the three agents.
- [ ] Reviewer tool restrictions (no approval-recording capability).

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/ux-skills-and-agents/` folder from the template
