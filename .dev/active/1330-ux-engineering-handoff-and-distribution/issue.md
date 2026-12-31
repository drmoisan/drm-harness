# ux-engineering-handoff-and-distribution (Issue #1330)

- Date captured: 2026-12-30
- Author: repository owner
- Status: Promoted -> .dev/active/1330-ux-engineering-handoff-and-distribution/ (Issue #1330)
- Epic: #1325 (ux-gated-workflow), wave 3 (final child); epic manifest `.dev/epics/ux-gated-workflow/epic.md`
- Depends on: ux-skills-and-agents (which depends on ux-run-state-and-approval-manifest, ux-approval-capture-and-write-boundaries, and ux-visual-evidence-and-design-tools)

- Issue: #1330
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1330
- Last Updated: 2026-12-31
- Work Mode: full-feature

## Problem / Why

The gated UX workflow of epic #1325 ends at gate G4 (interaction and readiness). Without a deterministic handoff, the approved UX scope does not reach the existing engineering orchestration in a bounded, verifiable form, and the approval binding established by G1 to G4 is lost at the point where production code changes start. The epic capability must also ship to every supported surface (Claude, Codex and AGENTS, Copilot) and be proven end to end against the acceptance scenarios UX-01 to UX-16 (owner decisions D1, D10, D16).

## Proposed Behavior

- A `ux-implementation-handoff` skill and its deterministic writer (D16). After G4 is approved, the writer produces a `.dev/potential/` entry that cites every approved artifact with its SHA-256, the approved scope and exact revisions, the screen, state, and transition mapping, the components and tokens, the Electron, React, and sidecar boundaries to preserve, the UX acceptance criteria and required evidence, the first bounded slice and its exclusions, and the return-to-design conditions. The entry feeds the existing `potential_to_issue`, `new_active_feature_folder`, `prd-feature`, and `/orchestrate` or `/epic-plan` path; no second scheduler is created. The writer refuses without a valid, current G4 approval (UX-05 handoff side, UX-14). The skill is produced through the harness generator for all three surfaces with parity-matrix entries.
- Distribution (D1, UX-16): every new skill, agent, hook, library, template, and profile from the whole epic is listed in the pack manifests for Claude, Codex and AGENTS, and Copilot as applicable; pack-manifest completeness and dependency-closure tests pass; an explicit Codex-only install path test exists; ordinary non-UX workflows are unaffected; `Invoke-HarnessGeneration.ps1 -Check` and the parity-matrix checks pass.
- An end-to-end acceptance suite: a synthetic Electron, React, and sidecar fixture application and a test suite demonstrating UX-01 to UX-16 end to end (UX-02 normal discovery-to-handoff flow G1 to G4 with concrete material, UX-14 handoff), with a traceability table mapping each scenario to its tests across the epic. The live portion of UX-12 is reported unverified pending owner Penpot sign-in (D6, D10).
- User documentation stating what is mechanically enforced and what remains agent policy, including the uncovered write paths.

## Acceptance Criteria (early draft)

- [ ] The handoff writer produces a `.dev/potential/` entry with every D16 element and SHA-256 citations, and refuses without a valid, current G4 approval.
- [ ] Every new epic artifact is listed in the applicable pack manifests, with completeness and dependency-closure tests passing and a Codex-only install path test.
- [ ] A synthetic fixture application and end-to-end suite cover UX-01 to UX-16 with a traceability table; the live portion of UX-12 is reported unverified.
- [ ] User documentation separates mechanical enforcement from agent policy and lists uncovered write paths.

## Constraints & Risks

- Synthetic fixtures only; every simulated approval and external response is labeled as a fixture.
- No npm dependencies are added to the harness (D7).
- Generated files change only through their sources and `Invoke-HarnessGeneration.ps1`; conflicts are resolved by regenerating (D3).
- Upstream contracts are prepared concurrently and are not yet merged; Phase 0 verifies them on the integration branch.
- Fast mode: no child pull request; CI-dependent criteria are pending integration CI.
- Out of scope: merging `main`, publishing, releasing (D4).

## Test Conditions to Consider

- [ ] Unit coverage of the handoff writer (refusal paths, hash citation, element completeness)
- [ ] End-to-end scenario suite over the synthetic fixture application
- [ ] Pack-manifest completeness, dependency closure, and Codex-only install path

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/ux-engineering-handoff-and-distribution/` folder from the template
