# ux-review-corrections (Spec)

- **Issue:** #1386
- **Parent:** epic #1325
- **Related:** #1327, #1328, #1329, #1330 (follow-up); #1385 (works in the same area)
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-bug

This file is the only source of the acceptance criteria. The evidence for the statements below is in `research/2027-01-02T12-23-ux-review-corrections-research.md` in this folder; its `## Orchestrator Addendum` (D1 to D9) takes precedence over the text above it.

## Overview

The review of integration pull request #1384 found five defects or gaps in the UX workflow. Each lies between two children of epic #1325, so no child review found it.

| Finding | Cause | Criteria |
|---|---|---|
| 1. On Codex, the start of a UX agent is recorded as not validly routed, and its tool calls and stop are refused. | `record-subagent-routing-attestation.ps1` reads three state files. The UX coordinator stores its receipts in `artifacts/orchestration/ux-state.json`, which is not among them. | AC-1 |
| 2. With G1 to G4 approved, ordinary commands such as `mkdir -p "$OUT/x"` stay refused. | `Get-UxWriteBoundaryTargetCode` returns `UX_BOUNDARY_TARGET_NOT_DERIVABLE` before it considers the gate states. | AC-2 to AC-5 |
| 3. The write of a JSON input file for the Penpot adapter can be refused in the temporary folder of the system. | The preimplementation gate classifies `.json` as an implementation path. Its scratch rule (#1026) admits the file in the usual Claude case, but not in every case, and the texts do not name the exceptions. The finding is narrower than first reported. | AC-6 |
| 4. The skill does not say that the base names of the UX agents may not be started on Codex. | The SubagentStart and SubagentStop matchers and the routing checks cover only generated profile names such as `ux-designer-c3`. | AC-7 |
| 5. A checkout with `core.autocrlf=true` may make approvals stale in a destination. | An approval is bound to file bytes, and line-ending conversion changes them. This is reasoned, not tested. | AC-8 |

## Terms

- **Hidden target**: a write target that cannot be derived from the command text (one unresolvable record).
- **Store**: the approval receipt store. Its parent folder is named `.drm-harness`.
- **Four gates approved**: G1, G2, G3, and G4 each have the recorded status `approved`.
- **Current**: no recorded gate status is `stale` or `reopened`. The hook compares recorded statuses and does not compute hashes again (D5).
- **Revoked**: no gate status has this name. The recorded status `reopened` is the one meant. The text `revoked` is an unknown status and makes the run state `invalid`. Both cases are refused and both are tested (D5).

## Behavior

### Codex routing attestation (AC-1)

- The recorder reads `ux-state.json` as the first name in its checkpoint list. The last matching receipt wins, so a receipt in one of the three existing files keeps precedence.
- Receipt matching and the comparison with profile and model do not change. A missing receipt, or one for another agent, profile, or model, gives an invalid attestation. A malformed file is skipped as for the other state files, which gives an invalid attestation when no other receipt matches.
- Residual: an old `ux-state.json` that holds a receipt for an agent that is not a UX agent now counts, subject to the same profile and model comparison.
- The other Codex hooks for an agent start, a tool call, or a stop are checked and recorded. The research found none that needs a change.

### Write boundary: hidden targets (AC-2, AC-3)

The decision for a hidden target that does not fall under the store rule is:

| State | Result |
|---|---|
| No UX run | No output, as before |
| Run active, four gates approved and current, profile readable | Not refused |
| Run active, any gate not approved, `stale`, or `reopened` | Refused with `UX_BOUNDARY_TARGET_NOT_DERIVABLE`, as before |
| Run state unreadable, malformed, with an unknown gate status, or with an evaluation error | Refused with the same code, as before |
| Profile unreadable, or with a malformed pattern | Refused with the same code, as before |

- Only the code for a hidden target is dropped. A missing path field and an internal error stay refused.
- "Not refused" means that there is no deny. `npm test > "$LOG" 2>&1` still returns the context text for an uncovered form.
- The scope value `production` does not prove that four gates are approved, so it is not used as the test.
- A hidden target has no known worktree and is judged by the state of the session worktree. This existing limit also applies to a hidden target in a sibling worktree.

### Write boundary: the store (AC-4)

- A command text with at least one hidden target names the store when it holds `.drm-harness` as a whole path segment, or directly after a variable reference as in `$H.drm-harness/x`, because the value of the variable can end with a slash. Quotes, line continuations, and backslashes are taken into account. Names such as `.drm-harness-other` and `drm-harness` do not match, and `.claude/lib/ux-approval/` does not match.
- Such a text is refused with `UX_BOUNDARY_RECEIPT_STORE_WRITE` in every state, with no run and with four gates approved included.
- A hidden target of a call whose working directory is the parent folder of the store or a folder below it is refused with the same code in every state, whatever the text names. The working directory is the `cwd` of the envelope, or the session root when that is missing or blank.
- The accepted cost applies to every text with a hidden target that names the folder, not only to one that reads the store, and to every call with a hidden target from such a working directory.
- The existing refusal of a derivable target in the store does not change.
- A readable text whose targets can all be derived and that only reads the store stays as today: this change does not refuse it.

### Texts (AC-5 to AC-8)

- The help blocks of the policy file and of both entry files, and the user guide `docs/ux-gated-workflow.md`, state the new scope of the refusal, its source, and the store rule.
- The `ux-design` skill, the Penpot runbook, and the help of `Invoke-UxPenpotAdapter.ps1` name one input-file form: a `.json` file that holds one JSON object, in a folder under the temporary folder of the operating system, outside every registered worktree.
- They name the refused cases: an epic scope, a registered worktree under the temporary folder, and Codex, where the `apply_patch` route has no scratch rule. They say that the step then needs a ready checkpoint.
- In an epic scope, the gate evaluates the epic checkpoint and the scope of the target first. A ready checkpoint of a single feature does not override a refusal made there.
- The `ux-orchestrate` skill states that only the generated profiles of the UX agents may be started on Codex, because the matchers and the routing checks do not cover the base names.
- The user guide gains the section `## Setup in a Destination` with the rule `.dev/ux/** -text`, its reason, and the statement that the effect was not tested.

## Scope

In scope: the Codex attestation recorder, the write-boundary policy, both write-boundary entry files, comment help of the Penpot adapter, the Penpot runbook, the `ux-design` and `ux-orchestrate` skills, the user guide, the copies of these files, and their tests.

Non-goals:

- No change of a preimplementation gate, a matcher, `.codex/config.toml`, or any other configuration.
- No change of adapter behavior and no new input-file extension.
- No new derivation of variables, globs, or substitutions by the command reader.
- No recomputation of approval hashes in the write-boundary hook.
- No edit of the spec of #1330. In the spec of #1327, only AC-36 and the statements that depend on it change.
- No live Codex agent start, no live Penpot check, and no test of the `.gitattributes` effect.

## Interfaces

- `EveryGateApproved`: a switch of `Get-UxWriteBoundaryDecision` in `ux-write-boundary-policy.ps1`, passed on to `Get-UxWriteBoundaryTargetCode`. It is false by default. Both entry files pass an explicit value from their one `Get-UxGateState` result. The value is true only for exactly the gates G1 to G4, each `approved`; an empty gate table gives false.
- `Test-UxWriteBoundaryEntryStoreNamed`: a pure function of the command text and `StoreRoot`, in both entry files with the same function text. It reads the parent folder name from `StoreRoot`, and an empty `StoreRoot` gives false. When it returns true for a text with a hidden target and no other store target was found, the entry file adds one target at the store root. The unchanged class test then refuses it.
- `Test-UxWriteBoundaryEntryStoreCwd`: a pure function of `Cwd` and `StoreRoot`, in both entry files with the same function text. It is true when the resolved `Cwd` is the parent folder of the store root or lies below it, and false when one value is empty or the store root has fewer than two segments. It adds the same store target under the same conditions as the naming function.
- Reason codes, state file formats, receipt formats, and hook registrations do not change.

## Decisions

| Decision | Basis |
|---|---|
| With four gates approved and current, a hidden target is not refused. This is an exception to AC-36 of #1327 and changes its scope through #1386. | Main-session decision MS-12, confirmed by the repository owner on 2027-01-02 |
| A text with a hidden target that names `.drm-harness` is refused as a store write in every state. Without this rule, the exception above would permit texts such as `rm -rf ~/.drm-harness/ux-approval/*`. | D1, D2 |
| Accepted cost: a text that names the store folder, not only one that reads the store, and also holds a hidden target is refused, with no run too. The same applies to each call with a hidden target from the parent folder of the store or a folder below it. | D2; findings F1 and F4 of the first review |
| The naming function stands in the entry files, because the policy file is near the limit of its size test. | D3 |
| The documented input-file form stays `.json`. Another extension would serve only to avoid the check. | D7 |
| The work mode is `full-bug`, and this file holds the criteria. | D9 |

Remaining limits of the store rule (D4): a path held wholly in a variable set elsewhere, a glob in the folder name itself such as `~/.drm-harn*`, a script file, and the literal parent folder in `rm -rf ~/.drm-harness`. The comparison of the name is case-sensitive, like the other path comparisons of the boundary, so on a file system that ignores case the folder name in another letter case is a further limit. A folder name that a variable, a brace expansion, or an escape sequence forms only in part is not recognized either. These texts are not recognized as store writes. AC-4 does not cover them. The working directory is compared as text and with letter case, the drive letter included.

The accepted cost and these limits are stated in the help text of the entry files and in the user guide.

## Constraints

- Files owned by #1385 are not edited: the reader files `ux-write-boundary-command*.ps1`, `enforce-ux-agent-write-scope.ps1`, `UxHandoffDocument.psm1`, and the `Penpot` item of `## Limits` in the user guide.
- The reader files keep a help sentence that does not name the four-gate exception. This is reported to #1385. A change of the reader's records or words there must also run the new approved-gates tests.
- The store rule is delivered before the exception for hidden targets, so that no commit opens the store.
- The policy file keeps four byte-identical copies of at most 499 lines. Every other changed hook, library file, and skill keeps its copies equal. Generated skill copies are produced by the generator and are not edited by hand.
- No approval receipt is read or created. Fixtures are synthetic and labeled as fixtures, and no test creates a file.

## Test Strategy

- Failing tests are recorded before the hook edits, under `evidence/regression-testing/` in this folder.
- AC-1: tests run the recorder command with the real attestation function and in-memory checkpoints: valid, missing, other agent, other profile, other model, malformed, and the precedence of each existing file.
- AC-2 to AC-4: one test file per runtime runs the real entry decision with in-memory seams. It covers the four commands, each gate in each status that is not `approved`, each state that cannot be read, the store texts in every state, and near misses. A comparison checks that both entry files hold the same naming function. Policy tests check that only the code for a hidden target is dropped.
- Existing tests that expect the refusal under production scope change their fixture scope to `preview`. Their expected codes do not change.
- AC-6: a joint test uses one path for the gate decision and the adapter's file reading. It covers the admitted `.json` form and each refused case that can be tested in memory.
- AC-5 to AC-8: text contract tests check each statement in every copy.
- Parity, generator, and push-down tests check the copies. The final loop compares results and coverage with the baseline.

## Numeric Basis

The wording "all four gates" in AC-2 rests on `## Numeric Derivation Evidence` in the research file. That record covers the complete family G1, G2, G3, G4, with two separate searches whose member sets are equal.

## Acceptance Criteria

- [x] AC-1: The Codex routing attestation also reads `ux-state.json`. A valid receipt there gives a valid attestation. A missing receipt and a wrong one (another agent, profile, or model) stay invalid, and a malformed file fails closed as for the other state files. Failing test first; hook and bundle copy are equal. Every other Codex hook that reads routing receipts for the same agent start, tool call, or stop is checked, and the record names each with its result.
- [x] AC-2: When all four gates are approved and current, a target that cannot be derived is not refused with UX_BOUNDARY_TARGET_NOT_DERIVABLE, on both runtimes. Tests cover `mkdir -p "$OUT/x"`, `npm test > "$LOG" 2>&1`, `rm -rf build/*.tmp`, and a heredoc written to `"$TMPDIR/a.txt"`.
- [x] AC-3: With any gate not approved, stale, or revoked, or with a run state or profile that cannot be read, the refusal of AC-2 is unchanged. Tests cover each gate and each of these states.
- [ ] AC-4: The approval receipt store is refused in every state, all gates approved included, also for a text that cannot be read but names the store.
- [x] AC-5: The change to the scope of AC-36 of #1327 is stated in the help block, the user guide, and this issue. The text of AC-36 states the exception, the date, #1386, and the confirmation of the repository owner.
- [x] AC-6: The `ux-design` skill and the Penpot runbook keep the `.json` form in the temporary folder of the system, outside every worktree, which the unchanged Claude preimplementation gate admits through its scratch rule (#1026). They name the cases in which a gate refuses it (epic scope, a registered worktree under the temporary folder, and Codex) and say that the step then needs a ready checkpoint. A test runs the gate decision and the adapter's file reading on that form and on each refused case that can be tested in memory. No other file extension is offered as a way to avoid the check. The gate is not changed.
- [x] AC-7: The Codex skill text states that only the generated profiles of the UX agents may be started, and why. No configuration is changed.
- [x] AC-8: The user guide documents the rule `.dev/ux/** -text` for the `.gitattributes` file of a destination, with its reason, and says that the effect was not tested.
