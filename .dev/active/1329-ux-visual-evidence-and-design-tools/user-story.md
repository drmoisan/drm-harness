# ux-visual-evidence-and-design-tools — User Story

- Issue: #1329
- Epic: #1325 (ux-gated-workflow), wave 1 child
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-12-31

## Story Statement

- As the repository owner running a gated UX workflow in a consuming application, I want each G2 and G3
  alternative captured to PNG at defined viewports and bound to the approval manifest by SHA-256, so that
  I approve the exact material I reviewed and a missing or failed capture leaves the gate pending instead
  of being replaced by prose.
- As the repository owner, I want the workflow to run fully without Penpot and to report missing Penpot
  capability explicitly, so that the optional canvas never blocks ordinary stages and no external-tool
  success is fabricated.
- As the repository owner using Penpot, I want the adapter to verify the session and explicit file,
  page, and board targets before writing, serialize writes, and resume without duplicate or destructive
  changes, so that my design files stay intact after a disconnect or interruption.
- As the repository owner, I want fixture results kept separate from live results and a runbook for the
  live check, so that I know what was verified and what still depends on my sign-in.
- As the repository owner adopting previews after G3, I want Storybook, MSW, and IPC or sidecar mock
  templates that add no dependency to the harness and state their limits, so that preview evidence is
  not mistaken for native Electron validation.

## Problem / Why

