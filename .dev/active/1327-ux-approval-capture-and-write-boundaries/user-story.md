# `2026-12-30-ux-approval-capture-and-write-boundaries` — User Story

- Issue: #1327
- Epic: `ux-gated-workflow` (epic issue #1325), wave 1; depends on `ux-run-state-and-approval-manifest` (issue #1326)
- Owner: drmoisan
- Status: Draft
- Last Updated: 2027-01-01
- Spec: `spec.md` in this folder (coordinator decisions CD-1 and CD-2, design decisions DD-1 to DD-16, and the detailed acceptance criteria AC-01 to AC-86)

## Story Statement

- As the owner of an application repository that runs the gated UX workflow, I want a gate approval to be recorded only after I typed `/ux-approve <gate> <option>` myself, so that an agent's recommendation, directive, or statement cannot stand in for my decision.
- As the owner of that repository, I want writes to preview and production paths to be denied by hook until the gate that permits them is approved, so that visual decisions are settled before prototype or production code changes.
- As the `ux-orchestrate` coordinator (an agent), I want a lookup that returns a matching, unexpired receipt or a specific rejection, so that I record an approval only when a receipt exists and can report why one does not.
- As the `ux-orchestrate` coordinator (an agent), I want a lookup by receipt hash and session that I can pass to the approval-record validation and to the resumption report, so that a record is valid only when the owner's receipt for it exists.
- As the `ux-orchestrate` coordinator (an agent), I want to write the profile selection, approval records, and approval manifests under `.dev/ux/` without a ready engineering checkpoint, so that I can record a gate decision in a consuming repository, while code files under `.dev/ux/` stay inside the preimplementation gate.
- As a maintainer of the harness, I want the hooks to be inert in a repository with no UX run and to state their limits, so that ordinary workflows are unaffected and the controls are not overstated.

## Problem / Why

The gated UX workflow (epic #1325) records a human decision at each of four gates (G1 brief, G2 structure, G3 visual direction, G4 interaction and readiness). Two controls are missing:

1. Approval capture (decision D11). Nothing distinguishes an approval the owner typed from one an agent asserted. An agent recommendation, a planning directive, validator success, or a hash alone must never constitute consent.
2. Write boundaries (decision D14). Nothing mechanically prevents prototype or production writes in a consuming application before the gate that permits them.

Source records: `.dev/epics/ux-gated-workflow/epic.md`, `.dev/epics/ux-gated-workflow/intake/drm-harness-ux-handoff.md`, and `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (D1 to D16 take precedence over the handoff).

## Personas & Scenarios

- Persona: repository owner
  - Runs the UX workflow in an application repository from a Claude Code or Codex main session.
  - Cares that each gate decision is their own and is bound to what they reviewed.
  - Constraint: works through one coordinating entry point and does not inspect hook internals.
  - Frustration: an agent that proceeds on its own recommendation, or that edits production code while the visual direction is still open.
- Persona: `ux-orchestrate` coordinator (agent, wave 2)
  - Records approvals and advances gates.
  - Constraint: may record an approval only after the lookup returns `Found`; it cannot write the receipt store.
- Persona: harness maintainer
  - Ships the hooks through the pack manifests to Claude and Codex destinations.
  - Cares that repositories with no UX run see no change and that documentation states the non-cryptographic limit.

- Scenario 1: approving a gate (synthetic fixture)
  1. The coordinator presents the G2 review material and waits.
  2. The owner types `/ux-approve G2 fixture-option-b`.
  3. The capture hook of the runtime writes one receipt outside the workspace and adds context text naming the gate, the option, and the receipt hash.
  4. The coordinator calls the lookup with the gate, option, repository root, and workflow. The lookup returns `Found`.
  5. The coordinator records the approval with `receipt_sha256` (owned by `ux-skills-and-agents`).
- Scenario 2: an approval that is not the owner's (UX-07, receipt side)
  1. An agent states that G2 is approved, or a directive says to proceed.
  2. No capture hook ran on its accepted event, so no receipt exists.
  3. The lookup returns `Missing` with a reason. A stale receipt returns `Expired`, a receipt of another repository, workflow, or gate returns `UnrelatedScope`, a damaged receipt returns `Malformed`, and a receipt already used returns `Replayed`.
  4. The coordinator does not record an approval.
- Scenario 3: early prototype or production work (UX-05)
  1. A run is active and G3 is not approved.
  2. An agent attempts to edit a declared preview path or production path.
  3. The boundary hook denies the call with `UX_WRITE_BOUNDARY_BLOCKED:` and a reason code.
  4. After G3 is approved, preview writes are permitted and production writes are still denied. After G4 is approved, production writes are permitted.
- Scenario 4: a preview that grows into a production refactor (UX-06)
  1. G3 is approved and G4 is not.
  2. An agent issues one patch that changes a preview file and a production component.
  3. The boundary hook denies the whole call and lists the production path, so the scope change is surfaced and goes through G4.
- Scenario 5: a repository with no UX run
  1. No `artifacts/orchestration/ux-state.json` exists.
  2. Edits and Bash commands proceed as before; the boundary hook emits nothing.
  3. A typed `/ux-approve` writes no receipt and the context text says that no UX run is active.

## Acceptance Criteria

- [x] On Claude, an owner-typed `/ux-approve <gate> <option>` command (a fixture `UserPromptExpansion` envelope in tests) writes one receipt outside the workspace that holds the gate, the repository and workflow scope, the option, the SHA-256 of the exact prompt text, the session, the runtime, the capture event, and the creation and expiry times.
- [x] On Codex, the same command with the `/` or the `$` prefix (a fixture `UserPromptSubmit` envelope in tests) writes a receipt of the same shape through the same library.
- [x] Text that is not the fixed form, and an envelope from an event other than the runtime's accepted capture event, writes no receipt.
- [x] The capture hook never blocks the owner's prompt, and its context text says whether a receipt was written and, when written, names the gate, the option, and the receipt hash without the store path.
- [x] A typed approval in a worktree with no active UX run writes no receipt and says why.
- [x] The receipt lookup returns `Found` for a matching, unexpired receipt and otherwise returns `Missing`, `Expired`, `UnrelatedScope`, `Malformed`, or `Replayed` with a specific reason, and never writes the store (UX-07, receipt side).
- [x] No agent statement, directive, or hash alone produces a receipt or a `Found` result (UX-07, receipt side).
- [x] A lookup by receipt hash and session returns the receipt under the field names of the upstream approval-record check (`gate`, `option`, `repository`, `workflow_slug`, `receipt_sha256`, `session`, `recorded_at`, `expires_at`) or returns nothing; passed as the receipt lookup of the merged `Test-UxApprovalRecord`, it validates a fixture record that matches its fixture receipt and rejects a record whose session, hash, repository, workflow, option, or expiry does not match (UX-07, receipt side).
- [x] The returned receipt hash is computed from the stored file bytes, the returned expiry is never later than the creation time plus the receipt lifetime, and the stored receipt and the lookup by gate and option are unchanged.
- [x] The preimplementation gate on Claude and on Codex treats `.dev/ux/application-profile.json` and the approval record and approval manifest files under `.dev/ux/<workflow-slug>/approvals/` as record writes, and still treats as implementation writes a code file under `.dev/ux/`, an unknown JSON name, a look-alike folder, and a path with a `..` segment.
- [x] The `.dev/ux/` classification gives no approval authority and does not exempt `git add` or `git commit`; the hook help and the execution-environment brief state both limits.
- [x] Before G3 is approved, a write to a declared preview or production path is denied on Claude and on Codex; after G3 and before G4 a preview write is allowed and a production write is denied; after G4 a production write is allowed (UX-05).
- [x] A call that extends from a preview path into a production path before G4 is denied, and the deny text lists the production path (UX-06).
- [x] Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`, `Edit`, and `Write`, and Bash write commands with a visible target are covered; a target that cannot be derived on a modelled write command is denied while a run is active.
- [x] A visible agent write to the receipt store is denied at all times.
- [x] With no `ux-state.json` present and no receipt-store target, ordinary non-UX workflows are unaffected: the boundary hook emits nothing.
- [x] An unreadable or invalid `ux-state.json` denies preview and production writes and names the file.
- [x] Uncovered paths are documented in the `ux-approve` skill and the hook help, separately from the covered tools, with the stated contract that `ux-orchestrate` carries the text and the coordinator records uncovered events per run (UX-05).
- [x] A `ux-approve` command skill ships with model invocation disabled on Claude, generated from its harness source; hooks, library, and skill ship through the `core` pack manifests of both bundles; registrations are edited in the native registration files with equal bundle copies and parity-matrix entries; no generated file is hand-edited and the generator check reports no drift.
- [x] The hook help, the skill text, and the execution-environment brief state that the receipt prevents fabrication by assertion, is not cryptographic authentication, does not prevent a process that writes the store directly, and that the controls are policy-level.
- [x] Every simulated approval in tests is a labeled fixture, and no test creates a file or reads a real user profile.
- [x] Each new PowerShell production file has at least 85% line coverage in the local gate, and new files stay within the 500/700/800 line tiers.
- [ ] The new hook suites pass in the Linux hook-suite job and the Windows PowerShell shard jobs, with coverage confirmed by the aggregator (pending integration CI)

## Non-Goals

- The `ux-state` validator, the approval manifest, invalidation, and the `ux-workflow` library (issue #1326).
- Evidence capture and the Penpot adapter.
- The workflow skills and agents other than the `ux-approve` command stub, including recording an approval and recording uncovered events per run.
- The engineering handoff and the end-to-end UX-01 to UX-16 suite.
- Receipt-backed gate state in the boundary hook (research Option B, follow-up). Editing `ux-state.json` alone can open a boundary; this limit is disclosed.
- Cryptographic authentication of approvals, and prevention of a process that writes the receipt store directly.
- A Copilot twin of either hook.
- A preimplementation-gate exemption for staging or committing `.dev/ux/` records, and any change to the `ux-workflow` library.
- A live check of a typed `/ux-approve` at the pinned Claude Code version; it is an owner check after merge, reported as unverified, and not a completion condition.
