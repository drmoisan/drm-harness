# Code Review: Preflight test inventory and plan gate G14 (#1332), remediation cycle 1

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1332-preflight-reports-test-gaps-incrementally`
**Base Branch:** `main` (merge base `63bd5c69db1142bf45ee8a3924a0d01cccce8a6d`)
**Head Branch:** `bug/preflight-reports-test-gaps-incrementally-1332` (`0a6512cf7d954ff67aeba355a582ece10dd56d48`, pull request #1344)
**Review Type:** Re-audit after remediation cycle 1

---

## Executive Summary

The branch now holds two merges: `main`, with #1334 and #1339, and the branch of #1335 at `651674c511f9308c63a4aee7eec92b12c6ef9431`. The own change of #1332 is 121 files. Since the earlier review, nine of its files outside `.dev/` changed in substance: the four contract copies, both inventory modules (comment only), both parity suites, and one wording test file.

**What changed:**
The contract copies combine the rules of four issues. One paragraph was added to both contract sources, which states that the `ci-merge-base` baseline rule governs older wording. This branch no longer deletes the repeated Phase 0 lines, because a test of #1335 requires them. The ledger entry became 0019. Both parity suites gained four edge-value rows.

**Result of the merge examination:**

- **Rule presence.** Each contract copy holds the requirement test inventory, the classification and the "can own" definition (#1332); the `ci-merge-base` baseline and the concurrent phase gate (#1334); the two self-review rows (#1335); and the exit 75 rule, which agrees with the admission text of `test-execution-policy` (#1339). Each source equals its bundle copy. The diff from the #1335 head removes only the sentences that #1332 replaces.
- **Added baseline paragraph.** It is correct and needed. At the CURRENT cadence, four older sections describe a local baseline run or a comparison with it, and no rule stated which text applies. All four named sections exist in both contracts, and the T4 and T6 precedence agrees with `### Runtime Tiers`.
- **Repeated Phase 0 lines.** The retained copy is word for word the text of `## Phase 0 Requirements`, so it gives no second rule.
- **Executor text.** The own change to the generator source is identical before and after the merges. The inventory check before completion does not conflict with a concurrent gate, which must close before the final QA loop. Both generators report no drift.
- **Cadence and orchestrate text.** The cadence sentence is the same in the contracts, the executor, and both `orchestrate` skills. Neither skill restates the in-place fix limit.
- **Renumbering.** Entry, index row, patch name, and `reduction:` value agree, and current citations use 0019. Entry 0018 equals the #1335 version.

**Top 3 risks:**
1. Completeness of the requirement list still depends on the model. The spec states this limit.
2. The result assumes that #1345 merges first and unchanged. A later change to it requires a new merge and a regenerated patch 0019.
3. The installed MCP validator does not apply G14 until an extension release.

**PR readiness recommendation:** **Go** — no Blocker or Major finding. Merge depends on #1345 and on green CI at the pull request head.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `plan.2026-12-31T11-26.md` (feature folder) | `## Requirement Test Inventory`, row R-127 | The row says that the repeated Phase 0 paragraphs occur once. The spec has withdrawn this requirement (change E), and the named test now requires one occurrence only of the `Output Summary:` paragraph. | None required. The plan is an executed record, and `spec.md` and the merge record state the withdrawal. | A reader of the plan alone could expect the earlier behavior. No requirement of the current spec lacks a test. | `spec.md`, `### Contract, agents, and rule`; `evidence/other/merge-1335.2027-01-01T02-57.md` |
| Info | `scripts/harness-generation/sources/agents/feature-review.md` | `### Verification Procedure` | The text flags a coverage drop from the `Phase 0 baseline` as FAIL and does not state the exception for a `ci-merge-base` baseline. `feature-review-workflow` states it. | Add the exception in a follow-up. | The text came with #1334 and is not an edit of this branch. The workflow skill is more specific, so a reviewer has a rule to follow. | Comparison of both texts; also recorded in `contradiction-read.P1` |
| Info | `spec.md` | AC-15 | The criterion is checked from the earlier head, and CI has not finished on this head. | The orchestrator confirms it at S9 for the final head, or clears the check if CI fails. | The criterion refers to the pull request head, which changed. | `gh pr checks 1344` |
| Minor | `scripts/harness-generation/sources/agents/atomic-planner.md`; `extensions/drm-harness/resources/feature-templates/*/plan.yyyy-MM-ddTHH-mm.md` | preflight summary; section list | Carried over from the earlier review: these planning surfaces do not mention the inventory. | Update them in a follow-up. | The texts are incomplete, not false. The contract governs. | `code-review.2026-12-31T21-22.md` |
| Warning | `extensions/drm-harness/jest.config.cjs` | whole file | 710 logical lines, above the 700-line advisory tier. | Consider moving the threshold table to its own module. | Advisory only; the limit is 800. | Logical line count |

