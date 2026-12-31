---
epic: ux-gated-workflow
integration_branch: epic/ux-gated-workflow-integration
created_at: 2026-12-31T01:15:06Z
fast_mode: true
child_ci: integration_only
# PLANNING MANIFEST. issue_num values are placeholders (0) until each child's promotion receipt
# back-fills them; depends_on uses feature_folder hints until back-fill. The final resolved form
# is committed before the kickoff artifact is written.
intent:
  epic_type: enabler
  business_outcome_hypothesis: A consuming application repository can run a gated UX workflow (brief, structure, visual direction, interaction and readiness) through one coordinating entry point, where each of the four gates records an owner-typed approval bound to hashed review material, early prototype or production writes are denied by hook, material changes invalidate only the affected downstream decisions, and the approved scope hands off to the existing engineering orchestration without a second scheduler.
  leading_indicators:
    - A synthetic electron-react-sidecar fixture run reaches G4 and produces a .dev/potential handoff entry that cites every approved artifact with its SHA-256.
    - An approval record whose receipt is missing, expired, unrelated, or whose manifest hash no longer matches is rejected by validation.
    - A write to a declared production path before G4, or to a preview path before G3, is denied on Claude and on Codex.
  nfrs:
    - Synthetic fixtures only; every simulated approval and every simulated Penpot response is labeled as a fixture.
    - No npm dependencies are added to the harness; preview tooling ships as templates only (D7).
    - Generated harness files change only through their sources and Invoke-HarnessGeneration.ps1; conflicts in generated files are resolved by regenerating (D3).
    - Credentials and approval receipts are never committed; receipts live outside the workspace (D6, D11).
    - Line coverage >= 85% on new PowerShell (no branch gate); line >= 85% and branch >= 75% on new Python and TypeScript; files stay within the 500/700/800 line tiers.
features:
  - issue_num: 0
    feature_folder: ux-run-state-and-approval-manifest
    depends_on: []
  - issue_num: 0
    feature_folder: ux-approval-capture-and-write-boundaries
    depends_on: [ux-run-state-and-approval-manifest]
  - issue_num: 0
    feature_folder: ux-visual-evidence-and-design-tools
    depends_on: [ux-run-state-and-approval-manifest]
  - issue_num: 0
    feature_folder: ux-skills-and-agents
    depends_on: [ux-run-state-and-approval-manifest, ux-approval-capture-and-write-boundaries, ux-visual-evidence-and-design-tools]
  - issue_num: 0
    feature_folder: ux-engineering-handoff-and-distribution
    depends_on: [ux-skills-and-agents]
---

# ux-gated-workflow - Epic

- Epic issue: #1325
- Owner: Dan Moisan
- Last Updated: 2026-12-31

## Intake Records

- `intake/drm-harness-ux-handoff.md` — requirements and design proposal (intake, not an approved plan).
- `intake/aligned-design-decisions.md` — owner-approved decisions D1 to D16. Where the two differ, D1 to D16 take precedence.

## Goal

Implement a reusable gated UX workflow capability in drm-harness: one coordinating entry point
(`ux-orchestrate`), five skills (`ux-orchestrate`, `ux-brief`, `ux-design`, `ux-review`,
`ux-implementation-handoff`), three agents (`ux-brief-facilitator`, `ux-designer`, `ux-reviewer`),
four human decision gates (G1 brief, G2 structure, G3 visual direction, G4 interaction and
readiness), hashed approval binding, dependency-tag invalidation, phase-specific write
boundaries, an optional Penpot adapter, and a handoff into the existing engineering orchestration.
The capability ships to Claude, Codex, and Copilot through the harness generator, the parity
matrix, and the pack manifests (D1).

## Scope

- Run state: `artifacts/orchestration/ux-state.json` as a new validated artifact type with Python,
  TypeScript, and MCP valid-type ports, and its path in the preimplementation gate's
  `$script:CheckpointPaths` (D13).
- Durable records under `.dev/ux/<workflow-slug>/` in a consuming application (D13).
- Application profile record with two shipped profiles, `electron-react-sidecar` and `web-react`,
  each declaring production and preview paths (D8, D14).
- Approval capture through a Claude UserPromptSubmit hook and an extension of the Codex
  `authorize-root-epic-invocation.ps1` pattern; receipts outside the workspace (D11).
