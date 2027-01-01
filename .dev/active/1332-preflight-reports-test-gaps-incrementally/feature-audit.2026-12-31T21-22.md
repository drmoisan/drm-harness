# Feature Audit: Preflight reports test gaps incrementally (#1332)

**Audit Date:** 2026-12-31
**Feature Folder:** `.dev/active/1332-preflight-reports-test-gaps-incrementally`
**Base Branch:** `main`
**Head Branch:** `bug/preflight-reports-test-gaps-incrementally-1332`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (commit `9aec8aca0c049a696bccdf256633b5d6cb268453`)
- **Head branch/commit:** `bug/preflight-reports-test-gaps-incrementally-1332` (commit `8a1e6fbf6de6b32d4faa187219cb5deb15351c9a`, pull request #1344)
- **Merge base:** `9aec8aca0c049a696bccdf256633b5d6cb268453`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage and JUnit reports, and reviewer checks at the head
- **Feature folder used:** `.dev/active/1332-preflight-reports-test-gaps-incrementally`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** full branch diff, 106 files.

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
10. AC-10: Ledger entry 0018, its stored patch, and its index row exist, the reduction commit's subject carries the entry's `reduction:` token, and `ProcessReductionChain.Ledger.Tests.ps1` passes on the final tree.
11. AC-11: Fail-before evidence for the new G14 and wording tests is recorded under `evidence/regression-testing/`.
12. AC-12: The new modules meet the repository coverage thresholds, and `jest.config.cjs` carries a threshold entry for the TypeScript module.
13. AC-13: The replay comparison described in `## Test Strategy` is recorded under `evidence/other/`. This criterion is met by the complete record, whatever the comparison shows. If the replay cannot run, the record states the reason.
14. AC-14: The formatting, linting, type-checking, and test stages for Python, TypeScript, and PowerShell pass in one clean pass.
15. AC-15 (CI-dependent): All required CI checks pass at the pull request head.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | R-006 to R-069 and R-141 matched in both suites; final runs have 0 failures | read tests; match rows to JUnit |  |
| 2 | AC-2 | PASS | 8 parity rows; 20000 generated inputs give 0 mismatches | test_plan_gate_inventory_parity.py and its Jest twin |  |
| 3 | AC-3 | PASS | `test_g14_no_section_gives_no_finding`; the diff changes no G1 to G13 expected finding | git diff on the test tree | Documentation literals moved to G14, which AC-7 requires |
| 4 | AC-4 | PASS | `test_cli_rejects_plan_with_g14_finding`; `test_validate_artifact_rejects_plan_with_g14_finding` | final pytest and Jest gates |  |
| 5 | AC-5 | PASS | Both contracts read against requirements 18 to 27; `PCW-INV-` cases for each sentence | planning-contract-wording.Tests.ps1 |  |
| 6 | AC-6 | PASS | Contract sentences ONE-ROW, OLD-PLANS, and GOVERNS; executor and review sentences on all surfaces | planning-contract-wording.Tests.ps1 |  |
| 7 | AC-7 | PASS | Rule table row, severity section, and shipped set; both contracts state G1 through G14 | test_plan_gate_document_docs.py and test_plan_gate_scratch_docs.py |  |
| 8 | AC-8 | PASS | Reviewer run at the head: both checks exit 0; 24 bundle copies identical | Invoke-HarnessGeneration.ps1 -Check; generate_codex_agent_variants --check; cmp |  |
| 9 | AC-9 | PASS | No hook or tool schema path in the diff; `scope-check.2026-12-31T20-58.md` lists the lines that hold a signal literal | git diff --name-only |  |
| 10 | AC-10 | PASS | Commit 5122cad36 holds the entry, patch, and index row; the chain and index tests exit 0 in the review re-run at the head | launcher pester -TestPath |  |
| 11 | AC-11 | PASS | Three artifacts under `evidence/regression-testing/`, each with the expected cause | read artifacts |  |
| 12 | AC-12 | PASS | Python 100% lines and branches; TypeScript 100% lines, 97.5% branches; threshold entry present | read raw coverage reports |  |
| 13 | AC-13 | PASS | `replay-1298-comparison.2026-12-31T21-10.md` records the plan version, all 55 findings, and a result for each of the six listed gaps | sha256sum of the plan and spec at commit 51044201f | The result was five of six. The criterion is met by the complete record |
| 14 | AC-14 | PASS | Three final static artifacts and three final test artifacts, one pass, no rewrite | read artifacts |  |
| 15 | AC-15 (CI-dependent) | UNVERIFIED | CI was running at the reviewed head; the language checks were pending | gh pr checks 1344 | CI-dependent; the orchestrator checks it off after the CI gate |

### Requirement test inventory

The reviewer checked the 141 rows of `## Requirement Test Inventory` in the plan. All 136 `TEST:` rows match a test that exists and passed in the final runs or, for the Jest-only rows, a test read in the source of a suite with 0 failures. The assertions of the new tests were read against their requirements. The five `NO-TEST:` reasons hold:

- R-101 is model behavior; the replay record now exists and shows one missed gap.
- R-136 and R-137 are properties of the commit history and the branch diff; the reviewer confirmed both with git.
- R-138 is a past state; the fail-before artifacts record it.
- R-139 is a gate measurement; the reviewer confirmed the figures.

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

1. Confirm the required CI checks at the final pull request head, then check off AC-15.
2. Consider the three Minor findings of the code review on this branch or in a follow-up.

---

## Acceptance Criteria Check-off

AC-13 was checked off in `spec.md` by this review. AC-1 to AC-12 and AC-14 were already checked, and this review confirms them. AC-15 stays unchecked. The edit is not committed.

### Acceptance Criteria Status

- Source: `.dev/active/1332-preflight-reports-test-gaps-incrementally/spec.md`
- Total AC items: 15
- Checked off (delivered): 14
- Remaining (unchecked): 1
- Items remaining: AC-15 (CI-dependent): All required CI checks pass at the pull request head.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 15 | 14 | 1 | Checkbox-backed |
