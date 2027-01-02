# Code Review: UX review corrections (Issue #1386)

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1386-ux-review-corrections`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `6d4355ccad512488bfb8745d783ce4eb06350b5b`)
**Head Branch:** `bug/ux-review-corrections-1386` at `5c8864b7c5630b76feba76a1de7b6fa3bb082a24`
**Review Type:** Review after remediation cycle 1, over the whole branch diff

---

## Executive Summary

Review-Verdict: PASS

The blocking finding F1 of the first review is closed on both runtimes. One pure function compares the working directory with the parent folder of the store, and the existing condition adds the store target when it is true. An in-memory comparison with the merge base and with the first reviewed head found no regression: the correction changes results only for working directories in that folder, and each change is a refusal of a hidden target.

No blocking finding remains. F2 and F4 of the first review are closed by text. F3 stays open because its edit needs a confirmation that this run does not have.

**PR readiness recommendation:** Go, for the merge into the integration branch.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md`, `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md` | `user-story.md` line 82; AC-36 | F3, open from the first review. Line 82 says that a target that cannot be derived is denied while a run is active, without the exception. AC-36 says that the code is not returned once four gates are approved, but an unreadable or malformed profile keeps the denial. Remediability: human_decision_required. Finding-Scope: contained. | The epic parent asks the repository owner to confirm both wording changes, or accepts the recorded difference. | Not blocking: no criterion of #1386 requires these two texts, AC-5 covers the parts of AC-36 that were confirmed, and the code is stricter than AC-36. The specification, the help, and the guide state the exception. #1327 is `full-feature`, so its two criteria sources disagree until this is decided. | `open-items-1327.2027-01-02T14-32.md`; reading |
| Info | Both entry files | `Invoke-UxWriteBoundaryDecision`, derivation of `$storeRoot` | F5, open from the first review. When the store root cannot be derived (an empty profile path, or a store inside the session root), both store rules give false. Remediability: autonomous. Finding-Scope: contained. | No change needed. | The specification states that an empty root gives false. A literal store path has had the same gap since #1327. | Reading |
| Info | `ux-write-boundary-command*.ps1` | help text | F6, open from the first review. The help says that such an operand is denied while a run is active, without the exception. Remediability: external_dependency. Finding-Scope: contained. | #1385 corrects it. | The files belong to #1385, and the plan holds the note. | Reading |
| Info | Both entry files | `Test-UxWriteBoundaryEntryStoreCwd` | F7. The working directory is compared as text. A symbolic link to the store, or a drive letter in another letter case on Windows, is not recognized. Remediability: autonomous. Finding-Scope: contained. | No change needed now. Consider one rule for letter case for all comparisons of the boundary in a later issue. | The help, the guide, and the specification state the textual comparison. The comparison of literal store paths has had the same property since #1327. | Policy audit, Appendix B; reading |

No covered file has 700 or more logical lines.

### Findings of the first review

| Finding | State |
|---|---|
| F1 (Blocking) | Closed on Claude and on Codex |
| F2 (Minor) | Closed: the limits name a folder name that is formed only in part |
| F3 (Minor) | Open, not blocking |
| F4 (Info) | Closed: the accepted cost names every text with a hidden target that names the folder |
| F5, F6 (Info) | Open, no action in this issue |

---

## Implementation Audit

### Working-directory rule (cycle 1)

- `Test-UxWriteBoundaryEntryStoreCwd` has one function text in both entry files. It resolves both paths with the existing text function, takes the parent folder from the store root, and compares whole segments.
- It runs only when a hidden target exists and no other store target was found. A literal operand and a text that only reads keep their results.
- The fallback for a missing or blank working directory is the session root, as before.
- The policy file, the reason codes, and the reader files are unchanged in the cycle.
- With no run, a hidden target from such a directory is now refused. The merge base gave no output there. The specification and the guide state this cost.

### Codex recorder

- `ux-state.json` is first in the list and the last match wins, so a receipt in an orchestrator file keeps precedence. Matching by agent, model, effort, and profile is unchanged.

### Gate condition

- `EveryGateApproved` is true only for exactly four gates with the recorded status `approved`, and only after the state document passed its checks. A `stale` or `reopened` gate, or an unknown status, restores the refusal.
- The policy tests the store class and the missing run first. The exception needs the state `active` and a readable profile.

### AC-36 of #1327

- The criterion and its four dependent statements agree with the code, the help, and the guide on the gate condition. The store sentence holds within the limits that it refers to. F3 is the remaining difference.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Fail-before evidence | Recorded for cycle 1: 151 failures, exactly the planned cases |
| State matrix | The nine forms of F1 in three states, and one form in every other state |
| Near misses | A similar name, an equal name elsewhere, `..` out of the folder, the user profile, and a missing value |
| Runtime parity | Equal function text proved by a test; the probes gave equal results on both runtimes |
| Changed tests | Only fixture helper parameters changed in the cycle; no row was removed or changed |
| Hygiene | No temporary file, sleep, or process start |

One test of the cycle first passed with the function absent, because two empty texts are equal. The executor found this, added an assertion, and recorded it.

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Receipt store with four gates approved | Refused for each text that names it, and for each hidden target from its parent folder or below |
| Remaining ways to reach the store | The stated limits, and the recognized forms that the boundary does not cover, such as `xargs` and inline programs |
| Attestation | No receipt is accepted without the existing comparison |
| Gate files, matchers, permissions | Unchanged |
| Secrets and personal data | None in the diff; no absolute home path |

---

## Research Log

- Read: the Claude entry file, the comparison of the Codex entry file with it, the changes of the policy file and the recorder, all changes of cycle 1, and all text changes of the branch.
- Ran: the generator check, the evidence-location validator, the inventory check, and the in-memory probes.
- Parsed: the coverage and JUnit files of the final Pester run.
- Relied on the first review for the unchanged tests of AC-1 and AC-6, with the results of the final JUnit file.
- Not run: any test suite, a live Codex or Penpot session, and any Windows host. No approval receipt was read.

---

## Verdict

**Ready.** Blocking findings: 0. Other findings: F3 (Minor), and F5, F6, and F7 (Info).
