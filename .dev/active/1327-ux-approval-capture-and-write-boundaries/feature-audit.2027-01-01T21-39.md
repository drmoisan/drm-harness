# Feature Audit: UX approval capture and write boundaries (#1327)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1327-ux-approval-capture-and-write-boundaries`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-approval-capture-and-write-boundaries-1327`
**Work Mode:** `full-feature`
**Audit Type:** Acceptance review after remediation cycle 2 (third review)

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration`
- **Head branch/commit:** `feature/ux-approval-capture-and-write-boundaries-1327` (commit `b1a4652fa032ae81b19752e8589db5599ce4c26b`)
- **Merge base:** `1c48c57cfc8e101fca5e691191dcd9f12c937a2f`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2027-01-01 21:29 UTC for this head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` against the merge base
  - Feature evidence: `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/`, including the five confirmation records `qa-gates/confirmation-*.2027-01-01T21-26.md` and the criteria record `qa-gates/ac-status.2027-01-01T20-45.md`
  - Additional evidence: `artifacts/pester/pester-junit.xml` and `artifacts/pester/powershell-coverage.xml` of the confirmation pass, and the parser probes in Appendix B of `policy-audit.2027-01-01T21-39.md`
- **Requirements source:** `spec.md` (AC-01 to AC-86) and `user-story.md` (23 criteria)
- **Work mode resolution note:** `issue.md` carries the explicit marker `- Work Mode: full-feature`.
- **Scope note:** the audit covers the full branch diff. This fast-mode epic child has no pull request and no child CI run, so criteria that require integration CI stay open.
- **Method note:** outside the feature folder, the head differs from the second-review head `7a58c709d` in the parser file, its three copies, three suites, the two Codex gate copies (comment lines only), and nine files that the merge of the integration branch changed. For every criterion whose production files and suites are unchanged, the evaluation of `feature-audit.2027-01-01T19-09.md` is carried forward after that comparison, and the full confirmation pass on the merged tree reports 0 failures. AC-35, AC-36, AC-38, AC-40, AC-41, AC-46, AC-48, AC-56, AC-57, AC-81 and the matching user-story criteria were evaluated again.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md` — 86 criteria
- `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md` — 23 criteria

The criteria are listed by identifier with an abbreviated label. The source files hold the full text. This review changed no criterion text.

### From spec.md

| Group | Identifiers | Subject |
|---|---|---|
| Approval capture and fixed form | AC-01 to AC-15 | Receipt written per runtime, parser rules, prompt hash, store location, hook outcome, unchanged epic hook |
| Lookup | AC-16 to AC-24 | `Found`, `Missing`, `Expired`, `UnrelatedScope`, `Malformed`, `Replayed`, ordering, read-only seams, no receipt by value |
| Write boundary | AC-25 to AC-41 | Gate rules per path class, mixed calls, inert with no run, state errors, tool path fields, `apply_patch`, Bash commands, receipt store, uncovered forms, twin parity |
| Skill, registration, distribution | AC-42 to AC-49 | Skill copies, registrations, dispatch registry, parity matrix, manifests, virtual directory, brief |
| Documentation and limits | AC-50 to AC-52 | Limit statements, uncovered list, Option B statement |
| Upstream contracts, fixtures, quality gates | AC-53 to AC-62 | Contract verification, fixture labeling, seams, coverage, size, conventions, four integration-CI criteria |
| Model invocation denial | AC-63 to AC-66 | `Skill` deny rules, registration, handler-side check |
| Lookup by hash | AC-67 to AC-76 | Field mapping, hash, effective expiry, null cases, seam use, upstream seam, repository key, unchanged store |
| `.dev/ux/` record classification | AC-77 to AC-83 | Exempt forms, negative rows, gate decisions, staging, parity, help text, references |
| Accessors and path matching | AC-84 to AC-86 | State accessor and existence seam in both hooks, path-match table |

### From user-story.md

US-1 to US-23 name the 23 checkbox lines of `## Acceptance Criteria` in file order (lines 69 to 91 of `user-story.md`).

---

## Acceptance Criteria Evaluation

### spec.md

