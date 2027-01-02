# Gated UX Workflow

The gated UX workflow takes a design from a brief to an engineering handoff. The owner approves four gates in order, and each approval binds to the exact files that were reviewed.

| Gate | Decision | What the approval permits |
| --- | --- | --- |
| G1 | The brief | Nothing outside the UX records |
| G2 | The structure | Nothing outside the UX records |
| G3 | The visual direction | Bounded preview work |
| G4 | The states and interactions | Production work in the approved scope |

Start or resume a run with the `ux-orchestrate` skill. The owner approves a gate by typing `/ux-approve <gate> <option>` on Claude or `$ux-approve <gate> <option>` on Codex. After G4, the `ux-implementation-handoff` skill writes one entry under `.dev/potential/`. That entry goes through the existing promotion path to `/orchestrate` or `/epic-plan`. The UX workflow has no scheduler of its own.

The records of a run are under `.dev/ux/<workflow-slug>/`. The run state is `artifacts/orchestration/ux-state.json`.

## Mechanically Enforced

- Write-boundary hook: `enforce-ux-write-boundary.ps1` judges Edit, Write, `apply_patch`, and Bash with a visible target. It denies a declared preview path before G3 is approved and a declared production path before G4 is approved. It also refuses a hidden target, which is a write target that the command text does not show, while a run is active until all four gates are approved. This changes the scope of AC-36 of #1327 through #1386. It refuses a write to the receipt store in every state. Apart from the receipt store, it acts only while a UX run is active.
- Receipt capture hooks: `record-ux-approval.ps1` writes a receipt from the message that the owner typed. It exists for Claude and for Codex.
- Validator rejection of stale or unbound approvals: the library rejects an approval that is malformed, that belongs to another scope, gate, or option, that has no matching receipt, or whose evidence changed.
- Writer refusals: the handoff writer stops with `UX_HANDOFF_REFUSED:` and a reason code, and writes no entry, when a gate, an approval, a citation, or the handoff input is not current and complete.

On Claude, `enforce-ux-agent-write-scope.ps1` also denies the three UX agents writes to approval records, to the run state, and to the receipt store, and limits `ux-reviewer` to its findings folder. No Codex hook reads the identity of an agent, so this rule is policy on Codex.

## Agent Policy

No hook or validator checks the following. They depend on the agents that follow the skills, and on review.

- Gate presentation: the coordinator shows the owner the concrete material of a gate before it asks for a decision.
- Reviewer materiality: the reviewer decides whether a finding blocks a gate.
- Bash with an invisible target: an agent does not write a preview or production file through a command whose target the hook cannot see.
- External tools: an agent does not use a tool outside the hook surface to pass a gate.
- Penpot canvas edits: an agent changes only the designated file, page, and board.
- Edits outside agent sessions: a person who edits files directly keeps to the approved scope.

UX agents write no memory. All three agents declare `memory: project`, and the workflow does not use it. Rule U2 of the agent write scope denies a memory write of `ux-reviewer`. No hook denies one of `ux-brief-facilitator` or `ux-designer`, so for these two the rule is policy only.

## Uncovered Write Paths

The write boundary does not judge the following:

- Shell targets not visible in command text: variables, substitutions, and shell-expanded globs outside modelled commands.
- Script files, interpreters with inline programs, `xargs`, `find -exec`, `git checkout` and `git apply`, package scripts, and formatters with a write option.
- Tools outside the hook surface: MCP tools that write files, subprocesses of allowed commands, a human edit outside the agent, and Copilot, which has no PreToolUse twin.

The store rule has an accepted cost and limits. A command text that only reads the receipt store and also holds a hidden target is refused in every state, with no run too. The rule does not recognize a path held wholly in a variable set elsewhere, a glob in the folder name, a script file, or the literal parent folder, as in `rm -rf ~/.drm-harness`. The comparison of the name is case-sensitive, so on a file system that ignores case the folder name in another letter case is not recognized.

A hidden target of a call whose working directory is the parent folder of the store or a folder below it is refused as a store write in every state, whatever the text names. The accepted cost applies to every text with a hidden target that names the folder, not only to one that reads the store, and to every call with a hidden target from such a working directory. A folder name that a variable, a brace expansion, or an escape sequence forms only in part is not recognized. The working directory is compared as text and with letter case, the drive letter included.

