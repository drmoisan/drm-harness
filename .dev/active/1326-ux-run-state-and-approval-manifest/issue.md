# ux-run-state-and-approval-manifest (Issue #1326)

- Date captured: 2026-12-30
- Author: repository owner
- Status: Promoted -> .dev/active/1326-ux-run-state-and-approval-manifest/ (Issue #1326)
- Epic: #1325 (ux-gated-workflow), wave 0, no dependencies
- Epic manifest: `.dev/epics/ux-gated-workflow/epic.md`

- Issue: #1326
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1326
- Last Updated: 2026-12-31
- Work Mode: full-feature

## Problem / Why

The gated UX workflow of epic #1325 needs a shared foundation that every other child of the epic consumes: a validated run-state artifact, a durable record layout, an approval record shape that binds an owner decision to hashed review material, an approval-manifest hash and staleness check, dependency-tag invalidation, resumption verification, gate readiness checks, and an application profile that declares production and preview paths. Without these contracts, the approval-capture hooks, the write-boundary hook, evidence capture, the skills, and the engineering handoff have no common state or approval model to read.

## Proposed Behavior

- `ux-state` run-state artifact at `artifacts/orchestration/ux-state.json`: Python validator `scripts/dev_tools/validate_ux_state.py` wired into the `validate_orchestration_artifacts` dispatcher, a TypeScript port under `extensions/drm-harness/src/lib/validate/`, the MCP valid-type list entry `ux-state`, and the path added to the preimplementation gate's `$script:CheckpointPaths` (D13). The state records the current stage, gate statuses G1 to G4, the pending decision or blocker (waiting-for-human distinguished from technical failure using the existing `blocked_reason` vocabulary), target references, and the next action.
- Durable record layout `.dev/ux/<workflow-slug>/` and the approval record shape (D11, D12, D13): gate, repository and workflow scope, option, `manifest_sha256`, receipt reference (`receipt_sha256`, session, time), accepted uncertainties, next permitted scope, and `depends_on` tags. Recording an approval requires a matching, unexpired receipt reference; an agent recommendation, a directive, validator success, or a bare hash never stands in for one (UX-07).
- Approval manifest (D12): a SHA-256 per evidence file plus optional Penpot file, page, and board IDs and export hashes; recomputation and a staleness check, following the pr-body receipt pattern in `.claude/hooks/enforce-pr-author-skill-helpers.ps1`. Shared PowerShell library `.claude/lib/ux-workflow/UxWorkflow.psm1`.
- Dependency-tag invalidation (D15): a tagged-input change reopens that gate and all downstream gates; other changes are recorded as corrections; an approval-manifest file change always makes that approval stale (UX-08). Revised or combined candidates never inherit a prior approval (UX-04).
- Resumption verification (UX-09) and gate readiness refusal when review material is missing or a blocking finding is unresolved (UX-10).
- Shared visual foundation reuse with explicit dependency references (UX-15).
- Application profile schema and two shipped profiles, `electron-react-sidecar` and `web-react`, each declaring `production_paths` and `preview_paths`; Electron is never the default (D8, D14).

## Acceptance Criteria (early draft)

- [ ] UX-04: a revised or combined candidate does not inherit a prior candidate's approval.
- [ ] UX-07 (record side): stale, unrelated, malformed, or unbound approval data is rejected; a recommendation, directive, validator success, or bare hash is not accepted as an approval.
- [ ] UX-08: a tagged-input change reopens that gate and every downstream gate; unaffected decisions remain usable; a manifest file change makes that approval stale.
- [ ] UX-09: resumption recovers stage, decisions, remaining questions, target references, and blockers, and detects missing or changed evidence.
- [ ] UX-10: a gate does not report readiness when review material is missing or a blocking finding is unresolved, and the next required action is stated.
- [ ] UX-15: a later workflow reuses an approved shared visual foundation only through explicit dependency references.
- [ ] `ux-state` validates through the Python CLI, the TypeScript port, and the MCP valid-type list, and its path is in the preimplementation gate's checkpoint paths.

## Constraints & Risks

- Synthetic fixtures only; every simulated approval and external response is labeled as a fixture.
- No npm dependencies are added. Generated harness files change only through their sources and the generator.
- Approval receipts are never committed; the record holds a receipt reference only. The receipt prevents agent fabrication and is not cryptographic authentication (D11).
- Out of scope: the approval capture hooks, the write-boundary hook, evidence capture, Penpot, skills, agents, and distribution.

## Test Conditions to Consider

- [ ] Unit coverage for the Python validator, the TypeScript port, and the PowerShell module
- [ ] Parity corpus shared by the Python and TypeScript validators
- [ ] Pester coverage for manifest recomputation, staleness, invalidation, readiness, and resumption

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/ux-run-state-and-approval-manifest/` folder from the template
