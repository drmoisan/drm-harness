# Code Review: Pester slow files and lane tags (#1307)

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1307-pester-slow-files-and-lane-tags`
**Base Branch:** `main` (merge base `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1`)
**Head Branch:** `bug/pester-slow-files-and-lane-tags-1307` (`e5f524bec8c8c994fa8be3ff38353a0d4cd4d403`)
**Review Type:** Initial review

---

## Executive Summary

**What changed:**
The CI unit shards now exclude the integration lane by the suffixes of the test-execution policy, and a new job runs exactly those files with coverage. The lane classifier reads Pester tags from the syntax tree. Repeated work was removed from four production modules, five guard suites, the epic-state guard, and the direct-planner suites.

**Top 3 risks:**
1. The epic-state guard did not become faster in CI: 330.2 s, against 333.5 s before (CR-1).
2. `BlastRadius.HistoricalRuns.Tests.ps1` is at 61.2 s, above the limit (CR-2).
3. Several files are at 40 s to 50 s, so a slow runner can bring one near the limit (CR-4).

**PR readiness recommendation:** **No-Go** until CR-1 and CR-2 are corrected. The remaining code is ready, and every CI check is green on the head.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | `Describe` `BeforeAll` (variable-load report) and the AC-4 rows, through `Get-EpicStateIsolationVariableBinding` in `EpicStateIsolation.HookReference.Helpers.ps1` | CR-1: the file takes 330.2 s in the PR-head run; the baseline is 333.5 s. AC-17 requires less than 60 s. The cases account for about 93 s (AC-4 rows 67.9 s, AC-5 rows 13.7 s, AC-6 rows 11.3 s), so about 237 s is set-up time. | Index each suite tree once: collect assignments, hashtables, commands, and strings in one walk with a compiled `AstVisitor` and read the index from every caller. `FindAll` with a script-block predicate calls script code for every node. `HookGraphEdgeVisitor` in this branch is a working example. | `FindAll` walks are repeated per variable. A binding index alone is not enough: in the reviewer's prototype it reduced the report from 26.5 s to 14.1 s locally with identical output. | CI run 53218578094, shard 1 JUnit; `diagnose` output; evidence/regression-testing/runtime-epic-state.2027-01-01T20-56.md |
| Blocking | `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | `matches the pinned speed_first section for harness-learnings-2026-11-09` (27.1 s), through `Test-MergeablePath`, `Get-NonMergeablePathEntry`, and `Get-OverlappingPathPair` in `BlastRadiusConflict.psm1` | CR-2: the file takes 61.2 s in the PR-head run. AC-17 requires less than 60 s. | Evaluate each item's path list once per pattern list: memoize the filtered list and the overlap records by content, or build the pattern part of the memo key once per list. | The verdict memo rebuilds a key over the whole pattern list on every call. One `speed_first` evaluation of 8 items makes 11,283 `Test-MergeablePath` calls and filters each list 14 times. | CI run 53218578094, shard 3 JUnit; reviewer call counts |
| Minor | `.claude/skills/atomic-plan-contract/SKILL.md` | bullet "Name the runner and job for a Pester acceptance criterion" | CR-3: the bullet says that the aggregator requires the static and shard jobs and that Pester suites run in the shard jobs. It does not name the integration-lane job. | Add the lane job in a follow-up, with the bundle copy. | A planner that reads only this bullet would name a shard for a lane file. The bullet defers to the brief, which is correct. | Reviewer reading; the executor reported the same point in evidence/qa-gates/self-review.2027-01-01T23-45.md |
| Info | `config/test-cadence.json` outlier limit | files near the limit | CR-4: `test-name-uniqueness` is at 50.0 s, both direct-planner twins at 43.9 s, `DocsLedgerCommands.UpdateLedger` at 41.1 s, and `DocsPythonTokens` at 40.4 s. | Watch these files after the merge. Do not change the limit. | The evidence tables show differences of more than 40% between runs for some files. | CI run 53218578094, shard JUnit files |
| Info | `.claude/lib/docs/DocsSchema.psm1`, `.claude/lib/blast-radius/BlastRadiusConflict.psm1` | `Get-DocsComposedSchemaSet`, `Test-MergeablePath` | CR-5: the composed set is returned by reference, and neither cache has a size limit. | No action. | No caller writes to a composed set, and each cache lives for one process. | evidence/other/schema-mutation-check.2027-01-01T22-27.md |
| Info | `.github/workflows/_poshqc.yml` | aggregator step "Require the static and shard jobs to succeed" | CR-6: the step also checks the lane job, but its name does not say so. | Rename it when the workflow is next changed, together with the test that matches the name. | A reader of a failed run sees an incomplete step name. | Reviewer reading; WF10 pins the present name |

