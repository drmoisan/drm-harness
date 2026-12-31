# `2026-12-30-ux-run-state-and-approval-manifest` — User Story

- Issue: #1326
- Parent: epic #1325 (`ux-gated-workflow`), wave 0
- Owner: drmoisan
- Status: Ready for Planning
- Last Updated: 2026-12-31
- Spec: `.dev/active/1326-ux-run-state-and-approval-manifest/spec.md`

## Story Statement

- As the repository owner running a gated UX workflow in a consuming application, I want each gate approval bound to my own typed decision and to hashed review material, so that no agent recommendation, directive, or validator result can stand in for my approval.
- As the repository owner, I want a material change to a brief, structure, visual rule, or service constraint to reopen only the decisions that depend on it, so that unaffected decisions remain usable and I review only what changed.
- As the `ux-orchestrate` coordinator (skills child), I want a validated run-state artifact and a resumption report, so that an interrupted run resumes at the correct stage with its decisions, questions, targets, and blockers, and detects missing or changed evidence.
- As the author of the approval-capture and write-boundary hooks (wave 1), I want a fixed approval record shape, a receipt-lookup seam, a gate-state query, and an application-profile read function, so that my hooks read one contract instead of inventing their own.
- As the author of evidence capture and the Penpot adapter (wave 1), I want a fixed approval-manifest format and hash recomputation function, so that the entries I emit bind directly to approvals.

## Problem / Why

The gated UX workflow of epic #1325 needs a shared foundation that every other child of the epic consumes: a validated run-state artifact, a durable record layout, an approval record shape that binds an owner decision to hashed review material, an approval-manifest hash and staleness check, dependency-tag invalidation, resumption verification, gate readiness checks, and an application profile that declares production and preview paths. Without these contracts, the approval-capture hooks, the write-boundary hook, evidence capture, the skills, and the engineering handoff have no common state or approval model to read.

## Personas & Scenarios

- Persona: repository owner (approver)
  - Owns the consuming application and decides each of the gates G1 to G4.
  - Cares that an approval reflects a decision they typed, bound to the exact material they reviewed.
  - Constrained by limited review time; does not want to re-approve unaffected decisions.
  - Frustration this feature addresses: an agent presenting its own recommendation, or an outdated approval, as owner consent.
- Persona: coordinator agent (`ux-orchestrate`, delivered by the skills child)
  - Runs in the main session and records approvals after consuming a receipt.
  - Needs deterministic functions for record validation, readiness, invalidation, and resumption that return reason codes and a next action.
  - Constrained by the preimplementation gate and, later, the write-boundary hook.
- Persona: downstream child implementer (waves 1 to 3)
  - Builds the capture hooks, write-boundary hook, evidence capture, skills, and handoff concurrently with siblings.
  - Needs fixed function names, parameter shapes, and record formats listed in `spec.md` `## Downstream Interface Contracts`.

- Scenario: a revised candidate does not inherit approval (UX-04)
  - The owner approved `option-b` at G2. The designer revises it into `option-b-r1`.
  - The coordinator checks the G2 approval against `option-b-r1`. `Test-UxApprovalRecord` returns `OPTION_MISMATCH`, even though `candidate_lineage` names `option-b`.
  - The coordinator presents `option-b-r1` for a new G2 decision.
- Scenario: an agent-authored approval is rejected (UX-07)
  - A record appears with `source: "recommendation"` and a `manifest_sha256` but no receipt reference.
  - `Test-UxApprovalRecord` rejects it with `SOURCE_NOT_OWNER_RECEIPT`. A second record that names a receipt for a different option is rejected with `RECEIPT_MISMATCH`.
  - The gate stays unapproved, and the coordinator asks the owner for a decision.
- Scenario: a service constraint changes after G3 (UX-08)
  - The G3 approval carries `input:service-constraints`, and the G4 approval carries `gate:G3`.
  - `Get-UxInvalidatedGates` reopens G3 and G4 and leaves G1 and G2 usable. A change to an untagged copy file is returned as a correction for the reviewer's materiality statement. An edited screenshot listed in the G2 manifest makes the G2 approval stale.
- Scenario: resume after interruption (UX-09)
  - A session ends while G3 waits for the owner. A new session calls `Get-UxResumptionReport`.
  - The report returns stage `visual`, the approved G1 and G2 decisions, the pending G3 question, remaining questions, target references, and the blocker classified as `waiting_for_human`. It lists an evidence file that was deleted since G2.
