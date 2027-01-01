# Code Review: Planner fan-in route of the epic merge gate (#1331)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
**Base Branch:** `main` (merge base `49e2fdcf90266083dd0d7efd4d952909058ae284`)
**Head Branch:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331` (`1a57241f4caf22e0ebabfb6c069dce4fe60c7b4d`, pull request #1363)
**Review Type:** Full re-review after remediation cycle 2

---

## Executive Summary

The branch changes 95 files.

**What changed since the last review:**
The helper reads `symbolic-ref -q HEAD` in the folder in which git merges, and denies unless it names the target branch. An admitted merge now uses six git calls. The spec, the fixture, and the suites state this.

**What holds:**
N1 and every earlier finding are closed. The intended merge is admitted in both runtimes, and git completes it.

**Top risk:**
The route reads checkpoint property names with a comparison that ignores invisible characters. A record that does not meet the condition can therefore be admitted (N2). The likelihood is low, because the planner does not write such names.

**PR readiness recommendation:** **No-Go** until N2 is corrected and CI has passed.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` (four copies) | N2: every property read through `Get-EpicMergeGateChildCiOrdinalProperty` | The function compares names with `-ceq`, which compares by culture and ignores invisible characters, and it returns the first match. A key such as `next_step` followed by a zero-width space or a soft hyphen is read as `next_step`. If it stands before the exact key, the exact value is ignored. If the exact key is missing, it replaces it. The route then admits a merge whose exact record does not meet the condition. | Read properties in the helper with a local function that compares names with `[string]::Equals` and `StringComparison.Ordinal`. Use it for every read in the helper. | The issue requires a denial when the condition does not hold. `spec.md` requires comparison by code unit for property names, and the suites already test invisible characters in values and refs. The merge base denied each input. | Probes Z1 to Z4 |
| Info | `.claude/hooks/enforce-epic-merge-gate-child-ci.ps1` | `Get-EpicMergeGateChildCiOrdinalProperty`, unchanged code | The same lookup serves the execution-time leg and the child CI opt-out. Its comment says that it matches names as Python and TypeScript do, which is not correct for invisible characters. | File a follow-up issue. Do not change it on this branch. | It exists at the merge base, and a change would affect execution-time decisions. | Code read |
| Info | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` | order 3 | An epic checkpoint that is a JSON object but has no `integration_branch`, or has an array there, does not stop the route. | No change needed. The rule can be tightened later through the spec. | Order 3 of the spec defines it this way: the object does not name the branch. The planner condition itself is fully verified. The merge base denied the merge because it had no planner route. | Probes J2 and J3 |
| Info | `.codex/hooks/enforce-epic-merge-gate.ps1` | the session root of the direct-merge leg | The Codex gate does not examine a merge without `-C` in an integration worktree when its repository root is on another branch. | Keep it in the follow-up issue, item 5. | The merge base behaves in the same way. | Probe A2 |
| Info | `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | target selection, unchanged code | The leg takes no decision for an integration worktree with a detached HEAD, or for a `-C` path that is no listed worktree. | Keep it in the follow-up issue, item 5. | The merge base behaves in the same way. | Probe E3; previous probes L2c and L5b |
| Info | `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/other/` | both follow-up files | A conflict in an admitted fan-in merge cannot be ended with `git merge --abort` or `--continue`, and checkpoints below an inaccessible worktree are not read. | File the follow-up issue when this pull request merges. | The spec sets this outside the scope. | Both follow-up files |

One blocking finding.

---

## Status of the Previous Findings

| Item | Status | Verification by the reviewer |
|---|---|---|
| N1, checked-out branch | Closed | The three states were built again: a locked worktree without its `.git` file, a folder registered with a backslash, and a folder replaced by a link. Each was denied at stage K4 in both runtimes. The intact locked worktree stays admitted. |
| F1, exact target | Closed | A zero-width character in `-C` gives stage T. A backslash gives K3. |
| F2, PowerShell words | Closed | Typographic quotes and `--%` give K3. |
| F3, empty checkpoint | Closed | An empty epic file gives stage T, and an empty planner file gives K1. |
| F4, Windows paths | Closed in code | The reader code is unchanged since it passed on Windows at the previous head. The Windows result of this head is pending. |
| A1, absolute `-C` | Closed | Without `-C` in the integration worktree, the Claude gate gives K3. The Codex row above exists at the merge base. |
| A2, drive root | Closed | `GATE-DRIVE-ROOT` is in both gate suites. |

