# Code Review: Planner fan-in route of the epic merge gate (#1331)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
**Base Branch:** `main` (merge base `49e2fdcf90266083dd0d7efd4d952909058ae284`)
**Head Branch:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331` (`0c4ec6f795ced3be6dfc45f729a33f8a4dc79434`, pull request #1363)
**Review Type:** First full review

---

## Executive Summary

The branch changes 68 files.

**What changed:**
When no epic checkpoint names the integration branch, the direct-merge leg now calls a new helper. The helper checks the planner checkpoint, the command shape, the merge state, the pushed head, the prepared and cleared feature, the pinned `head_sha`, the merge base, and the changed paths. It admits the merge only when every check passes. The `epic-plan` skill records this state before the merge.

**What holds:**
The order of the checks matches the spec. In the reviewer's probes the real gates of both runtimes admitted the intended merge and denied a branch-name operand, a head that is no longer the pushed head, a production path in the change, and an unreadable checkpoint file.

**Top risks:**
1. Under PowerShell, an admitted command can merge a branch that no planner record names, including production files (F2).
2. A `-C` path that only resembles the recorded worktree is verified against one worktree, and git merges into another (F1).
3. An empty checkpoint file is treated as absent (F3).

**PR readiness recommendation:** **No-Go** until F1 to F4 are corrected.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` (four copies) | F1: `Get-EpicMergeGateDirectPlannerOperand` and the start of `Get-EpicMergeGateDirectPlannerDetail`; the target is selected in `enforce-epic-merge-gate-direct.ps1` with `$_.Root -ceq $targetRoot` | The helper trusts the target worktree that the leg selected. That selection uses a culture comparison, which ignores a zero-width character, and a normalization that turns a backslash into a slash. With such a path the checks run on the planner's worktree, and git merges in a different one. | In the helper, require exactly one live entry whose root equals the target root by code unit and whose branch equals the target branch, and refuse a backslash in the `-C` value. | The admitted merge lands in an integration branch that no planner checkpoint names. AC-3 requires a denial. The spec requires ordinal path comparison. | Probes P1 and P2 |
| Blocking | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` (four copies) | F2: the `$word` grammar in `Get-EpicMergeGateDirectPlannerOperand` | The grammar accepts message words that PowerShell reads differently: typographic quotes end a quoted string, and `--%` is removed from the arguments. The operand that the gate verified is then not the commit, or not the only commit, that git merges. | Refuse U+2018 to U+201B and U+201C to U+201E in quoted words, and refuse a bare word that starts with `-` or `@`. | The Codex configuration supports Windows, where commands run under PowerShell. The self-review states that text which POSIX shells and PowerShell read differently is refused. AC-7 requires a denial of each other form. | Probes P3, P4, and P5 |
| Blocking | `.claude/hooks/enforce-epic-merge-gate.ps1`, `.codex/hooks/enforce-epic-merge-gate.ps1` (two copies each) | F3: the epic and planner checkpoint readers | `Get-Content -Raw` returns `$null` for a zero-length file, and the helper reads `$null` as an absent file. A damaged epic or planner checkpoint therefore does not deny. | Return an empty string when the file exists and its content is `$null`. The helper then denies at order 3 or at K1. | The issue requires a denial when the condition cannot be read. AC-4 and AC-15 require a denial for blank planner text and for a malformed epic checkpoint. The spec lists this case as a residual risk, but a correction is small. | Probes P6 and P7 |
| Blocking | `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` with `.claude/hooks/enforce-epic-merge-gate.ps1` | F4: the planner reader, `Join-Path $Root 'artifacts/...'` | All four rows of the suite that reach the gate fail on Windows. `Join-Path` returns a path that starts with a backslash and has no drive, and the `-Path` validation of `Get-EpicOrchestratorCheckpointContent` rejects it. | Build the path with a forward slash, as the epic reader does through `Join-WorktreeResolutionPath`. | CI cannot pass, and the required gate is red. The cause is the synthetic root of the test; a real Windows root has a drive letter and passes the validation. | .dev/active/1331-fast-merge-gate-denies-epic-planner-fan-inUN, PowerShell QC shard 1 |
| Minor | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` | header, `Residual risks` | If the folder of a listed worktree is replaced by a link to another worktree, the gate verifies the listed branch and git merges in the link target. The header does not state this. | Add the case to the residual risks in the header and in `spec.md`. A check would need one more git call, which AC-18 does not allow. | The command is the canonical one and git's own worktree list is then wrong. Whoever can replace that folder can also write the planner record (residual risk 1). For that reason this row does not block. | Probe P8 |
| Info | `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/other/follow-up.2027-01-01T14-04.md` | items 1 to 4 | A conflict in an admitted fan-in merge cannot be ended with `git merge --abort` or `--continue`, because both stay denied. | File the follow-up issue when this pull request merges. | The spec sets this outside the scope. The planner can now reach that state. | Spec and follow-up text |