The coordinator reports an uncovered event in the status of the run.

## Limits

- Receipts: a receipt prevents agent fabrication of an approval by assertion. It is not cryptographic authentication. A process that writes the receipt store directly is not prevented.
- Hashes: the writer recomputes the manifest hashes of the approved gates. This is a policy-level integrity check, not a cryptographic control.
- Previews: preview evidence is not validation of native Electron behavior. Focus, shortcuts, native dialogs, window sizing, and the sidecar lifecycle need a check in the shell.
- Penpot: the scoped read, create, property change, and SVG export were verified live on 2027-01-01. One part of the live check of UX-12 is open: the interrupted write was not exercised live and is unverified pending owner sign-in. The steps are in `.claude/lib/ux-evidence/penpot-live-check-runbook.md`.
- Approval command: the live `/ux-approve` check is unverified until the owner runs it in a session. The tests use fixture envelopes.
- Approved option: the option of an approval record is checked against the receipt only, because the run state holds no selected option.
- Handoff input: the preimplementation gate admits a file-tool write of `.dev/ux/<workflow-slug>/handoff/handoff-input.json` without a ready orchestration checkpoint. `git add` and `git commit` of the file are not admitted without one.
- Python publisher: the Python command line of the Codex publisher with `--packs core` does not publish the `.codex/lib/` libraries. A publication of the full tree and the TypeScript publisher do publish them.

## Setup in a Destination

Add this rule to the `.gitattributes` file of a destination repository:

```text
.dev/ux/** -text
```

An approval is bound to the bytes of the reviewed files. Line-ending conversion, for example with `core.autocrlf=true`, changes these bytes and can make an approval stale. The effect was not tested.

## Traceability

The source of this table is `tests/scripts/ux-workflow/acceptance/data/ux-acceptance-traceability.json`. The approvals, receipts, and Penpot responses of the tests are fixtures. `verified` means that the named tests pass. `unverified-live` means that the fixture tests pass and that a live check is still open.