---

## Reviewer Probes

Each probe ran the real `enforce-epic-merge-gate.ps1` of Claude and Codex, at the head and at the merge base, against a scratch repository with a bare origin, a main checkout, a prepared and pushed child, and integration worktrees. Both runtimes gave the same result unless the row says otherwise.

| Probe | Command or state | Merge base | Head |
|---|---|---|---|
| A0, A1 | intended merge, plain and with a quoted path and message | deny T | admit |
| A2 | no `-C`, working directory in the integration worktree | Claude deny T; Codex not examined | Claude deny K3; Codex not examined |
| A3, A4 | backslash in `-C`; zero-width character in `-C` | deny T | deny K3; deny T |
| A5, A6 | typographic quotes; `--%` | deny T | deny K3 |
| A7, A8 | empty epic checkpoint; empty planner checkpoint in another worktree | deny T | deny T; deny K1 |
| B1 | worktree folder with brackets in its name | deny T | admit |
| E1, E2 | the commit of `main`; a branch name | deny T | deny K5; deny K3 |
| E3 | integration worktree with a detached HEAD | not examined | not examined |
| E4, E5 | recorded commit is no longer the pushed head; child changes a production file | deny T | deny K5; deny K8 |
| L1, L3, L5 | the three states of N1 | deny T | deny K4 |
| L3a | locked integration worktree, intact | deny T | admit |
| S1 | the integration branch is a symbolic ref to `main` | not examined | not examined |
| J1 | planner text with trailing content | deny T | deny K1 |
| J2, J3 | epic checkpoint with an array as branch; without a branch | deny T | admit |
| Z0 | `next_step` is `EPIC_EXECUTION_READY` | deny T | deny K2 |
| Z1 | as Z0, with an earlier key `next_step` plus a zero-width space or a soft hyphen that holds `P5` | deny T | **admit** |
| Z2 | no `head_sha`; only a key `head_sha` plus a zero-width space | deny T | **admit** |
| Z3 | `integration_branch` names another epic; an earlier key with a zero-width space names the target | deny T | **admit** |
| Z4 | epic checkpoint whose `integration_branch` names the target, after an earlier key with a zero-width space | deny T | **admit** |
| Z5 | key `Next_step` beside `next_step` | deny T | deny K1 |

The reviewer applied the recommended lookup to a scratch copy of both runtimes. Z1 was then denied at K2, Z2 at K6, and Z3 and Z4 at stage T. The intended merge stayed admitted.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The new check reads the folder in which git works, so it does not depend on the listing.
- It runs before the other git checks, and its output is compared exactly.
- The suites assert the full list of git arguments.

#### What needs correction

- N2. The helper compares values by code unit but not names.

### Instruction text audit

- Both dialects give the same steps and the same command. They agree with the gate.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- All seven new suites, the shared case helper, and the fixture with 227 rows.
- The fail-before and pass-after records of cycle 2, and its verification run with the JUnit and coverage files.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, process, or host path.
- **Isolation:** one condition per row.
- **Speed:** in-memory rows.
- **Diagnostics:** rows compare the exact reason and the exact git arguments.
- **Gap:** the rows `O5-KEY-CASE`, `K2-KEY-CASE`, `K5-KEY-CASE`, and `K6-SHA-KEY-CASE` test letter case in names. No row tests an invisible character in a name (N2).

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read |
| No unsafe subprocess or command construction | PASS | Git receives an argument array with one checked object id |
| Input validation at boundaries | FAIL | N2: property names |
| Error handling remains explicit | PASS | A7, A8, and J1 |
| Configuration / path handling is safe | PASS | L1, L3, and L5 |
| Only the planner fan-in merge is admitted | FAIL | N2 |

---

## Research Log

No external research was required.

---

## Verdict

Cycle 2 is complete for N1. One further correction in the helper is required, so that the record that the gate verifies is the record as written.
