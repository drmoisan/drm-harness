# Code Review: Preflight test inventory and plan gate G14 (#1332)

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1332-preflight-reports-test-gaps-incrementally`
**Base Branch:** `main` (merge base `9aec8aca0c049a696bccdf256633b5d6cb268453`)
**Head Branch:** `bug/preflight-reports-test-gaps-incrementally-1332` (`8a1e6fbf6de6b32d4faa187219cb5deb15351c9a`, pull request #1344)
**Review Type:** Initial review

---

## Executive Summary

The branch changes 106 files. The executable part is small: one new validator rule in Python (207 lines) and TypeScript (219 lines), two call sites, and one Jest threshold entry. The rest is contract, agent, and rule text with generated and bundled copies, tests, a process-reduction ledger entry with its stored patch, and feature evidence.

**What changed:**
Preflight must list every testable requirement before it reads the plan's inventory, and settle every difference in round one. A missing test that an existing task can own is added in place as a `PF-` row. New plans carry `## Requirement Test Inventory`, rule G14 checks its rows on the Blocking channel, the executor confirms the named tests, and feature review verifies each row.

The reviewer read both modules against requirements 5 to 17 of `spec.md`, ran both on 20000 generated plans (0 mismatches in 47640 findings), matched all 141 inventory rows of the plan, and compared 24 bundle copies with their sources.

**Top 3 risks:**
1. Completeness of the requirement list depends on the model. The replay of the #1298 plan missed one of six known gaps. The spec states this limit.
2. Two planning surfaces, the planner agent summary and the plan templates, do not mention the inventory. A planner that relies on them rather than on the contract can omit it.
3. The installed MCP validator does not apply G14 until an extension release.

**PR readiness recommendation:** **Go** — no Blocker or Major finding. Merge still depends on green CI at the pull request head (AC-15).

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `scripts/harness-generation/sources/agents/atomic-planner.md` | paragraph that starts "Preflight is single-pass" | The planner's summary of trivial and substantive defects was not updated. It does not say that a missing test which an existing task can own is fixed in place, or that a test no task can own is returned. | Update the source and regenerate, or replace the list with a pointer to `### Single-Pass Preflight`. A follow-up is acceptable. | The summary is now incomplete relative to the contract that the same agent loads. The contract governs, so behavior is not contradicted. | Text search for the preflight classification across the agent files |
| Minor | `extensions/drm-harness/resources/feature-templates/{bug,feature,refactor}/plan.yyyy-MM-ddTHH-mm.md` | section list | The plan templates have no `## Requirement Test Inventory` section, although the contract requires it in a new plan. | Add the heading with one example row in a follow-up, or state in the contract that the templates omit it. | A plan started from a template can omit the section, and neither G14 nor preflight reports the omission as a defect. | Heading listing of the bug template; search for the section name finds no template |
| Minor | `.dev/engineering/process-reductions/0018-preflight-test-inventory.md` | `## Summary`, last sentence | The entry says that the `Merge commit:` line carries the issue number as a stand-in. That line now carries pull request #1344. | Delete the sentence. The ledger folder is outside the stored patch, so no patch regeneration is needed. | The statement is false at the reviewed head. | `git show` of the last commit, which changed only the `Merge commit:` line |
| Nit | `scripts/dev_tools/plan_gate_inventory.py`, `extensions/drm-harness/src/lib/validate/plan-gate-inventory.ts` | `_parse_row` and `parseRow` documentation | The comment says that a row with an empty field never splits into four fields. The row `- R-001 \|  \| P1-T1 \| P1-T1 \| TEST: x` does: its second field becomes `\| P1-T1`, and the row is accepted. | Limit the claim to rows with exactly four intended fields. | The behavior follows requirement 9 as written, so only the comment is inaccurate. | Reviewer run of the Python function on this input returned no finding; both runtimes agree |
| Info | Pull request #1344 description | `## Verification` and `## Follow-ups` | Two statements are out of date: that later commits change only the feature folder (the last commit changes the ledger entry), and that the stand-in number must still be replaced. | Update the description when AC-13 and AC-15 are settled. | Readers rely on the description for the state of the branch. | `gh pr view 1344` and `git log` |
| Info | `evidence/other/replay-1298-comparison.2026-12-31T21-10.md` | comparison table | The replay reported five of six known gaps. One "Reported" result, the planner-root row, rests on an interpretation that the record states. | None. AC-13 is met by a complete record. | The record does not overstate the result. | Input hashes match commit 51044201f of the #1298 branch |
| Warning | `extensions/drm-harness/jest.config.cjs` | whole file | 703 logical lines, above the 700-line advisory tier. | Consider moving the threshold table to its own module. | Advisory only; the limit is 800. | Logical line count |