No Blocker or Major findings.

**Examined and not a finding:** the branch percentage of `plan-gate-inventory.ts` (97.50% to 97.43%). Repeated runs with and without the four new rows show that the rows remove one V8 range at line 88, and that line 186 is the only uncovered branch in every run. Details are in section 5 of the policy audit.

**Closed since the earlier review:** the false stand-in sentence in the ledger entry, and the inaccurate comment on the row parser.

---

## Implementation Audit

### Python implementation audit

#### What changed well

- The corrected comment matches the behavior: a row with four intended fields and an empty one is malformed, and a row with an additional separator can still split into four.

#### Typing and API notes

- No code line changed in this cycle. The module stays fully typed, with no `Any` and no suppression.

#### Error handling and logging

- Unchanged. Every malformed bullet gives a finding.

### TypeScript implementation audit

#### What changed well

- The same comment correction as in Python. No code line changed.

#### Type safety and maintainability

- No `any` and no suppression.

#### Error handling and logging

- Unchanged, and equal to the Python module.

### PowerShell implementation audit

#### What changed well

- In the own change, one wording case was narrowed with a comment that names #1335. It still checks both paragraphs in the section that owns them.

#### API and safety notes

- The two production files in the full diff belong to #1335. They only read files, write to standard output, and have full line coverage. Their own review found no Blocker or Major finding, and this reading found none.

#### Error handling and logging

- The report script builds its complete output before it writes, and exits 1 with a message on error.

---

## Test Quality Audit

The four new rows are identical in both runtimes, compare whole finding strings, and cover the applicable values of the #1335 self-review rule. A null row does not apply, because both functions take text.

### Reviewed test and QA artifacts

- `tests/scripts/dev_tools/test_plan_gate_inventory_parity.py` and `extensions/drm-harness/test/lib/validate/plan-gate-inventory-parity.test.ts` — rows `blank-value`, `whitespace-value`, `case-variant-value`, and `non-ascii-id`.
- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1` — the narrowed case.
- `evidence/qa-gates/remediation-gate.2027-01-01T03-18.md` — gate results and coverage.
- `evidence/other/merge-1335.2027-01-01T02-57.md` and both `contradiction-read` artifacts — statements compared with the files.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, or process.
- **Isolation:** each row checks one value form.
- **Speed:** 440 pytest cases in 1.86 s.
- **Diagnostics:** row names state the value form.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Own diff read; the leak scan reports 0 failures |
| No unsafe subprocess or command construction | PASS | No process is started by the changed modules |
| Input validation at boundaries | PASS | Blank, whitespace-only, and non-ASCII values are reported |
| Error handling remains explicit | PASS | Unchanged from the earlier review |
| Configuration / path handling is safe | PASS | The Jest configuration keeps both added threshold entries and adds no exclusion |
| No hook, permission, or workflow change | PASS | `git diff --name-only` against `main` lists none |

---

## Research Log

No external research was required.

---

## Verdict

The merge keeps the rules of all four issues, and no contradiction was found among the compared contract, executor, and cadence texts. The findings are non-blocking and need no change on this branch. The change can continue through the pull request flow after #1345 merges and the required CI checks pass.
