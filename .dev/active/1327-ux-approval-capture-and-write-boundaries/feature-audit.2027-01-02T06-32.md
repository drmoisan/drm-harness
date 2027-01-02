# Feature Audit: UX approval capture and write boundaries (#1327)

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1327-ux-approval-capture-and-write-boundaries`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-approval-capture-and-write-boundaries-1327`
**Work Mode:** `full-feature`
**Audit Type:** Acceptance review after remediation cycle 4 (fifth review)

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration`
- **Head branch/commit:** `feature/ux-approval-capture-and-write-boundaries-1327` (commit `1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09`)
- **Merge base:** `001d7bb0371e4b92d55ec16807b663372ce3a700`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2027-01-02 06:18 UTC for this head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` against the merge base
  - Feature evidence: `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/`, including the final-QC records `qa-gates/final-qc-static-*.2027-01-02T05-57.md`, `qa-gates/pester-final.2027-01-02T06-09.md`, `qa-gates/pytest-final.2027-01-02T06-12.md`, `qa-gates/jest-extension-final.2027-01-02T06-12.md`, and `qa-gates/final-qc-comparison.2027-01-02T06-13.md`, the gate record `qa-gates/phase-gate.P2.2027-01-02T05-53.md`, the criteria record `qa-gates/ac-status.2027-01-02T05-54.md`, the Bash comparison `other/plain-form-bash-parse.2027-01-02T05-33.md`, and the refusal-rate record `other/refusal-rate.2027-01-02T05-39.md`
  - Additional evidence: `artifacts/pester/pester-junit.xml` and `artifacts/pester/powershell-coverage.xml` of the final run, and the 598 parser probes in Appendix B of `policy-audit.2027-01-02T06-32.md`
- **Requirements source:** `spec.md` (AC-01 to AC-86) and `user-story.md` (23 criteria)
- **Work mode resolution note:** `issue.md` carries the explicit marker `- Work Mode: full-feature`.
- **Scope note:** the audit covers the full branch diff. This fast-mode epic child has no pull request and no child CI run, so criteria that require integration CI stay open and are recorded as pending, not as failures of this review.
- **Method note:** outside the feature folder, cycle 4 changed the parser file, the new structure file, the entry hook (each in four locations), both `core.json` manifests, the four brief copies, and eleven test files. For every criterion whose production files and suites are unchanged, the evaluation of `feature-audit.2027-01-02T00-30.md` is carried forward after that comparison, and the full final run reports 0 failures. AC-35, AC-36, AC-38, AC-39, AC-40, AC-41, AC-47, AC-49, AC-50 to AC-52, AC-56, AC-57, AC-58, and the matching user-story criteria were evaluated again.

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
| AC-01 to AC-15 | PASS | Carried forward: capture suites and `UxApprovalReceipt.Tests.ps1`, 0 failures in the final run; files unchanged | |
| AC-16 to AC-24 | PASS | Carried forward: `UxApprovalReceipt.Lookup.Tests.ps1`; files unchanged | |
| AC-25 to AC-34 | PASS | `enforce-ux-write-boundary.Tests.ps1` and `.Targets.Tests.ps1` on both runtimes, 0 failures in the final run (47, 269, 45, and 270 tests) | |
| AC-35 | PASS | Plain forms: each modelled command on a governed, an ungoverned, and the store path in every plain wrapper gives the exact result (2592 rows per run, 0 differing; `AC-35 <Outcome> <Command> on a <PathKind> path` on both runtimes). Probes of this review: 122 plain texts and 43 plain heredoc texts give the exact target; `sed` without `-i` and read-only commands give no record. The texts of F16, F17, and F18 give an unresolvable record and are denied during a run | Evaluated on the reading that the check-off rests on: exact results for the plain forms of DD-8, and a fail-closed record under AC-36 for every other text in which a write can run. Two consequences are recorded and are not blocking: a write on an ungoverned path in a text outside the plain forms is denied during a run (one moved row), and a read-only command in such a text is denied during a run when the text holds a quoted write word at a blind command position or an output operator (F22). The reading is consistent with AC-36 and with the verification section of the fourth-review inputs, which accepts "the exact target or an unresolvable record"; it is listed for owner confirmation and is not approved here |
| AC-36 | PASS | `AC-36 denies <Kind>` on both runtimes (56 cases, including the ten moved rows and the forms of F16 to F19), `denies rm on a production path after <Fragment> during a run`, and `gives no output with no run for rm on a production path after <Fragment>`; 136 probe texts outside the plain forms give a record | One form is not denied: a message heredoc as the operand of a modelled write command returns a placeholder target (F23, non-blocking, not ordinary command text; the pre-cycle reader gave an unresolvable record) |
| AC-37 | PASS | Carried forward; files unchanged | |
| AC-38 | PASS | `AC-38 denies <Tool> under the fixture store <StateCase>` (40 cases) and `denies rm of the fixture store after <Fragment> <StateCase>` (100 cases) on both runtimes; ten probe texts keep the store path as a target, an operand, or a word, among them both store texts of F16 and F17 | The criterion names a literal or `~/` operand. A store path in the body of a message heredoc is not seen (F23) |
| AC-39 | PASS | `denies with exactly <Code>` rows (13 cases); store targets of unresolvable records stand after the exact targets and before the other unresolvable targets | |
| AC-40 | PASS | `keeps one uncovered record for a package script in a quoted substitution`; entry rows unchanged; probes `bash <<'EOF'` and `python3 -c` give the uncovered form | |
| AC-41 | PASS | One SHA-256 for the four copies of the policy file, the parser file, the scan file, and the structure file (this review); `ux-write-boundary.Parity.Tests.ps1`, 105 tests, 0 failures | |
| AC-42 to AC-46, AC-48 | PASS | Carried forward; files unchanged | |
| AC-47 | PASS | Each `core.json` lists the structure file; `lists <Path> in <Manifest>` rows and the manifest closure tests passed | |
| AC-49 | PASS | The four brief copies name the structure file (`states <Line> in brief copy <Copy>`, 116 cases); generator check with no drift in `qa-gates/final-qc-static-powershell.2027-01-02T05-57.md` | |
| AC-50 to AC-52 | PASS | `states <Item> in the help block` and `ux-approve-skill-contract.Tests.ps1` read the help block of the structure file (339 tests, 0 failures) | Two statements of the help block are less exact than the behavior (F22, F23) |
| AC-53 | PASS | Carried forward: `evidence/other/contract-verification.2027-01-01T10-21.md` | |
| AC-54, AC-55 | PASS | The new cases are command texts passed to pure functions, with `fixture` names | |
| AC-56 | PASS | Every new production file is at or above 85% line coverage in the coverage file of the final run (structure twins 175 of 175; lowest of the branch 86.08%) | |
| AC-57 | PASS | Logical line counts in this review: largest covered file 588, parser file 498, its suite 490, structure file 339 | |
| AC-58 | PASS | Format and analyzer clean over 1285 files and over the 19 cycle files by path | |
| AC-59 to AC-62 | UNVERIFIED | Pending integration CI | No CI run exists for this head |
| AC-63 to AC-66 | PASS | Carried forward; files unchanged | |
| AC-67 to AC-76 | PASS | Carried forward; files unchanged | |
| AC-77 to AC-83 | PASS | Carried forward; files unchanged in cycle 4 | |
| AC-84 to AC-86 | PASS | Carried forward; the boundary entry suites passed in the final run | |

