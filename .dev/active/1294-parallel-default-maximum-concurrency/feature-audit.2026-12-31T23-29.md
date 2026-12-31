# Feature Audit: Parallel default maximum concurrency (Issue #1294)

---

**Audit Date:** 2026-12-31
**Feature Folder:** `.dev/active/1294-parallel-default-maximum-concurrency`
**Base Branch:** `main`
**Head Branch:** `feature/parallel-default-maximum-concurrency-1294`
**Work Mode:** `full-feature`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main` resolved at `4b22c27b750af71025c8acc0ffd8bb72f7852fc8` in the PR context)
- **Head branch/commit:** `feature/parallel-default-maximum-concurrency-1294` (commit `853b3d3cf517bb7f6d64a5834d2477379d6b3524`, PR #1350)
- **Merge base:** `9aec8aca0c049a696bccdf256633b5d6cb268453`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2026-12-31 23:24 UTC for head `853b3d3cf`)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff 9aec8aca0...853b3d3cf`
  - Feature evidence: `.dev/active/1294-parallel-default-maximum-concurrency/evidence/` (baseline, qa-gates, other, regression-testing)
  - Additional evidence: reviewer checks recorded in `policy-audit.2026-12-31T23-29.md` (mirror `cmp`, evidence-location validator, file sizes, config member equality)
- **Feature folder used:** `.dev/active/1294-parallel-default-maximum-concurrency`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-feature`, so `spec.md` and `user-story.md` are the sources; the `issue.md` checkboxes are not authoritative.
- **Scope note:** Full branch diff from the merge base; the changes `main` brought in through `7a9dd904f` are excluded by the three-dot diff. The final-QA evidence was recorded on the tree of `a7597f54c`; later commits change only the feature folder.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1294-parallel-default-maximum-concurrency/spec.md` — `## Acceptance Criteria` (AC-1 to AC-23), `## Definition of Done` (7), `## Seeded Test Conditions` (3)
- `.dev/active/1294-parallel-default-maximum-concurrency/user-story.md` — `## Acceptance Criteria` (US-1 to US-9)

### Acceptance criteria

