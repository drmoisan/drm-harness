# 2026-12-30-ux-engineering-handoff-and-distribution — Spec

- **Issue:** #1330
- **Parent (optional):** #1325 (epic `ux-gated-workflow`, wave 3, final child)
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Draft
- **Version:** 0.3
- **Revision note:** 0.3 applies the delivered upstream contracts recorded in `research/research-refresh.2027-01-02T01-39.md`; no acceptance criterion changed.

## Overview

The gated UX workflow of epic #1325 ends at gate G4 (interaction and readiness). Without a deterministic handoff, the approved UX scope does not reach the existing engineering orchestration in a bounded, verifiable form, and the approval binding established by G1 to G4 is lost at the point where production code changes start. The epic capability must also ship to every supported surface (Claude, Codex and AGENTS, Copilot) and be proven end to end against the acceptance scenarios UX-01 to UX-16 (owner decisions D1, D10, D16).

This child delivers three things:

1. The `ux-implementation-handoff` skill and its deterministic writer (D16).
2. Distribution of every new file of the whole epic through the pack manifests, the parity matrix, and the harness generator, including an explicit Codex-only install test (D1, UX-16).
3. An end-to-end acceptance suite over a synthetic Electron, React, and sidecar fixture application, a traceability table for UX-01 to UX-16, and user documentation that separates mechanical enforcement from agent policy (D10, D14).

Authoritative inputs: `research/research.2026-12-31T01-27.md`, `research/research-refresh.2027-01-02T01-39.md` (governs where the two differ), `.dev/epics/ux-gated-workflow/epic.md`, and `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (D1 to D16 take precedence over the intake proposal `drm-harness-ux-handoff.md`).

Preparation mode: this document set specifies behavior only; no implementation is part of preparation.

## Behavior

- A `ux-implementation-handoff` skill and its deterministic writer (D16). After G4 is approved, the writer produces a `.dev/potential/` entry that cites every approved artifact with its SHA-256, the approved scope and exact revisions, the screen, state, and transition mapping, the components and tokens, the Electron, React, and sidecar boundaries to preserve, the UX acceptance criteria and required evidence, the first bounded slice and its exclusions, and the return-to-design conditions. The entry feeds the existing `potential_to_issue`, `new_active_feature_folder`, `prd-feature`, and `/orchestrate` or `/epic-plan` path; no second scheduler is created. The writer refuses without a valid, current G4 approval (UX-05 handoff side, UX-14). The skill is produced through the harness generator for all three surfaces with parity-matrix entries.
- Distribution (D1, UX-16): every new skill, agent, hook, library, template, and profile from the whole epic is listed in the pack manifests for Claude, Codex and AGENTS, and Copilot as applicable; pack-manifest completeness and dependency-closure tests pass; an explicit Codex-only install path test exists; ordinary non-UX workflows are unaffected; `Invoke-HarnessGeneration.ps1 -Check` and the parity-matrix checks pass.
- An end-to-end acceptance suite: a synthetic Electron, React, and sidecar fixture application and a test suite demonstrating UX-01 to UX-16 end to end (UX-02 normal discovery-to-handoff flow G1 to G4 with concrete material, UX-14 handoff), with a traceability table mapping each scenario to its tests across the epic. The live portion of UX-12 is reported unverified pending owner Penpot sign-in (D6, D10).
- User documentation stating what is mechanically enforced and what remains agent policy, including the uncovered write paths.

### Writer semantics

- Success path: the G4 approval exists, validates, and is current; its approval manifest recomputes to the recorded `manifest_sha256`; the G1 to G3 approvals are current; no blocking review finding is open (UX-10); the handoff input names every D16 element; the target file is absent or byte-identical to the rendered output. The writer then writes one potential entry and one durable citation record, and prints `Created: <repository-relative path>` or `Unchanged: <repository-relative path>` to stdout.
- Refusal path: the checks run in a fixed order before any write, and the first failing check ends the run. Nothing is written. stderr carries one line `UX_HANDOFF_REFUSED: <CODE>: <detail>` with repository-relative paths only. The ordered refusal codes are:
  1. `STATE_MISSING` — no readable `artifacts/orchestration/ux-state.json` for the workflow.
  2. `G4_NOT_APPROVED` — the gate-state query does not report G4 as approved.
  3. `APPROVAL_RECORD_INVALID` — the G4 approval record fails the upstream record validator: missing fields, a missing receipt reference, a receipt marked expired or unconsumed, or a repository, workflow scope, or gate that does not match the run (an unrelated approval).
  4. `UPSTREAM_GATE_NOT_CURRENT` — any G1 to G3 approval is stale or reopened (D15).
  5. `MANIFEST_HASH_MISMATCH` — a recomputed manifest entry differs from the recorded hash, or an entry's file is missing; the detail names the first differing path in ordinal order.
  6. `BLOCKING_FINDING_OPEN` — a review finding designated blocking is unresolved.
  7. `HANDOFF_INPUT_INCOMPLETE` — the handoff input lacks a D16 element; the detail names the missing element.
  8. `TARGET_EXISTS_DIFFERENT` — the target potential entry or citation record exists with different content.
- Receipt expiry is evaluated when the coordinator records the approval (D11). The writer re-validates the approval record and recomputes the manifest; it does not consume receipts. The upstream record stores no receipt consumption, so the record validator calls an injected receipt lookup: a receipt that the lookup does not return counts as unconsumed, and a receipt counts as expired when the approval was recorded at or after its expiry, not when it expires later. Both refuse with `APPROVAL_RECORD_INVALID`. The manifest codes of the record validator are reported by check 5, so the order above holds. A malformed state is reported as `STATE_MISSING`. A record marked as a fixture is refused by the command-line writer.
- Determinism: citations are sorted ordinally by gate, then by path or Penpot target; the same inputs and the same injected clock produce byte-identical output; output is ASCII only; no line inside any section begins with `## `, including inside code fences.
- Edge cases: a Penpot manifest entry without a file path cites the file, page, and board IDs and the export hash; an evidence file deleted after approval yields `MANIFEST_HASH_MISMATCH`; a G2 reopened by a tagged-input change yields `UPSTREAM_GATE_NOT_CURRENT`; a combined candidate approved at G3 is cited as the combined candidate only (UX-04); a reused shared visual foundation is cited with its own approval and scope (UX-15); CRLF evidence text is hashed as bytes without normalization.
- No second scheduler: the writer never invokes MCP tools, `gh`, or `git`. The coordinator, following the skill, invokes `mcp__drm-harness__potential_to_issue` and `mcp__drm-harness__new_active_feature_folder`, then `/orchestrate`, or `/epic-plan` when the slice exceeds one feature.

