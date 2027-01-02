# Feature Audit: UX approval capture and write boundaries (#1327)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1327-ux-approval-capture-and-write-boundaries`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-approval-capture-and-write-boundaries-1327`
**Work Mode:** `full-feature`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `origin/epic/ux-gated-workflow-integration`
- **Head branch/commit:** `feature/ux-approval-capture-and-write-boundaries-1327` (commit `81b658230ae228e873775acba156303636e1dd5c`)
- **Merge base:** `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2027-01-01 18:11 UTC for this head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` against the merge base
  - Feature evidence: `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/`
  - Additional evidence: the final-pass `artifacts/pester/pester-junit.xml` and coverage files, and the parser probes in Appendix B of `policy-audit.2027-01-01T18-12.md`
- **Requirements source:** `spec.md` (AC-01 to AC-86) and `user-story.md` (23 criteria)
- **Work mode resolution note:** `issue.md` carries the explicit marker `- Work Mode: full-feature`.
- **Scope note:** the audit covers the full branch diff. This fast-mode epic child has no pull request and no child CI run, so criteria that require integration CI stay open.
- **Method note:** a criterion is evaluated as PASS when its named tests exist in the test sources, the suites that hold them passed in the final-pass JUnit file with 0 failures, and the production code read in the code review agrees with the criterion. Test bodies were read for a sample of criteria (AC-18, AC-27, AC-39, AC-72 to AC-74), not for every criterion.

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
| AC-01 to AC-15 | PASS | `record-ux-approval.Tests.ps1` and `record-ux-approval.StateAndWorktree.Tests.ps1` (Claude 60 tests, Codex 58 tests), `UxApprovalReceipt.Tests.ps1` (83 tests); 0 failures. AC-15: empty diff for the epic hook, the authority store, and their suite | Code read: parser, builder, store assertion, create-new writer |
| AC-16 to AC-24 | PASS | `UxApprovalReceipt.Lookup.Tests.ps1` (74 tests), 0 failures | AC-18 test body read: boundary at the instant and one tick earlier |
| AC-25 to AC-34 | PASS | `enforce-ux-write-boundary.Tests.ps1` and `.Targets.Tests.ps1` on both runtimes (209 tests), `ux-write-boundary-policy.Tests.ps1` (116 tests); 0 failures | AC-27 test body read |
| AC-35 | PARTIAL | The spaced forms of every modelled command are denied and tested (`ux-write-boundary-command.Tests.ps1`, 106 tests). The attached redirection form and a modelled command after a prefix word with an option are not denied | Findings F1 and F2 of `code-review.2027-01-01T18-12.md`; probes in `policy-audit.2027-01-01T18-12.md` Appendix B |
| AC-36 to AC-41 | PASS | Same suites as AC-25; `ux-write-boundary.Parity.Tests.ps1` (89 tests); twin files byte-equal in this review | AC-39 test body read |
| AC-42 to AC-49 | PASS | `ux-approve-skill-contract.Tests.ps1` (259 tests), `ux-hooks.Registration.Tests.ps1` (21 tests), `PreToolUseDispatch.Parity.Tests.ps1` (101 tests); generator check with no drift in this review; registration files equal their bundle copies | Codex dispatcher timeout 750 |
| AC-50 to AC-52 | PASS | `ux-approve-skill-contract.Tests.ps1`; statements read in the hook help and the skill | The limits of F1 and F2 are outside the listed statements; see AC-35 |
| AC-53 | PASS | `evidence/other/contract-verification.2027-01-01T10-21.md` | Not re-verified against the upstream spec name by name |
| AC-54, AC-55 | PASS | `evidence/qa-gates/isolation-and-size.2027-01-01T18-03.md`; leak scan 0 failures; search of the changed tests in this review | |
| AC-56 | PASS | `artifacts/pester/powershell-coverage.xml` parsed in this review: 13 new files, 86.08% to 100.00% | |
| AC-57 | PASS | Logical line counts in this review: largest new file 494; split points recorded in `evidence/other/final-qa-restart.2027-01-01T17-12.md` and named in spec Version 0.9 | |
| AC-58 | PASS | `hook-dependency-guard-completeness.Tests.ps1` (852 tests) passed; the module convention suite is part of the full run with 0 failures | |
| AC-59 to AC-62 | UNVERIFIED | Pending integration CI | No CI run exists for this head |
| AC-63 to AC-66 | PASS | `enforce-ux-approve-typed-invocation.Tests.ps1` (33 tests), `hook-dependency-failure.Claude.Tests.ps1`, capture suites; hook read | No Codex copy of the hook exists, as AC-65 requires |
| AC-67 to AC-71 | PASS | `UxApprovalReceipt.ByHash.Tests.ps1` (46 tests) | |
| AC-72 to AC-74 | PASS | `UxApprovalReceipt.Seam.Tests.ps1` (9 tests) ran in the final pass with 0 failures | The earlier lane deviation is resolved by the rename |
| AC-75, AC-76 | PASS | `UxApprovalReceipt.Tests.ps1`, `.ByHash.Tests.ps1`; empty diff under `.claude/lib/ux-workflow/` and both copies | |
| AC-77 to AC-83 | PASS | `enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` (Claude 42, Codex 23) and `.Parity.Tests.ps1` (60); helper read; four copies byte-equal | |
| AC-84 to AC-86 | PASS | Capture and boundary suites; `ux-write-boundary-path-match.Tests.ps1` (106 tests) | |

