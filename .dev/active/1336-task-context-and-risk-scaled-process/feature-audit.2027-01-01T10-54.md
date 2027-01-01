# Feature Audit: Task context and risk-scaled process (#1336)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1336-task-context-and-risk-scaled-process`
**Base Branch:** `origin/main`
**Head Branch:** `feature/task-context-and-risk-scaled-process-1336`
**Work Mode:** `full-feature`
**Audit Type:** Acceptance re-audit after remediation cycle 2

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `feature/task-context-and-risk-scaled-process-1336` (commit `1efa2fa8416de8153f1ea3337e7634fa2cb3a251`)
- **Merge base:** `7f04459d66987d1e48fb9f80eb36f66c4259aced`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: the JUnit and coverage reports of the cycle 2 gate, CI run 53119834073 on the previous head, and reviewer checks at the head. Cases named below that the cycle 2 selection does not include were read by the previous review in the report of the sync check, and their code and tests are unchanged since
- **Feature folder used:** `.dev/active/1336-task-context-and-risk-scaled-process`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-feature`.
- **Scope note:** full branch diff, 223 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` — 15 criteria
- `user-story.md` — 7 criteria

### Acceptance criteria

`spec.md`:

1. G15 reports each finding of section 1.3 for a new plan, with byte-identical findings in Python and TypeScript from one corpus.
2. G15 exempts each non-code task of section 1.2, and a well-formed block on a code task gives no finding.
3. A plan stamped before the cutoff, with an unrecognized name, or validated without a path gives no G15 finding; a plan stamped exactly at the cutoff is checked, in both zones.
4. The risk rule returns the route and reason of section 2.2 for each signal alone, no signal, and each invalid form, with equal results in Python, TypeScript, and PowerShell from one corpus.
5. Each completion check of section 2.4 gives its exact message in Python, TypeScript, and PowerShell, and a checkpoint without `route_decision` gives no new error.
6. The batch-budget hooks allow a fourth production file under a valid `small` decision, and deny it in direct mode, without a valid decision, and after a signal becomes `true` while the route is still `small`.
7. The small-path text requires task checks, the phase gate, the final QA loop, independent `feature-review`, and CI; the `small` route still requires `feature-review` and `ci_gate`.
8. The Claude small-path text states one combined preflight-and-execute delegation, one planner revision, a halt on a second substantive stop, and the manual bootstrap clause, and no longer states a routine Phase-0-only run.
9. The executor stop hook allows a valid escalation line with unchecked tasks, and refuses it when any one condition of section 4.2 is not met.
10. The completion checks reject an escalated item that ends on `small` and accept the record of an escalated item on `large`; the monotonic hook allows `S2_research` inserted in order; and the orchestrator text states the steps of section 4.3.
11. The gaps of sections 2.4 and 7 are stated in the instruction text or the ledger entry, and the search hits of section 5 each have a recorded disposition.
12. `evidence/other/net-size.<timestamp>.md` reports the measured lines and bytes as section 5 defines.
13. The ledger entry of section 8 exists with its index row, and the process-reduction ledger tests pass.
14. Mirrors, bundles, and generated files match their sources, and the final QA loop passes for Python, TypeScript, and PowerShell with the coverage thresholds met.
15. CI is green on the PR head. (CI-dependent)

`user-story.md`:

