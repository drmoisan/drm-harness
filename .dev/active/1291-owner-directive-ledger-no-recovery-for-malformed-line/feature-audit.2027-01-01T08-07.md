# Feature Audit: Owner-directive ledger has no recovery for a malformed line (Issue #1291)

---

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line`
**Base Branch:** `main`
**Head Branch:** `bug/owner-directive-ledger-no-recovery-for-malformed-line-1291`
**Work Mode:** `full-bug`
**Audit Type:** Initial review

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main`, commit `b89bb1b70ded92855714c12bf324451fdfc6366d`)
- **Head branch/commit:** `bug/owner-directive-ledger-no-recovery-for-malformed-line-1291` (commit `46b938902ce40de6b8d8a912574f835669da54d7`)
- **Merge base:** `49c91879da73b0a3426f20b094fc602209864462`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/evidence/`
- **Feature folder used:** `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line`
- **Requirements source:** `spec.md`, `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`.
- **Scope note:** Full branch diff. `origin/main` is ahead of the merge base and changes no file of this branch outside `.dev/`.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/spec.md` — 21 criteria, numbered in list order

### Acceptance criteria

1. AC-1: Issue repro, item path
2. AC-2: Missing valid entry still blocks
3. AC-3: Parent path parity
4. AC-4: Non-object lines
5. AC-5: Reused id
6. AC-6: Valid-only ledger
7. AC-7: Pinned warning token
8. AC-8: Warning writer seam
9. AC-9: Checkpoint errors still block
10. AC-10: PreToolUse guard unchanged
11. AC-11: Existing tests updated
12. AC-12: Hook help text
13. AC-13: Bundle parity
14. AC-14: Owner-directives skill updated through its source
15. AC-15: Orchestrator-state rule updated through its source
16. AC-16: Execution-environment brief updated through its source
17. AC-17: Generator and parity checks pass
18. AC-18: Test isolation
19. AC-19: Linux compatibility in the CI job `poshqc / PowerShell hook suites (Linux)`
20. AC-20: Coverage
21. AC-21: Full toolchain pass

---

## Acceptance Criteria Evaluation

"Final run" is the full Pester or pytest run of the final gate, read from its JUnit file.

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | R-001 in the final run; reviewer repro through the real functions returned null and one warning naming lines 1 and 2 | Scratch probe; `pester-junit.xml` |  |
| 2 | AC-2 | PASS | R-002; reviewer repro blocked with `OWNER_DIRECTIVE_RELAY_MISSING` and the warning was written | Scratch probe; `pester-junit.xml` |  |
| 3 | AC-3 | PASS | R-003 and R-004, each for epic and parallel | `pester-junit.xml` |  |
| 4 | AC-4 | PASS | R-005; `warns about an invalid item ledger line without blocking` | `pester-junit.xml` |  |
| 5 | AC-5 | PASS | R-006: both lines are named, and nothing is selected | `pester-junit.xml` |  |
| 6 | AC-6 | PASS | R-016, four cases with zero writer calls | `pester-junit.xml` |  |
| 7 | AC-7 | PASS | R-012, exact-text assertion for two errors | Read test |  |
| 8 | AC-8 | PASS | R-013, R-014, R-015; the reviewer probe used the default writer, and the line reached stderr | Scratch probe; read test |  |
| 9 | AC-9 | PASS | R-018, R-019; the issue #1139 check runs earlier in the entry hook and is unchanged | Read source and JUnit |  |
| 10 | AC-10 | PASS | No change to the hook, the modules, or the two named suites; R-022 and R-023 passed | `git diff --name-only` |  |
| 11 | AC-11 | PASS | Three tests assert the warning; `fail-before.2027-01-01T06-38.md`; a search finds no test that asserts the former block | `git grep` |  |
| 12 | AC-12 | PASS | R-031, R-032, and the diff | `git diff` |  |
| 13 | AC-13 | PASS | The two files are byte-identical; R-033 passed | `cmp` |  |
| 14 | AC-14 | PASS | Both sections read; four copies verified; the contract suite passed (72 cases) | `cmp`; `pester-junit.xml` | The two Codex bundle copies were copied, because the generator does not write them |
| 15 | AC-15 | PASS | Scope bullet and Enforcement bullet read; no drift | Generator `-Check` evidence |  |
| 16 | AC-16 | PASS | Only the named bullet changed; R-038 and R-040 passed | `git diff` |  |
| 17 | AC-17 | PASS | `final-qc-static.2027-01-01T08-00.md`; R-041 and R-042 passed | Read evidence and JUnit |  |
| 18 | AC-18 | PASS | Test files read; leak scan clean | Read test and evidence |  |
| 19 | AC-19 | UNVERIFIED | The three suites pass on a case-sensitive Linux host; the named CI job was pending at review time | `gh pr checks 1360` | CI-dependent; decided at S9 |
| 20 | AC-20 | UNVERIFIED | Hook file 94.81% (128 of 135) against 85% and a 94.70% baseline; the writer and both changed branches are covered | `powershell-coverage.xml` | Every local condition holds. The baseline is a CI figure, so the plan closes the no-drop part CI against CI at S9 |
| 21 | AC-21 | PASS | Second pass clean: static, Pester, and pytest; file-size gate passed; largest file 436 lines | Read evidence |  |

---

## Summary

**Overall Feature Readiness:** PASS, subject to CI

**Criteria summary:**
- **PASS:** 19 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 2 criteria (CI-dependent)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. AC-19 and the no-drop part of AC-20 need the CI result on the pull request head.

**Recommended follow-up verification steps:**

1. At S9, confirm the Linux hook-suite job and the CI coverage of the hook file against the 94.70% baseline, then check off AC-19 and AC-20.
2. File the two follow-up items of the spec: a Bash-append guard for the ledger and a ledger-append helper.
3. Confirm with the destination repository owner whether the `OD-PDF-*` lines were appended through Bash.

---

## Acceptance Criteria Check-off

No source-file checkbox was changed by this review. The 19 criteria evaluated as PASS were already checked, and the two CI-dependent criteria stay unchecked.

### Acceptance Criteria Status

- Source: `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/spec.md`
- Total AC items: 21
- Checked off (delivered): 19
- Remaining (unchecked): 2
- Items remaining: Linux compatibility (AC-19); Coverage (AC-20)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 21 | 19 | 2 | AC-19 and AC-20 are checked off by the orchestrator run at S9 |
