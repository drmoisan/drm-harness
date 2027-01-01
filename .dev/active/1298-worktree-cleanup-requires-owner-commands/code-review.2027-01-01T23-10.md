# Code Review: Worktree cleanup requires owner commands (#1298)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1298-worktree-cleanup-requires-owner-commands`
**Base Branch:** `origin/main` (merge base `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1`)
**Head Branch:** `bug/worktree-cleanup-requires-owner-commands-1298` (`605fa48b681981b1f9bf1de316df9de12726dddb`, pull request #1371)
**Review Type:** Second review after remediation cycle 1, full branch diff

---

## Executive Summary

The branch changes 140 files. Two Claude removal gates gain two allow conditions, an unlock helper releases locks of ended sessions, and removal commands use `core.longpaths`. Cycle 1 added two refusals to the new allow conditions.

**F1 and F2 are closed.** The reviewer repeated the 12 probes of the first review and added 15. Each former allow is now a refusal that names the inner worktree or the file.

**This branch changes two enforcement hooks.**

**Top 3 risks:**
1. M1: a changed file that a user marked `assume-unchanged` is not visible to the clean check.
2. One unreadable run checkpoint in any worktree stops all standalone and planning removals until it is corrected. This is the required behavior, and the refusal names the file.
3. Windows long-path removal is not verified on a Windows host.

**PR readiness recommendation:** **Go**, after the pending CI checks of the head pass.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1`, `.claude/hooks/hook-planner-worktree-removal.ps1` | `Status` fact of both branches | M1. `git status` does not report a changed tracked file that carries the `assume-unchanged` bit, so both gates allow the removal. `skip-worktree` was not probed and is expected to behave the same. | Follow-up: refuse when `git ls-files -v` in the target shows such an entry, or add the case to the owner decisions in `spec.md`. | The change is not committed anywhere. It is not blocking, because a user must set the bit by hand, no file of this repository outside `.dev` names either option, and git's own removal check uses the same status. | Policy audit, Appendix B, probes 20 and 21 |
| Minor | `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` and both gate files | Epic planner, recorded item, recorded feature, and manifest branches | These existing allow branches have neither the inner-worktree check nor the new state check. | Record one follow-up issue for all of them. Invariants I1 and I4 keep them unchanged here. | The gap existed before this branch, and the branch does not widen it. | Code read; remediation probe 16; `self-review.2027-01-01T23-01.md`, "Remaining limit" |
| Info | `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` | `Get-RemovalGateStateDefect` | The gate run took 2.4 seconds with 34 registered worktrees, against 1.6 seconds on `main` (one measurement each). | No action. | A removal is rare, and the state check itself took 0.24 seconds for 29 roots. | Policy audit, Appendix B |
| Info | `.claude/hooks/hook-planner-worktree-removal.ps1` | integration ancestor check | When `origin/<item_branch>` was pruned after the merge, the check ends with `GIT_FAILED`, and run closing defers the worktree. | Observe the frequency; correct in a follow-up if it is common. | The result is a safe refusal, and the spec states it. | `spec.md`, "Resulting pushed check order" |
| Info | `.claude/lib/bash/abandon-parallel-item.sh` and the epic-orchestrate skill | removal commands | These keep the form without the long-path option. | Follow-up, as the spec states. | Stated as out of scope. | `spec.md`, non-goals |

No covered file reaches the 700-line tier.

---

## Implementation Audit

### Closure of F1

- `Get-RemovalGateNestedRoot` reads every `worktree` line, including bare, locked, and prunable entries, and compares whole path segments. A sibling with the same name prefix is not matched.
- The check runs before the lock check and before git runs on the target.

### Closure of F2

- `Get-RemovalGateStatePresence` treats only a missing file or directory as absent. Each other failure refuses.
- The check covers each live root. A state file below a registered root that the queries did not examine also refuses.
- The text must be a JSON object. Empty, truncated, array, scalar, and JSON null text refuse.
- The shared resolver modules are unchanged, so other gates keep their behavior.

### New refusals of legitimate removals

- Missing directories and readable unrelated checkpoints do not refuse. A root path of another host is absent here and is expected to behave as a missing directory.
- An inner registration whose directory is missing refuses until the registration is pruned. The remediation inputs require this.

### Python and Bash

No change in the cycle. The result of the first review stands.

---

## Test Quality Audit

- 42 added rows failed before the correction, each with an observed allow.
- One row per checkpoint kind runs the real resolver with mocked text, which closes the gap that hid F2.
- R-115 was replaced by a refusal row (R-022), with the reason in the test.
- Epic-record rows assert that the new checks are not called.
- M1 has no row.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Recorded leak scan: 0 failures |
| No unsafe subprocess or command construction | PASS | Argument arrays; no process start added in the cycle |
| No force removal added | PASS | Diff read; probe 2 |
| Input validation at boundaries | PASS | Plain-command rule, item-branch rule, lock pattern |
| No loss of uncommitted or unmerged work | PASS | Probes 3, 7, 8, 20, 23, 24; residual M1 |
| Unreadable state denies | PASS | Probes 5, 6, 11, 12, 26, 27 |
| Settings, CLAUDE.md, AGENTS.md unchanged | PASS | Empty diff |

---

## Research Log

No external research was required.

---

## Verdict

No blocking finding remains. M1 and the check of the existing allow branches are follow-up work.