16. A new plan is rejected when a code task has no valid context block, and accepted when every code task has one.
17. Existing plans without the block and existing checkpoints without a route decision remain valid.
18. The same recorded risk signals always select the same path, and any true, missing, unknown, or non-boolean signal selects the full path.
19. A low-risk item of more than three production files can complete on the shorter path, which keeps task tests, the final QA loop, independent review, and CI.
20. An item can move from the shorter path to the full path during execution without losing finished tasks, and cannot complete on the shorter path afterwards.
21. The measured change in instruction text size is reported, and process-reduction ledger entry 0020 (or the next free number) records the reduction and how to revert it.
22. CI is green on the PR head. (CI-dependent)

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | spec 1 | PASS | 57 corpus cases in both runtimes; code read | test_plan_gate_context.py; plan-gate-context.test.ts |  |
| 2 | spec 2 | PASS | `CTX[exempt-*]`, `CTX[suffix-*]`, `CTX[three-kinds]`; `_is_code_task` read against section 1.2 | same suites | See the Info row on script-only tasks |
| 3 | spec 3 | PASS | `CTX[ny-*]`, `CTX[utc-*]`, `CTX[no-path]`, `CTX[unrecognized-name]` | same suites |  |
| 4 | spec 4 | PASS | 26 resolver cases, equal in three runtimes | test_orchestrator_state_route_decision.py; its Jest twin; `RD-CORPUS` in the JUnit report |  |
| 5 | spec 5 | PASS | 31 completion cases; `ROUTE[key-absent]`; messages compared with section 2.4 | same suites |  |
| 6 | spec 6 | PASS | `BUD-VALID-SMALL`, `BUD-DIRECT-MODE`, `BUD-NO-RECORD`, `BUD-SIGNAL-TRUE` on Claude and Codex | JUnit report: 124 `BUD-` cases passed |  |
| 7 | spec 7 | PASS | `RSR-SMALL-CONTROLS`, `RSR-ROUTE-CONFIG`, `test_small_route_completion_requires_ci_gate`; cycle 1 changed only the two route descriptions | JUnit report; final-pytest |  |
| 8 | spec 8 | PASS | The one section read in full; `RSR-SMALL-*`, `RSR-BOOTSTRAP`, `RSR-NO-PHASE0-ONLY` | JUnit report; repository search |  |
| 9 | spec 9 | PASS | 3 allowed forms, 7 signals, 17 refusals | JUnit report: 30 `ESC-` cases passed | Each condition of section 4.2 has a refused row |
| 10 | spec 10 | PASS | `ROUTE[escalated-*]`, both `S2_research` cases, `RSR-ORCH-ESCALATION-STEPS` | JUnit report; final-pytest |  |
| 11 | spec 11 | PASS | `RSR-GAPS`; 581 hits with a disposition; `search-dispositions.2027-01-01T08-36.md` states both memory files as updated | files read; independent search |  |
| 12 | spec 12 | PASS | Recomputed by the previous review: equal; the merge base and the instruction text are unchanged since | git diff -U0 per file |  |
| 13 | spec 13 | PASS | Entry, index row, and patch exist; the ledger chain suite passes in the cycle 2 gate | git apply -R --check |  |
| 14 | spec 14 | PASS | No generator drift in the cycle 2 gate; the reviewer compared all 37 mirrored files: identical; final artifacts meet the thresholds; direct checks report 0 findings for the PowerShell files below dot folders | byte comparison; final artifacts; phase-gate.P1.2027-01-01T10-50.md | The PowerShell static part of the full run skipped dot folders; the direct checks supply it |
| 15 | spec 15 | UNVERIFIED | CI run 53128185217 on the head was in progress | gh pr view 1361 | CI-dependent; verified at S9 |
| 16 | user story 1 | PASS | `test_plan_subcommand_reports_g15_for_new_plans_only` and the corpus | final-pytest |  |
| 17 | user story 2 | PASS | `CTX[ny-before]`, `CTX[utc-before]`, `CTX[no-path]`, `ROUTE[key-absent]` | final-pytest; JUnit report |  |
| 18 | user story 3 | PASS | Pure function; resolver corpus | final-pytest; JUnit report | No shipped Claude instruction bypasses the signals any longer |
| 19 | user story 4 | PASS | `BUD-VALID-SMALL`; `test_small_route_completion_requires_ci_gate`; small-path text | JUnit report; final-pytest |  |
| 20 | user story 5 | PASS | `ESC-VALID`; `ROUTE[escalated-small-rejected]`; planner keeps checked tasks by contract text | JUnit report; final-pytest |  |
| 21 | user story 6 | PASS | Size report and ledger entry 0020 with revert steps | git diff -U0; git apply -R --check |  |
| 22 | user story 7 | UNVERIFIED | CI run 53128185217 on the head was in progress | gh pr view 1361 | CI-dependent; verified at S9 |

### Requirement test inventory

The reviewer checked all 115 rows of the plan: every named corpus case and test exists, and `PCW-INV-PHASE0-ONCE-CLAUDE` is a data-driven name of `planning-contract-wording.Tests.ps1`. The corpora and the new suites assert their requirement. The three `NO-TEST:` reasons hold:

- R-097 (a disposition for each search hit): the record exists and is complete. The record stamped 2027-01-01T08-36 corrects the one disposition that the earlier review refused.
- R-099 (size report): the previous review repeated the measurement, and it matched.
- R-103 (the eligibility function is not edited): the diff lists neither file.

The five rows of the cycle 2 plan hold. R-002 names `BUD-NAME-CASE`, whose cases pass in the JUnit report; R-003 names the parity suite, which passes; R-005 names the ledger chain suite, which passes. R-001 and R-004 carry `NO-TEST:` reasons: both are analyzer and gate results, and the gate artifact records them.

The five rows of the cycle 1 plan also hold. R-001, R-002, R-004, and R-005 name `RSR-MEMORY-RISK-RULE`, `RSR-LEDGER-ENTRY`, and `RSR-ROUTE-DESCRIPTION`, which the previous review read as passed. R-003 is an evidence file and exists.

### Specification text outside the criteria

`spec.md` section 5: "The change updates every statement that a search for `1-3`, `1–3`, `Phase 0 only`, and `file-count driven` shows to be false". This is met. Cycle 1 corrected the shipped orchestrator memory note and its index line, and the reviewer's own search found no other false statement on the Claude side.

---

## Summary

**Overall Feature Readiness:** READY; merge waits for CI

**Criteria summary:**
- **PASS:** 20 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 2 criteria, both CI-dependent
- **FAIL:** 0 criteria

**Top gaps:**

1. CI on the head had not finished.

**Recommended follow-up verification steps:**

1. Confirm the required CI checks at the pull request head and then check off the two CI-dependent criteria.
2. Merge before the G15 cutoff, or check open parallel plans stamped after it.

---

## Acceptance Criteria Check-off

The 20 passing criteria were already checked. This review confirms each one and changed no criterion. The two CI-dependent criteria stay unchecked.

### Acceptance Criteria Status

- Source: `.dev/active/1336-task-context-and-risk-scaled-process/spec.md` and `.dev/active/1336-task-context-and-risk-scaled-process/user-story.md`
- Total AC items: 22
- Checked off (delivered): 20
- Remaining (unchecked): 2
- Items remaining: "CI is green on the PR head. (CI-dependent)" in each file

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 15 | 14 | 1 | Checkbox-backed |
| `user-story.md` | 7 | 6 | 1 | Checkbox-backed |