No file-size Warning: the largest changed file has 699 logical lines.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- `Get-DocsPythonToken`, `ConvertTo-DiscoveryCanonicalFragment`, and `Get-DocsComposedSchemaSet` give output identical to the merge base on every input the reviewer compared.
- The memo keys use a count or length prefix for each part, and the comparison is ordinal, so two inputs cannot share a key.
- `Test-PoshQCLaneCompleteness` takes the full file list from the lane manifest. The shard manifests cannot supply it, because the exclusion runs before the sharding.
- A lane selection that matches no file throws, so the lane job cannot pass without a test.

#### Classifier

The reviewer ran both versions over every `*.Tests.ps1` file. The new version no longer reports `test-execution-policy.Tests.ps1` and `TestCadenceDiagnostic.Tests.ps1`. It still reports the three integration files that carry a tag. No other result changed. A file that does not parse falls back to the text rule.

#### API notes

- `-IncludeTestFileSuffix` and `-LaneFileListPath` are optional. The local runner passes neither.

### Workflow audit

- The shards and the lane job hold the same three policy lines, and a test requires them in both.
- The CI log states: 6 shards and 8 lane files, 1033 test files, 39114 tests equal to the discovery count.
- The merged report lists 544 files at 97.32% lines. No file is below its baseline percentage.

### Python implementation audit

Only two test files changed. Names, type hints, and docstrings follow the surrounding code.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `EpicMergeGateDirectPlanner.Observation.Tests.ps1` proves recording, one evaluation per row, the missing and throwing cases, the gh count, and read-only results.
- Both planner twins keep every `Should` line. The added gh finding covers calls that the direct `Should -Invoke` line can no longer see.
- `DiscoveryEncoding.StringEscape.Tests.ps1` compares 400 seeded strings with a character-by-character reference.
- `DocsPythonTokens.NameWhitespacePosition.Tests.ps1` shifts a window end through 13 positions.
- `evidence/other/assertion-identity.2027-01-01T21-51.md` and `evidence/other/assertion-identity.2027-01-01T22-23.md` match the reviewer's own comparison.
- `evidence/other/shared-scan-identity.2027-01-01T22-23.md` records byte-identical output of the five guards before and after the change.

### Quality assessment prompts

- **Determinism:** no clock read, sleep, or unseeded random value.
- **Isolation:** new suites import their module with `-Force` and remove it.
- **Speed:** CR-1 and CR-2.
- **Diagnostics:** failures name the seed, case, and character codes.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Reviewer diff inspection |
| No unsafe command construction | ✅ PASS | The workflow passes the suffixes as a typed array |
| Input validation at boundaries | ✅ PASS | Lane manifest without a suffix, no match, missing file, and duplicate file all throw |
| Error handling remains explicit | ✅ PASS | No catch-all was added |
| Merge-gate decisions unchanged | ✅ PASS | The production hook files and the decision table are not in the diff |

---

## Research Log

No external research was required.

---

## Verdict

The change is correct and its CI run is green, but two files of the outlier set stay above the limit that the item exists to enforce. Correct CR-1 and CR-2, then confirm with `diagnose` against the new PR-head run.
