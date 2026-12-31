# Code Review: Write-set derivation of read_paths (Issue #1288)

---

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1288-blast-radius-counts-read-only-citations`
**Base Branch:** `main`
**Head Branch:** `bug/blast-radius-counts-read-only-citations-1288`
**Review Type:** Initial review

---

## Executive Summary

The change corrects the defect described in the issue: a file that a plan only cites was priced as a write, so unrelated items were serialized. The reviewer read the full source diff, the tests, and the execution evidence, probed the parser with additional inputs, and re-ran the changed suites. The implementation matches the specification.

**What changed:**
`Get-BlastRadiusReadOnlyPath` now parses an optional `## Write Set` section. When it is well formed, every radius path that no entry equals or overlaps is read-only, except the feature-folder glob. Otherwise the earlier title heuristic applies. The plan contract, six templates, the planner surfaces, and the parallel-orchestration rule describe the section.

**Top 3 risks:**
1. An entry written in a different path form from the radius marks a written path as read-only (first finding).
2. A malformed section falls back without a message, so a planner may not notice that the declaration had no effect.
3. One local test failure caused by the environment leaves the clean full pass to CI.

**PR readiness recommendation:** **Go** — there is no Blocker or Major finding; CI must confirm the full pass.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/lib/blast-radius/BlastRadiusAccess.psm1` | `Get-PlanWriteSet`, `Test-WriteSetReadOnlyPath` | Entry tokens are compared without normalization or validation of their form. An entry with a leading `./`, a leading `/`, backslashes, or different letter case is well formed but does not match the radius path, so the path the plan writes is returned as read-only. | In a follow-up, normalize such tokens, or treat a token that is not in repository-relative form as malformed so that the fallback applies. | The error lowers the estimated conflict cost, so two items that write the same file can be placed in one cohort. The specification accepts the risk of a wrong write set, its well-formedness rule tests only for empty tokens and whitespace, and drift detection reports the write as an escape. For those reasons it is not blocking. | Reviewer probe: the plan updates `.claude/lib/alpha/Alpha.psm1` and lists it as `./.claude/lib/alpha/Alpha.psm1`; `Get-BlastRadiusReadOnlyPath` returns `.claude/lib/alpha/Alpha.psm1`. The backslash and leading-slash forms give the same result. |
| Info | `.claude/lib/blast-radius/BlastRadiusAccess.psm1` | `Get-BlastRadiusReadOnlyPath` | A malformed section selects the fallback with no indication. A wrapped bullet or a multi-line HTML comment is enough. | Consider reporting the selected branch in the `access-paths` output, or the plan-validator rule that the specification lists as a non-goal. | The author sees unexpected edges and no cause. The behavior is as specified. | Reviewer probe: both shapes return an empty list. |
| Info | `.claude/lib/blast-radius/BlastRadiusAccess.psm1` | `Get-PlanWriteSet` | Fenced code blocks are not recognized, so a quoted `## Write Set` line counts as a heading. | Add a fence rule if plans begin to quote the section. | In most cases the result is a fallback, which is the conservative direction. | Code inspection; also recorded in `self-review.2026-12-31T17-39.md`. |
| Nit | `.claude/lib/blast-radius/BlastRadiusAccess.psm1` | `Test-WriteSetFeatureFolderGlob` | Repeats the private predicate `Test-FeatureFolderGlob` of `BlastRadiusWriteIntent.psm1`. | Share one function when either copy next changes. | Two copies can diverge. The specification excludes the other module from this change. | Code inspection. |

No Blocker or Major findings. No covered file is at or above 700 lines, so there is no file-size Warning.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The new behavior is selected by one early branch, and the heuristic code path is unchanged.
- The overlap test is the existing primitive, so directory entries and globs behave as they do in the conflict relation.
- The template placeholder contains whitespace, so an unedited template selects the fallback. The reviewer confirmed this.

#### API and safety notes

- The exported functions and signatures are unchanged. New functions use approved verbs, `CmdletBinding`, and `OutputType`.
- Scheduling, radius derivation, and the admission script are unchanged.

#### Error handling and logging

- Malformed content does not throw. An unreadable plan still exits 1 with the existing prefix.

---

## Test Quality Audit

The tests cover every branch of the new code, and the fail-before record shows 12 cases failing before the fix for the expected reason.

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1` — 19 new cases. The fallback cases cite a prose-only path, so they fail if a malformed section is applied.
- `tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.WriteSetReproduction.Tests.ps1` — reproduces the issue under the committed weights and shows that the radius is unchanged.
- `evidence/regression-testing/fail-before.2026-12-31T16-31.md` — failing state before the fix.
- `evidence/qa-gates/review-rerun.2026-12-31T17-55.md` — 335 of 335 pass, including the test that failed in the full gate.

### Quality assessment prompts

- **Determinism:** in-memory inputs and fixed timestamps.
- **Isolation:** one rule per case.
- **Speed:** at most 0.221 s per write-set case.
- **Diagnostics:** full-list comparison with stated reasons.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection. |
| No unsafe subprocess or command construction | PASS | The module starts no process. |
| Input validation at boundaries | PASS | Tokens are checked as the specification states; see the Minor finding for path form. |
| Error handling remains explicit | PASS | Existing failure behavior is retained and tested. |
| Configuration / path handling is safe | PASS | Paths are compared as text and never opened. |

---

## Research Log

No external research was required.

---

## Verdict

The change is ready for the normal pull request flow. The Minor finding is suitable for a follow-up issue, because correcting it would change the well-formedness rule in the specification.
