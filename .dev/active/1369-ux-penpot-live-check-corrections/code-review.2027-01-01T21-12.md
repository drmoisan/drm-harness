# Code Review: UX Penpot live-check corrections (Issue #1369)

---

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1369-ux-penpot-live-check-corrections`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `bug/ux-penpot-live-check-corrections-1369`
**Review Type:** Initial full branch review

---

## Executive Summary

The reviewer read the full code, runbook, and test diff, the journal module, the shared field helpers, and the execution evidence, and probed `Compare-UxPenpotReadBack` with values parsed from JSON.

**What changed:**
`Compare-UxPenpotReadBack` now compares property values with `Test-UxPenpotValueMatch`: numbers match within 0.001 at any depth, and other values keep the exact comparison. The operation id and journal writer are unchanged. The runbook states where to read `session_id` and records that assumption I1 does not hold in Claude Code. A comment in the Codex preimplementation gate hook is one line shorter.

**Top 3 risks:**
1. A requested change of 0.001 or less cannot be told apart from the old value. The help text states this.
2. A tolerance is not transitive, so two payload shapes with the same name and values about 0.001 apart can be classified by board order. The result is then `partial`, which blocks and does not dispatch again.
3. The inclusive limit is evaluated in binary floating point, so a nominal difference of 0.001 at a value such as 120 is judged different.

**PR readiness recommendation:** **Go** — there is no Blocker or Major finding.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | `Test-UxPenpotValueMatch`, number case | The limit is exact only where binary subtraction is exact: 120 against 120.001 and against 119.999 returns `none`, while 0 against 0.001 returns `full`. | No change required. If the module is next edited, the help can state that the limit is evaluated in double precision. | The observed noise is about 0.000005, far inside the limit. | Reviewer probe with parsed JSON values. |
| Info | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | `Compare-UxPenpotReadBack`, holder selection | With two payload shapes of one name (widths 120 and 120.0012), board values 120.0006 and 120 give `full` in one order and `partial` in the other. | No change required for this item. A best-match or full-assignment selection would remove the order effect if such payloads become possible. | The input is contrived, and `partial` fails toward an owner decision rather than a repeated write. | Reviewer probe. |
| Info | `.dev/active/1369-ux-penpot-live-check-corrections/evidence/issue-updates/` | Untracked folder | The issue body update record is not committed. | Commit it with the review artifacts. | Evidence that is not committed can be lost with the worktree. | `git status --short`. |

No Blocker or Major findings.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The canonical-JSON equality test runs first, so every pair that matched before still matches.
- Key comparison stays case-sensitive through `Test-UxField`; list length and order are kept; an empty object does not match an empty list.
- A Boolean, null, or numeric string never enters the tolerance path.

#### API and safety notes

- No exported function, parameter, or journal field changed. The only caller of `Compare-UxPenpotReadBack` is `Resolve-UxPenpotResume`, in the fallback path.

#### Error handling and logging

- Unreadable input handling is unchanged.

The Codex hook diff changes a comment only. No Python, TypeScript, or C# file is in the diff.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/ux-evidence/UxPenpotReadBack.Tests.ps1`
- `tests/scripts/claude-lib/ux-evidence/UxPenpotRunbook.Tests.ps1`
- `evidence/regression-testing/fail-before.2027-01-01T19-50.md` — 4 failed on the unfixed module.
- `evidence/regression-testing/pass-after.2027-01-01T20-00.md` — 237 tests, 0 failures.
- `artifacts/pester/pester-junit.xml` of the final full run — all 20 new cases passed.

### Quality assessment prompts

- **Determinism:** literal in-memory values.
- **Isolation:** one compared property per exact-type case.
- **Speed:** no process start and no disk write.
- **Diagnostics:** case names state the input and expectation.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection. The runbook names a property, not a session id value. |
| No unsafe subprocess or command construction | PASS | None added. |
| Input validation at boundaries | PASS | Unchanged. |
| Error handling remains explicit | PASS | Unchanged. |
| Configuration / path handling is safe | PASS | No path change. |

---

## Research Log

The runbook facts were compared with `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/other/penpot-live-check.2027-01-01T19-12.md` on the integration branch, read only. No Penpot tool was called.

---

## Verdict

The change is ready for the normal pull request flow. No remediation cycle is required.