- Scenario: readiness refused (UX-10)
  - The coordinator asks whether G4 is ready. A blocking finding for G4 is open and no application profile is selected.
  - `Test-UxGateReadiness` returns not ready with `BLOCKING_FINDING_OPEN` and `PROFILE_NOT_SELECTED`, and a next action that names the finding and the selection file `.dev/ux/application-profile.json`.
- Scenario: reuse of a shared visual foundation (UX-15)
  - A second workflow reuses the approved G3 visual foundation of the first workflow.
  - Its G3 record carries a `reuses[]` entry naming the first workflow's approval record and `manifest_sha256`. The entry validates, but the second workflow's own G3 still requires the owner's receipt-backed approval.

All approvals, receipts, and Penpot identifiers in these scenarios are exercised in tests as labeled fixtures.

## Acceptance Criteria

- [ ] UX-04: an approval recorded for one candidate option does not validate for a revised or combined candidate option, even when the candidate lineage names the original option.
- [ ] UX-07 (record side): stale, unrelated, malformed, or unbound approval data is rejected with a stated reason code; a recommendation, directive, validator success, or bare hash is not accepted as an approval; a fixture record is rejected outside test use.
- [ ] D11: an approval requires a receipt reference that the injected receipt lookup confirms for the same gate, option, repository, workflow, hash, and session, consumed before the receipt expired; an approval consumed in time stays valid after the receipt expires.
- [ ] D12: an approval binds to a manifest of SHA-256 hashes of every evidence file and optional Penpot export; recomputation detects every missing or changed file and makes that approval stale.
- [ ] UX-08: a tagged-input change reopens that gate and every downstream gate; unaffected decisions remain usable; an untagged change is returned as a correction for a materiality statement; a manifest file change makes that approval stale.
- [ ] UX-09: resumption recovers stage, decisions, remaining questions, target references, pending decision, and blockers, distinguishes waiting for a human from technical failure, and detects missing or changed evidence.
- [ ] UX-10: a gate does not report readiness when review material is missing or changed, a blocking finding is unresolved, or an upstream gate is unapproved, and every readiness result states the next required action.
- [ ] UX-15: a later workflow reuses an approved shared visual foundation only through an explicit `reuses[]` reference with a matching manifest hash, and its own gate decisions still require their own approval.
- [ ] D8, D14: the `web-react` and `electron-react-sidecar` profiles ship with the library, each declaring disjoint `production_paths` and `preview_paths`; a consuming repository selects one through `.dev/ux/application-profile.json`; a missing selection is a refusal with a next action, and Electron is never applied by default.
- [ ] D14: the gate-state query reports no write scope before G3 approval, preview scope after G3 approval, and production scope after G4 approval, and treats stale or reopened gates as unapproved.
- [ ] D13: `ux-state` validates through the Python CLI, the TypeScript port, and the MCP valid-type list with byte-identical error strings over a shared fixture corpus, and its path is appended at the end of the preimplementation gate's `$script:CheckpointPaths` in every gate copy while `$script:DocsEstateCheckpointPaths` stays unchanged.
- [ ] The library is mirrored byte-identically into the Claude bundle, listed in `pack-manifests/core.json`, and classified in `quality-tiers.yml`, and the existing bundle, pack-manifest, and quality-tier checks pass.
- [ ] The documentation states that the receipt reference prevents agent fabrication but is not cryptographic authentication (D11).
- [ ] New Python and TypeScript code meets line >= 85% and branch >= 75% coverage, and new PowerShell code meets line >= 85% coverage, using synthetic, labeled fixtures and no temporary files.
- [ ] The full toolchain and CI pass on `epic/ux-gated-workflow-integration` after this child merges (pending integration CI).

## Non-Goals

- The approval receipt capture hook, the receipt store, and the receipt lookup implementation (wave-1 child `ux-approval-capture-and-write-boundaries`).
- The write-boundary hook and the preimplementation-gate classification of `.dev/ux/` writes (same wave-1 child).
- Evidence capture with headless Chrome and the Penpot adapter (wave-1 child `ux-visual-evidence-and-design-tools`).
- UX skills and agents (`ux-skills-and-agents`, `ux-engineering-handoff-and-distribution`).
- Distribution to consumers: pack wiring, parity-matrix entries, generator sources, and an extension release. Only the mechanical bundle mirror required by existing contract tests is in scope.
- Python or TypeScript validators for approval records, manifests, or profiles.
- Cryptographic authentication of approvals.
- A pull request: in fast mode this child merges directly into the integration branch.