No Blocker or Major findings.

---

## Implementation Audit

### Python implementation audit

#### What changed well

- One pure module for one rule. It reuses `unfenced_lines`, `normalize_plan_whitespace`, and `G13_TASK_PATTERN`, so fences, line endings, and whitespace are handled as in the other document rules.
- The section loop closes an empty section at the next heading, so findings stay in line order without a sort.

#### Typing and API notes

- Fully typed with a `NamedTuple` for the row; no `Any` and no suppression. `PlanGateReport` is imported under `TYPE_CHECKING`, which keeps the import graph acyclic.
- The new public surface is `G14_SEVERITY` and `evaluate_inventory_gates`.

#### Error handling and logging

- Every malformed bullet gives a finding. The function raises nothing and does no I/O.

### TypeScript implementation audit

#### What changed well

- The structure follows the Python module function by function, which makes comparison direct.

#### Type safety and maintainability

- No `any` and no suppression. One tuple assertion follows an explicit length check.
- The case-insensitive placeholder pattern has no `u` flag, so non-ASCII letters do not fold to ASCII; this matches `re.ASCII` in Python.

#### Error handling and logging

- Same behavior as the Python module.

### PowerShell implementation audit

#### What changed well

- Only a test file changed. Each contract sentence is read from the section that must hold it, so text in another section does not satisfy a case.

#### API and safety notes

- Not applicable; no production PowerShell changed.

#### Error handling and logging

- Failed assertions name the file and section.

---

## Test Quality Audit

Every reported condition has passing and failing cases in both runtimes, and whole finding strings are compared.

### Reviewed test and QA artifacts

- `tests/scripts/dev_tools/test_plan_gate_inventory.py` and `extensions/drm-harness/test/lib/validate/plan-gate-inventory.test.ts` — requirements 5 to 17, wiring, and error output; read in full.
- `tests/scripts/dev_tools/test_plan_gate_inventory_parity.py` and its Jest twin — identical inputs and strings.
- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1` — 193 `PCW-INV-` results in the final run, 0 failed.
- `evidence/regression-testing/` — three fail-before records with the expected causes.
- `evidence/qa-gates/coverage-comparison.2026-12-31T20-57.md` — figures recomputed from the raw reports and confirmed.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, or process in the new cases.
- **Isolation:** each case asserts one condition on in-memory text.
- **Speed:** the 852-case pytest selection that includes these files took 4.29 s.
- **Diagnostics:** case names state the condition; failures show the full finding list.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read; the leak scan reports 0 failures |
| No unsafe subprocess or command construction | PASS | The new modules start no process |
| Input validation at boundaries | PASS | Each malformed bullet is reported once |
| Error handling remains explicit | PASS | A G14 finding reaches standard error with exit code 1 |
| Configuration / path handling is safe | PASS | One threshold entry added; no coverage exclusion |
| Regular expression cost | PASS | The patterns have no nested repetition over the same characters |
| Runtime parity | PASS | 20000 generated inputs, 0 mismatches |

---

## Research Log

No external research was required.

---

## Verdict

The implementation matches the spec, and the two runtimes agree. The three Minor findings concern text that does not change behavior and can be fixed on this branch or in a follow-up. The change is ready for the normal pull request flow once the required CI checks pass.
