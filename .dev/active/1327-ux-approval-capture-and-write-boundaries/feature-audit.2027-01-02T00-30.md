# Feature Audit: UX approval capture and write boundaries (#1327)

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1327-ux-approval-capture-and-write-boundaries`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-approval-capture-and-write-boundaries-1327`
**Work Mode:** `full-feature`
**Audit Type:** Acceptance review after remediation cycle 3 (fourth review)

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration`
- **Head branch/commit:** `feature/ux-approval-capture-and-write-boundaries-1327` (commit `4aebeeedf756353c4119506ebc44b82103353459`)
- **Merge base:** `1c48c57cfc8e101fca5e691191dcd9f12c937a2f`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2027-01-02 00:22 UTC for this head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` against the merge base
  - Feature evidence: `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/`, including the five confirmation records `qa-gates/confirmation-*` with the stamps `2027-01-01T23-49` to `2027-01-02T00-17`, the gate record `qa-gates/phase-gate.P2.2027-01-01T23-44.md`, the probe table `other/probe-table.2027-01-01T23-28.md`, and the recheck `other/appendix-b-recheck.2027-01-01T23-28.md`
  - Additional evidence: `artifacts/pester/pester-junit.xml` and `artifacts/pester/powershell-coverage.xml` of the confirmation pass, and the 269 parser probes in Appendix B of `policy-audit.2027-01-02T00-30.md`
- **Requirements source:** `spec.md` (AC-01 to AC-86) and `user-story.md` (23 criteria)
- **Work mode resolution note:** `issue.md` carries the explicit marker `- Work Mode: full-feature`.
- **Scope note:** the audit covers the full branch diff. This fast-mode epic child has no pull request and no child CI run, so criteria that require integration CI stay open.
- **Method note:** outside the feature folder, cycle 3 changed the parser file, the new scan file, the entry hook (each in four locations), both `core.json` manifests, the four brief copies, and nine test files. For every criterion whose production files and suites are unchanged, the evaluation of `feature-audit.2027-01-01T21-39.md` is carried forward after that comparison, and the full confirmation pass reports 0 failures. AC-35, AC-36, AC-38, AC-40, AC-41, AC-47, AC-49, AC-50 to AC-52, AC-56, AC-57, and the matching user-story criteria were evaluated again.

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
| AC-25 to AC-34 | PASS | `enforce-ux-write-boundary.Tests.ps1` and `.Targets.Tests.ps1` on both runtimes, 0 failures in the confirmation pass; the entry hooks changed in the dot-source line and the parser call only | |
| AC-35 | PARTIAL | Every modelled command in the 72 wrapper positions of the probe table is read on a governed and an ungoverned path (2448 rows per copy, 0 differing), and the forms of F13, F14, and F12 are corrected (probes). Three forms of ordinary command text return no record: a later command after a quoted substitution that holds `case` as an argument (F16, a regression of cycle 3), a substitution inside a parameter expansion in a quoted span (F17), and a call that holds an ANSI-C string with an escaped apostrophe (F18) | Findings F16 to F18 of `code-review.2027-01-02T00-30.md`; probes in `policy-audit.2027-01-02T00-30.md` Appendix B. The negative half of the criterion holds: an ungoverned path, `sed` without `-i`, and read-only commands give no denial in the probes and in the targets suites |
| AC-36 | PASS | `AC-36 denies <Kind>` on both runtimes with the rows of the cycle (`>&` before a substitution, a relative operand after a `cd` inside a quoted substitution, `rm` on the line after an arithmetic shift); probes | The criterion concerns unresolvable operands of a command that the parser reads; F16 to F18 are recorded under AC-35 |
| AC-37 | PASS | Carried forward; files unchanged | |
| AC-38 | PASS | `AC-38` rows of both targets suites, including `Bash with rm in a quoted substitution, with no run`; probe `echo "$(rm -rf ~/.drm-harness/ux-approval)"` returns the target | Holds for the tools and the forms the parser reads. `x="$(echo case)"; rm -rf ~/.drm-harness/ux-approval` returns no record at this head and returned the target before the cycle; following the convention of the earlier reviews, the unread forms are recorded under AC-35 (F16, F17) |
| AC-39 | PASS | Carried forward; `denies with exactly <Code>` rows unchanged | |
| AC-40 | PASS | Stated row `a package script in a quoted substitution` (one uncovered record, no target); entry rows unchanged | |
| AC-41 | PASS | One SHA-256 for the four copies of the policy file, the parser file, and the scan file (this review); `ux-write-boundary.Parity.Tests.ps1`, 97 tests, 0 failures | |
| AC-42 to AC-46, AC-48 | PASS | Carried forward; files unchanged | |
| AC-47 | PASS | Each `core.json` lists the scan file; `lists <Path> in <Manifest>` rows and the manifest closure tests passed | |
| AC-49 | PASS | The four brief copies have one hash and name the scan file; generator check with no drift in `qa-gates/confirmation-static.2027-01-01T23-49.md` | |
| AC-50 to AC-52 | PASS | `ux-approve-skill-contract.Tests.ps1` reads the help block of the scan file as well (299 tests, 0 failures) | The forms of F16 to F18 are outside the listed statements; see AC-35 |
| AC-53 | PASS | Carried forward: `evidence/other/contract-verification.2027-01-01T10-21.md` | |
| AC-54, AC-55 | PASS | The new cases are command texts passed to pure functions, with `fixture` names | |
| AC-56 | PASS | Every new production file is at or above 85% line coverage in the coverage file of the confirmation pass (scan twins 148 of 148; lowest of the branch 86.08%) | |
| AC-57 | PASS | Logical line counts in this review: largest covered file 588, parser file 493, its suite 493, scan file 369 | |
| AC-58 | PASS | Format and analyzer clean over 1267 files and over the 13 cycle files by path | |
| AC-59 to AC-62 | UNVERIFIED | Pending integration CI | No CI run exists for this head |
| AC-63 to AC-66 | PASS | Carried forward; files unchanged | |
| AC-67 to AC-76 | PASS | Carried forward; files unchanged | |
| AC-77 to AC-83 | PASS | Carried forward; files unchanged in cycle 3 | |
| AC-84 to AC-86 | PASS | Carried forward; the boundary entry suites passed in the confirmation pass | |

