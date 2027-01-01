# Code Review: Planner fan-in route of the epic merge gate (#1331)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
**Base Branch:** `main` (merge base `c4c80d2b8e337e16bdbbbc32f8f00dbd1ff3c1d1`)
**Head Branch:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331` (`a13f4ce3b5b7382f2e29ef081e4c90aa0d374598`, pull request #1363)
**Review Type:** Full re-review after remediation cycle 3 and a merge of `main`

---

## Executive Summary

The branch changes 117 files.

**What changed since the last review:**
The helper has its own property lookup by code unit and a strict parser that refuses repeated names. An epic or planner checkpoint whose `integration_branch` is unusable denies. A near match of a terminal `next_step`, a second entry for the matched branch or folder, and a malformed list element deny. Only the helper changed among the hooks. `main` was merged without a conflict.

**What holds:**
Every earlier finding is closed. The intended merge is admitted in both runtimes, and git completes it. No probed input outside the verified condition is admitted.

**Top risk:**
The gate reads only the checkpoints of worktrees that git lists as live. This is the rule of the existing leg (R1).

**PR readiness recommendation:** **Go**, after CI passes on this head. Windows shard 2 failed in its tool installation step and must be run again.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | R1: `ConvertFrom-EpicMergeGateDirectPorcelain`, unchanged code | When the root folder of a worktree cannot be accessed, git lists the worktree as prunable and the leg drops it. An epic checkpoint below it that names the target is then not read, and the planner route admits the merge. | Add it to the follow-up issue, which already lists prunable and inaccessible worktrees. | Not blocking. `spec.md` limits order 3 to live worktrees, the planner condition itself is fully verified, and the leg applies the same rule to execution-time merges at the merge base. An unreadable file or checkpoint folder in a live worktree does deny. | Probes U1 to U6 |
| Minor | `.claude/skills/epic-plan/SKILL.md` and the Codex dialect | R2: fan-in step 2 | The gate requires `next_step` in printable ASCII. The skill does not say so. A planner that writes, for example, a dash outside ASCII is denied at K2, and the text does not name the cause. | Add one sentence to step 2 in a later change. | The gate denies, and the planner can correct the value. No merge is wrongly admitted. | Probe J4 |
| Info | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` | R3: order 7 | A `next_step` that names a terminal value after other text is admitted, including `STATUS: EPIC_EXECUTION_READY`. | Accept as it is. | See the first judgment below. | Probes J1 and J2 |
| Info | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` | R4: property lookup | An unknown key with an invisible character before a valid exact key no longer causes a denial. | Accept as it is. | See the second judgment below. | Probe J3 |
| Info | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` | R5: planner checkpoint | The route does not read `epic_worthiness`. A checkpoint with the verdict `non_epic` and a planning `next_step` is admitted. | No change needed. | The planner validator rejects this combination. The spec does not list the field, and the merge is still the recorded and cleared fan-in. | Probe J5 |
| Info | `.github` checks of pull request #1363 | R6: `poshqc / PowerShell QC shard 2` | The job failed while it installed the PowerShell tools. No test ran. | Run the job again. | The required gate cannot pass before that. The failure gives no result about the branch. | Job log 164688442245 |
| Info | `.codex/hooks/enforce-epic-merge-gate.ps1` and the direct-merge leg | R7: target selection, unchanged code | No decision is taken for a Codex merge without `-C`, or for an integration worktree with a detached HEAD. | Keep both in the follow-up issue. | The merge base gives the same result for each. | Probes A1 and E3 |
| Info | `.claude/hooks/enforce-epic-merge-gate-child-ci.ps1` | R8: `Get-EpicMergeGateChildCiOrdinalProperty`, unchanged code | The shared lookup still ignores invisible characters for execution-time decisions, and the leg accepts repeated names. | File the follow-up issue from the three files in `evidence/other/` when this pull request merges. | It exists at the merge base and lies outside the planner route. | Code read |

No blocking finding.

---

## Judgment of the Two Noted Behaviors

1. **A `next_step` that names a terminal value later in its text.** Accepted. The planner validator treats planning as ended only when `next_step` equals the terminal value exactly, so such a text records a planning step. A sentence such as `P5 fan-in, then set EPIC_EXECUTION_READY` is a legitimate planner note. The merge is still bound to a prepared and cleared child, its recorded object id, its pushed head, and the permitted paths.
2. **An unknown key with an invisible character before a valid exact key.** Accepted. The exact key is the record that the validators and every other reader use, and it meets the condition in full. The unknown key is treated as any other unknown key. The opposite case, in which the exact record fails, denies (Z1 to Z4).

Neither behavior admits a merge outside the verified condition.

---

## Status of the Previous Findings