- Approval manifests with a SHA-256 per evidence file and Penpot target IDs and export hashes,
  recomputed on every dependent action (D12), modeled on the pr-body receipt in
  `enforce-pr-author-skill-helpers.ps1`.
- Dependency-tag invalidation (D15).
- A PreToolUse write-boundary hook for Claude and Codex (Edit, Write, `apply_patch`, and Bash
  with a visible target); uncovered paths documented and recorded per run (D14).
- HTML/CSS wireframe and screen evidence captured to PNG with headless Chrome at defined window
  sizes, hashed (D5).
- Optional Penpot adapter against the hosted MCP endpoint, tested with labeled fixtures; live
  check documented in a runbook and reported unverified until the owner authenticates (D6).
- Preview templates and guidance only: Storybook story, MSW HTTP handler, IPC or sidecar mock
  adapter (D7).
- Engineering handoff that writes a `.dev/potential/` entry citing approved artifacts and hashes,
  acceptance criteria, and return-to-design conditions (D16).
- Acceptance scenarios UX-01 to UX-16, all required; only the live portion of UX-12 may remain
  unverified (D10).

## Non-Goals

- Product-specific UX discovery for the motivating application.
- Adding npm dependencies to the harness or installing preview tooling into any application.
- Committing credentials, Penpot tokens, or approval receipts.
- A second engineering scheduler, checkpoint system, or delivery system.
- Cryptographic authentication of approvals; the receipt prevents agent fabrication only (D11).
- Merging `main`, publishing packages, or creating a release (D4).

## Shared Design

- Gate order G1 -> G2 -> G3 -> G4. Each approval binds: gate, repository and workflow scope,
  selected option, approval-manifest hash, receipt (SHA-256 of the owner's typed text, session,
  time), accepted uncertainties, and next permitted scope.
- An approval is recorded only by the coordinator after it consumes a matching, unexpired receipt.
  An agent recommendation, a planning directive, validator success, or a hash alone never
  constitutes consent. `ux-reviewer` can never record an approval (D9).
- Write boundaries: before G3, preview and production paths are denied; G3 approved permits preview
  paths only; G4 approved permits production paths through native engineering orchestration.
- Invalidation: each decision carries dependency tags (gates and inputs). A tagged-input change
  reopens that gate and all downstream gates; other changes are recorded as corrections and
  `ux-reviewer` states materiality. Any change to an approval-manifest file makes that approval
  stale.
- Interface contracts owned by the wave-0 child and consumed downstream: the `ux-state.json`
  schema, the application profile schema, the approval manifest format and hash recomputation
  function, the approval record shape, and the invalidation function.

## Planned Contract Names

Children are prepared concurrently, so the names below are fixed here as the planning contract.
The wave-0 child adopts them; a child that must change one records the change in its spec and
the downstream plans' Phase 0 verification tasks reconcile against the integration branch.

| Contract | Owner | Planned name |
| --- | --- | --- |
| Run-state artifact type | ux-run-state-and-approval-manifest | `artifact_type: "ux-state"`, path `artifacts/orchestration/ux-state.json`; Python validator `scripts/dev_tools/validate_ux_state.py`; TypeScript port under `extensions/drm-harness/src/lib/validate/`; MCP valid-type list entry `ux-state`. |
| Shared PowerShell library | ux-run-state-and-approval-manifest | `.claude/lib/ux-workflow/` (module `UxWorkflow.psm1`): approval-manifest build and recompute, staleness check, dependency-tag invalidation, gate-state query, application-profile read. |
| Application profile | ux-run-state-and-approval-manifest | Profile schema plus two shipped profiles, `electron-react-sidecar` and `web-react`, each declaring `production_paths` and `preview_paths`. |
| Durable record layout | ux-run-state-and-approval-manifest | `.dev/ux/<workflow-slug>/` in the consuming repository (brief, alternatives, evidence, approval records, handoff). |
| Approval record | ux-run-state-and-approval-manifest | Fields: gate, repository and workflow scope, option, `manifest_sha256`, receipt reference (`receipt_sha256`, session, time), accepted uncertainties, next permitted scope, `depends_on` tags. |
| Approval receipt store and capture | ux-approval-capture-and-write-boundaries | Owner command form `/ux-approve <gate> <option>`; receipts stored outside the workspace; Claude UserPromptSubmit hook and Codex hook extending the `authorize-root-epic-invocation.ps1` pattern; a receipt lookup function consumed by the coordinator. |
| Write-boundary hook | ux-approval-capture-and-write-boundaries | One PreToolUse hook for Claude and Codex reading the profile paths and current gate state. |
| Evidence capture | ux-visual-evidence-and-design-tools | HTML/CSS evidence captured to PNG by headless Chrome at profile-defined window sizes; output is a set of approval-manifest entries in the wave-0 format. |
| Penpot adapter | ux-visual-evidence-and-design-tools | Fixture-tested adapter, Penpot file/page/board IDs and export hashes as manifest entries, live-check runbook. |
| Skills and agents | ux-skills-and-agents, ux-engineering-handoff-and-distribution | Skills `ux-orchestrate`, `ux-brief`, `ux-design`, `ux-review` (wave 2) and `ux-implementation-handoff` (wave 3); agents `ux-brief-facilitator`, `ux-designer`, `ux-reviewer`. |