| Criterion | Status | Evidence | Notes |
|---|---|---|---|
| AC-01 to AC-15 | PASS | Carried forward: capture suites and `UxApprovalReceipt.Tests.ps1`, 0 failures in the confirmation pass; files unchanged | |
| AC-16 to AC-24 | PASS | Carried forward: `UxApprovalReceipt.Lookup.Tests.ps1`; files unchanged | |
| AC-25 to AC-34 | PASS | `enforce-ux-write-boundary.Tests.ps1` and `.Targets.Tests.ps1` on both runtimes, 0 failures in the confirmation pass; policy suite unchanged | |
| AC-35 | PARTIAL | Every modelled command at the start of a segment, behind a prefix word, after a reserved word, after a leading redirection, in a group, a subshell, a function body, a `case` branch, and an unquoted substitution is denied on a governed path, and the operator forms of F10 are read (`ux-write-boundary-command.Tests.ps1`, 282 tests; AC-35 rows of both entry suites; probes). A modelled command inside a double-quoted command substitution is not seen | Finding F13 of `code-review.2027-01-01T21-39.md`; probes in `policy-audit.2027-01-01T21-39.md` Appendix B, table `Form of F13`. The parts that findings F9 and F10 named are met |
| AC-36 | PASS | `AC-36 denies <Kind>` on both runtimes with the rows of the cycle; probes for a variable, a substitution, a glob, a brace, `cd` before a relative operand, and a directory option | The criterion concerns unresolvable operands of a command that the parser reads; F13 is recorded under AC-35. `>&$(cmd)` gives a wrong target (F14, Minor): the operator is outside the set that DD-8 names |
| AC-37 to AC-41 | PASS | Same suites; `AC-38` rows of the cycle for the receipt store; `ux-write-boundary.Parity.Tests.ps1` (89 tests); the four parser copies have one hash and 479 lines in this review | AC-38 holds for the tools and the forms the parser reads; the form of F13 is recorded under AC-35 |
| AC-42 to AC-49 | PASS | Carried forward; both `core.json` files keep this branch's entries after the merge and hold no duplicate path; the four brief copies have one hash; generator check with no drift in `qa-gates/confirmation-static.2027-01-01T21-26.md` | |
| AC-50 to AC-52 | PASS | Carried forward; the help-block sections that the contract suite reads are unchanged | The form of F13 is outside the listed statements; see AC-35 |
| AC-53 | PASS | Carried forward: `evidence/other/contract-verification.2027-01-01T10-21.md` | |
| AC-54, AC-55 | PASS | Carried forward; the rows that the cycle added are command texts passed to pure functions | |
| AC-56 | PASS | Every new production file is at or above 85% line coverage in the coverage file of the confirmation pass (lowest 86.08%; parser twins 226 of 226) | |
| AC-57 | PASS | Logical line counts in this review: largest covered file 588, parser file 479, its suite 492, Codex gate 500 | |
| AC-58 | PASS | Carried forward; format and analyzer clean over 1264 files in the confirmation pass | |
| AC-59 to AC-62 | UNVERIFIED | Pending integration CI | No CI run exists for this head |
| AC-63 to AC-66 | PASS | Carried forward: `enforce-ux-approve-typed-invocation.Tests.ps1`; files unchanged | |
| AC-67 to AC-76 | PASS | Carried forward: `UxApprovalReceipt.ByHash.Tests.ps1`, `.Seam.Tests.ps1`; files unchanged | |
| AC-77 to AC-83 | PASS | Carried forward: gate-helper suites; the gate parity suites (60 and 165 tests) passed on the merged tree; the Codex gate copies differ from the second-review head only in comment lines and integration-side changes | |
| AC-84 to AC-86 | PASS | Carried forward; the boundary entry suites passed in the confirmation pass | |

### user-story.md

| Criterion | Status | Evidence | Notes |
|---|---|---|---|
| US-1 to US-5 (capture on Claude and Codex, non-matching text, no block, no active run) | PASS | As AC-01 to AC-14 | |
| US-6, US-7 (lookup statuses, no receipt from assertion) | PASS | As AC-16 to AC-24 | |
| US-8, US-9 (lookup by hash, computed hash and expiry) | PASS | As AC-67 to AC-76 | |
| US-10, US-11 (`.dev/ux/` classification and its limits) | PASS | As AC-77 to AC-83 | |
| US-12, US-13 (gate rules, mixed call) | PASS | As AC-25 to AC-27 | |
| US-14 (covered tools; Bash write commands with a visible target) | PARTIAL | As AC-35 | F13: a Bash write command with a visible literal target inside a double-quoted command substitution is not covered |
| US-15 to US-17 (receipt store denial, inert with no run, unreadable state) | PASS | As AC-29, AC-30, AC-38 | US-15 holds for the tools and the forms the parser reads; the form of F13 is recorded under US-14 |
| US-18 (uncovered paths documented) | PASS | As AC-51 | |
| US-19 (skill and distribution) | PASS | As AC-42 to AC-48 | |
| US-20 (limit statements) | PASS | As AC-50 | |
| US-21 (fixtures, no file) | PASS | As AC-54, AC-55 | |
| US-22 (coverage and size) | PASS | As AC-56, AC-57 | |
| US-23 (CI suites) | UNVERIFIED | Pending integration CI | |

---

## Summary

| Source | Total | PASS | PARTIAL | FAIL | UNVERIFIED |
|---|---|---|---|---|---|
| `spec.md` | 86 | 81 | 1 | 0 | 4 |
| `user-story.md` | 23 | 21 | 1 | 0 | 1 |

- Findings F9 and F10 of the second review are closed.
- One requirement is still partially met in both sources: the Bash coverage of AC-35 and US-14, now through finding F13.
- Five criteria depend on integration CI and cannot be verified before the merge into the integration branch.
- The live-session checks of DD-13 are unverified and are not acceptance criteria.
- Recommendation: remediation required before the merge.

---

## Acceptance Criteria Check-off

- No criterion was newly checked off. Every criterion evaluated as PASS was already checked.
- Two check-offs that the executor restored after cycle 2 were reverted by this review, with no text change, because the criteria are PARTIAL: `AC-35` in `spec.md`, and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `user-story.md` (US-14). The next remediation cycle checks them again after F13 is closed. The two edits are in the working tree of the item worktree and are not committed by this review.
- AC-59 to AC-62 and US-23 stay unchecked as pending integration CI.

### Acceptance Criteria Status

- Source: `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`, `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md`
- Total AC items: 109 (86 and 23)
- Checked off (delivered): 102 (81 and 21)
- Remaining (unchecked): 7 (5 and 2)
- Items remaining: AC-35 (PARTIAL, F13); AC-59, AC-60, AC-61, AC-62 (pending integration CI); US-14 (PARTIAL, F13); US-23 (pending integration CI)
- Other checkbox sections: `## Definition of Done` and `## Seeded Test Conditions (from potential)` of `spec.md` hold unchecked lines that are not acceptance criteria and were not changed.