### user-story.md

| Criterion | Status | Evidence | Notes |
|---|---|---|---|
| US-1 to US-5 (capture on Claude and Codex, non-matching text, no block, no active run) | PASS | As AC-01 to AC-14 | |
| US-6, US-7 (lookup statuses, no receipt from assertion) | PASS | As AC-16 to AC-24 | |
| US-8, US-9 (lookup by hash, computed hash and expiry) | PASS | As AC-67 to AC-76 | |
| US-10, US-11 (`.dev/ux/` classification and its limits) | PASS | As AC-77 to AC-83 | |
| US-12, US-13 (gate rules, mixed call) | PASS | As AC-25 to AC-27 | |
| US-14 (covered tools; Bash write commands with a visible target) | PARTIAL | As AC-35 | F16 to F18: a Bash write command with a visible literal target is not covered in three forms |
| US-15 to US-17 (receipt store denial, inert with no run, unreadable state) | PASS | As AC-29, AC-30, AC-38 | US-15 holds for the forms the parser reads; the unread forms are recorded under US-14 |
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

- The forms of F13 that the third review listed, F14, and F12 are corrected.
- One requirement is still partially met in both sources: the Bash coverage of AC-35 and US-14, now through findings F16 (a regression of cycle 3), F17, and F18.
- Five criteria depend on integration CI and cannot be verified before the merge into the integration branch.
- The live-session checks of DD-13 are unverified and are not acceptance criteria.
- Recommendation: remediation required before the merge.

---

## Acceptance Criteria Check-off

- No criterion was newly checked off. Every criterion evaluated as PASS was already checked.
- Two check-offs that the executor restored in cycle 3 (commit `7b565d8f7`) were reverted by this review, with no text change, because the criteria are PARTIAL: `AC-35` in `spec.md` (line 827), and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `user-story.md` (line 82, US-14). The two edits are in the working tree of the item worktree and are not committed by this review.
- AC-59 to AC-62 and US-23 stay unchecked as pending integration CI.

### Acceptance Criteria Status

- Source: `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`, `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md`
- Total AC items: 109 (86 and 23)
- Checked off (delivered): 102 (81 and 21)
- Remaining (unchecked): 7 (5 and 2)
- Items remaining: AC-35 (PARTIAL, F16 to F18); AC-59, AC-60, AC-61, AC-62 (pending integration CI); US-14 (PARTIAL, F16 to F18); US-23 (pending integration CI)
- Other checkbox sections: `## Definition of Done` and `## Seeded Test Conditions (from potential)` of `spec.md` hold unchecked lines that are not acceptance criteria and were not changed.
