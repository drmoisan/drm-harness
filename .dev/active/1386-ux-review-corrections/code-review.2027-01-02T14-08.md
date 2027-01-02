# Code Review: UX review corrections (Issue #1386)

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1386-ux-review-corrections`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `6d4355ccad512488bfb8745d783ce4eb06350b5b`)
**Head Branch:** `bug/ux-review-corrections-1386` at `684f735a581b886768747c730aebb1f325c8fe35`
**Review Type:** First review, over the whole branch diff

---

## Executive Summary

The code is small and follows the existing structure. The recorder change, the gate condition, and the text changes are correct. The policy drops only the code of a hidden target, and each state that cannot be read keeps the refusal.

One blocking defect was found in the store rule. It looks for the folder name in the command text only, so a call whose working directory is the store or its parent folder is not recognized. With four gates approved, `rm -rf *` is then admitted in the store. The merge base refused it during a run.

**PR readiness recommendation:** No-go until F1 is corrected.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/enforce-ux-write-boundary.ps1`, `.codex/hooks/enforce-ux-write-boundary.ps1`, and both bundle copies | `Get-UxWriteBoundaryEntryTarget`, the condition that calls `Test-UxWriteBoundaryEntryStoreNamed` (Claude file, line 263) | F1. A hidden target is not tied to the store when the envelope `cwd` is the store, a folder below it, or its parent folder. With four gates approved, `rm -rf *`, `rm $F`, and `echo x > "G4.$ID.json"` are admitted there. | Add the store target also when a hidden target exists and the resolved `cwd` equals the parent folder of the store root or lies below it. Add rows to both ApprovedGates files, and state the rule in the help, the user guide, and the specification. | AC-4 requires the refusal in every state. The change of this branch removed the refusal that held during a run, and the form is not among the stated limits. Reaching it needs a session whose working directory is there, which Claude Code permits only inside its working directories. | Policy audit, Appendix B |
| Minor | Both entry files, `docs/ux-gated-workflow.md`, `spec.md` | limits of the store rule | F2. A folder name that stands partly in an expansion is admitted with four gates approved: `D=.drm; rm -rf ~/$D-harness/*`, `~/.drm-{harness,x}/`, and an ANSI-C escape. The stated limits name only a path held wholly in a variable and a glob. | Extend the limits sentence: a folder name that a variable, a brace expansion, or an escape sequence forms only in part. | The limit is acceptable for a policy-level control, but AC-36 of #1327 refers to these texts as the complete list. | Policy audit, Appendix B |
| Minor | `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md`, `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md` | `user-story.md` line 82; AC-36 | F3. The criterion in `user-story.md` still says that a target that cannot be derived is denied while a run is active. AC-36 says that the code is not returned once four gates are approved; with an unreadable profile it still is. | Add the exception to line 82. Add to AC-36 that an unreadable or malformed profile keeps the denial. | #1327 is `full-feature`, so both files are criteria sources and now disagree. The code is stricter than AC-36, and the specification of #1386 and the policy help state it correctly. The change of `user-story.md` needs the same confirmation scope as AC-36. | Reading; `AC-3 refuses <Form> when <StateCase>` |
| Info | Both entry files | `Test-UxWriteBoundaryEntryStoreNamed` | F4. The accepted cost covers also a text that only mentions the folder name, for example `grep .drm-harness docs/a.md > "$OUT"` or a commit message beside `> "$LOG"`, with no run too. The texts describe only a text that reads the store. | Consider the wording "names" in place of "reads". | The behavior follows the decision. Ordinary forms, such as `2>/dev/null` and a heredoc commit message, are not refused. | Policy audit, Appendix B |
| Info | Both entry files | `Invoke-UxWriteBoundaryDecision`, derivation of `$storeRoot` | F5. When the store root cannot be derived (an empty profile path, or a store inside the session root), the name rule gives false, and with four gates approved a hidden target in the store is admitted. | No change needed; consider one sentence in the help. | The specification states that an empty root gives false. A literal store path has had the same gap since #1327. | Reading |
| Info | `ux-write-boundary-command*.ps1` | help text | F6. The help says that such an operand is denied while a run is active, without the exception. | #1385 corrects it. | The files belong to #1385, and the plan holds the note. | Reading |

No covered file has 700 or more logical lines.

---

## Implementation Audit

### Codex recorder

- `ux-state.json` is first in the list and the last match wins, so a receipt in an orchestrator file keeps precedence. Matching by agent, model, effort, and profile is unchanged.
- The record of the other Codex hooks lists 36 files. The residual for an old `ux-state.json` is stated.

### Gate condition

- `EveryGateApproved` is true only for exactly four gates with the recorded status `approved`, and only after the state document passed its checks. A `stale` or `reopened` gate restores the refusal, also when `PermittedScope` is `production`.
- The policy tests the store class and the missing run first. The exception needs the state `active` and a readable profile.
- A hidden target in a sibling worktree is judged by the session worktree. This limit is documented.

### Store rule

- Quotes, continuations, both readings of a backslash, and a name after a variable are handled. Near misses are not refused.
- The pattern escapes the folder name. No process is started.
- The working directory is not considered (F1).

### AC-36 of #1327

- The criterion, the reason-code table, the Bash tool paragraph, rule Q, and the enforcement summary carry the exception. They agree with the code, the help, and the user guide on the gate condition. The differences are F1 and F3.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Fail-before evidence | Recorded for P1-T1, P1-T2, and the correction of P1-T4 |
| State matrix | Each gate in four statuses, unknown status, three state failures, two profile failures |
| Runtime parity | One function text, proved by a test; the probes gave equal results on both runtimes |
| Changed tests | Only the fixture scope changed; the codes are the same |
| Joint test of AC-6 | The real gates and the real adapter read one path; epic rows assert `target-unresolvable` |
| Missing input | Working directory in the store (F1); each fixture envelope uses the worktree root |
| Hygiene | No temporary file, sleep, or process start |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Receipt store with four gates approved | Refused for each text that names it; admitted for the forms of F1 and F2 |
| Attestation | No receipt is accepted without the existing comparison |
| Gate files, matchers, permissions | Unchanged |
| Secrets and personal data | None in the diff; no absolute home path |

---

## Research Log

- Read in full: the Claude entry file, the policy file, the changed parts of the Codex entry file and the recorder, the gate-state library, the new tests except the Codex twin of ApprovedGates, and all text changes.
- Ran: the generator check, the evidence-location validator, and the in-memory probes.
- Parsed: the coverage and JUnit files of the final Pester run and the Python totals.
- Not run: any test suite, a live Codex or Penpot session, and any Windows host. No approval receipt was read.

---

## Verdict

**Not ready.** Blocking findings: 1 (F1). Non-blocking findings: F2 and F3 (Minor), F4 to F6 (Info).
