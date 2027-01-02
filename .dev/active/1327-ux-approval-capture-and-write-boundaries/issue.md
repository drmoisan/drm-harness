# ux-approval-capture-and-write-boundaries (Issue #1327)

- Date captured: 2026-12-30
- Author: repository owner
- Status: Promoted -> .dev/active/1327-ux-approval-capture-and-write-boundaries/ (Issue #1327)
- Epic: ux-gated-workflow (epic issue #1325), wave 1
- Depends on: ux-run-state-and-approval-manifest (wave 0)

- Issue: #1327
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1327
- Last Updated: 2026-12-31
- Work Mode: full-feature

## Problem / Why

The gated UX workflow (epic #1325) records a human decision at each of four gates (G1 brief, G2 structure, G3 visual direction, G4 interaction and readiness). Two controls are missing:

1. Approval capture (decision D11). Nothing distinguishes an approval the owner typed from one an agent asserted. An agent recommendation, a planning directive, validator success, or a hash alone must never constitute consent.
2. Write boundaries (decision D14). Nothing mechanically prevents prototype or production writes in a consuming application before the gate that permits them.

Source records: `.dev/epics/ux-gated-workflow/epic.md`, `.dev/epics/ux-gated-workflow/intake/drm-harness-ux-handoff.md`, and `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (D1 to D16 take precedence over the handoff).

## Proposed Behavior

Approval capture (D11):

- A new Claude UserPromptSubmit hook and a Codex hook that extends the `.codex/hooks/authorize-root-epic-invocation.ps1` pattern recognize the owner's own typed message in the fixed form `/ux-approve <gate> <option>`.
- On a match, the hook writes a receipt outside the workspace. The receipt holds the gate, the repository and workflow scope, the option, the SHA-256 of the exact typed text, the session, and the time.
- A receipt lookup function, consumed by the `ux-orchestrate` coordinator, returns a matching, unexpired receipt or a specific rejection (missing, expired, unrelated scope, malformed).
- The Claude hook is registered through the harness sources and the generator, never by editing a generated file.
- Documentation states that the receipt prevents agent fabrication and is not cryptographic authentication.

Write boundaries (D14):

- One PreToolUse hook for Claude and Codex, shipped through the pack manifests, reads the application profile (`production_paths`, `preview_paths`) and the current gate state from `artifacts/orchestration/ux-state.json`.
- Before G3 is approved it denies writes to preview paths and production paths. After G3 and before G4 it permits preview paths and denies production paths. After G4 it permits production paths.
- It covers Edit, Write, Codex `apply_patch`, and Bash commands where the target is visible. Uncovered paths are documented and recorded per run.
- A workspace with no `ux-state.json` is unaffected: the hook emits nothing.

Contracts consumed from the wave-0 child (Planned Contract Names in the epic manifest): the `ux-state` artifact, `.claude/lib/ux-workflow/UxWorkflow.psm1` (gate-state query and application-profile read), the application profile schema, and the approval record with its receipt reference (`receipt_sha256`, session, time).

## Acceptance Criteria (early draft)

- [ ] An owner-typed `/ux-approve <gate> <option>` message on Claude writes one receipt outside the workspace with gate, scope, option, SHA-256 of the exact text, session, and time.
- [ ] The same message on Codex writes a receipt of the same shape through the Codex hook.
- [ ] Text that is not the fixed form, or that does not originate from the owner prompt event, writes no receipt.
- [ ] The receipt lookup rejects a missing, expired, unrelated, or malformed receipt with a specific reason (UX-07, receipt side).
- [ ] Before G3, a write to a declared preview or production path is denied on Claude and on Codex; after G3 and before G4 a preview write is allowed and a production write is denied; after G4 a production write is allowed (UX-05).
- [ ] A write that extends from a preview path into a production path before G4 is denied and surfaced (UX-06).
- [ ] Edit, Write, Codex `apply_patch`, and Bash with a visible target are covered; uncovered paths are documented and recorded per run.
- [ ] With no `ux-state.json` present, ordinary non-UX workflows are unaffected.
- [ ] Hooks ship through the pack manifests and the registration is generated from the harness sources.
- [ ] Documentation states the non-cryptographic limit of the receipt.

## Constraints & Risks

- Synthetic fixtures only; every simulated approval is labeled as a fixture.
- Receipts are never committed and live outside the workspace.
- Generated harness files change only through their sources and `Invoke-HarnessGeneration.ps1`; conflicts in generated files are resolved by regenerating (D3).
- Upstream contracts are prepared concurrently and are not merged; Phase 0 of the plan must verify them on the integration branch and record BLOCKED otherwise, and must reconcile against any `## Contract Changes` section in the upstream spec.
- The controls are policy-level, not security controls; Bash targets that are not visible in command text are not covered.
- Line coverage of at least 85% on new PowerShell; files stay within the 500/700/800 line tiers.
- Fast mode: this child opens no pull request; acceptance criteria that depend on CI are pending integration CI.

## Test Conditions to Consider

- [ ] Unit coverage areas: prompt-form parser, receipt writer and lookup with injected clock and file seams, boundary decision by gate state and path class, Bash target extraction.
- [ ] Integration scenarios: UX-05, UX-06, and UX-07 (receipt side) against a synthetic `electron-react-sidecar` fixture.
- [ ] CLI/API examples: hook envelopes for Claude and Codex.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/ux-approval-capture-and-write-boundaries/` folder from the template
