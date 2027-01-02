# ux-sample-slice-1 (Potential)

- Date captured: 2026-12-31
- Author: ux-implementation-handoff (generated)
- Status: Draft
- UX Workflow: sample
- UX Handoff Manifest SHA-256: 827c347d81dd825a8ff5b382fafc2fcd865fae207048eed751ba6922bfd8f4b9

## Problem / Why

The design of the UX workflow `sample` passed the gates G1 to G4. Slice 1 needs an implementation that keeps the approved scope and can be checked against the approved artifacts.

## Proposed Behavior

Implement slice 1 as the approved artifacts below show it. A change to an approved decision goes back to the UX workflow.

### Approved Scope and Revisions

- G1: option `brief-first`, approved at 2026-12-31T08:10:00Z, next permitted scope `none`
  - Record: `.dev/ux/sample/approvals/G1-1.json`; manifest SHA-256 `1f31c04930dd870daf710e5c44ebae41acf4310ad82e92a6137a80e7afc4358d`
  - Scope: repository `fixture-owner/fixture-app`, workflow `sample`
- G2: option `structure-combined`, approved at 2026-12-31T09:10:00Z, next permitted scope `none`
  - Record: `.dev/ux/sample/approvals/G2-1.json`; manifest SHA-256 `7345a8790d2272a6cb3fc31891a5f9c521c31677d868f52e357883a5d4bfdcb5`
  - Scope: repository `fixture-owner/fixture-app`, workflow `sample`
- G3: option `visual-quiet`, approved at 2026-12-31T10:10:00Z, next permitted scope `preview`
  - Record: `.dev/ux/sample/approvals/G3-1.json`; manifest SHA-256 `f1a67ba67576cc870e13c9ce874d7c17331eff169a60c9a150d347c4f8dfb97f`
  - Scope: repository `fixture-owner/fixture-app`, workflow `sample`
- G4: option `states-first`, approved at 2026-12-31T11:10:00Z, next permitted scope `production`
  - Record: `.dev/ux/sample/approvals/G4-1.json`; manifest SHA-256 `c7651516fc5d589d876d5ed94442f29621d154370219f9e7153da3c6cdfecc43`
  - Scope: repository `fixture-owner/fixture-app`, workflow `sample`

### Approved Artifacts (SHA-256)

- G1: file `.dev/ux/sample/brief.md`, SHA-256 `61d2b4cb9655218968c039cd628c573c54b15038869792305369c423532d20cc`
- G2: file `.dev/ux/sample/alternatives/structure-combined/index.html`, SHA-256 `441a1a439d4558839ad0d2b8e54e0417a61adee66b06daf0f8dd6c28de5bc374`
- G2: file `.dev/ux/sample/evidence/structure-combined/index.desktop.png`, SHA-256 `de9f6285b564ccd3f221a03405d5352d5129b6d929b72da19855ecaedb597ec3`
- G2: file `.dev/ux/sample/evidence/structure-combined/index.narrow.png`, SHA-256 `2484eaf3c608d271170c5e5af5cc4d4ea518c5dabbc77d2c34fec738d6427d2a`
- G3: file `.dev/ux/sample/alternatives/visual-quiet/index.html`, SHA-256 `ca9f358b7a127098ba982c0e8c9644716825ab74a9431dfa310934327a70d592`
- G3: file `.dev/ux/sample/evidence/visual-quiet/index.desktop.png`, SHA-256 `de9f6285b564ccd3f221a03405d5352d5129b6d929b72da19855ecaedb597ec3`
- G3: file `.dev/ux/sample/evidence/visual-quiet/index.narrow.png`, SHA-256 `2484eaf3c608d271170c5e5af5cc4d4ea518c5dabbc77d2c34fec738d6427d2a`
- G4: file `.dev/ux/sample/alternatives/states/index.html`, SHA-256 `b354528c51ac3b2aa8606a29a7b38cf9204d6a92e482acd1c57a2871637a6640`
- G4: file `.dev/ux/sample/evidence/states/index.desktop.png`, SHA-256 `de9f6285b564ccd3f221a03405d5352d5129b6d929b72da19855ecaedb597ec3`
- G4: file `.dev/ux/sample/evidence/states/index.narrow.png`, SHA-256 `2484eaf3c608d271170c5e5af5cc4d4ea518c5dabbc77d2c34fec738d6427d2a`

### Screen, State, and Transition Mapping

- - screen: Imports
  - states:
    - loading
    - empty
    - default
    - error
    - unavailable-service
  - transitions: loading to default when GET /imports answers; any state to unavailable-service when the sidecar stops

### Components, Styles, Tokens, and Assets

- ImportPanel
- token color.text
- token color.surface

### Platform Boundaries to Preserve

- Electron main: The main process owns the file dialog and the sidecar process.
- Electron preload: The preload script exposes openFile and onSidecarStatus only.
- Electron renderer: The renderer has no Node access.
- React: ImportPanel keeps its sidecarUrl property.
- Sidecar HTTP and IPC: GET /imports keeps its response shape; sidecar:status stays an IPC event.

### First Bounded Slice

Read-only list of imports with progress.

### Exclusions

- Removal of an import
- Account settings

## Acceptance Criteria (early draft)

- [ ] The list shows each import with its state.
  - Evidence: Component test of ImportPanel
- [ ] A stopped sidecar shows the unavailable-service state.
  - Evidence:
    - Renderer test with the network error response
    - Check in the Electron shell

## Constraints & Risks

### Return-to-Design Conditions

- `input:navigation`: a change of this input reopens G2, G3, G4.
- `input:service-contract`: a change of this input reopens G4.
- `input:user-roles`: a change of this input reopens G1, G2, G3, G4.
- `input:visual-rules`: a change of this input reopens G3, G4.

A change to a cited artifact makes its approval stale and returns the work to its gate.

### Accepted Uncertainties

- G1: The error texts for support are open.
- G4: The stop time of a large import is not measured.

### Enforcement Limits

- The SHA-256 values are a policy-level integrity check. They are not a cryptographic control.
- The write boundary judges file tools and shell commands with a visible target. It does not judge targets held in variables, scripts, package commands, other tools, or edits made outside the agent.
- The implementation workflow, not the handoff writer, checks that the code matches the approved artifacts.

## Test Conditions to Consider

- [ ] The evidence named by each acceptance criterion exists and passes
- [ ] Each listed screen, state, and transition is covered
- [ ] Each platform boundary keeps its contract
- [ ] The SHA-256 of each cited artifact matches before the implementation starts

## Next Step

- [ ] Promote this entry with `mcp__drm-harness__potential_to_issue` and the work mode `full-feature`
- [ ] Create the feature folder with `mcp__drm-harness__new_active_feature_folder`
- [ ] Run `/orchestrate` for the feature, or `/epic-plan` when the slice exceeds one feature