### Potential entry shape

The entry keeps the five `##` headings that `promote_potential` in `scripts/dev_tools/potential_to_issue.py` reads, plus `## Next Step`, and carries the D16 elements as `###` subsections, so the existing promotion path copies every element into the GitHub issue body without code change:

```text
# ux-<workflow-slug>-slice-<n> (Potential)

- Date captured: <yyyy-MM-dd from the injected clock>
- Author: ux-implementation-handoff (generated)
- Status: Draft
- UX Workflow: <workflow-slug>
- UX Handoff Manifest SHA-256: <hash of the canonical citation list>

## Problem / Why
## Proposed Behavior
### Approved Scope and Revisions
### Approved Artifacts (SHA-256)
### Screen, State, and Transition Mapping
### Components, Styles, Tokens, and Assets
### Platform Boundaries to Preserve
### First Bounded Slice
### Exclusions
## Acceptance Criteria (early draft)
## Constraints & Risks
### Return-to-Design Conditions
### Accepted Uncertainties
### Enforcement Limits
## Test Conditions to Consider
## Next Step
```

`## Next Step` names `mcp__drm-harness__potential_to_issue` with work mode `full-feature`, then `mcp__drm-harness__new_active_feature_folder`, then `/orchestrate` or `/epic-plan`.

## Inputs / Outputs

- Inputs (CLI flags, files, env vars):
  - `artifacts/orchestration/ux-state.json` (run state, wave 0 contract).
  - Approval records and approval manifests under `.dev/ux/<workflow-slug>/approvals/` (wave 0 contract).
  - Evidence files and Penpot target records named by the manifests (waves 0 and 1).
  - `.dev/ux/<workflow-slug>/handoff/handoff-input.json`, a coordinator-authored record defined by this child, carrying the D16 content not already present in approval records.
  - The development-docs root resolved by `Resolve-DevelopmentDocsRoot` (`.claude/lib/development-docs/DevelopmentDocsRoot.psm1`): the module default is `docs/features`, and `config/orchestration-routing.json` of this repository selects `.dev`.
  - No environment variables are read.
- Outputs (artifacts, logs, telemetry):
  - `<docs-root>/potential/<yyyy-MM-dd>-ux-<workflow-slug>-slice-<n>.md`.
  - `.dev/ux/<workflow-slug>/handoff/handoff-citations.json`, the durable citation list (D13).
  - stdout `Created: <path>` or `Unchanged: <path>`; stderr `UX_HANDOFF_REFUSED: <CODE>: <detail>`.
- Config keys and defaults: none added. The potential root follows the existing development-docs root resolution.
- Versioning or backward-compatibility constraints: the potential entry format is the existing `.dev/potential/template.md` heading set; `potential_to_issue`, `new_active_feature_folder`, and `prd-feature` are not changed.

