# Feature Audit: UX approval capture and write boundaries (#1327)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1327-ux-approval-capture-and-write-boundaries`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-approval-capture-and-write-boundaries-1327`
**Work Mode:** `full-feature`
**Audit Type:** Acceptance review after remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration`
- **Head branch/commit:** `feature/ux-approval-capture-and-write-boundaries-1327` (commit `7a58c709d14858ceedfae24dfad1ea4f89e6ab50`)
- **Merge base:** `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2027-01-01 19:08 UTC for this head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` against the merge base
  - Feature evidence: `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/`, including the remediation gate `qa-gates/phase-gate.P1.2027-01-01T19-04.md` and the criteria record `qa-gates/ac-status.2027-01-01T19-05.md`
  - Additional evidence: `artifacts/pester/pester-junit.xml` and `artifacts/pester/powershell-coverage.xml` of the remediation gate, and the parser probes in Appendix B of `policy-audit.2027-01-01T19-09.md`
- **Requirements source:** `spec.md` (AC-01 to AC-86) and `user-story.md` (23 criteria)
- **Work mode resolution note:** `issue.md` carries the explicit marker `- Work Mode: full-feature`.
- **Scope note:** the audit covers the full branch diff. This fast-mode epic child has no pull request and no child CI run, so criteria that require integration CI stay open.
- **Method note:** outside the feature folder, the head differs from the first-review head `81b658230` in the parser file, its three copies, and three suites. For every criterion whose production files and suites are unchanged, the evaluation of `feature-audit.2027-01-01T18-12.md` is carried forward after that comparison. AC-35, AC-36, AC-38, AC-40, AC-41 and the matching user-story criteria were evaluated again from the gate run, the current parser file, and the probes.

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
| AC-01 to AC-15 | PASS | Carried forward: capture suites and `UxApprovalReceipt.Tests.ps1`, 0 failures in the final pass; files unchanged | |
| AC-16 to AC-24 | PASS | Carried forward: `UxApprovalReceipt.Lookup.Tests.ps1`; files unchanged | |
| AC-25 to AC-34 | PASS | `enforce-ux-write-boundary.Tests.ps1` and `.Targets.Tests.ps1` on both runtimes (235 tests in the gate run, 0 failures); policy suite unchanged | |
| AC-35 | PARTIAL | The spaced and attached forms of `>` and `>>` and every modelled command at the start of a segment or behind a prefix word are denied and tested (`ux-write-boundary-command.Tests.ps1`, 220 tests; AC-35 rows of both entry suites). A modelled command after a shell reserved word or a leading redirection is not seen, an operand with an attached input operator is read with a wrong path, and `>&` with a file name is skipped | Findings F9 and F10 of `code-review.2027-01-01T19-09.md`; probes in `policy-audit.2027-01-01T19-09.md` Appendix B. The parts that findings F1 and F2 of the first review named are met |
| AC-36 | PASS | `AC-36 denies <Kind>` on both runtimes with the three rows of the cycle; parser rows for a variable, a glob, an absent operand, a directory option, and an unmodelled prefix option | The criterion concerns unresolvable operands of a command that the parser reads; F9 and F10 are recorded under AC-35 |
| AC-37 to AC-41 | PASS | Same suites; `AC-38 denies Bash with an attached redirection under the fixture store with no run`; `ux-write-boundary.Parity.Tests.ps1` (89 tests); the four parser copies have one hash in this review | AC-38 holds for the tools and the forms the parser reads; the forms of F9 and F10 are recorded under AC-35 |
| AC-42 to AC-49 | PASS | Carried forward; `ux-approve-skill-contract.Tests.ps1` (259 tests) and `PreToolUseDispatch.Parity.Tests.ps1` (101 tests) passed again in the gate run; generator check with no drift in this review | |
| AC-50 to AC-52 | PASS | Carried forward; the help-block sections that the contract suite reads are unchanged | The forms of F9 and F10 are outside the listed statements; see AC-35 |
| AC-53 | PASS | Carried forward: `evidence/other/contract-verification.2027-01-01T10-21.md` | |
| AC-54, AC-55 | PASS | Carried forward; the lines that the cycle added to the tests hold no file, clock, or environment access | |
| AC-56 | PASS | Parser twins 195 of 195 lines in the gate coverage file; the other new files 86.08% to 100.00% in the final pass | |
| AC-57 | PASS | Logical line counts in this review: largest covered file 588, parser file 415, its suite 453 | |
| AC-58 | PASS | Carried forward; analyzer and formatter clean on the changed files in this review | |
| AC-59 to AC-62 | UNVERIFIED | Pending integration CI | No CI run exists for this head |
| AC-63 to AC-66 | PASS | Carried forward: `enforce-ux-approve-typed-invocation.Tests.ps1`; files unchanged | |
| AC-67 to AC-76 | PASS | Carried forward: `UxApprovalReceipt.ByHash.Tests.ps1`, `.Seam.Tests.ps1`; files unchanged | |
| AC-77 to AC-83 | PASS | Carried forward: gate-helper suites; files unchanged | |
| AC-84 to AC-86 | PASS | Carried forward; the boundary entry suites passed again in the gate run | |

### user-story.md

| Criterion | Status | Evidence | Notes |
|---|---|---|---|
| US-1 to US-5 (capture on Claude and Codex, non-matching text, no block, no active run) | PASS | As AC-01 to AC-14 | |
| US-6, US-7 (lookup statuses, no receipt from assertion) | PASS | As AC-16 to AC-24 | |
| US-8, US-9 (lookup by hash, computed hash and expiry) | PASS | As AC-67 to AC-76 | |
| US-10, US-11 (`.dev/ux/` classification and its limits) | PASS | As AC-77 to AC-83 | |
| US-12, US-13 (gate rules, mixed call) | PASS | As AC-25 to AC-27 | |
| US-14 (covered tools; Bash write commands with a visible target) | PARTIAL | As AC-35 | F9 and F10: Bash write forms with a visible literal target are not covered |
| US-15 to US-17 (receipt store denial, inert with no run, unreadable state) | PASS | As AC-29, AC-30, AC-38 | US-15 holds for the tools and the forms the parser reads; the forms of F9 and F10 are recorded under US-14 |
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

- Findings F1 and F2 of the first review are closed.
- One requirement is still partially met in both sources: the Bash coverage of AC-35 and US-14, now through findings F9 and F10.
- Five criteria depend on integration CI and cannot be verified before the merge into the integration branch.
- The live-session checks of DD-13 are unverified and are not acceptance criteria.
- Recommendation: remediation required before the merge.

---

## Acceptance Criteria Check-off

- No criterion was newly checked off.
- Two check-offs that the executor restored after cycle 1 were reverted by this review, with no text change, because the criteria are PARTIAL: `AC-35` in `spec.md`, and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `user-story.md` (US-14). The next remediation cycle checks them again after F9 and F10 are closed. The two edits are in the working tree of the item worktree and are not committed by this review.
- AC-59 to AC-62 and US-23 stay unchecked as pending integration CI.

### Acceptance Criteria Status

- Source: `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`, `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md`
- Total AC items: 109 (86 and 23)
- Checked off (delivered): 102 (81 and 21)
- Remaining (unchecked): 7 (5 and 2)
- Items remaining: AC-35 (PARTIAL, F9 and F10); AC-59, AC-60, AC-61, AC-62 (pending integration CI); US-14 (PARTIAL, F9 and F10); US-23 (pending integration CI)
- Other checkbox sections: `## Definition of Done` and `## Seeded Test Conditions (from potential)` of `spec.md` hold ten unchecked lines that are not acceptance criteria and were not changed.