## Decomposition and Waves

| Wave | Feature | Depends on | Complexity | Rationale |
| --- | --- | --- | --- | --- |
| 0 | ux-run-state-and-approval-manifest | none | C3 | New validated artifact type across Python, TypeScript, and MCP; state-transition and invalidation invariants; contracts every other child consumes. |
| 1 | ux-approval-capture-and-write-boundaries | wave 0 | C4 | Novel consent-capture hooks on two runtimes plus a cross-runtime write-boundary hook; security-adjacent; reads the profile and state contracts. |
| 1 | ux-visual-evidence-and-design-tools | wave 0 | C3 | Headless-Chrome capture producing manifest entries, Penpot adapter with fixtures and runbook, preview templates; emits the manifest format from wave 0. |
| 2 | ux-skills-and-agents | waves 0 and 1 | C3 | Four workflow skills and three agents with model routing and generator sources; they cite the state, receipt, boundary, and evidence tools. |
| 3 | ux-engineering-handoff-and-distribution | wave 2 | C3 | `ux-implementation-handoff` skill and writer, pack manifests and parity entries, Codex-only install test, and the end-to-end UX-01 to UX-16 acceptance suite. |

Epic-worthiness: five independently mergeable children; the combined scope (new artifact type with
three ports, two new hooks on two runtimes, a capture tool, an external-tool adapter, five skills,
three agents, three-surface distribution, and sixteen acceptance scenarios) exceeds one large-path
feature's practical change budget.

## Acceptance Scenario Ownership

| Scenario | Primary owner | Notes |
| --- | --- | --- |
| UX-01 | ux-skills-and-agents | Verified end to end in ux-engineering-handoff-and-distribution. |
| UX-02 | ux-engineering-handoff-and-distribution | End-to-end synthetic flow G1 to G4 to handoff. |
| UX-03 | ux-visual-evidence-and-design-tools | Skill behavior in ux-skills-and-agents. |
| UX-04 | ux-run-state-and-approval-manifest | Non-transfer of approval to revised or combined candidates. |
| UX-05 | ux-approval-capture-and-write-boundaries | Handoff rejection side in ux-engineering-handoff-and-distribution. |
| UX-06 | ux-approval-capture-and-write-boundaries | |
| UX-07 | ux-run-state-and-approval-manifest | Receipt side in ux-approval-capture-and-write-boundaries. |
| UX-08 | ux-run-state-and-approval-manifest | |
| UX-09 | ux-run-state-and-approval-manifest | |
| UX-10 | ux-run-state-and-approval-manifest | Gate readiness with missing material or blocking finding. |
| UX-11 | ux-visual-evidence-and-design-tools | |
| UX-12 | ux-visual-evidence-and-design-tools | Live portion unverified until owner sign-in (D6, D10). |
| UX-13 | ux-visual-evidence-and-design-tools | |
| UX-14 | ux-engineering-handoff-and-distribution | |
| UX-15 | ux-run-state-and-approval-manifest | Shared visual foundation reuse; skill side in ux-skills-and-agents. |
| UX-16 | ux-engineering-handoff-and-distribution | Includes Codex-only install path. |

Fast mode: children open no pull request and merge directly into the integration branch. Child
acceptance criteria that depend on CI are pending integration CI.
