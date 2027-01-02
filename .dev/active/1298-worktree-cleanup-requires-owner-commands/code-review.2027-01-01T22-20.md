# Code Review: Worktree cleanup requires owner commands (#1298)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1298-worktree-cleanup-requires-owner-commands`
**Base Branch:** `origin/main` (merge base `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1`)
**Head Branch:** `bug/worktree-cleanup-requires-owner-commands-1298` (`a442464a8ae10c038ae27be4148691e0449f95fc`, pull request #1371)
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The branch changes 121 files. Two Claude removal gates gain two allow conditions, an unlock helper releases locks of ended sessions, and removal commands use `core.longpaths`.

**What is sound:** each new condition accepts only one plain command, the clean and ancestry checks read git directly, and every modelled refusal was observed in the live gate scripts. The lock helper keeps the lock on every uncertain reading.

**This branch changes two enforcement hooks.**

**Top 3 risks:**
1. F1: the clean check does not see another worktree inside the target, so uncommitted work there can be deleted.
2. F2: a corrupt or unreadable run checkpoint is read as "no run records this worktree".
3. Windows long-path removal is not verified on a Windows host.

**PR readiness recommendation:** **No-go.** Two blocking findings.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1`, `.claude/hooks/hook-standalone-worktree-removal.ps1`, `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` | `Add-StandaloneWorktreeFact` (`Listing`); `Get-PlannerWorktreeRemovalTargetDecision` | F1. The new branches allow a removal when another registered worktree is inside the target. `.claude/worktrees` is ignored by this repository, so `git status` of the target does not show it. | Refuse `IN_USE` when a listed root other than the target is inside the target. The listing is already in hand. | The removal deletes ignored content, which includes the inner worktree and its uncommitted work. The owner requirement excludes this. | Policy audit, Appendix B, probes 7 and 8: both gates allow, also when the inner worktree is locked by a live process |
| Blocking | `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1`, `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` | `Test-StandaloneWorktreeRunRecorded`; `Add-PlannerWorktreeInUseFact` | F2. A run checkpoint that exists but cannot be read or parsed counts as absent, so the new branches allow the removal. | For both new branches, refuse when an epic or parallel checkpoint below a live root, or the checkpoint of the target, exists and cannot be read as a JSON object. | The owner requirement states that an unreadable state denies. The function help and the refusal text state the same, and the self-review records it as met. | Probes 5, 6, 11, and 12: allow. Probes 4 and 10, with the same checkpoints intact: deny. Test row R-115 expects the allow |
| Minor | `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` | U4 to U6, epic records | The existing epic planner branch has the same two gaps. | Record a follow-up issue. Invariant I4 keeps this branch unchanged here. | The gap existed before this branch. | Code read |
| Info | `.claude/hooks/hook-planner-worktree-removal.ps1` | integration ancestor check | When `origin/<item_branch>` was pruned after the merge, the check ends with `GIT_FAILED`, and a detached record is not compared with `main`. Run closing then defers each such worktree. | Observe the frequency; correct in a follow-up if it is common. | The result is a safe refusal, and the spec states it, but owner work remains. | `spec.md`, "Resulting pushed check order" |
| Info | `.claude/lib/bash/abandon-parallel-item.sh` and the epic-orchestrate skill | removal commands | These keep the form without the long-path option. | Follow-up, as the spec states. | Stated as out of scope. | `spec.md`, non-goals |

No covered file reaches the 700-line tier.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The plain-command rule is an allowlist for the whole text and refuses missing text.
- Each git fact is collected only when the decision asks for it, and any unexpected exit code refuses.
- A JSON array cannot pass as a checkpoint object.
- `NOT_LOCAL` and the specific "no process" error keep a lock whose process cannot be judged.

#### Cause of F2

`Get-WorktreeRunCheckpointText` returns `$null` for an absent file and for an unreadable file. `Get-WorktreeRunCheckpoint` returns `$null` for text that does not parse. `Resolve-WorktreeRunTargetByRecord` then reports `NoTarget`. The adapter checks for a `$null` result and a thrown error, and neither occurs. The unit tests mock the resolver with those two results, so they do not show the real behavior.

### Python and Bash implementation audit

- Python: no production change. The tolerance test is typed.
- Bash: two argument changes. The status handling is unchanged, and no force flag is passed.

---

## Test Quality Audit

- The pure decisions have one row for each step and code.
- Both gates have allow rows that failed before the change, and ordering rows with call counts.
- Missing: a registered worktree inside the target, and an unreadable run checkpoint through the real resolver.
- R-115 must change for parallel records with the correction of F2.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Recorded leak scan: 0 failures |
| No unsafe subprocess or command construction | PASS | Argument arrays |
| No force removal added | PASS | Diff read; probe 2 |
| Input validation at boundaries | PASS | Plain-command rule, item-branch rule, lock pattern |
| No loss of uncommitted work | FAIL | F1 |
| Unreadable state denies | FAIL | F2 |
| Settings, CLAUDE.md, AGENTS.md unchanged | PASS | Empty diff |

---

## Research Log

No external research was required.

---

## Verdict

Two blocking findings remain, F1 and F2. Both can be corrected in files that this branch already changes.
