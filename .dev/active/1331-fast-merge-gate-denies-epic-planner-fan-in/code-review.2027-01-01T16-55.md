# Code Review: Planner fan-in route of the epic merge gate (#1331)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
**Base Branch:** `main` (merge base `49e2fdcf90266083dd0d7efd4d952909058ae284`)
**Head Branch:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331` (`1d7f083ab1791e868259890d43c44d29dcb5d73c`, pull request #1363)
**Review Type:** Full re-review after remediation cycle 1

---

## Executive Summary

The branch changes 87 files.

**What changed since the last review:**
The helper compares the target root and branch by code unit, requires one absolute `-C` path, and accepts a narrower command text. The readers of both gates treat an empty file or a directory at a checkpoint path as damaged. The reader paths no longer depend on the host.

**What holds:**
The previous findings are closed. The reviewer ran the real gates again with the earlier inputs, and each input is now denied in both runtimes. The intended merge is admitted.

**Top risk:**
The route trusts the branch that git's worktree list gives for the target. It does not check which branch is checked out in the folder in which git will merge. Where the two differ, the route admits a merge into the wrong branch (N1).

**PR readiness recommendation:** **No-Go** until N1 is corrected.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` (four copies) | N1: `Get-EpicMergeGateDirectPlannerDetail`, between order 8 and order 9 | The target branch comes only from the worktree list. In three states the folder that git uses has another branch checked out: a locked worktree whose `.git` file is missing, a worktree whose folder name contains a backslash while another folder exists at the slash form, and a worktree folder replaced by a link. The route admits the merge, and git merges into the other branch. | Before the first git check, read `symbolic-ref -q HEAD` in the target root and deny unless it exits 0 and equals `refs/heads/<branch>` by code unit. | The issue admits only the fan-in into the integration branch and requires a denial when the state is ambiguous. The merge base denied these commands. One check closes all three states, because in each probe the value differed from the listed branch. | Probes L1, L3, and L5 |
| Info | `.codex/hooks/enforce-epic-merge-gate.ps1` | the session root of the direct-merge leg | The Codex gate judges a merge without `-C` by its own repository root, not by the working directory. Such a merge in an integration worktree is not examined. | Keep it in the follow-up issue, item 5. | The merge base behaves in the same way, and the branch does not change it. | Probe L2 |
| Info | `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | target selection, unchanged code | A `-C` path that is no listed worktree, for example a subfolder of an integration worktree or an unlisted link to it, is not examined. | Keep it in the follow-up issue, item 5. | The merge base behaves in the same way in both runtimes. | Probes L2c, L5b, and L1c |
| Info | `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | `ConvertFrom-EpicMergeGateDirectPorcelain`, unchanged code | A worktree folder without access permission is listed as prunable, so its checkpoints are not read. A damaged or second checkpoint in it has no effect. | No change on this branch. Mention it in the follow-up issue. | The rule for live worktrees existed before. The target, the planner record, and the commit are still verified, so the admitted merge is the intended one. | Probe Q17 |
| Info | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` | `ConvertFrom-EpicMergeGateDirectPlannerJson` | When a checkpoint repeats a key, the last value counts. | No change needed. | The leg at the merge base uses the same parser. The planner does not write repeated keys. | Probe L4 |
| Info | `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/other/follow-up.2027-01-01T14-04.md` | items 1 to 4 | A conflict in an admitted fan-in merge cannot be ended with `git merge --abort` or `--continue`. | File the follow-up issue when this pull request merges. | The spec sets this outside the scope. | Spec and follow-up text |

One blocking finding.

---

## Status of the Previous Findings

| Item | Status | Verification by the reviewer |
|---|---|---|
| F1, exact target | Closed | Order 3 requires exactly one entry with the same root and branch by code unit. A zero-width character gives stage T. A backslash in `-C` is refused by the grammar. |
| F2, PowerShell words | Closed | Typographic quotes and `--%` give K3. The character lists and the quoted `--%` rule were read in the code. |
| F3, empty checkpoint | Closed | An empty epic file gives stage T, and an empty planner file gives K1, with the real readers of both gates. |
| F4, Windows paths | Closed | The paths are composed with a forward slash. Row `GATE-DRIVE-ROOT` compares the exact text. The rows that failed on Windows pass in CI at the reviewed head. |
| A1, absolute `-C` | Closed | A merge without `-C` in the integration worktree gives K3 in the Claude gate. Codex behavior is stated in the Info row above. |
| A2, drive root in both runtimes | Closed | `GATE-DRIVE-ROOT` exists in both gate suites and passes on both systems. |
| Minor row, folder replaced by a link | Part of N1 | The header states it, but a check is possible and also closes the two other states. |

---

## The Two Open Limits of the Self-Review

**Limit 1, unusual worktree folder names.** The listing parser exists at the merge base. There, every planning merge into an integration branch was denied, so the limit had no effect on planning. This branch makes it reachable: the command of probe L1 was denied at the merge base and is admitted now, and git then merged into `main`. It is part of N1. Without the unusual worktree, the same command is not examined by the merge-base gate either (probe L1c).

**Limit 2, Codex merge without `-C`.** It exists at the merge base with the same result. This branch neither makes it reachable nor makes it worse.

---

## Reviewer Probes

Each probe ran the real `enforce-epic-merge-gate.ps1` of Claude and Codex, at the head and at the merge base, against a scratch repository with a bare origin, a main checkout, a prepared and pushed child, and integration worktrees. `<sha>` is the recorded `head_sha`. `<I>` is the recorded integration worktree.

| Probe | Command or state | Merge base, both runtimes | Head, both runtimes |
|---|---|---|---|
| Q0, Q1 | intended merge, plain and with a quoted path and message | deny T | admit |
| Q2 | the commit of `main` as operand | deny T | deny K5 |
| Q3 to Q6 | a second line, `&`, a carriage return, a redirection | deny T | deny K3 |
| Q7 | two `-C` options | deny T | deny K3 |
| Q8 | no `-C`, session in the main checkout on `main` | not examined | not examined |
| Q9 | zero-width character in `-C` | deny T | deny T |
| Q10, Q11 | typographic quotes; `--%` | deny T | deny K3 |
| Q12, Q13 | empty epic checkpoint; epic checkpoint with another route | deny T | deny T |
| Q14, Q15 | link without a target; checkpoint folder without permission | deny T | deny, read error |
| Q16 | empty planner checkpoint beside the valid one | deny T | deny K1 |
| Q17 | another worktree folder without permission | deny T | admit |
| Q18 | `next_step` is `EPIC_EXECUTION_READY` | deny T | deny K2 |
| L1 | `<I>` is registered as `main/p\I`, the folder `main/p/I` exists, `-C` names the latter | deny T | **admit; git merged into `main`** |
| L1a | as L1, without that folder | deny T | deny K4 |
| L1c | the command of L1 without the unusual worktree | not examined | not examined |
| L2 | no `-C`, working directory `<I>` | Claude deny T; Codex not examined | Claude deny K3; Codex not examined |
| L2c | `-C` at a subfolder of `<I>`, branch name as operand | not examined | not examined |
| L3 | `<I>` is a locked worktree below the main checkout, and its `.git` file is missing; the canonical command | deny T | **admit; git merged into `main`** |
| L4 | repeated `integration_branch` key | deny T | admit |
| L5 | `<I>` is a link to a second integration worktree | deny T | **admit; git merged into the second branch** |
| L5b | an unlisted link to the second integration worktree | not examined | not examined |

In L1 and L3 `git symbolic-ref -q HEAD` gave `refs/heads/main`. In L5 it gave the second integration branch. In the normal layout it gave the expected branch.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- Each correction only narrows what the route admits.
- The grammar lists the permitted characters instead of the refused ones for bare words.
- An empty value and an absent file are now different results of the readers.

#### What needs correction

- N1. The likelihood is low: L3 needs a damaged worktree, and L1 and L5 need an unusual folder. In L3, however, the planner gives the correct command and git's list does not report the damage, because a locked worktree is never shown as prunable. The merged content is the verified planning commit, so the effect is a planning merge on a wrong local branch.

### Instruction text audit

- Both dialects give the same steps, with the absolute `-C` path. They agree with the gate.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- All seven new suites, the shared case helper, and the fixture.
- The fail-before and pass-after records of the remediation, and its phase gate with the JUnit and coverage files.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, process, or host path.
- **Isolation:** one condition per row.
- **Speed:** in-memory rows.
- **Diagnostics:** rows compare the exact reason and the exact git arguments.
- **Gap:** no row for a checked-out branch that differs from the listed branch (N1).

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read |
| No unsafe subprocess or command construction | PASS | Git receives an argument array with one checked object id |
| Input validation at boundaries | PASS | Anchored grammar; exact comparison |
| Error handling remains explicit | PASS | Q12 to Q16 |
| Configuration / path handling is safe | FAIL | N1 |
| Only the planner fan-in merge is admitted | FAIL | N1 |

---

## Research Log

No external research was required.

---

## Verdict

The remediation is complete for the reported findings. One further check is required, so that the branch that the gate verifies is the branch that git changes.