Four blocking findings.

---

## Reviewer Probes

Each probe ran the real `enforce-epic-merge-gate.ps1` of the reviewed head (Claude and Codex) and of the merge base (Claude) against a scratch repository with a bare origin, a main checkout, a prepared and pushed child, and integration worktrees. `<sha>` is the recorded `head_sha`. `<I>` is the recorded integration worktree. The merge base denied each probe at stage T.

| Probe | Command or state | Claude head | Codex head | Effect |
|---|---|---|---|---|
| P0 | `git -C <I> merge --no-ff --no-edit <sha>` | admit | admit | intended merge |
| P1 | `-C '<I>` followed by U+200B, a second worktree on `epic/zw-integration` | admit | admit | the merge was made in `epic/zw-integration`; `<I>` did not change |
| P2 | `-C` with a backslash before the last segment, a second worktree on `epic/bs-integration` | admit | admit | the merge was made in `epic/bs-integration`; `<I>` did not change |
| P3 | `-m 'a’ origin/unlisted ‘b' <sha>` | admit | admit | the PowerShell parser reads `origin/unlisted` as a separate argument |
| P4 | `-m "a” other -m “b" <sha>` | admit | admit | PowerShell passes `other` to git as a further merge head, and git accepts the command |
| P5 | `-m --% <sha>`, upstream configured | admit | admit | under PowerShell git used `<sha>` as the message and merged the upstream branch, with the unverified file `src/new.py` |
| P6 | zero-length `epic-orchestrator-state.json` in a live worktree | admit | admit | damaged epic state is ignored |
| P7 | zero-length `epic-planner-state.json` beside the valid one | admit | admit | damaged planner state is ignored |
| P8 | `<I>` replaced by a link to another worktree | admit | admit | the verified branch is not the merged branch |
| P9 | branch-name operand | deny K3 | deny K3 | correct |
| P10 | child head changed and pushed, old `head_sha` used | deny K5 | deny K5 | correct |
| P11 | child changes `src/app.py` | deny K8 | deny K8 | correct |
| P12 | checkpoint file without read permission | deny, read error | deny, read error | correct |

P3 to P5 affect a session whose shell is PowerShell. In a POSIX shell the same texts are one message word. The reviewer tested the PowerShell behavior with PowerShell 7 on Linux, not in a Codex session on Windows.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The helper decides only where the leg already denied, so a case that it does not admit keeps a denial.
- Only exit code 1 proves that no merge is in progress. A timeout denies.
- The operand is a full object id that the pushed ref, the planner record, and the command must all agree on.
- The changed paths are read from a NUL-separated list without rename detection, and links and submodules are refused.
- Recorded names never become git arguments.

#### What needs correction

- The comparison rule in the header covers recorded strings, refs, and paths, but not the selected target root (F1).
- The anchored grammar was designed for POSIX shells and for some PowerShell forms; three forms remain (F2).

### Instruction text audit

- Both dialects give the same four steps: push and fetch, record, merge, backfill. The record is written before the merge.
- The text forbids a forged execution checkpoint.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- All seven new suites, the shared case helper, and the fixture.
- The baseline, phase-gate, final, and sync-check artifacts.
- The CI shard reports at the reviewed head.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, or process. One suite depends on the platform (F4).
- **Isolation:** one condition per row.
- **Speed:** in-memory rows.
- **Diagnostics:** rows compare the exact reason and the exact git arguments.
- **Gap:** `K1-BLANK` supplies an empty string directly and so does not show that the real readers return `$null` for an empty file (F3).

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read |
| No unsafe subprocess or command construction | PASS | Git receives an argument array with one checked object id |
| Input validation at boundaries | FAIL | F1 and F2 |
| Error handling remains explicit | FAIL | F3 |
| Configuration / path handling is safe | FAIL | F1 |
| Only the planner fan-in merge is admitted | FAIL | F1, F2, and F3 |

---

## Research Log

No external research was required.

---

## Verdict

The design is sound, and each correction is small and local. The gate must not merge in its present state, because it admits merges that the planner record does not name.
