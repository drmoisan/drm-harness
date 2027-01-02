# Feature Audit: UX boundary heredoc operand (Issue #1381)

---

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1381-ux-boundary-heredoc-operand`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `bug/ux-boundary-heredoc-operand-1381`
**Work Mode:** `minor-audit`
**Audit Type:** Acceptance re-audit after remediation cycle 2

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration` (`origin`, commit `4e067b323f3284ad7cd7f720ebba74cb9d900e29`)
- **Head branch/commit:** `bug/ux-boundary-heredoc-operand-1381` (commit `548369db222d43486b0832cf141863098d7c507f`)
- **Merge base:** `4e067b323f3284ad7cd7f720ebba74cb9d900e29`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/`
- **Requirements source:** `issue.md`, `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: minor-audit`.
- **Interpretation notes:**
  - Decision MS-6 reads "a command-word position" in AC-2 as a command-word position that the reader identifies.
  - AC-1 to AC-3 are read for texts of plain forms, which is where the reader replaces a span and where the issue locates the defect. Finding F5 describes a text outside the plain forms with the same result at the merge base.
  - A span inside an option name is neither an operand, a redirection operand, nor a command word. The scope choice of MS-6 lists it among the limits, so finding F7 is not evaluated against a criterion.
- **Scope note:** Full branch diff. No criterion depends on CI; the CI run of the integration pull request is pending.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1381-ux-boundary-heredoc-operand/issue.md` — criteria 1 to 7

### Acceptance criteria

1. AC-1: The span as the operand, or part of an operand, of a modelled write command is unresolvable and goes through rules Q and S. A test shows the failure first.
2. AC-2: The same holds for the operand of an output redirection and for the span, or a word that holds it, at a command-word position.
3. AC-3: With a run active, a protected path in the body is refused on both runtimes. A path under the approval receipt store in the body is refused on both runtimes, with and without a run.
4. AC-4: The span as an argument of a command that is not modelled stays admitted.
5. AC-5: The other plain or opaque forms were searched once for the same kind of hidden operand, the record names each form and its result, and a hidden operand found is corrected.
6. AC-6: The refusal-rate measurement is repeated and reported beside 2557 of 21720.
7. AC-7: The help block states the new rule, and the four copies of each changed file are byte-identical.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | `gives a record and no target for <Form>` and `returns the store path as a word for <Form>` pass, with the `sed` orders of F1; fail-before recorded in the original plan and in both cycles | Read `pester-junit.xml`; reviewer probes: 0 body paths missed in 4000 generated texts of plain forms | F1 and F6 are closed |
| 2 | AC-2 | PASS | Redirection and command-word rows pass, with store rows for `2>>`, `>&`, `&>`, `&>>`, and `3<>` | Read `pester-junit.xml`; reviewer probes | Read as MS-6 states |
| 3 | AC-3 | PASS | The 28 deny cases of the issue pass on each runtime, each store row with and without a run | Read `pester-junit.xml`; reviewer probes of `Invoke-UxWriteBoundaryDecision` | A body path in another worktree than the session root is decided against the session root, as every unresolvable text is (F8) |
| 4 | AC-4 | PASS | `keeps <Form> without a record` and `gives no output during a run for <Form>` | Read `pester-junit.xml`; reviewer probes |  |
| 5 | AC-5 | PASS | `evidence/other/hidden-operand-search.2027-01-02T07-22.md` | Read the record | The record searched forms at the merge base |
| 6 | AC-6 | PASS | `evidence/other/refusal-rate.2027-01-02T07-28.md`: 2561 of 21226 beside 2557 of 21720. The plans of both cycles state why no rerun was needed | Read the record; the comparison record of cycle 2 shows equal records before and after that cycle in 15000 texts |  |
| 7 | AC-7 | PASS | Rule M in the help block; equal hashes of the four copies of each file | `sha256sum`; read `pester-junit.xml` |  |

---

## Summary

**Overall Feature Readiness:** PASS. All criteria are met, and no blocking finding remains.

**Criteria summary:**
- **PASS:** 7 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing readiness:** none.

**Recommended follow-up verification steps:**

1. Record F7 (a span inside an option name) and F8 (a literal path in another worktree beside a counted span) as follow-ups. Both forms were refused at the merge base.
2. Record F5 as a follow-up to #1327.
3. Confirm the PowerShell checks on the integration pull request; that CI run is pending.

---

## Acceptance Criteria Check-off

All seven criteria were already checked in `issue.md` and were verified against the evidence above. This review newly checked off no item and changed no checkbox and no criterion text.

### Acceptance Criteria Status

- Source: `.dev/active/1381-ux-boundary-heredoc-operand/issue.md`
- Total AC items: 7
- Checked off (delivered): 7
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `issue.md` | 7 | 7 | 0 | Checkbox-backed |