### user-story.md

| Criterion | Status | Evidence | Notes |
|---|---|---|---|
| US-1 to US-5 (capture on Claude and Codex, non-matching text, no block, no active run) | PASS | As AC-01 to AC-14 | |
| US-6, US-7 (lookup statuses, no receipt from assertion) | PASS | As AC-16 to AC-24 | |
| US-8, US-9 (lookup by hash, computed hash and expiry) | PASS | As AC-67 to AC-76 | |
| US-10, US-11 (`.dev/ux/` classification and its limits) | PASS | As AC-77 to AC-83 | |
| US-12, US-13 (gate rules, mixed call) | PASS | As AC-25 to AC-27 | |
| US-14 (covered tools; Bash write commands with a visible target) | PARTIAL | As AC-35 | F1 and F2: two Bash write forms with a visible literal target are not covered |
| US-15 to US-17 (receipt store denial, inert with no run, unreadable state) | PASS | As AC-29, AC-30, AC-38 | US-15 holds for the tools and spaced forms; the two forms of F1 and F2 are recorded under US-14 |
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

- One requirement is partially met in both sources: the Bash coverage of AC-35 and US-14, through findings F1 and F2.
- Five criteria depend on integration CI and cannot be verified before the merge into the integration branch.
- The live-session checks of DD-13 are unverified and are not acceptance criteria.
- Recommendation: remediation required before the merge.

---

## Acceptance Criteria Check-off

- No criterion was newly checked off. The executor had checked every criterion that this audit evaluates as PASS.
- Two check-offs were reverted by this review, with no text change, because the criteria are PARTIAL: `AC-35` in `spec.md`, and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `user-story.md` (US-14). The remediation cycle checks them again after F1 and F2 are closed.
- AC-59 to AC-62 and US-23 stay unchecked as pending integration CI.

### Acceptance Criteria Status

- Source: `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`, `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md`
- Total AC items: 109 (86 and 23)
- Checked off (delivered): 102 (81 and 21)
- Remaining (unchecked): 7 (5 and 2)
- Items remaining: AC-35 (PARTIAL, F1 and F2); AC-59, AC-60, AC-61, AC-62 (pending integration CI); US-14 (PARTIAL, F1 and F2); US-23 (pending integration CI)
- Other checkbox sections: `## Definition of Done` and `## Seeded Test Conditions (from potential)` of `spec.md` hold ten unchecked lines that are not acceptance criteria and were not changed.