The gated UX workflow (epic #1325) needs reviewable visual evidence for gates G2 and G3, an optional
richer design canvas, and preview guidance for consuming applications. Prose is not acceptable as
visual evidence (D5), so the harness needs a capture tool whose outputs bind to approval manifests by
SHA-256, an optional Penpot adapter that never fabricates external-tool success (D6), and preview
templates that do not add dependencies to the harness (D7).

## Personas & Scenarios

- Persona: repository owner (sole approver)
  - Owns the consuming application (for example an `electron-react-sidecar` or `web-react` profile) and
    the harness.
  - Cares that approvals bind to concrete, hashed material and that agents cannot fabricate evidence or
    tool success.
  - Constraints: no new npm dependencies in the harness; credentials stay in host configuration; Penpot
    sign-in is a manual step only the owner can perform.
  - Frustrations: prose substituted for visuals, silent tool failures, duplicated or overwritten design
    work after an interrupted session.
- Persona: `ux-designer` agent (wave 2 consumer)
  - Drives the capture tool and the Penpot adapter through their entry scripts.
  - Needs specific failure codes and a next-action contract, not free-text judgment.

- Scenario 1: capture G2 structural alternatives (UX-03)
  1. The `ux-designer` agent writes self-contained HTML for alternatives `g2-option-a` and `g2-option-b`
     under `.dev/ux/<workflow-slug>/`.
  2. It runs `Invoke-UxEvidenceCapture.ps1` per alternative. Viewports come from an explicit list, else
     the profile field `evidence_viewports`, else the defaults `desktop` 1440x900 and `narrow` 390x844.
  3. Chrome is resolved from `UX_CHROME_PATH`, `CHROME_PATH`, PATH, or platform defaults.
  4. Each PNG is validated by signature, IHDR dimensions, and IEND chunk and hashed; entries are returned.
  5. One viewport produces no output; the tool reports `UX_CAPTURE_NO_OUTPUT` for that viewport, emits
     no entry for it, and the gate stays pending until a valid capture exists.
  6. The owner reviews the PNGs and approves through the wave-0 and receipt mechanisms.

- Scenario 2: run without Penpot (UX-11)
  1. The owner has not registered `penpot`.
  2. The capability check reports `not_configured` with `PENPOT_NOT_CONFIGURED`.
  3. HTML capture, review, and approval proceed; Penpot-specific work is listed as blocked.

- Scenario 3: Penpot write interrupted and resumed (UX-12)
  1. The owner has registered and authenticated `penpot` and opened the designated file and plugin.
  2. The adapter requires a `scope_verified` record for the explicit file, page, and board before
     releasing a write.
  3. The session disconnects after dispatch; the adapter reports `PENPOT_DISCONNECTED`.
  4. On resume, the open operation becomes `unknown`; a read-only probe for the `op_id` marker either
     confirms it without re-dispatch or releases one re-dispatch. No delete or replace is offered.
  5. The SVG export is written to disk, hashed, recorded as `penpot-export` and `penpot-target` entries,
     and captured to PNG through the same capture path.

- Scenario 4: live check still pending
  1. Before owner sign-in, only labeled fixtures have run.
  2. The live-check status is `unverified`, naming owner authentication as the missing prerequisite.
  3. The owner follows `penpot-live-check-runbook.md` when ready; only `source: live` records can change
     the status to `verified`.

- Scenario 5: preview after G3 (UX-13)
  1. After G3, the application adopts the Storybook, MSW, and IPC or sidecar mock templates.
  2. Previews exercise HTTP and IPC boundaries with representative responses and error cases.
  3. Each template states that native Electron focus, shortcuts, dialogs, window sizing or scaling, and
     sidecar lifecycle are not validated, and those checks are recorded as not performed.

## Acceptance Criteria

- [x] UX-03 (evidence side): as the owner, I receive one PNG per HTML source and viewport for each alternative, each recorded as a `png-capture` manifest entry with a lowercase hexadecimal SHA-256 of the stored bytes, plus an `html-source` entry per source.
- [x] UX-03 (evidence side): capture viewports come from an explicit list, else the profile field `evidence_viewports`, else the documented defaults (`desktop` 1440x900 scale 1; `narrow` 390x844 scale 1).
- [x] As the owner, I see a specific failure code (`UX_CAPTURE_NO_OUTPUT`, `UX_CAPTURE_NOT_PNG`, `UX_CAPTURE_SIZE_MISMATCH`, `UX_CHROME_NOT_FOUND`, `UX_CAPTURE_SOURCE_MISSING`, `UX_CAPTURE_REMOTE_REFERENCE`, or `UX_CAPTURE_INVALID_VIEWPORT`) for any capture that fails, no manifest entry is emitted for it, and the gate stays pending.
- [x] Prose is never accepted as evidence: no failure, unknown result, or prose description becomes a manifest entry.
- [x] Chrome is resolved portably on Windows, macOS, and Linux through an explicit path, `UX_CHROME_PATH`, `CHROME_PATH`, PATH lookup, or platform defaults, and `--no-sandbox` is used only on explicit opt-in recorded in the run output.
- [x] Unit tests launch no browser, create no temporary files, and set no environment variables; the browser and file reads sit behind mocked seams.
- [x] UX-11: without Penpot configured, the adapter reports `PENPOT_NOT_CONFIGURED`, and evidence capture and the other stages work without it.
- [x] UX-12: a disconnect (`PENPOT_DISCONNECTED`), a missing export (`PENPOT_EXPORT_MISSING`), a scope mismatch (`PENPOT_SCOPE_MISMATCH`), a locked write (`PENPOT_WRITE_LOCKED`), an unsupported or destructive operation (`PENPOT_UNSUPPORTED_OPERATION`), and an unrecognized error (`PENPOT_UNKNOWN_ERROR`, raw text preserved) are each reported specifically against labeled fixtures.
- [ ] UX-12: writes require explicit file, page, and board targets verified before release, are serialized per Penpot file, and resume after interruption confirms or re-dispatches once without duplicate or destructive changes; a repeated unknown result yields `PENPOT_RESUME_BLOCKED`.
- [x] UX-12: a valid Penpot SVG export is hashed from the stored file and recorded as `penpot-export` and `penpot-target` entries with its Penpot IDs.
- [x] Every simulated Penpot response is labeled as a fixture, and the live-check status is `verified` only from live records; fixture success is never reported as a live result.
- [x] The live-check runbook exists, and the live check is reported as `unverified`, naming owner authentication as the missing prerequisite, until the owner runs it (D6, D10).
- [x] No credential is committed and no user configuration (`~/.claude.json`, `~/.codex/config.toml`) or project `.mcp.json` is edited.
- [x] UX-13: Storybook CSF3, MSW HTTP handler, IPC mock-adapter, and sidecar mock-adapter templates plus preview guidance exist, handle HTTP and IPC boundaries, and each carries the disclaimer that preview evidence is not native Electron validation.
- [x] No npm dependency is added to the root `package.json` or `extensions/drm-harness/package.json`.
- [ ] Every new `.claude/lib/ux-evidence/` file has a byte-identical bundle copy and a `core.json` entry, and the bundle and pack-manifest contract suites pass (pending integration CI).
- [ ] New PowerShell production files each reach line coverage >= 85% (no branch gate for PowerShell) (pending integration CI).
- [ ] All new files stay within the 500/700/800 line tiers, with none above 800 lines (pending integration CI).

## Non-Goals

- Skills and agents that drive these tools (ux-skills-and-agents).
- Codex and `.agents` copies, dedicated packs, parity entries, and the end-to-end UX-01 to UX-16 suite
  (ux-engineering-handoff-and-distribution).
- Manifest build, recompute, staleness, gate readiness, and profile schema (wave 0).
- Running the live Penpot check, handling OAuth tokens, or editing MCP registration.
- Destructive Penpot operations and PNG export through `export_shape` `filePath`.
- Installing Storybook, MSW, or any npm dependency into the harness or an application.
