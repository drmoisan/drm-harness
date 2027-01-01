# Feature Audit: Preflight reports test gaps incrementally (#1332)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1332-preflight-reports-test-gaps-incrementally`
**Base Branch:** `main`
**Head Branch:** `bug/preflight-reports-test-gaps-incrementally-1332`
**Work Mode:** `full-bug`
**Audit Type:** Re-audit after remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `main` (commit `63bd5c69db1142bf45ee8a3924a0d01cccce8a6d`)
- **Head branch/commit:** `bug/preflight-reports-test-gaps-incrementally-1332` (commit `0a6512cf7d954ff67aeba355a582ece10dd56d48`, pull request #1344)
- **Merge base:** `63bd5c69db1142bf45ee8a3924a0d01cccce8a6d`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage reports and reviewer checks at the head
- **Feature folder used:** `.dev/active/1332-preflight-reports-test-gaps-incrementally`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** full branch diff, 179 files. The own change of #1332 is the 121-file diff from `651674c511f9308c63a4aee7eec92b12c6ef9431`.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` — only source

### Acceptance criteria

1. AC-1: Python and TypeScript unit tests cover every requirement under `### G14 predicate` and pass.
2. AC-2: Parity tests pass and show identical G14 finding strings in both runtimes for the same inputs.
3. AC-3: A plan with no inventory section produces no G14 finding, and the existing G1 to G13 tests pass with no change to their expected findings, including those for G13.
4. AC-4: The Python CLI and the TypeScript validator both reject a plan that has a G14 finding.
5. AC-5: Both contracts state the requirements under `### Preflight`, including the definition of "can own", and wording tests assert this.
6. AC-6: The contract states requirements 28 and 29, the executor agents state requirement 30, and the feature-review agents state requirement 31 with the Blocking severity; wording tests assert each.
7. AC-7: The plan-acceptance-gates rule and both contracts document G14 and state the shipped set as G1 through G14, and the documentation tests pass.
8. AC-8: The harness generation check, the Codex variant check, and the push-down resource contract tests pass, showing that generated files and bundle copies match their sources.
9. AC-9: The branch diff against `main` changes no file under `.claude/hooks/` or `.codex/hooks/`, no preflight signal, and no MCP tool schema.
10. AC-10: Ledger entry 0019, its stored patch, and its index row exist, the reduction commit's subject carries the entry's `reduction:` token, and `ProcessReductionChain.Ledger.Tests.ps1` passes on the final tree.
11. AC-11: Fail-before evidence for the new G14 and wording tests is recorded under `evidence/regression-testing/`.
12. AC-12: The new modules meet the repository coverage thresholds, and `jest.config.cjs` carries a threshold entry for the TypeScript module.
13. AC-13: The replay comparison described in `## Test Strategy` is recorded under `evidence/other/`. This criterion is met by the complete record, whatever the comparison shows. If the replay cannot run, the record states the reason.
14. AC-14: The formatting, linting, type-checking, and test stages for Python, TypeScript, and PowerShell pass in one clean pass.
15. AC-15 (CI-dependent): All required CI checks pass at the pull request head.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | Both inventory unit suites pass at the head | review pytest and Jest runs | No G14 code line changed in this cycle |
| 2 | AC-2 | PASS | 12 shared parity rows, four of them new, with equal finding strings | test_plan_gate_inventory_parity.py and its Jest twin |  |
| 3 | AC-3 | PASS | `test_g14_no_section_gives_no_finding`; the plan-gate suites of G1 to G13 pass | review pytest and Jest runs |  |
| 4 | AC-4 | PASS | Wiring cases of both unit suites | review pytest and Jest runs |  |
| 5 | AC-5 | PASS | Both merged contracts read against requirements 18 to 27; `PCW-INV-` cases pass in the gate | planning-contract-wording.Tests.ps1 | Withdrawn change E is not part of this criterion |
| 6 | AC-6 | PASS | Requirements 28 to 31 are present in the merged contracts, executors, and review agents | planning-contract-wording.Tests.ps1 |  |
| 7 | AC-7 | PASS | Rule file and both contracts state G1 through G14 | test_plan_gate_document_docs.py and test_plan_gate_scratch_docs.py |  |
| 8 | AC-8 | PASS | Reviewer run: both checks exit 0, and 24 bundle copies are identical; push-down contract tests pass in the gate | Invoke-HarnessGeneration.ps1 -Check; generate_codex_agent_variants --check; cmp |  |
| 9 | AC-9 | PASS | No hook or tool schema path in the diff against `main` | git diff --name-only | Also holds with the files of #1335 |
| 10 | AC-10 | PASS | Entry 0019, patch, and index row exist; commit d30229452 has `reduction: 0019` in its subject; the patch reverse-applies at the head; the chain tests passed on the same tree outside the feature folder | git apply -R --check; task-check.P3 and remediation gate | Two earlier commits of this branch carry `reduction: 0018`, which was the number at that time |
| 11 | AC-11 | PASS | Three artifacts under `evidence/regression-testing/`, unchanged | read artifacts |  |
| 12 | AC-12 | PASS | Python 100% lines and branches; TypeScript 221/221 lines and 38/39 branches; threshold entry kept after the merge | read raw coverage reports | The 0.07-point difference is not a loss of coverage |
| 13 | AC-13 | PASS | `replay-1298-comparison.2026-12-31T21-10.md`, unchanged | read artifact |  |
| 14 | AC-14 | PASS | `remediation-gate.2027-01-01T03-18.md`: every stage exits 0 and rewrites nothing | read artifact | Selection form, as the contract requires for a cycle. The full local runs are those of 2026-12-31T20-57 |
| 15 | AC-15 (CI-dependent) | UNVERIFIED | CI was running at the reviewed head; the Python coverage and PowerShell checks were pending | gh pr checks 1344 | Class `awaiting_ci`; the orchestrator confirms it at S9 |

### Changes to the spec in this cycle

The reviewer compared `spec.md` with the version at the earlier reviewed head.

- **Acceptance criteria:** the only text change is the ledger number in AC-10, from 0018 to 0019. The spec already said to use the next free number when 0018 is taken on `main`, so the meaning is unchanged. AC-13 and AC-15 changed from unchecked to checked.
- **Scope, ledger, and risk text:** the same renumbering.
- **Design:** change E is withdrawn, because #1335 governs that text. No acceptance criterion and no numbered requirement depended on it.

### Requirement test inventory

The reviewer checked the 15 rows of the remediation plan. The named tests of the ten `TEST:` rows (R-002, R-004, R-005, R-007 to R-011, R-014, and R-015) exist and passed in the gate. The five `NO-TEST:` reasons hold:

- R-001: both merge commits have two parents, and neither side was rebased.
- R-003: current citations name 0019; the remaining 0018 texts are records.
- R-006: the 64 patch paths equal the own changed paths, and the commit has the reduction line.
- R-012: the reviewer repeated the comparison and found no contradiction among the files it covers.
- R-013: the stand-in sentence is absent from the entry.

Of the 141 rows of the first plan, R-127 refers to withdrawn change E (Info finding in the code review), and R-133 now applies to entry 0019. The others were checked by the earlier review, and no code they test changed.

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 14 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 1 criterion (AC-15, CI-dependent)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None in the delivered work. AC-15 waits for CI.

**Recommended follow-up verification steps:**

1. Confirm the required CI checks at the final pull request head.
2. Merge #1345 first. If it changes before its merge, merge it again here and regenerate patch 0019.

---

## Acceptance Criteria Check-off

All 15 criteria were already checked in `spec.md`. This review confirms AC-1 to AC-14 and changes no checkbox. AC-15 was checked from the earlier head; its result for this head is pending.

### Acceptance Criteria Status

- Source: `.dev/active/1332-preflight-reports-test-gaps-incrementally/spec.md`
- Total AC items: 15
- Checked off (delivered): 15
- Remaining (unchecked): 0
- Items remaining: none; AC-15 must be confirmed by CI for the reviewed head

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 15 | 15 | 0 | AC-15 awaits CI confirmation at this head |