### user-story.md

| Criterion | Status | Evidence | Notes |
|---|---|---|---|
| US-1 to US-5 (capture on Claude and Codex, non-matching text, no block, no active run) | PASS | As AC-01 to AC-14 | |
| US-6, US-7 (lookup statuses, no receipt from assertion) | PASS | As AC-16 to AC-24 | |
| US-8, US-9 (lookup by hash, computed hash and expiry) | PASS | As AC-67 to AC-76 | |
| US-10, US-11 (`.dev/ux/` classification and its limits) | PASS | As AC-77 to AC-83 | |
| US-12, US-13 (gate rules, mixed call) | PASS | As AC-25 to AC-27 | |
| US-14 (covered tools; Bash write commands with a visible target) | PASS | As AC-35 and AC-36 | The clause "a target that cannot be derived on a modelled write command is denied while a run is active" now covers every text outside the plain forms; F23 is the recorded exception |
| US-15 to US-17 (receipt store denial, inert with no run, unreadable state) | PASS | As AC-29, AC-30, AC-38 | |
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
| `spec.md` | 86 | 82 | 0 | 0 | 4 |
| `user-story.md` | 23 | 22 | 0 | 0 | 1 |

- The three blocking findings of the fourth review (F16, F17, F18) are closed, and AC-35 and US-14 are met.
- Two non-blocking findings are new: F22 (read-only commands refused in a text outside the plain forms during a run) and F23 (a message heredoc as the operand of a modelled write command). Both are in `code-review.2027-01-02T06-32.md` with a recommendation for a follow-up change.
- Five criteria depend on integration CI and cannot be verified before the merge into the integration branch. They are pending, not failed.
- The live-session checks of DD-13 are unverified and are not acceptance criteria.
- For the owner, not approved by this review: the reading of AC-35 stated above, CD-1 and CD-2, DEV-1 to DEV-3, the refused wrapper start of cycle 4, and the coordinator's design direction of cycle 4.
- Recommendation: ready for the merge into the integration branch.

---

## Acceptance Criteria Check-off

- No criterion was newly checked off by this review. Every criterion evaluated as PASS was already checked.
- `AC-35` in `spec.md` and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `user-story.md` (US-14) were checked again by the executor in commit `1fa1f5665`, with no text change. This review confirms both check-offs and changed neither file.
- AC-59 to AC-62 and US-23 stay unchecked as pending integration CI.

### Acceptance Criteria Status

- Source: `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`, `.dev/active/1327-ux-approval-capture-and-write-boundaries/user-story.md`
- Total AC items: 109 (86 and 23)
- Checked off (delivered): 104 (82 and 22)
- Remaining (unchecked): 5 (4 and 1)
- Items remaining: AC-59, AC-60, AC-61, AC-62 (pending integration CI); US-23 (pending integration CI)
- Other checkbox sections: `## Definition of Done` and `## Seeded Test Conditions (from potential)` of `spec.md` hold unchecked lines that are not acceptance criteria and were not changed.
