# Feature Audit: Write-set derivation of read_paths (Issue #1288)

---

**Audit Date:** 2026-12-31
**Feature Folder:** `.dev/active/1288-blast-radius-counts-read-only-citations`
**Base Branch:** `main`
**Head Branch:** `bug/blast-radius-counts-read-only-citations-1288`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main`, commit `e263b616525934a2f9b958e7e3bde4051e751574`)
- **Head branch/commit:** `bug/blast-radius-counts-read-only-citations-1288` (commit `e926e2548d8b1c1b7f64eb8e7d681ad021185024`)
- **Merge base:** `e263b616525934a2f9b958e7e3bde4051e751574`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff e263b6165..e926e2548`
  - Feature evidence: `.dev/active/1288-blast-radius-counts-read-only-citations/evidence/`
  - Additional evidence: `.dev/active/1288-blast-radius-counts-read-only-citations/evidence/qa-gates/review-rerun.2026-12-31T17-55.md`
- **Feature folder used:** `.dev/active/1288-blast-radius-counts-read-only-citations`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** Full branch diff. The PR context artifacts name the reviewed head.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1288-blast-radius-counts-read-only-citations/spec.md` — only source

### Acceptance criteria

1. A Pester case in a new write-set `Describe` of `tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1` passes, asserting that a radius path cited only in the body of an `Update` task and absent from a well-formed `## Write Set` is returned by `Get-BlastRadiusReadOnlyPath` as read-only.
2. A Pester case passes asserting that a radius path cited only in plan prose outside every task window, and absent from a well-formed `## Write Set`, is returned as read-only.
3. A Pester case passes asserting that a radius path equal to a `## Write Set` entry is not returned as read-only.
4. A Pester case passes asserting that a glob radius entry overlapping a literal `## Write Set` entry, and a literal radius path covered by a glob `## Write Set` entry, are not returned as read-only.
5. A Pester case passes asserting that the item's feature-folder glob is never returned as read-only, even when it is absent from the `## Write Set`.
6. Pester cases pass asserting that an absent section, an empty section, a duplicated `## Write Set` heading, and an entry token containing whitespace each produce the same result as the title heuristic for the same plan text.
7. A Pester case passes asserting that a trailing parenthetical (`create`, `modify`, `delete`) on an entry does not change the decision, and that plan text with CRLF line endings is parsed the same as LF text.
8. A Pester case passes asserting that write-set output follows `RadiusPath` order without repeats.
9. Every existing case of `Describe 'Read-only path derivation'`, including `rejects a path named by an Update task`, passes without modification.
10. A new case in `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1` passes, asserting that `access-paths` returns write-set-derived `read_paths` for an item whose mocked plan text carries a `## Write Set`; the existing case `access-paths returns derived read paths per item` passes unchanged.
11. A reproduction test passes in which the issue's items each cite `config/poshqc-coverage.json`, `config/ci-docs-only-paths.json`, and `.claude/lib/docs/Invoke-DocsCommand.ps1` only in write-task bodies or prose and declare their own writes in a `## Write Set`: the cited files are derived read-only for every item, `Get-BlastRadiusConflictEdge` under the committed weights of `config/blast-radius.json` returns no edge among the items, and every item falls into the same cohort.
12. A test asserts that `blast_radius.paths` for a plan carrying a `## Write Set` is identical to the radius derived for the same plan without the section (the write set never narrows the radius).
13. The unreadable-plan-path case of `access-paths` still exits 1 with the `parallel admission failed: ` prefix, and no new rejection code is introduced.
14. `.claude/skills/parallel-plan/SKILL.md` `### Planner procedure` states that `access-paths` derives `read_paths` from the plan's `## Write Set` when present, that declaring read citations through the write set is the sanctioned mechanism, and that the radius is not narrowed; the tokens `derive read_paths with access-paths` and `with a one-line rationale per path` remain present.
15. `.claude/agents/parallel-planner.md` states the same write-set mechanism while retaining the statement that the configured tolerance is the only sanctioned relaxation of an edge and that a radius is never hand-narrowed.
16. `.claude/skills/parallel-add/SKILL.md` wording on `read_paths` derivation is consistent with the write-set mechanism.
17. `scripts/harness-generation/sources/rules/parallel-orchestration.md` (`**Soft-overlap handling.**`) describes write-set derivation of `read_paths`, keeps the token `never removes it from blast_radius.paths`, and `.claude/rules/parallel-orchestration.md` and its bundle copy are produced by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, not by hand edits.
18. `.claude/skills/atomic-plan-contract/SKILL.md`, `.agents/skills/atomic-plan-contract/SKILL.md`, `extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md` each define the optional `## Write Set` section under `## Canonical Plan Format`, including the entry format, the well-formedness rule, and the fallback behavior.
19. `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md`, `.dev/templates/bug/plan.yyyy-MM-ddTHH-mm.md`, `.dev/templates/refactor/plan.yyyy-MM-ddTHH-mm.md`, and their copies under `extensions/drm-harness/resources/feature-templates/` each carry a `## Write Set` section placeholder.
20. Residuals R1, R2, and R3 are recorded as follow-up candidates (non-goals) in the feature's review or PR description.
21. `extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusAccess.psm1` (and any new blast-radius module with its `pack-manifests/core.json` entry) is byte-identical to its source, and `test_push_down_claude_resource_contracts.py` and `test_push_down_claude_pack_manifest_completeness.py` pass (plus `test_push_down_pack_manifest_dependency_closure.py` when a new module is added).
22. The bundle copies of `parallel-plan`, `parallel-add`, `parallel-planner`, and the `atomic-plan-contract` skills match their sources, and `test_push_down_codex_and_agents_resource_contracts.py` and `test_push_down_codex_and_agents_pack_manifest_completeness.py` pass.
23. `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` reports no drift, and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` passes.
24. `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`, `planning-contract-wording.Tests.ps1`, `test-cadence-wording.Tests.ps1`, `runtime-tier-wording.Tests.ps1`, and `parallel-gate-wording.Tests.ps1` pass, and the pinned sentence `Hard classes are always edges` is unchanged.
25. The plan-template suites `tests/scripts/dev_tools/test_new_active_feature_folder_part2.py` and `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py`, together with `test_claude_rules_frontmatter.py` and `test_push_down_issue_824_follow_ups.py`, pass.
26. No change is made to `Get-BlastRadius`, `Get-WriteIntentPlanPath`, `Get-BlastRadiusConflictEdge`, `Get-BlastRadiusPairDecision`, `.claude/lib/bash/compute-cohorts.sh`, or `scripts/dev_tools/_blast_radius_scheduling.py`, and no logic is added to `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`.
27. Changed lines in `BlastRadiusAccess.psm1` (and any new module) are covered, and its line coverage meets the repository threshold against the `Phase 0 baseline`.
28. Full toolchain pass completed for every language in scope (format, lint, type-check where applicable, tests) in one clean pass.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | Task-body citation is read-only | PASS | BlastRadiusAccess.Tests.ps1: derives a path cited only in an Update task body | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 2 | Prose citation is read-only | PASS | BlastRadiusAccess.Tests.ps1: derives a path cited only in plan prose | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 3 | Path equal to an entry is written | PASS | BlastRadiusAccess.Tests.ps1: keeps a path equal to a write-set entry written | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 4 | Overlap in both directions is written | PASS | BlastRadiusAccess.Tests.ps1: the two overlap cases | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 5 | Feature-folder glob is never read-only | PASS | BlastRadiusAccess.Tests.ps1: never derives the feature-folder glob | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 6 | Absent and malformed sections fall back | PASS | BlastRadiusAccess.Tests.ps1: falls back to the title heuristic, eight shapes | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 7 | Parenthetical ignored; CRLF equals LF | PASS | BlastRadiusAccess.Tests.ps1: the two named cases | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 8 | RadiusPath order without repeats | PASS | BlastRadiusAccess.Tests.ps1: returns write-set paths in RadiusPath order without repeats | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 9 | Existing derivation cases unchanged | PASS | The diff only appends a new `Describe` and edits the file help; the existing cases pass | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 10 | access-paths returns write-set paths | PASS | PrecedenceGate suite: access-paths derives read paths from a plan write set; the existing case is unchanged | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 11 | Issue reproduction yields one cohort | PASS | Reproduction suite: read_paths equal the three shared files and there is no edge. The test asserts zero edges; one cohort follows because coloring uses only keys and edges | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 12 | Radius identical with and without the section | PASS | Reproduction suite: keeps blast_radius.paths unchanged when a write set is added | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 13 | Unreadable plan path exits 1 | PASS | PrecedenceGate suite: exit 1, prefix, no rejection code | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 14 | parallel-plan wording | PASS | Diff read; pinned tokens pass in the wording suite | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 15 | parallel-planner wording | PASS | Diff read; line 234 keeps the only-sanctioned-relaxation statement | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 16 | parallel-add wording | PASS | Diff read; consistent with the mechanism | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 17 | Rule source and generated copies | PASS | Source diff read; the generation gate passes; scope-check.2026-12-31T17-37.md | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 18 | Contract in four copies | PASS | Diff read; both source and bundle pairs identical | `cmp <source> <bundle copy>` |  |
| 19 | Template placeholder in six files | PASS | Diff read; three pairs identical | `cmp <source> <bundle copy>` |  |
| 20 | R1, R2, R3 recorded | PASS | self-review.2026-12-31T17-39.md, `## Follow-up candidates`, and the Summary of this audit | read from executor evidence |  |
| 21 | Module mirror and push-down contracts | PASS | Copies identical; phase-gate.P3.2026-12-31T17-22.md (whole tests/scripts/dev_tools folder) | `cmp <source> <bundle copy>` |  |
| 22 | Skill and agent bundle copies | PASS | Copies identical; phase-gate.P3.2026-12-31T17-22.md | `cmp <source> <bundle copy>` |  |
| 23 | Generator check and repository gate | PASS | scope-check.2026-12-31T17-37.md; the gate suite passes in the review re-run | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 24 | Runtime wording suites | PASS | phase-gate.P3.2026-12-31T17-22.md (whole claude-runtime folder); the pinned sentence is present once in the rule | read from executor evidence |  |
| 25 | Plan-template suites | PASS | phase-gate.P3.2026-12-31T17-22.md (whole tests/scripts/dev_tools folder) | read from executor evidence |  |
| 26 | Excluded functions and files unchanged | PASS | None of the named files is in the branch diff | `git diff --name-only` |  |
| 27 | Changed lines covered | PASS | 109 of 109 lines, recomputed from the shard reports; baseline 66 of 66 | launcher `pester -TestPath` (review-rerun.2026-12-31T17-55.md) |  |
| 28 | Full toolchain pass in one clean pass | UNVERIFIED | Format, lint, and pytest passed. The full Pester gate exited 1 on one environment failure, also in the baseline; it passes with `python` on PATH | CI at the PR head | CI-dependent; stays unchecked |

