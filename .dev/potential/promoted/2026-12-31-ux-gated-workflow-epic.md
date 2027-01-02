# ux-gated-workflow-epic (Issue #1325)

- Date captured: 2026-12-31
- Author: epic-planner (epic ux-gated-workflow)
- Status: Promoted -> .dev/active/1325-ux-gated-workflow-epic/ (Issue #1325)
- Work Mode: full-feature

- Issue: #1325
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1325
- Last Updated: 2026-12-31
## Problem / Why

The owner needs a reusable, systematic UX workflow for consuming application repositories (motivating profile: Electron shell, React renderer, Python sidecar). The workflow must explore alternatives, converge on an approvable brief, settle structure and appearance with little code churn, add behavioral complexity after visual approval, and hand the approved scope to the existing engineering orchestration. drm-harness has no UX skills, agents, run state, approval binding, or write boundaries for this today.

Intake records: `.dev/epics/ux-gated-workflow/intake/drm-harness-ux-handoff.md` (requirements and design proposal) and `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (owner decisions D1 to D16, which take precedence). Epic manifest: `.dev/epics/ux-gated-workflow/epic.md`.

## Proposed Behavior

- One coordinating entry point, `ux-orchestrate`, with five skills and three agents (`ux-brief-facilitator`, `ux-designer`, `ux-reviewer`), shipped to Claude, Codex, and Copilot.
- Four human gates (G1 brief, G2 structure, G3 visual direction, G4 interaction and readiness). An approval is valid only with a receipt written by a prompt hook from the owner's own typed message, and it binds to a SHA-256 manifest of the reviewed material.
- Run state in `artifacts/orchestration/ux-state.json` (new validated artifact type); durable records in `.dev/ux/<workflow-slug>/`.
- Dependency-tag invalidation; phase-specific write boundaries enforced by a PreToolUse hook on Claude and Codex.
- HTML/CSS evidence captured by headless Chrome; optional Penpot adapter tested with labeled fixtures; preview templates only.
- A post-G4 handoff that writes a `.dev/potential/` entry feeding the existing promotion and orchestration path.

## Child Features

1. ux-run-state-and-approval-manifest (wave 0)
2. ux-approval-capture-and-write-boundaries (wave 1)
3. ux-visual-evidence-and-design-tools (wave 1)
4. ux-skills-and-agents (wave 2)
5. ux-engineering-handoff-and-distribution (wave 3)

## Acceptance Criteria (early draft)

- [ ] Acceptance scenarios UX-01 to UX-16 pass with synthetic fixtures; only the live portion of UX-12 may remain unverified pending owner sign-in to Penpot.
- [ ] Ordinary non-UX workflows are unaffected and existing generation and distribution checks pass.
- [ ] The epic stops at the integration-to-main pull request; main is merged only by the owner; nothing is published or released.
