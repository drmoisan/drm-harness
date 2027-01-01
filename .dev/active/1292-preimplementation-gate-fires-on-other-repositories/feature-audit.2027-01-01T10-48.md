# Feature Audit: Preimplementation gate fires on other repositories (Issue #1292)

---

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1292-preimplementation-gate-fires-on-other-repositories`
**Base Branch:** `main`
**Head Branch:** `bug/preimplementation-gate-fires-on-other-repositories-1292`
**Work Mode:** `full-bug`
**Audit Type:** Initial review

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main`, commit `7f04459d66987d1e48fb9f80eb36f66c4259aced`)
- **Head branch/commit:** `bug/preimplementation-gate-fires-on-other-repositories-1292` (commit `1f63e68dbeeb72a8ae4ea15fdfc5aac8610c1393`)
- **Merge base:** `7f04459d66987d1e48fb9f80eb36f66c4259aced`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated for this head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1292-preimplementation-gate-fires-on-other-repositories/evidence/`
- **Feature folder used:** `.dev/active/1292-preimplementation-gate-fires-on-other-repositories`
- **Requirements source:** `spec.md`, `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`.
- **Scope note:** Full branch diff. The merge base equals `origin/main`. The caller's additional fail-closed requirement is evaluated below the criteria.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1292-preimplementation-gate-fires-on-other-repositories/spec.md` — 17 criteria, numbered in list order

### Acceptance criteria

1. AC-1: Foreign-repository allow
2. AC-2: Foreign-repository allow in an epic-scope session
3. AC-3: Fail closed: session repository via absolute path
4. AC-4: Fail closed: registered worktree
5. AC-5: Fail closed: ancestor of the session root
6. AC-6: Fail closed: variable selector
7. AC-7: Fail closed: relative selector
8. AC-8: Fail closed: chained non-git segment
9. AC-9: Fail closed: listing failure
10. AC-10: Fail closed: common-directory failure
11. AC-11: Fail closed: same common directory through a different spelling
12. AC-12: `commit-tree` and `commit-graph` not classified; `commit` and `add` still classified
13. AC-13: New sibling byte-identical and listed in both manifests
14. AC-14: Changed gates equal their bundle copies; guarded dot-source
15. AC-15: Existing `-C C:/repo/wt` deny rows keep denying
16. AC-16: `execution-environment` brief states both changes in all copies
17. AC-17: 500-line bounds

---

## Acceptance Criteria Evaluation

Row identifiers are those of the named Pester cases. Each was found, passed, in the JUnit report of the final full run, on both surfaces.

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | G1, G2, F1, F2 on both surfaces; fail-before record; reviewer probe with real git returned true for both forms | `pester-junit.xml`; scratch probe |  |
| 2 | AC-2 | PASS | G3 on both surfaces, with zero calls of the epic-scope decision | `pester-junit.xml`; scratch probe |  |
| 3 | AC-3 | PASS | F3, G4; reviewer probe with the main checkout and doubled slashes | `pester-junit.xml`; scratch probe |  |
| 4 | AC-4 | PASS | F4, G5; reviewer probe with a real sibling worktree | `pester-junit.xml`; scratch probe |  |
| 5 | AC-5 | PASS | F5, G6 | `pester-junit.xml`; scratch probe |  |
| 6 | AC-6 | PASS | F7, G7 with `TARGET_WORKTREE_NOT_DERIVABLE` | `pester-junit.xml`; scratch probe |  |
| 7 | AC-7 | PASS | F8, G8 | `pester-junit.xml`; scratch probe |  |
| 8 | AC-8 | PASS | F10, G9 | `pester-junit.xml`; scratch probe |  |
| 9 | AC-9 | PASS | F12, F13, G10 | `pester-junit.xml`; scratch probe |  |
| 10 | AC-10 | PASS | F14, F15, G11 | `pester-junit.xml`; scratch probe |  |
| 11 | AC-11 | PASS | F16, G12; reviewer probe with a symbolic link and a `.git` file | `pester-junit.xml`; scratch probe |  |
| 12 | AC-12 | PASS | C1, C2, G13; reviewer probe of 15 forms | `pester-junit.xml`; scratch probe |  |
| 13 | AC-13 | PASS | SHA256 comparison of four copies; parity suite; contract tests | `sha256sum`; `cmp`; `pester-junit.xml` |  |
| 14 | AC-14 | PASS | Byte comparison; parity, Codex byte-identity, and dependency-guard suites passed | `sha256sum`; `cmp`; `pester-junit.xml` |  |
| 15 | AC-15 | PASS | H1; both command-exemption suites are unedited and passed | `pester-junit.xml`; scratch probe |  |
| 16 | AC-16 | PASS | Diff read; brief, parity, and ledger-chain suites passed | `git diff`; `pester-junit.xml` |  |
| 17 | AC-17 | PASS | Reviewer count: 500, 498, and 162 | Logical line count |  |

### Additional requirement: the gate stays fail-closed for this repository

Result: PASS with one Minor residual.

- No command text form was found that the predicate accepts and that bash or PowerShell reads as an operation on this repository.
- The changed staging pattern releases only subcommands that continue `add` or `commit` with a hyphen. `git commit-tree` with `git update-ref` is the documented residual.
- One class is accepted that the base gate denies and that acts on this repository: a selector that reaches this repository through a host path alias that git does not resolve. It was confirmed with a Linux bind mount. It needs a host-level alias and is recorded as a Minor finding in `code-review.2027-01-01T10-48.md`.

---

## Summary

**Overall Feature Readiness:** PASS, subject to CI

**Criteria summary:**
- **PASS:** 17 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. At S9, confirm the CI result on the pull request head and compare PowerShell coverage CI against CI.
2. File a follow-up for the host-alias residual: document it, or compare file identity of the common directories.
3. Confirm the common-directory comparison on Windows, as the spec already lists.

---

## Acceptance Criteria Check-off

No source-file checkbox was changed by this review. All 17 criteria evaluated as PASS were already checked.

### Acceptance Criteria Status

- Source: `.dev/active/1292-preimplementation-gate-fires-on-other-repositories/spec.md`
- Total AC items: 17
- Checked off (delivered): 17
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 17 | 17 | 0 | The three unchecked items under Test Strategy are not acceptance criteria |