| Item | Status | Verification by the reviewer |
|---|---|---|
| F1, exact target | Closed | A zero-width character in `-C` gives stage T. |
| F2, PowerShell words | Closed | Typographic quotes and `--%` give K3. |
| F3, empty checkpoint | Closed | An empty epic file gives stage T, and an empty planner file gives K1. |
| F4, Windows paths | Closed in code | The gate files are unchanged since they passed in CI on Windows at the previous head. The result of this head is pending. |
| A1, absolute `-C` | Closed | The Claude gate gives K3. R7 states the Codex case. |
| A2, drive root | Closed | `GATE-DRIVE-ROOT` passes in both gate suites. |
| N1, checked-out branch | Closed | The three states give K4. The intact locked worktree stays admitted. |
| N2, property names | Closed | Z1 gives K2, Z2 gives K6, Z3 and Z4 give stage T. |
| A3, unusable branch | Closed | An epic checkpoint without a branch gives stage T. A second planner with an array gives K1. |
| A4, repeated name | Closed | A plain and an escaped repeat give K1. |
| A5, terminal near match | Closed | Another case, a space before or after, other separators, a number, and null give K2. |
| Sweep | Closed | The reviewer read each comparison, default, and list read of the admit path. No further gap was found. |

---

## Reviewer Probes

Each probe ran the real `enforce-epic-merge-gate.ps1` of Claude and Codex, at the head and at the merge base, against a scratch repository with a bare origin, a main checkout, prepared and pushed children, and an integration worktree. Both runtimes gave the same result unless the row says otherwise.

| Probe | Command or state | Merge base | Head |
|---|---|---|---|
| V1, V2 | intended merge, plain and with a quoted path and message | deny T | admit |
| W1 | skill procedure: fan-in of child 1, then child 2, with the real merges | not run | admit both; child 2 is denied at K5 until it is recorded |
| W2, W3 | child pushed again after clearance; recorded child that changes a source file | not run | deny K5; deny K8 |
| B1 | planner state is an empty object | deny T | deny T |
| B2 to B4 | `pull`; a branch name; a chained command | deny T | deny K3 |
| B5, B6 | the commit of `main`; `merge --abort` | deny T | deny K5; deny T |
| B7, B8 | entry already `fanned_in`; preflight not clear | deny T | deny K5; deny K6 |
| F1, F2, F3 | the inputs of F1 to F3 | deny T | deny T; deny K3; deny T and K1 |
| A1 | no `-C`, working directory in the integration worktree | Claude deny T; Codex not examined | Claude deny K3; Codex not examined |
| E3 | integration worktree with a detached HEAD | not examined | not examined |
| L1, L3, L5 | the three states of N1 | deny T | deny K4 |
| L3a | locked integration worktree, intact | deny T | admit |
| Z1 to Z4 | the inputs of N2 | deny T | deny K2; deny K6; deny T; deny T |
| A3, A4, A5 | ten inputs of the additions | deny T | deny, as stated above |
| O1 | epic checkpoint of another epic | deny T | admit |
| J0 | JSON nested deeper than the parser limit | deny T | deny K1 |
| J1, J2 | terminal value later in the text; `STATUS: EPIC_EXECUTION_READY` | deny T | admit (R3) |
| J3 | invisible key variant before a valid exact key | deny T | admit (R4) |
| J4 | `next_step` with a dash outside ASCII | deny T | deny K2 (R2) |
| J5 | `epic_worthiness.verdict` is `non_epic` | deny T | admit (R5) |
| U1, U2 | unreadable epic file; inaccessible checkpoint folder in a live worktree | deny T | deny, verification error |
| U3, U4 | epic checkpoint that is a broken link; unreadable planner file | deny T | deny, verification error |
| U5 | worktree root inaccessible, epic checkpoint below it names the target | deny T | admit (R1) |
| U6 | as U5, accessible | deny F | deny F |

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- Near matches are used only to add a denial, so the looser comparison cannot admit a merge.
- The strict parser runs before the conversion, and its document is disposed.
- The helper has 498 lines, and each rule is a small pure function.

#### What needs correction

- Nothing on this branch.

### Instruction text audit

- Both dialects give the same steps and the same command. They agree with the gate, apart from the missing sentence of R2.

### Merge of `main`

- `git merge-tree` of the two parents gives the tree of merge commit `633a30fdc`. The only later change is one evidence file. Both sides are intact, including the task trial text of #1337 in the brief.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- All seven new suites, the shared case helper, and the fixture with 303 rows.
- The fail-before and pass-after records of cycle 3, its gate, the sync check, and the JUnit and coverage files.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, process, or host path.
- **Isolation:** one condition per row.
- **Speed:** in-memory rows.
- **Diagnostics:** rows compare the exact reason and the exact git arguments.
- **Copies:** the Claude and Codex helpers run the same rows, and the bundle copies are compared byte for byte.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read |
| No unsafe subprocess or command construction | PASS | Git receives an argument array with one checked object id |
| Input validation at boundaries | PASS | Z1 to Z4, A3 to A5, J0 |
| Error handling remains explicit | PASS | F3, U1 to U4 |
| Configuration / path handling is safe | PASS | F1, L1, L3, and L5 |
| Only the planner fan-in merge is admitted | PASS | The probe table |

---

## Research Log

No external research was required.

---

## Verdict

PASS. Merge after CI has passed on this head.