| Scenario | Owner child | Tests | Status |
| --- | --- | --- | --- |
| UX-01 | ux-skills-and-agents | `UX-01 brief separates facts from assumptions (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.DiscoveryToHandoff.Tests.ps1`)<br>`lists the ten Brief Content rows in order` (`tests/scripts/claude-runtime/ux-skills-and-agents-contract.Tests.ps1`) | verified |
| UX-02 | ux-engineering-handoff-and-distribution | `UX-02 drives G1 to G4 and hands off the approved scope (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.DiscoveryToHandoff.Tests.ps1`)<br>`UX-02 writes fixture receipts only to the in-memory seam` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.DiscoveryToHandoff.Tests.ps1`)<br>`AC-01 writes one receipt for the Claude envelope fixture` (`tests/scripts/claude-hooks/record-ux-approval.Tests.ps1`)<br>`AC-02 writes one receipt for the Codex envelope fixture` (`tests/scripts/codex-hooks/record-ux-approval.Tests.ps1`) | verified |
| UX-03 | ux-visual-evidence-and-design-tools | `UX-03 alternatives are inspectable outputs (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.DiscoveryToHandoff.Tests.ps1`)<br>`returns one html-source per source and one png-capture per source and viewport` (`tests/scripts/claude-lib/ux-evidence/UxEvidenceCapture.Tests.ps1`) | verified |
| UX-04 | ux-run-state-and-approval-manifest | `UX-04 approval does not transfer to a revised or combined candidate (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.Candidates.Tests.ps1`)<br>`UX-04 a combined candidate is presented with its own material (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.Candidates.Tests.ps1`) | verified |
| UX-05 | ux-approval-capture-and-write-boundaries | `UX-05 write boundary denies production writes before G4 (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.WriteBoundaries.Tests.ps1`)<br>`UX-05 write boundary denies a preview before G3 and permits it afterward (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.WriteBoundaries.Tests.ps1`)<br>`UX-05 handoff refuses a state without G4 (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.Handoff.Tests.ps1`)<br>`AC-25 <Outcome> <Tool> of a <PathKind> path when <State>` (`tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1`)<br>`AC-25 <Outcome> <Tool> of a <PathKind> path when <State>` (`tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1`) | verified |
| UX-06 | ux-approval-capture-and-write-boundaries | `UX-06 preview expansion is routed to approval (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.WriteBoundaries.Tests.ps1`)<br>`AC-27 denies a call over a preview and a production path` (`tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1`) | verified |
| UX-07 | ux-run-state-and-approval-manifest | `UX-07 rejects <Case> approval data (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.ApprovalValidity.Tests.ps1`)<br>`UX-07 rejects an approval without an owner decision: <Case> (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.ApprovalValidity.Tests.ps1`)<br>`AC-20 Malformed: <Condition>` (`tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Lookup.Tests.ps1`) | verified |
| UX-08 | ux-run-state-and-approval-manifest | `UX-08 a change invalidates affected approvals only (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.InvalidationResume.Tests.ps1`)<br>`two-step-closure` (`tests/scripts/claude-lib/ux-workflow/UxGateState.Tests.ps1`) | verified |
| UX-09 | ux-run-state-and-approval-manifest | `UX-09 resume recovers state and detects changed evidence (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.InvalidationResume.Tests.ps1`)<br>`changed-path` (`tests/scripts/claude-lib/ux-workflow/UxResumption.Tests.ps1`) | verified |
| UX-10 | ux-run-state-and-approval-manifest | `UX-10 missing material or blocking finding blocks readiness (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.InvalidationResume.Tests.ps1`)<br>`ready-next-action` (`tests/scripts/claude-lib/ux-workflow/UxGateState.Readiness.Tests.ps1`)<br>`BLOCKING_FINDING_OPEN for <Case> (fixture)` (`tests/scripts/claude-lib/ux-workflow/UxImplementationHandoff.Refusal.Tests.ps1`) | verified |
| UX-11 | ux-visual-evidence-and-design-tools | `UX-11 reports the missing Penpot capability (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.DesignTools.Tests.ps1`)<br>`reports not_configured when there is no observation` (`tests/scripts/claude-lib/ux-evidence/UxPenpotObservation.Tests.ps1`) | verified |
| UX-12 | ux-visual-evidence-and-design-tools | `UX-12 <Case> is reported and scope is preserved (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.DesignTools.Tests.ps1`)<br>`releases one re-dispatch for the fixture without a marker, and then blocks` (`tests/scripts/claude-lib/ux-evidence/UxPenpotJournal.Tests.ps1`)<br>`refuses a stored export that is <Name>` (`tests/scripts/claude-lib/ux-evidence/UxPenpotObservation.Tests.ps1`) | unverified-live |
| UX-13 | ux-visual-evidence-and-design-tools | `UX-13 previews handle HTTP and IPC and claim no native validation (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.DesignTools.Tests.ps1`)<br>`starts <_> with the disclaimer` (`tests/scripts/claude-lib/ux-evidence/UxPreviewTemplates.Tests.ps1`) | verified |
| UX-14 | ux-engineering-handoff-and-distribution | `UX-14 handoff output equals the golden fixture entry` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.Handoff.Tests.ps1`)<br>`UX-14 handoff rerun over the fixture reports Unchanged` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.Handoff.Tests.ps1`)<br>`test_golden_entry_promotes_with_every_subsection_and_citation` (`tests/scripts/dev_tools/test_ux_handoff_potential_consumability.py`) | verified |
| UX-15 | ux-run-state-and-approval-manifest | `UX-15 reuses a shared foundation with its own approval (fixture)` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.DiscoveryToHandoff.Tests.ps1`)<br>`does-not-satisfy-own-gate` (`tests/scripts/claude-lib/ux-workflow/UxApprovalRecord.Binding.Tests.ps1`) | verified |
| UX-16 | ux-engineering-handoff-and-distribution | `UX-16 <_> approval hook emits nothing for a non-UX fixture prompt` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.Distribution.Tests.ps1`)<br>`UX-16 write-boundary hook emits no decision without fixture state` (`tests/scripts/ux-workflow/acceptance/UxAcceptance.Distribution.Tests.ps1`)<br>`publishes every path of the Codex-only expected list` (`extensions/drm-harness/test/lib/push-down/codex-only-ux-install.test.ts`)<br>`test_ux_epic_paths_listed_in_core_manifests` (`tests/scripts/dev_tools/test_ux_epic_pack_manifest_placement.py`) | verified |