1. AC-1: `scheduling-mode` resolution: default, flag, directive precedence, and invalid value.
2. AC-2: `parallel-plan` skill and `parallel-planner` agent resolve, pass, and record the mode; `argument-hint` lists `--scheduling`.
3. AC-3: `safety_first` and no-mode output equal the pinned expectations on existing fixtures, with no `cost_class`.
4. AC-4: read-only and mergeable elements are tolerated with cost 0 or 15 and placed in one cohort.
5. AC-5: shared-surface and contract classes; `hard: false`; edge only when cost exceeds benefit.
6. AC-6: each class contributes once.
7. AC-7: tie tolerated; tolerance 0 strict; absent key equals `safety_first`; no aggregate cap.
8. AC-8: benefit from `estimated_minutes` with band fallback.
9. AC-9: hypothesis properties of the speed-first output.
10. AC-10: config readers accept and validate `conflict_tolerance.speed_first`; member byte-equal in both config copies.
11. AC-11: `Get-ParallelDurationEstimate` per-item estimate with measured or default stages.
12. AC-12: remediation minutes median, latest file per issue, skipped malformed entries, no estimate without plan tasks.
13. AC-13: `estimate-durations` reads stage-timing files through the read seam and prints the documented shape.
14. AC-14: `/parallel-add` admission and `test-precedence -Mode speed_first` under the recorded mode.
15. AC-15: drift parity under `speed_first` and absent mode.
16. AC-16: `reuse-edges -Mode` recompute with `scheduling_mode_changed`.
17. AC-17: checkpoint validators in Python and TypeScript accept and reject the new fields with identical messages.
18. AC-18: manifest validators in Python and bash for M10 and M9 `cost_class`.
19. AC-19: `New-ParallelSchedulingRecord` projects the new keys only when present; pinned fixture byte-identical.
20. AC-20: replay fixture of the 2026-11-09 run, both sections, subset relation, Python and PowerShell agreement.
21. AC-21: `max_concurrency` default 32 in Python and bash accessors; bounds unchanged.
22. AC-22: skills and agents state the two-mode rule and the default 32; wording suites pass.
23. AC-23: harness generation has no drift, bundle copies identical, `core.json` lists both new modules, push-down tests pass.
24. DoD-1: Acceptance criteria documented and mapped to tests.
25. DoD-2: Behavior matches acceptance criteria in all documented environments.
26. DoD-3: Tests updated/added.
27. DoD-4: Edge cases and error handling covered by tests.
28. DoD-5: Docs updated (rule source and generated rule, skills, agents, bundle mirrors).
29. DoD-6: Evidence of the replay and of `estimate-durations` output recorded under `<FEATURE>/evidence/other/`.
30. DoD-7: Toolchain pass completed (format, lint, type-check, test).
31. Seeded-1: planner tests for read-only, append-style, and same-function overlaps.
32. Seeded-2: admission tests for a mid-run `parallel-add`.
33. Seeded-3: replay of a recorded serialized run.
34. US-1: a new run records `speed_first`; read-only and mergeable overlaps share a cohort.
35. US-2: no hard class under `speed_first`; one price per class; no aggregate cap.
36. US-3: speed-first decisions record benefit, cost, `cost_class`, and verdict on every record.
37. US-4: duration estimates from measured medians with stated defaults and sources.
38. US-5: owner directive or flag selects `safety_first`, equal to the pre-#1294 output.
39. US-6: running runs keep their recorded mode.
40. US-7: replay shows every pair tolerated and one cohort under `speed_first`.
41. US-8: `max_concurrency` default 32 with bounds unchanged.
42. US-9: skills, agents, and the rule state both modes; mirrors match.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 mode resolution | PASS | `Invoke-ParallelAdmission.SchedulingMode.Tests.ps1`; task-check.P3-T1.2026-12-31T18-36.md | read from executor evidence (final-qc-test-pester.2026-12-31T23-03.md) |  |
| 2 | AC-2 planner instructions and argument-hint | PASS | `parallel-plan/SKILL.md` line 4 lists `--scheduling safety-first|speed-first`; wording suite | `grep -n argument-hint`; final-qc-test-pester.2026-12-31T23-03.md |  |
| 3 | AC-3 safety_first identity | PASS | Existing scheduling and historical-run fixtures unchanged; dispatch leaves the existing branch intact (code review) | final-qc-test-pytest.2026-12-31T23-07.md, final-qc-test-pester.2026-12-31T23-03.md |  |
| 4 | AC-4 read-only and mergeable tolerated | PASS | `speed-first-ac4-read-only-and-mergeable.json` in pytest and Pester | read from executor evidence |  |
| 5 | AC-5 surface and contract classes | PASS | `speed-first-ac5-surfaces-same-file-contract.json` | read from executor evidence |  |
| 6 | AC-6 class counted once | PASS | `speed-first-ac6-class-once.json` | read from executor evidence |  |
| 7 | AC-7 tie, tolerance 0, absent key, no cap | PASS | `speed-first-ac7-*.json`; `test_speed_first_without_key_is_strict_with_no_cost_class` | read from executor evidence |  |
| 8 | AC-8 benefit from estimates | PASS | `speed-first-ac8-benefit.json` | read from executor evidence |  |
| 9 | AC-9 properties | PASS | `test_blast_radius_speed_first_properties.py` | final-qc-test-pytest.2026-12-31T23-07.md |  |
| 10 | AC-10 config member | PASS | `test_blast_radius_config_tolerance_keys.py`, `speed-first-config-errors.json`; reviewer confirmed `conflict_tolerance` equal in both config copies | `json.load` comparison (policy audit 2.7) |  |
| 11 | AC-11 per-item estimate | PASS | `ParallelSchedulingInput.Tests.ps1`; estimate-durations evidence: 230 = 36 x 5 + 17 + 4 + 24 + 5 | read from executor evidence |  |
| 12 | AC-12 remediation median and sample rules | PASS | `ParallelSchedulingInput.Tests.ps1` | final-qc-test-pester.2026-12-31T23-03.md |  |
| 13 | AC-13 estimate-durations subcommand | PASS | Pester with mocked seam; `stage-timing-tree` fixture; estimate-durations.2026-12-31T23-14.md | read from executor evidence |  |
| 14 | AC-14 admission and test-precedence | PASS | `ParallelAdmissionPrecedence.Tests.ps1`, `ParallelAdmissionPrecedenceGate.Tests.ps1` | final-qc-test-pester.2026-12-31T23-03.md |  |
| 15 | AC-15 drift parity | PASS | `test_parallel_drift_scheduling.py`, `ParallelDrift.Tests.ps1`, fixtures under `tests/fixtures/parallel_drift/` | read from executor evidence |  |
| 16 | AC-16 reuse-edges recompute | PASS | `ParallelAdmissionPrecedenceGate.Tests.ps1` | final-qc-test-pester.2026-12-31T23-03.md |  |
| 17 | AC-17 checkpoint validators | PASS | `test_parallel_state_scheduling_fields.py`, `parallel-state-scheduling-fields.test.ts`, both parity suites, 14 fixtures under `tests/fixtures/parallel_state_scheduling/` | final-qc-test-pytest and final-qc-test-jest-extension artifacts |  |
| 18 | AC-18 manifest validators | PASS | `manifest_m9_*` and `manifest_m10_*` fixtures in the shared corpus; parity suites pass in the full runs | final-qc-test-pytest.2026-12-31T23-07.md, final-qc-test-bats.2026-12-31T23-12.md |  |
| 19 | AC-19 durable record projection | PASS | Admission Pester suites with the pinned `seed-scheduling-record.json` | final-qc-test-pester.2026-12-31T23-03.md |  |
| 20 | AC-20 replay fixture | PASS | `harness-learnings-2026-11-09.json`; replay evidence (28 pairs; 8 cohorts against 1) | replay-harness-learnings-2026-11-09.2026-12-31T19-30.md |  |
| 21 | AC-21 default 32 | PASS | `DEFAULT_MAX_CONCURRENCY = 32` (line 73) and `PM_DEFAULT_MAX_CONCURRENCY=32` (line 49); bats cases and corpus | `grep`; final-qc-test-bats.2026-12-31T23-12.md |  |
| 22 | AC-22 skill and agent statements | PASS | Diff read; orchestrator agent lines 231 to 245 state both modes; `parallel-orchestrate` keeps 17 `##` headings; wording suites pass | `grep -c '^## '`; read from executor evidence |  |
| 23 | AC-23 generation, mirrors, pack manifest | PASS | `-Check` no drift; 17 of 17 changed `.claude/` files identical to the bundle copies; `core.json` lines 353 and 377 | `cmp <source> <bundle copy>` |  |
| 24 | DoD-1 AC mapped to tests | PASS | Each AC names its suites; mapped in this table | read from executor evidence |  |
| 25 | DoD-2 behavior in documented environments | PASS | Full local suites on Linux with 0 failures | read from executor evidence | Windows CI jobs are pending at review time (concurrent mode) |
| 26 | DoD-3 tests added | PASS | 12 Python, 10 PowerShell, 3 TypeScript test files and one bats file changed or added | `git diff --name-status` |  |
| 27 | DoD-4 edge and error cases | PASS | Reject fixtures, config-error fixture, tie and tolerance-0 fixtures | read from executor evidence |  |
| 28 | DoD-5 docs updated | PASS | Rule source, generated rule, four skills, two agents, bundle copies | `cmp`; `-Check` |  |
| 29 | DoD-6 replay and estimate-durations evidence | PASS | Both files exist under `evidence/other/` | file listing |  |
| 30 | DoD-7 toolchain pass | PASS | Clean restarted final-QA loop (`final-qc-static-*.2026-12-31T22-47.md`, `final-qc-test-*.md`) | read from executor evidence |  |
| 31 | Seeded-1 planner overlap tests | PASS | AC-4, AC-5, AC-6 fixtures | read from executor evidence |  |
| 32 | Seeded-2 mid-run admission tests | PASS | AC-14 suites | read from executor evidence |  |
| 33 | Seeded-3 replay | PASS | AC-20 fixture and evidence | read from executor evidence |  |
| 34 | US-1 speed-first default and shared cohort | PASS | AC-1, AC-2, AC-4 | see rows 1, 2, 4 |  |
| 35 | US-2 no hard class, once per class, no cap | PASS | AC-5 to AC-8, AC-10 | see rows 5 to 8, 10 |  |
| 36 | US-3 recorded estimates and classes | PASS | AC-9, AC-17 to AC-19 | see rows 9, 17 to 19 |  |
| 37 | US-4 duration estimates | PASS | AC-11 to AC-13 | see rows 11 to 13 |  |
| 38 | US-5 safety-first selection and identity | PASS | AC-1, AC-3 | see rows 1, 3 |  |
| 39 | US-6 recorded mode kept | PASS | AC-14 to AC-16 | see rows 14 to 16 |  |
| 40 | US-7 replay | PASS | AC-20 | see row 20 |  |
| 41 | US-8 default concurrency | PASS | AC-21 | see row 21 |  |
| 42 | US-9 surface statements and mirrors | PASS | AC-22, AC-23 | see rows 22, 23 |  |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 42 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None. CI at the PR head is pending because the review ran concurrently with CI; the orchestrator records the CI results.

**Recommended follow-up verification steps:**

1. Confirm the CI rows of `## CI Cross-check` in the policy audit at head `853b3d3cf`, including the Windows extension and PowerShell jobs.
2. Consider recording the at-least-one-path condition of the shared-module `read_only` rule in the specification or rule text (code review, Info).
3. Calibrating `merge_pass_minutes` and `remediation_minutes` from `observed_resolution` telemetry remains a follow-up, as `user-story.md` `## Non-Goals` states.

---

## Acceptance Criteria Check-off

No source-file checkbox was changed by this review. All 42 criteria evaluated as PASS were already checked by the executor, and the reviewer verified each one against the evidence above.

### Acceptance Criteria Status

- Source: `.dev/active/1294-parallel-default-maximum-concurrency/spec.md`, `.dev/active/1294-parallel-default-maximum-concurrency/user-story.md`
- Total AC items: 42
- Checked off (delivered): 42
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 33 | 33 | 0 | Checkbox-backed: AC-1 to AC-23, 7 Definition of Done items, 3 seeded test conditions |
| `user-story.md` | 9 | 9 | 0 | Checkbox-backed |
