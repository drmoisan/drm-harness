# Feature Audit: Release flow selects major or minor bump (#1387)

**Audit Date:** 2027-01-02
**Feature Folder:** `.dev/active/1387-release-flow-selects-major-or-minor-bump`
**Base Branch:** `origin/main`
**Head Branch:** `feature/release-flow-selects-major-or-minor-bump-1387`
**Work Mode:** `full-feature`
**Audit Type:** Initial review

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `feature/release-flow-selects-major-or-minor-bump-1387` (commit `6019fcd3593ac9e95b94cb29f16ab05a84ce8420`)
- **Merge base:** `0a82ff97b439391dd4c2aa725b8866e88d01c9db`, which is also the current head of `origin/main`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw Pester coverage and JUnit reports in the worktree
- **Feature folder used:** `.dev/active/1387-release-flow-selects-major-or-minor-bump`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` states `full-feature`.
- **Scope note:** full branch diff, 35 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (7 criteria) and `user-story.md` (the same 7 criteria, with identical text). The sources have no numbers; AC1 to AC7 follow their order.

### Acceptance criteria

- AC1: `-BumpLevel major` and `-BumpLevel minor` pass that level to `npm version` for the extension and for the MCP server package; without the parameter, `patch` is passed.
- AC2: A value other than `patch`, `minor`, or `major`, including `Major` and an empty string, is refused before any git, gh, or npm call.
- AC3: `Invoke-FullReleaseFlow.ps1` passes the level unchanged to `Invoke-FullRelease.ps1`.
- AC4: The confirmation token, clean-tree, branch, check-wait, and merge rules are unchanged.
- AC5: The research step table records a verdict for every later step (version pins, release branch name, pull request title, tag push, publish workflows, verification, release hooks) on whether it assumes that only the patch number changes; any assumption found in code is corrected with a test, and a test with mocks proves the version pin, commit message, and pull request text for 2.0.6 -> 3.0.0.
- AC6: The tasks "Release: Open Full Version-Bump PR" and "Release: Automate Full Release Flow" offer the level with `patch` as the default, and the task details, script help, root `README.md`, and `extensions/drm-harness/PUBLISHING.md` describe the level.
- AC7: The script help, root `README.md`, and `extensions/drm-harness/PUBLISHING.md` state the recovery rule: after the release PR has merged, recover with `Invoke-ReleaseTagPush.ps1` and do not repeat the flow; if the run stopped before the merge, close the open release PR first.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC1 | PASS | Exact argument lists for both packages with `minor`, `major`, and no level; both calls use `$BumpLevel` | pester-junit.xml; diff read |  |
| 2 | AC2 | PASS | 16 refusal cases on both scripts and both functions with zero seam calls; exit code 1 in both `binding-exit-code` artifacts | pester-junit.xml; artifacts read | The refusal occurs at parameter binding |
| 3 | AC3 | PASS | Child 0 gets `-ConfirmToken yes -BumpLevel <level>` for each level; child 1 gets no level | pester-junit.xml; diff read | The default is asserted in the existing suite |
| 4 | AC4 | PASS | The diff changes none of these statements; the existing suites pass with one changed assertion, the child arguments | git diff; pester-junit.xml |  |
| 5 | AC5 | PASS | All seven steps have a verdict. The only code assumption is the bump literal, which is corrected with tests. The 2.0.6 to 3.0.0 test passes | Research table read; later scripts and workflows read by this review | The review agrees with each verdict that it checked; see the code review |
| 6 | AC6 | PASS | `ReleaseBumpLevel` has the default `patch` and is passed by both tasks; details, help, and both documents name the level | Contract suite, 15 cases; files read |  |
| 7 | AC7 | PASS | Help of both scripts and the section in both documents state both cases | Help and contract cases; files read | M1 of the code review suggests one more step for the direct script |

### Requirement test inventory

The plan has 27 rows. For each row, the named test exists and asserts the requirement, or the `NO-TEST:` reason holds.

---

## Summary

**Overall Feature Readiness:** all seven criteria are met.

**Criteria summary:**
- **PASS:** 7 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Limits of the evidence:** npm, git, and gh are mocked in every test. No CI run exists yet.

**Recommended follow-up verification steps:**

1. Open the pull request and wait for the CI gate on the final head.
2. Before the first major release, confirm that npm does not list 3.0.0 of the MCP package. The tags do not exist on origin.

---

## Acceptance Criteria Check-off

All boxes in both files were already checked by the executor. This review verified each criterion and keeps them checked. It changed no box and no criterion text.

### Acceptance Criteria Status

- Source: `.dev/active/1387-release-flow-selects-major-or-minor-bump/spec.md` and `.dev/active/1387-release-flow-selects-major-or-minor-bump/user-story.md`
- Total AC items: 7 in each file
- Checked off (delivered): 7 in each file
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|---|---|---|---|---|
| `spec.md` | 7 | 7 | 0 | Every check-off was verified |
| `user-story.md` | 7 | 7 | 0 | Same text as `spec.md` |
