# Code Review: Pester slow files and lane tags (#1307), re-audit after remediation cycle 2

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1307-pester-slow-files-and-lane-tags`
**Base Branch:** `main` (merge base `5435fdaaa661a1fcdec4ca673a41a649bc59a252`)
**Head Branch:** `bug/pester-slow-files-and-lane-tags-1307` (`dd3eb14988290d9103a8ca109236e96f292efa84`)
**Review Type:** Re-review after remediation cycle 2

---

## Executive Summary

**What changed:**
Cycle 2 merges `main` (#1370) into the branch, restores the sort order of the epic-state guard helper (CR-8), and skips a load call without an argument (CR-10). The review covers the full branch diff of 187 files: 79 outside the feature folder and 108 inside it.

**Top 3 risks:**
1. The workflow change is large, and the merge of #1370 touched the same steps. The workflow passed in CI run 53242683843 on this head.
2. Two files of the outlier file set are above 60 s in the CI shards of this head, so AC-17 is not met (CR-11). Rule R1 of the spec permits this as a recorded residual.
3. The concurrent runner of #1370 raises the time of a single file, so files near the limit can cross it from run to run.

**PR readiness recommendation:** **Go.** No finding stops the merge. CR-11 needs a follow-up issue.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Major | `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1`, `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | shards 6 and 5 | CR-11, does not stop the merge: the files take 91.3 s and 64.6 s on this head. AC-17 requires less than 60 s. | File the follow-up issue of R1 with these figures, leave AC-17 unchecked, and add the figures to `evidence/regression-testing/`. | R1 permits a residual after one further pass. The pass was made and the attribution is recorded for both files. The follow-up issue was not found. | JUnit files of run 53242683843; `evidence/regression-testing/runtime-local-after.2027-01-01T22-53.md` |
| Minor | `.claude/skills/atomic-plan-contract/SKILL.md` | bullet "Name the runner and job for a Pester acceptance criterion" | CR-3 (open): the bullet does not name the integration-lane job. | Add the lane job in a follow-up, with the bundle copy. | A planner that reads only this bullet would name a shard for a lane file. | First review |
| Info | `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`, `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` | shards 3 and 6 | CR-4 (updated): these files take 71.0 s and 61.8 s. They are not in the outlier file set of AC-17, but they can make `OUTLIERS_OK` of AC-23 fail. | Include both in the follow-up of CR-11. | On `main` they took 97.7 s and 56.7 s with the same runner. The second file is not changed by this branch. | JUnit files of runs 53242683843 and 53230316499 |
| Info | `EpicStateIsolation.*.Helpers.ps1` | memos | CR-5 (open): results are returned by reference, and the memos have no size limit. | No action. | No caller writes to a result, and a dot-source releases the memory. | Earlier reviewer measurement |
| Info | `.github/workflows/_poshqc.yml` | aggregator step "Require the static and shard jobs to succeed" | CR-6 (open): the step name does not mention the lane job. | Rename it in a later change of the workflow. | The step itself checks the lane job. | Reviewer reading |

No file-size Warning: the largest changed file has 699 logical lines.

---

## Implementation Audit

### Findings of the previous review

| Finding | State | Basis |
|---|---|---|
| CR-7, merge conflict | Resolved | GitHub reports `MERGEABLE`; the merged files were compared with both parents |
| CR-8, lost sort order | Resolved | The call casts both arguments to `[System.Array]`; comparison below |
| CR-9, no green run | Resolved: the run finished with success on this head | Run 53242683843 |
| CR-10, null load argument | Resolved | The null argument is skipped again; comparison below |

### PowerShell implementation audit

#### Guard helpers

The reviewer wrote a second input generator that does not use the executor's generator, and ran the merge-base helpers and the head helpers over the same suites. The forms include `begin`, `process`, and `end` blocks in different orders, traps, nested functions, quoted names and names with backticks, load calls without an argument, closures with cycles, duplicate library names, and parse errors.

| Seeds | Suites | Differences |
|---|---|---|
| 41 to 48 | 4,000 | 0 |

The inputs reached every finding kind, including `order violated`, a missing `Mock`, a missing `-ModuleName`, an import without `-Force`, and a hook without a dot-source. The four new cases (`BC-ORDERED-COMMAND`, `BC-END-BEFORE-BEGIN`, `BC-TRAP-ORDER`, and the `F-3` case) cover the two defects.

#### Production modules

The reviewer read the changed modules again and found no new defect. `Select-PoshQCLaneIncludedTestFile` throws when no file matches (`TLI03-NO-LANE-FILE`), so an empty lane fails the job. `Test-PoshQCLaneCompleteness` rejects duplicate, missing, and extra files.

### Workflow audit

- The shard step keeps the call of #1370 and adds `-ExcludeTestFileSuffix $laneSuffixes`. The suffixes come from the repository policy.
- The lane job has `timeout-minutes: 15` and selects with `-IncludeTestFileSuffix`.
- The aggregator needs the static, shard, and lane jobs, and keeps the completeness check, the test count, and the coverage merge.
- Every assertion of `main` in `PoshQcWorkflow.Tests.ps1` is present. The lines of this branch that are gone were replaced by the assertions of #1370 for the same step.
- The three runner modules, `config/test-cadence.json`, `config/test-execution-policy.json`, and `config/file-size-baseline.json` equal `main`. In `PoshQC.psm1` only the submodule list and the export list differ, so `Install-PoshQCTools` is unchanged.

The reviewer read the six shard manifests of run 53242683843. All six hold the same list of 1,030 files, no listed file has a lane suffix, and the six selections cover the list once without a duplicate. This is the shard part of the tree check that plan task P2-T3 could not run locally. The lane manifest selects the other 8 files. Together they equal the full list of 1,038 files, and the aggregator step "Verify shard completeness" passed.

### Python implementation audit

Only two test files changed, before this cycle.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `evidence/regression-testing/remediation2-fail-before.2027-01-02T02-51.md` shows the new guard cases failing before the correction.
- `evidence/other/remediation2-merge-check.2027-01-02T03-04.md` agrees with the reviewer's line comparison of the merged workflow tests.
- JUnit file of the full local run: 39,139 tests, 0 failures, 13 skipped.

### Quality assessment prompts

- **Determinism:** no clock read, sleep, or unseeded random value.
- **Isolation:** each suite starts with empty memos.
- **Speed:** the epic-state guard takes 33.2 s in CI, against 398.4 s on `main` with the same runner.
- **Diagnostics:** the new cases name the scenario and the expected finding.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Reviewer diff inspection |
| No unsafe command construction | ✅ PASS | The workflow passes the suffixes as a typed array |
| Input validation at boundaries | ✅ PASS | Lane manifest and module map errors are explicit |
| Error handling remains explicit | ✅ PASS | No catch-all was added |
| Guard keeps every denied case | ✅ PASS | No difference in the generated comparison |

---

## Research Log

No external research was required.

Observation outside this branch: six `DocsAnalyzer*.psm1` files on `main` call `[Array]::Sort` with a comparer in the form that caused CR-8. The executor reported it. It is suitable for a separate issue.

---

## Verdict

The corrections of cycle 2 are complete, and CI is green on this head. AC-17 stays unmet for two files. Rule R1 of the spec permits this, with a follow-up issue. Verdict: PASS.
