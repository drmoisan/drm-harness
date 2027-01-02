# Code Review: Pester slow files and lane tags (#1307), re-audit after remediation cycle 1

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1307-pester-slow-files-and-lane-tags`
**Base Branch:** `main` (merge base `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1`)
**Head Branch:** `bug/pester-slow-files-and-lane-tags-1307` (`ec8bbb1368c9d2566300ac4c6ff856f028f50883`)
**Review Type:** Re-review after remediation cycle 1

---

## Executive Summary

**What changed:**
Cycle 1 answers CR-1 and CR-2 of the first review. The epic-state guard reads each syntax tree once through an index, and its closures, census records, requirements, and findings are shared. `Test-SpeedFirstModuleReadOnly` no longer resolves paths that cannot change its result.

**Top 3 risks:**
1. The branch does not merge with `main`, and the merged workflow needs a decision (CR-7).
2. The guard can miss a `Mock` that precedes the hook dot-source (CR-8).
3. The CI times of the two outlier files are not known for this head.

**PR readiness recommendation:** **No-Go** until CR-7 and CR-8 are corrected and a green CI run exists for the new head (CR-9).

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.github/workflows/_poshqc.yml` | `poshqc-shard` and `poshqc-integration-lane`; also `PoshQcWorkflow.Tests.ps1`, `config/poshqc-shard-weights.json`, the four `execution-environment` copies, and ledger entry 0016 | CR-7: the branch conflicts with `origin/main` at `5435fdaaa` (#1373) in eight files. | Merge `main`. Keep `Invoke-PoshQCParallelTest` in the shard step and add `-ExcludeTestFileSuffix $laneSuffixes` to that call. Keep the lane job, and give it `timeout-minutes: 15`. | If the version of `main` is kept without the suffixes, lane files run in the shards again. If the branch version is kept, the concurrency of #1370 is lost. | `git merge-tree`; `gh pr view 1372` reports `CONFLICTING` |
| Blocking | `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` | `Get-EpicStateIsolationOrderedCommand`, line 350 | CR-8: the function returns its input order. A suite with its first `Mock` before the hook dot-source can pass. | Pass both arguments as `[System.Array]`, and add a case with commands out of order and a case for the lost finding. | PowerShell selects the generic `Array.Sort` overload and passes a converted copy of the items, so only the key array is sorted. | Reviewer comparison with the merge base, shown below |
| Blocking | `.github/workflows/_poshqc.yml` | whole file | CR-9: no green run of the changed workflow exists for this head. | Obtain a green CI run on the corrected head. | The rule modified-workflow-needs-green-run applies, and code outside the feature folder changed after run 53218578094. | GitHub API: 0 runs for the head SHA |
| Minor | `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1` | `Get-EpicStateIsolationLoadExpression`, last statement | CR-10: an `ArgumentList.Add()` call without an argument gives a null load, and `Get-EpicStateIsolationHookReference` then throws. The merge-base code skipped it. | Return the arguments only when they are not null, and add a case. | The guard fails instead of passing, so no finding is lost. The error names no suite. No committed suite has such a call. | Reviewer comparison: 354 of 5,992 synthetic suites stop with this error, 85 of them with valid syntax |
| Minor | `.claude/skills/atomic-plan-contract/SKILL.md` | bullet "Name the runner and job for a Pester acceptance criterion" | CR-3 (open from the first review): the bullet does not name the integration-lane job. | Add the lane job in a follow-up, with the bundle copy. | A planner that reads only this bullet would name a shard for a lane file. | First review |
| Info | `config/test-cadence.json` outlier limit | files near the limit | CR-4 (open): several files are at 40 s to 50 s. After #1373 a shard runs four workers at once, which can raise the time of a single file. | Read the per-file times of the next run with the new runner. | The times of the first review come from the earlier runner. | Shard weights on `main`: 348 s for the guard and 83 s for the historical runs, without the changes of this branch |
| Info | `EpicStateIsolation.*.Helpers.ps1` | index, block context, closure, requirement, and census memos | CR-5 (extended): results are returned by reference, and the memos have no size limit. | No action. | No caller writes to a result. All suites together retain 175 MB, and a dot-source releases it. | Reviewer measurement |
| Info | `.github/workflows/_poshqc.yml` | aggregator step "Require the static and shard jobs to succeed" | CR-6 (open): the step name does not mention the lane job. | Rename it during the merge of CR-7, if the tests that match the name are changed too. | A reader of a failed run sees an incomplete step name. | First review |

No file-size Warning: the largest changed file has 699 logical lines.

---

## Implementation Audit

### PowerShell implementation audit

#### Guard helpers

The reviewer ran the merge-base helpers and the present helpers over the same inputs and compared the parsed literals, hook literals, references, loads, closures, census records, findings, probe seams, and report lines.

| Input | Suites | Differences |
|---|---|---|
| Committed suites of both surfaces | all, 1,805 output lines | 0 |
| Committed suites with seeded edits (removed, swapped, repeated, wrapped, or recased lines, backticks) | 914 | 0 |
| Synthetic suites, three seeds | 5,992 | 354 with CR-10, 1 with CR-8 |
| Hand-written edge cases (nested functions, aliases, class methods, closures with cycles, letter case, empty and single-entry hashtables) | 48 | 0 |

Of the 354 suites with CR-10, 85 have valid syntax; the others have parse errors, and a parse error already fails the suite. With the two corrections applied in the scratch copy, the 5,992 synthetic suites give no difference.

#### CR-8 in detail

```powershell
BeforeAll {
    end { Mock <seam> ...; . '<hook>'; Import-Module ...; Mock <seam> ... }
    begin { Mock <seam> ... }
}
```

- Merge base: `hook dot-source, Import-Module, Mock order violated`.
- Head: no finding.

The tree order visits `begin` before `end`, so the unsorted list starts with the later `Mock`. No committed suite has this form. A `trap` that holds an outermost `BeforeAll` also changes the order of the findings.

#### `Test-SpeedFirstModuleReadOnly`

13,770 combinations of paths, access list, configuration, and module were compared, including null, blank, and non-text entries and invalid configurations: 104 true results, 8,622 errors, 0 differences. Both module copies are byte-identical.

#### Caches

- The syntax index uses weak keys, and the reviewer confirmed that a tree is released.
- Reader, closure, and suite-state entries are keyed by reader instance, so a new reader reads the files again. A file that changes during one session is not read again, as before this branch.
- The requirement list is keyed by the ordered hook names of a suite, which determine its closure.

### Workflow audit

The statement that the new runner does not know the lane exclusion is only partly correct. `Invoke-PoshQCParallelTest` on `main` has `-ExcludeTestFileSuffix` and passes it to the shard manifest and to each child process; the shard step does not use it. The runner has no option that selects only lane files, so the lane job keeps `Invoke-PoshQCTest -IncludeTestFileSuffix`.

Rules on `main` that the merged files must meet:

- `CiJobTimeLimit.Tests.ps1` requires a limit of 1 to 15 minutes for every job. The lane job has none.
- `PoshQcWorkflow.Tests.ps1` forbids `Invoke-PoshQCTest` in the shard job and lists exactly four jobs.
- The names `WF07`, `WF08`, and `WF09` exist on both sides with different meanings.
- `config/poshqc-shard-weights.json` on `main` still holds the four lane files that this branch removes.

### Python implementation audit

Only two test files changed, both before this cycle.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `enforce-gate-suites.EpicStateIsolation.SyntaxIndex.Tests.ps1` compares each node list with `FindAll` and proves reuse by object identity. It has no case for the sort function.
- `BlastRadiusSpeedFirst.ModuleReadOnly.Tests.ps1` covers each state of the access list, the early return, and both error paths.
- `evidence/regression-testing/remediation-after-epic-guard.2027-01-02T01-40.md` compares the committed suites only, which is why it does not show CR-8.

### Quality assessment prompts

- **Determinism:** no clock read, sleep, or unseeded random value.
- **Isolation:** each suite starts with empty memos.
- **Speed:** lower locally; CI decides.
- **Diagnostics:** the error of CR-10 names no suite.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Reviewer diff inspection |
| No unsafe command construction | ✅ PASS | The workflow passes the suffixes as a typed array |
| Input validation at boundaries | ✅ PASS | Lane manifest and module map errors are explicit |
| Error handling remains explicit | ✅ PASS | No catch-all was added |
| Guard keeps every denied case | ❌ FAIL | CR-8 |

---

## Research Log

No external research was required.

---

## Verdict

Cycle 1 removes the repeated work and keeps the output for every committed suite. CR-7 and CR-8 need a second cycle, and CR-9 closes with a green run on its head.