## API / CLI Surface

- Module `.claude/lib/ux-workflow/UxImplementationHandoff.psm1`: pure functions for input validation, the ordered refusal decision, the canonical citation list, and Markdown rendering. All I/O goes through injected script-block seams: `ReadBytes` (state, approval records, manifests, evidence, and existing targets), `ReadText` (`handoff-input.json` only), `WriteText`, `TestPath`, `Clock`, `ReceiptLookup`, and the development-docs root resolver seams, plus a `RepositoryRoot` value. The default `ReceiptLookup` is built from `Get-UxApprovalReceiptLookup` of `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` (#1327, to be confirmed after its merge). In-process tests may allow fixture records; the command line has no such option.
- Entry script `.claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1`: argument parsing, default seams, and exit codes. Invocation from the skill: `pwsh -NoProfile -File .claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1 -WorkflowSlug <slug> -SliceNumber <n>` (Claude path; the Codex path is `.codex/lib/ux-workflow/...`, supplied to the generated Claude copy by a skill substitutions file).
- Example invocations with expected outputs (concise):
  - Valid fixture state: exit 0, stdout `Created: .dev/potential/2026-12-31-ux-sample-slice-1.md`.
  - Repeat with identical inputs and clock: exit 0, stdout `Unchanged: .dev/potential/2026-12-31-ux-sample-slice-1.md`.
  - G4 not approved: exit 1, stderr `UX_HANDOFF_REFUSED: G4_NOT_APPROVED: <detail>`.
  - Missing or unknown argument: exit 2.
- Contracts and validation rules:
  - Exit codes: 0 written or unchanged; 1 refused; 2 invalid arguments.
  - Hash recomputation calls `Test-UxApprovalManifestCurrent` of `UxWorkflow.psm1` (V-2) through one adapter function in the writer module, follows the ordered check pattern of `Test-PrAuthorReceiptVerification` in `.claude/hooks/enforce-pr-author-skill-helpers.ps1`, and is documented as a policy-level integrity check, not a cryptographic control.
  - File names and parameter names of the writer avoid every token denied by `.claude/hooks/enforce-promotion-mcp-only.ps1` (`new-potential-entry.ps1`, `new_potential_bug_entry`, `potential_to_issue`, `new_active_feature_folder`).
  - `handoff-input.json` required members (names may be refined by the plan; no element may be dropped): `workflow_slug`, `slice_number`, `screen_state_transition_mapping`, `components_styles_tokens_assets`, `platform_boundaries` (Electron main, preload, renderer; React; sidecar HTTP and IPC), `acceptance_criteria` (each item with `evidence`), `first_slice`, `exclusions`. Approved scope, revisions, accepted uncertainties, and dependency tags come from the approval records; return-to-design conditions are derived from the D15 dependency tags, one per distinct `input:` tag, through `Get-UxInvalidatedGates`.

## Data & State

- Data transformations and invariants:
  - Approval records and manifests are read, never modified.
  - The canonical citation list is one row per manifest entry (gate, path or Penpot target, `sha256`), sorted ordinally; `UX Handoff Manifest SHA-256` is the lowercase hexadecimal SHA-256 of that list's canonical serialization.
  - Transition: G4 `approved` and current leads to handoff `written`. A later upstream invalidation marks the handoff stale through the upstream dependency-tag function (D15); the return-to-design conditions in the entry describe those triggers.
- Caching or persistence details: the potential entry is committed in the consuming repository; `handoff-citations.json` is a durable record under `.dev/ux/<workflow-slug>/handoff/` (D13). Disposable run state stays in `artifacts/orchestration/ux-state.json`. Approval receipts stay outside the repository (D11).
- Migration or backfill requirements (if any): none.

## Upstream Contract Dependencies

#1326, #1329, and #1369 are on the integration branch. #1327 is not merged and #1328 is not started; their names below are to be confirmed after they merge. This child consumes the following planned contracts from `## Planned Contract Names` of `.dev/epics/ux-gated-workflow/epic.md`:

| Planned contract | Owner | What this child needs |
| --- | --- | --- |
| Run-state artifact type: `ux-state`, `artifacts/orchestration/ux-state.json`, `scripts/dev_tools/validate_ux_state.py`, TypeScript port, MCP valid-type `ux-state` | ux-run-state-and-approval-manifest | Gate state for the writer; fixture state that validates in the acceptance suite; the path in the preimplementation gate's `$script:CheckpointPaths`. |
| Shared PowerShell library `.claude/lib/ux-workflow/UxWorkflow.psm1` | ux-run-state-and-approval-manifest | Gate-state query, manifest recompute with an injected byte reader, staleness check, dependency-tag invalidation, profile read; sibling `$PSScriptRoot` import by the writer. |
| Application profile (`electron-react-sidecar`, `web-react`, `production_paths`, `preview_paths`) | ux-run-state-and-approval-manifest | Exact profile file paths for manifests; confirmation that `.dev/potential/` and `.dev/ux/` are not production or preview paths. |
| Durable record layout `.dev/ux/<workflow-slug>/` | ux-run-state-and-approval-manifest | Location of approval records and the `handoff/` subfolder this child writes. |
| Approval record (gate, scope, option, `manifest_sha256`, receipt reference, accepted uncertainties, next permitted scope, `depends_on`) | ux-run-state-and-approval-manifest | Record validator `Test-UxApprovalRecord`, which takes the receipt lookup as a parameter. |
| Approval receipt store and capture (`/ux-approve <gate> <option>`, Claude `UserPromptExpansion` hook, Codex `UserPromptSubmit` hook, receipt lookup) | ux-approval-capture-and-write-boundaries | Hook entry functions and stream seams for in-process fixture approvals; hook file paths for the manifests. |
| Write-boundary hook (Claude and Codex PreToolUse) | ux-approval-capture-and-write-boundaries | Entry function for in-process UX-05 and UX-06 scenarios; registry entries and file paths for the manifests and the closure test. |
| Evidence capture (headless Chrome to PNG, manifest entries) | ux-visual-evidence-and-design-tools | Capture invoker seam for fixture bytes; file paths for the manifests. |
| Penpot adapter (fixture-tested, IDs and export hashes, runbook) | ux-visual-evidence-and-design-tools | Adapter entry points for UX-11 and UX-12 fixture scenarios; runbook path for the UX-12 traceability row. |
| Skills `ux-orchestrate`, `ux-brief`, `ux-design`, `ux-review`; agents `ux-brief-facilitator`, `ux-designer`, `ux-reviewer` | ux-skills-and-agents | Skill and agent file paths and matrix entries for distribution; the uncovered-path list in `ux-orchestrate` for documentation accuracy. |

Phase 0 of the plan verifies each item below on `origin/epic/ux-gated-workflow-integration`, records `BLOCKED` with the missing contract named when an item is absent, and reconciles against every `## Contract Changes` section in the upstream children's specs before any task that calls the contract is planned or executed.

| ID | Upstream | What this child needs | Delivered value, or value to be confirmed |
| --- | --- | --- | --- |
| V-1 | `.claude/lib/ux-workflow/UxWorkflow.psm1` gate-state query | G4 state and whether G1 to G3 are current | Delivered: `Read-UxGateState` and `Get-UxGateState`, and `Read-UxStateDocument` in `UxGateState.psm1`; codes `STATE_MISSING`, `STATE_MALFORMED` |
| V-2 | Approval-manifest recompute and staleness check | Recompute every manifest entry through an injected byte reader | Delivered: `Test-UxApprovalManifestCurrent` with `-ByteReader`, returning `Current`, `ReasonCodes`, `MissingPaths`, `ChangedPaths` |
| V-3 | Approval record validator and receipt lookup | Record validation with an injected lookup | Delivered: `Test-UxApprovalRecord`; the record stores no receipt consumption. To be confirmed (#1327): `Get-UxApprovalReceiptLookup` |
| V-4 | Codex route for the library | `.codex/lib/ux-workflow/` through `VIRTUAL_RESOURCE_DIRECTORIES` | Delivered upstream: pairs for `ux-workflow` and its `profiles`, in both publishers |
| V-5 | Profiles, templates, capture tool, Penpot adapter, runbook | Exact paths for manifest listing and the Codex-only expected list | Delivered: `.claude/lib/ux-workflow/profiles/` and `.claude/lib/ux-evidence/` with `templates/`; `ux-evidence` has no Codex route |
| V-6 | `$script:CheckpointPaths` includes `artifacts/orchestration/ux-state.json` | The coordinator's `pwsh -File` writer call is admitted by the preimplementation gate in a consuming repository | Delivered; a gate behavior test exists |
| V-7 | Skills and agents (wave 2); uncovered-path list in `ux-orchestrate` | Handoff skill cross-references; documentation accuracy | To be confirmed (#1328): skill text, `## Enforcement Boundaries`, and matrix entries |
| V-8 | Write-boundary hook | `.dev/potential/` and `.dev/ux/` are neither production nor preview paths in either shipped profile | Delivered: holds for both profiles |
| V-9 | Capture hooks (Claude `UserPromptExpansion`, Codex `UserPromptSubmit`) and write-boundary hooks | In-process invocation with payload strings and stream seams for the acceptance suite | To be confirmed (#1327): `Invoke-UxApprovalCaptureHook`, `Invoke-UxWriteBoundaryHook`, `Invoke-UxWriteBoundaryDecision`, and their seams |
| V-10 | `ux-state.json` validators (Python, TypeScript, MCP type) | The acceptance fixture state validates | Delivered: `validate_ux_state_text`, `validateUxStateText`, and MCP type `ux-state` |

Calls to upstream functions are routed through one adapter function per contract in the writer module, so a reconciled rename changes one place.

## Contract Changes

This child does not rename any planned contract name in `## Planned Contract Names` of the epic manifest. It records these outcomes:

- V-4, settled upstream: #1326 added the Codex publication of `.codex/lib/ux-workflow/` and its `profiles/` to both publishers. This child verifies the route, extends the mirrored file set to include the writer, and does not change those pairs.
- Codex publication of `ux-evidence`, taken over from #1329: the #1329 spec (Scope note OQ-3) assigns the Codex copies to this child. This child stores `.claude/lib/ux-evidence/` under `extensions/drm-harness/resources/lib/ux-evidence/` and adds the pairs `.codex/lib/ux-evidence` and `.codex/lib/ux-evidence/templates` to `VIRTUAL_RESOURCE_DIRECTORIES` in `scripts/dev_tools/push_down_codex_and_agents_customizations.py` and `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts`, before the `ux-workflow` pairs.
- Handoff record location: the record layout of #1326 names a single `handoff.md` under `.dev/ux/<workflow-slug>/` and assigns it to this child. This child writes the folder `.dev/ux/<workflow-slug>/handoff/` with `handoff-input.json` and `handoff-citations.json` and creates no `handoff.md`. The readable handoff is the potential entry.

New contracts introduced by this child (consumed by no upstream child): the writer module and entry script names, the refusal codes, the `handoff-input.json` record, and the `handoff-citations.json` record.

## Constraints & Risks

- Synthetic fixtures only; every simulated approval and external response is labeled as a fixture.
- No npm dependencies are added to the harness (D7).
- Generated files change only through their sources and `Invoke-HarnessGeneration.ps1`; conflicts are resolved by regenerating (D3).
- The contracts of #1327 and #1328 are not yet merged; Phase 0 verifies them on the integration branch.
- Fast mode: no child pull request; CI-dependent criteria are pending integration CI.
- Out of scope: merging `main`, publishing, releasing (D4); product-specific UX discovery.
- Fixtures: the fixture application, every simulated owner approval and receipt, and every simulated Penpot response are synthetic and carry `"fixture": true` in data and the word `fixture` in test names. Fixture receipts are written only to in-memory seams. No real approval receipt, Penpot token, or other credential is committed (D6, D11).
- Concurrent generated-file edits (D3): the parity matrix, pack manifests, the Codex `core.json` (also rewritten by `scripts/dev_tools/generate_codex_agent_variants.py`), and generated `.claude/skills` copies may conflict with concurrent runs; manifest conflicts are resolved as a union and generated files by regenerating, followed by `-Check`.
- Codex-only reachability: a Codex-only destination receives no `.claude/` tree, so shared skill text names Codex or runtime-neutral paths and the Claude paths come from substitutions.
- Hook execution on branches: isolated subagents run the default branch's hooks, so branch hook behavior is proven by Pester only; no criterion depends on a live isolated-agent hook run.
- Batch budget: the writer files in three locations exceed the direct-mode cap; the executor edits in the item worktree whose checkpoint selects the large path.
- Coverage: line >= 85% for new PowerShell (no branch gate); line >= 85% and branch >= 75% for new or changed Python and TypeScript production code. File-size tiers 500 (guidance), 700 (advisory), and 800 (hard block) apply to production, test, and reusable script files.

## Open Questions

Undecided and owned by the coordinator. The implementation does not depend on an answer; the user documentation states the present behavior of Q-A to Q-C.

- Q-A: `.dev/ux/<workflow-slug>/handoff/handoff-input.json` is not in the record exemption of the preimplementation gate (#1327). Without a ready `orchestrator-state.json`, a coordinator's file-tool write of it is denied in a consuming repository. Whether it joins the exemption is open.
- Q-B: the Python Codex publisher with `--packs core` publishes no `.codex/lib/` virtual directory; its full-tree mode and the TypeScript publisher do. Whether the gap is fixed here or in a separate issue is open. No acceptance criterion of this child fails because of it.
- Q-C: `UxEvidenceCapture.psm1` reads the default viewports from `.claude/lib/ux-workflow/profiles`, so a capture without `-Viewport` fails on a Codex-only installation. Whether this child may change that file of #1329 is open.
- Q-D: the repository convention lists a shared skill's `references/standard.md` in the Codex `shared.json` only, not in `core.json`. Whether the inventory criterion under `### Distribution` accepts this through its `shared.json` clause, as the plan assumes, is open.

## Implementation Strategy

- Implementation scope (what changes, not sequencing):
  - Skill source `.agents/skills/ux-implementation-handoff/SKILL.md` and `references/standard.md` (gold standard: first line `# Gold Standard: ux-implementation-handoff`, H2 headings `Objective`, `Observable Behaviors`, `Acceptance Checks`, no H3), a Codex bundle copy, an optional `scripts/harness-generation/sources/skills/ux-implementation-handoff.substitutions.json`, and the generated `.claude/skills/ux-implementation-handoff/SKILL.md` with its Claude bundle copy. The skill carries an `## Enforcement Boundary` section (D14) and links `docs/ux-gated-workflow.md`.
  - Writer module and entry script under `.claude/lib/ux-workflow/`, with byte-identical copies under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/` and `extensions/drm-harness/resources/lib/ux-workflow/`.
  - Parity-matrix entries `claude:skill:ux-implementation-handoff` (generated, `owner_child` 3) and `codex:skill:ux-implementation-handoff` (shared), at their sorted positions; a `copilot:skill:` entry only if the RepoGate requires one.
  - Pack manifests: every epic file in the `core` pack of each applicable surface; shared skills also in Codex `shared.json`.
  - Codex publication of `ux-evidence`: stored copies and two publisher pairs in Python and TypeScript.
  - Codex-only install test `extensions/drm-harness/test/lib/push-down/codex-only-ux-install.test.ts` (unit lane).
  - Fixture application `tests/fixtures/ux_electron_react_sidecar/` (source-like files with a `.txt` suffix, `fixture-manifest.json`, golden `expected/ux-sample-slice-1.md`).
  - Acceptance suite `tests/scripts/ux-workflow/acceptance/` (scenario-group test files, a dot-sourced loader, traceability data and test) and pytest `tests/scripts/dev_tools/test_ux_handoff_potential_consumability.py`.
  - Documentation `docs/ux-gated-workflow.md`, linked from the root `README.md`.
  - Execution-environment brief: one bullet in `## Contract Tests That Pin Mirrored Files` naming the new library parity test and the Codex-only install test, edited in `.agents/skills/execution-environment/SKILL.md`, regenerated for Claude, and hand-copied to the Codex bundle.
- New classes/functions/commands to add or update: writer functions for input validation, ordered refusal, citation list, render, and target comparison; one adapter function per upstream contract; CLI entry with default seams.
- Dependency changes (new/removed packages) and rationale: none. No npm, Python, or PowerShell package is added (D7).
- Logging/telemetry additions and locations: stdout `Created:` or `Unchanged:` lines and stderr refusal lines only.
- Rollout plan (feature flags, staged deploys, fallback path): the child merges into `epic/ux-gated-workflow-integration` (fast mode, no child pull request). Release to `main` is owner-only and out of scope (D4).

## Acceptance Criteria

### Handoff writer

- [x] With the valid fixture state, `Invoke-UxImplementationHandoff.ps1` exits 0, prints `Created: <path>`, and writes a potential entry whose rendered text equals the committed golden file `tests/fixtures/ux_electron_react_sidecar/expected/ux-sample-slice-1.md`.
- [x] The written entry contains `### Approved Scope and Revisions`, `### Approved Artifacts (SHA-256)`, `### Screen, State, and Transition Mapping`, `### Components, Styles, Tokens, and Assets`, `### Platform Boundaries to Preserve`, `### First Bounded Slice`, `### Exclusions`, `### Return-to-Design Conditions`, `### Accepted Uncertainties`, and `### Enforcement Limits`, and its `## Acceptance Criteria (early draft)` section lists each UX acceptance criterion with its required evidence; a Pester test asserts each subsection is non-empty.
- [x] `### Approved Artifacts (SHA-256)` lists one row per approval-manifest entry of G1 to G4 with gate, path or Penpot target, and a lowercase 64-character hexadecimal SHA-256 equal to the recomputed hash, sorted ordinally by gate then target.
- [x] A Penpot manifest entry is cited by file, page, and board IDs and export hash; a combined candidate approved at G3 is cited as the combined candidate only; a reused shared visual foundation is cited with its own approval; each case has a Pester test.
- [x] The writer writes `.dev/ux/<workflow-slug>/handoff/handoff-citations.json` whose citation list matches the entry's `UX Handoff Manifest SHA-256`.
- [x] Rerunning with identical inputs and clock exits 0 with `Unchanged: <path>` and leaves the target bytes unchanged.
- [x] Each refusal code `STATE_MISSING`, `G4_NOT_APPROVED`, `APPROVAL_RECORD_INVALID`, `UPSTREAM_GATE_NOT_CURRENT`, `MANIFEST_HASH_MISMATCH`, `BLOCKING_FINDING_OPEN`, `HANDOFF_INPUT_INCOMPLETE`, and `TARGET_EXISTS_DIFFERENT` has a Pester test that asserts exit code 1, the stderr line `UX_HANDOFF_REFUSED: <CODE>: <detail>`, and zero `WriteText` calls.
- [x] Ordered-precedence tests show that when two refusal conditions hold, the code earlier in the documented order is reported.
- [x] A G4 approval record with a missing receipt reference, a receipt marked expired, or a repository, workflow scope, or gate that does not match the run (unrelated) is refused with `APPROVAL_RECORD_INVALID`.
- [x] An evidence file changed or deleted after approval is refused with `MANIFEST_HASH_MISMATCH` naming the first differing repository-relative path; a G1, G2, or G3 approval made stale by a tagged-input change is refused with `UPSTREAM_GATE_NOT_CURRENT`.
- [x] Missing or unknown arguments exit 2; tests reach the CLI through injected seams with no process launch and no temporary file.
- [x] Rendered output is ASCII only and contains no line beginning with `## ` inside any section, verified by a Pester test over the golden output and over input text that contains `## ` lines.
- [x] The writer module and entry script contain no invocation of `gh`, `git`, or any MCP tool, and their file and parameter names contain none of the tokens denied by `.claude/hooks/enforce-promotion-mcp-only.ps1`; a Pester content test asserts both.
- [x] Upstream calls (gate-state query, manifest recompute, record validation, invalidation) go through one adapter function per contract in `UxImplementationHandoff.psm1`.
- [x] `tests/scripts/dev_tools/test_ux_handoff_potential_consumability.py` runs `promote_potential` on the golden entry with `FakeFileSystem` and `FakeGhClient` and asserts the issue title `ux-sample-slice-1`, the copied sections `Problem / Why`, `Proposed Behavior`, `Acceptance Criteria (early draft)`, `Constraints & Risks`, and `Test Conditions to Consider`, every `###` D16 subsection, every SHA-256 citation in the issue body, and the expected feature-folder token.
- [x] The two writer files under `.claude/lib/ux-workflow/` are byte-identical to their copies under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/` and `extensions/drm-harness/resources/lib/ux-workflow/`, asserted by a Pester parity test.

### Skill generation

- [x] `.agents/skills/ux-implementation-handoff/SKILL.md` and a conforming `references/standard.md` exist, the Codex bundle copy is text-equal, and the skill text names only Codex or runtime-neutral paths, with Claude paths supplied by a substitutions file.
- [x] `.claude/skills/ux-implementation-handoff/SKILL.md` and its Claude bundle copy are produced by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, and `Invoke-HarnessGeneration.ps1 -Check` exits 0.
- [x] The handoff skill states the procedure after the writer succeeds (`mcp__drm-harness__potential_to_issue` with work mode `full-feature`, `mcp__drm-harness__new_active_feature_folder`, then `/orchestrate` or `/epic-plan`) and contains an `## Enforcement Boundary` section listing the uncovered write paths and linking `docs/ux-gated-workflow.md`.
- [x] `config/harness-parity-matrix.json` holds `claude:skill:ux-implementation-handoff` (`generated`, `owner_child` 3, `generator` `harness-generation/skills`) and `codex:skill:ux-implementation-handoff` (`shared`) at their sorted positions, and `HarnessGeneration.RepoGate.Tests.ps1` and `HarnessParityMatrix.RepoGate.Tests.ps1` pass.

### Distribution

- [x] A Phase 0 inventory evidence file lists every skill, agent, hook, library, template, and profile file the epic added on the integration branch, and each listed file appears in the `core` pack manifest of every applicable surface (Claude `core.json`; Codex `core.json` and, for shared skills, `shared.json`; Copilot `core.json` where a `.github/` file exists), or is published through the Codex `resources/lib/ux-workflow/` virtual directory.
- [x] `.codex/lib/ux-workflow/` is published from `extensions/drm-harness/resources/lib/ux-workflow/` by both the Python publisher and the TypeScript publisher, unless Phase 0 records that an upstream child already added the route, in which case the existing route is verified.
- [x] `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `push-down-bundle-manifest-completeness.test.ts`, `test_push_down_pack_manifest_dependency_closure.py`, both resource-contract tests, `test_skill_bundle_contract_repo.py`, and `generate_codex_agent_variants.py --check` pass.
- [x] `extensions/drm-harness/test/lib/push-down/codex-only-ux-install.test.ts` (unit lane) drives `pushDownHarness` with only the `codex` ecosystem over the real bundle in memory and asserts that every UX path of a fixed expected list is published, no published path starts with `.claude/`, every `.codex/` and `.agents/` path named in a published UX skill or hook text resolves to a published path, the registered Codex hook closure is contained in the published set, and named pre-existing non-UX core paths are still published.
- [x] Ordinary non-UX workflows are unaffected: a fixture-labeled Pester test shows the approval hook emits nothing for a non-UX prompt and the write-boundary hook emits no decision when no `ux-state.json` exists, and the final QA full suites show no new failure relative to the `Phase 0 baseline`.
- [x] No dependency is added to any `package.json`, `pyproject.toml`, or lock file in the repository.

### End-to-end acceptance suite

- [x] `tests/fixtures/ux_electron_react_sidecar/` holds a text-only synthetic Electron main, preload, renderer, React, and sidecar application with `.txt`-suffixed source-like files and a `fixture-manifest.json`, and no committed `.dev/` or `artifacts/` directory.
- [x] Every simulated approval, receipt, and Penpot response in the fixture data carries `"fixture": true`, every test that uses one names it as a fixture, and all receipts are written only to in-memory seams; no receipt or credential is committed.
- [x] The UX-02 test drives the fixture through G1, G2, G3, and G4, records each approval from a fixture `/ux-approve` payload bound to a manifest of concrete fixture evidence (HTML/CSS files and PNG bytes), and ends with a handoff entry that cites the approved scope and revisions.
- [x] `tests/scripts/ux-workflow/acceptance/data/ux-acceptance-traceability.json` contains exactly one row for each of the 16 scenarios UX-01 to UX-16, each mapping to at least one test by path and name across the epic.
- [x] `UxAcceptance.Traceability.Tests.ps1` asserts that every scenario of the family has a row, every test path exists, every test name occurs in its file, and only UX-12 carries the status `unverified-live`.
- [x] The UX-12 row carries `unverified-live`, names owner Penpot authentication as the missing prerequisite, and references the live-check runbook; its fixture portion (disconnect, missing export, resumed write) is tested with fixture responses.
- [x] Every acceptance-suite and writer test passes locally in the Pester, pytest, and Jest unit lanes, with no process launch, network call, or temporary file in unit tests.
- [ ] The Pester acceptance suite and the writer tests pass in `poshqc / PowerShell QC` of the integration pull request (pending integration CI).
- [ ] The integration-lane tests, including `codex-bundle-publish.integration.test.ts`, pass on the integration pull request with the UX files present (pending integration CI).

### Documentation and brief

- [x] `docs/ux-gated-workflow.md` states what is mechanically enforced (write-boundary hook on Edit, Write, `apply_patch`, and Bash with a visible target; receipt capture hooks; validator rejection of stale or unbound approvals; writer refusals) and what remains agent policy (gate presentation, reviewer materiality, Bash with an invisible target, external tools, Penpot canvas edits, edits made outside agent sessions).
- [x] `docs/ux-gated-workflow.md` lists the uncovered write paths, states that the receipt prevents agent fabrication and is not cryptographic authentication, states that preview evidence is not validation of native Electron behavior, states that the UX-12 live check is unverified pending owner sign-in, and contains the traceability table with columns Scenario, Owner child, Tests, and Status matching the traceability data; the root `README.md` links the document.
- [x] `## Contract Tests That Pin Mirrored Files` of the execution-environment brief names the library parity test and the Codex-only install test in the source `.agents/skills/execution-environment/SKILL.md`, the generated `.claude/skills/execution-environment/SKILL.md`, its Claude bundle copy, and its Codex bundle copy, and the existing brief contract tests pass.

### Quality gates

- [x] Each new PowerShell production file has line coverage of at least 85% in the gate run's `artifacts/pester/powershell-coverage.xml`; changed Python and TypeScript production code has line coverage of at least 85% and branch coverage of at least 75%.
- [x] No new or changed production, test, or reusable script file exceeds 800 lines, and files at or above 500 lines are recorded with a split assessment.
- [x] The toolchain loop (format, lint, type check, architecture, unit tests, contract checks) completes in one clean pass for PowerShell, Python, and TypeScript, and `Invoke-PoshQCLeakScan` reports no leak.
- [ ] The integration pull request's required CI checks pass with this child merged (pending integration CI).

## Definition of Done

- [x] Acceptance criteria documented and mapped to tests or demos
- [ ] Behavior matches acceptance criteria in all documented environments
- [x] Tests updated/added (unit/integration as applicable)
- [x] Edge cases and error handling covered by tests
- [x] Docs updated (README, .dev/active/... links)
- [x] Telemetry/logging added or updated (if applicable)
- [x] Toolchain pass completed (format → lint → type-check → test)

## Seeded Test Conditions (from potential)
- [x] Unit coverage of the handoff writer (refusal paths, hash citation, element completeness)
- [x] End-to-end scenario suite over the synthetic fixture application
- [x] Pack-manifest completeness, dependency closure, and Codex-only install path