---

## Summary

**Overall Feature Readiness:** PASS, with one criterion that depends on CI

**Criteria summary:**
- **PASS:** 27 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 1 criterion
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None that requires a change on the branch. Criterion 28 needs a clean full pass, which this machine cannot produce because it has no command named `python`. It is treated as CI-dependent under the acceptance-criteria tracking rules, so it is not a remediation trigger.

**Recommended follow-up verification steps:**

1. After CI is green at the PR head, the item's orchestrator checks off criterion 28 in `spec.md` and re-runs the CI gate on the new head.
2. Carry the residuals into the pull request description as non-goals: R1, hard shared-surface classes ignore `read_paths`; R2, the module term of `Get-BlastRadiusPairCost` ignores access; R3, no owner override of the cohort assignment.
3. Consider a follow-up issue for the path-form finding in the code review.

---

## Acceptance Criteria Check-off

No source-file checkbox was changed by this review. The 27 criteria evaluated as PASS were already checked, and the reviewer verified each one. Criterion 28 stays unchecked.

### Acceptance Criteria Status

- Source: `.dev/active/1288-blast-radius-counts-read-only-citations/spec.md`
- Total AC items: 28
- Checked off (delivered): 27
- Remaining (unchecked): 1
- Items remaining: Full toolchain pass completed for every language in scope (format, lint, type-check where applicable, tests) in one clean pass.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 28 | 27 | 1 | Checkbox-backed; the remaining item is pending CI |
