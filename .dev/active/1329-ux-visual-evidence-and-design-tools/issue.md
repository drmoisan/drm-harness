# ux-visual-evidence-and-design-tools (Issue #1329)

- Date captured: 2026-12-30
- Author: repository owner
- Status: Promoted -> .dev/active/1329-ux-visual-evidence-and-design-tools/ (Issue #1329)
- Epic: #1325 (ux-gated-workflow), wave 1 child; depends on ux-run-state-and-approval-manifest

- Issue: #1329
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1329
- Last Updated: 2026-12-31
- Work Mode: full-feature

## Problem / Why

The gated UX workflow (epic #1325) needs reviewable visual evidence for gates G2 and G3, an optional
richer design canvas, and preview guidance for consuming applications. Prose is not acceptable as
visual evidence (decision D5), so the harness needs a capture tool whose outputs bind to approval
manifests by SHA-256, an optional Penpot adapter that never fabricates external-tool success
(D6), and preview templates that do not add dependencies to the harness (D7).

## Proposed Behavior

- Visual evidence capture (D5): self-contained HTML/CSS wireframes and screens are captured to PNG by
  headless Chrome at the window sizes the application profile defines. The browser executable is
  resolved portably. The SHA-256 of each output becomes an approval-manifest entry in the format the
  wave-0 child defines in `.claude/lib/ux-workflow/UxWorkflow.psm1`. Missing evidence leaves the
  gate pending. The browser process sits behind a seam, so unit tests launch no browser and create
  no temporary files.
- Penpot adapter (D6): optional integration with the hosted MCP endpoint
  `https://design.penpot.app/mcp/stream` (server name `penpot`, registered by the owner in user
  scope). The adapter verifies the connection and target scope before any modification, operates on
  explicit file, page, and board targets, serializes writes, resumes without duplicate or
  destructive changes, reports disconnects, missing exports, and unsupported operations accurately,
  and records Penpot IDs and export hashes as manifest entries. It is built and tested against
  labeled fixtures, and a runbook describes the live check, which stays unverified until the owner
  authenticates. The repository documents registration but never commits credentials or edits user
  configuration.
- Preview templates and guidance (D7): a Storybook story pattern, an MSW handler pattern for HTTP,
  and an IPC or sidecar mock-adapter pattern. No npm dependency is added to the harness. Preview
  evidence is never reported as validation of native Electron behavior.

## Acceptance Criteria (early draft)

- [ ] UX-03 (evidence side): structural and visual alternatives produce inspectable PNG evidence with SHA-256 manifest entries.
- [ ] UX-11: without Penpot configured, evidence capture and the other stages work, and missing Penpot capability is reported explicitly.
- [ ] UX-12: disconnect, missing export, and interrupted write are reported specifically, and resume avoids duplicate or destructive changes (live portion may remain unverified per D10).
- [ ] UX-13: preview templates handle HTTP and IPC boundaries, and preview evidence is not reported as native Electron validation.

## Constraints & Risks

- Synthetic fixtures only; every simulated Penpot response is labeled as a fixture.
- No npm dependencies added; no credentials committed; no user configuration edited.
- Depends on the wave-0 manifest format and application profile, prepared concurrently and not yet merged.

## Test Conditions to Consider

- [ ] Unit coverage of capture planning, hashing, and manifest-entry emission with an injected browser seam
- [ ] Penpot adapter state handling against labeled fixtures (disconnect, missing export, resume)
- [ ] Template content contract tests

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/ux-visual-evidence-and-design-tools/` folder from the template
