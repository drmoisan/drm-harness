# Feature Audit: UX boundary heredoc operand (Issue #1381)

---

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1381-ux-boundary-heredoc-operand`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `bug/ux-boundary-heredoc-operand-1381`
**Work Mode:** `minor-audit`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration` (`origin`, commit `128a6b99208422720a4fca8f44d0ac510fab9cb9`)
- **Head branch/commit:** `bug/ux-boundary-heredoc-operand-1381` (commit `2322aa8a2be47bdd9685b60eb7aab2995896127d`)
- **Merge base:** `128a6b99208422720a4fca8f44d0ac510fab9cb9`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/`
- **Requirements source:** `issue.md`, `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: minor-audit`.
- **Interpretation note:** decision MS-6 reads "a command-word position" in AC-2 as a command-word position that the reader identifies.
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
| 1 | AC-1 | PARTIAL | `gives a record and no target for <Form>` passes; fail-before recorded. For `sed` with the in-place option after a span, the text gives a record but does not go through rules Q and S | Read `pester-junit.xml`; reviewer probes | Finding F1 |
| 2 | AC-2 | PASS | Redirection and command-word rows pass; probes with reserved words, prefix words, groups, and attached operators give a record | Read `pester-junit.xml`; reviewer probes | Read as MS-6 states |
| 3 | AC-3 | PARTIAL | The 12 deny rows pass on each runtime. `sed SPAN(s/a/b/) -i SPAN(STORE)`, its `-e` form, and `sed s/a/b/ SPAN(STORE) -i` give no store target, so they are not refused without a run | Reviewer probe of `Get-UxWriteBoundaryEntryTarget` | Finding F1. The part "with a run active" is met |
| 4 | AC-4 | PASS | `keeps <Form> without a record` and `gives no output during a run for <Form>`; 0 additional refusals in 128 generated admitted texts | Read `pester-junit.xml`; reviewer probes |  |
| 5 | AC-5 | PASS | `evidence/other/hidden-operand-search.2027-01-02T07-22.md`: 48 texts for 15 rows, each with a result and a disposition; three further forms corrected with tests | Read the record |  |
| 6 | AC-6 | PASS | `evidence/other/refusal-rate.2027-01-02T07-28.md`: 2561 of 21226 beside 2557 of 21720; the old reader refuses 2550 of the same 21226 | Read the record | The population difference is stated |
| 7 | AC-7 | PASS | Rule M in the help block; equal hashes of the four copies of each file | `sha256sum`; read `pester-junit.xml` |  |

---

## Summary

**Overall Feature Readiness:** PARTIAL

**Criteria summary:**
- **PASS:** 5 criteria
- **PARTIAL:** 2 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. F1: a receipt-store path in the span operand of `sed` is not refused without a run when the in-place option stands after a span.

**Recommended follow-up verification steps:**

1. Add the three texts to the reader suite and both decision suites, correct the blind route in CMD and its copies, and run the remediation gate.
2. Check AC-1 and AC-3 again after the correction.

---

## Acceptance Criteria Check-off

The review changed two checkboxes in `issue.md` from checked to unchecked, AC-1 and AC-3, because each is PARTIAL. No criterion text was changed. The other five criteria were already checked and were verified against the evidence above.

### Acceptance Criteria Status

- Source: `.dev/active/1381-ux-boundary-heredoc-operand/issue.md`
- Total AC items: 7
- Checked off (delivered): 5
- Remaining (unchecked): 2
- Items remaining: AC-1, AC-3

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `issue.md` | 7 | 5 | 2 | Checkbox-backed |
