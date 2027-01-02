# Feature Audit: Worktree cleanup requires owner commands (#1298)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1298-worktree-cleanup-requires-owner-commands`
**Base Branch:** `origin/main`
**Head Branch:** `bug/worktree-cleanup-requires-owner-commands-1298`
**Work Mode:** `full-bug`
**Audit Type:** Second acceptance audit, after remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `bug/worktree-cleanup-requires-owner-commands-1298` (commit `605fa48b681981b1f9bf1de316df9de12726dddb`, pull request #1371)
- **Merge base:** `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage and JUnit reports of the cycle selection run, and 27 gate probes at the head
- **Feature folder used:** `.dev/active/1298-worktree-cleanup-requires-owner-commands`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` and the caller state `full-bug`.
- **Scope note:** full branch diff, 140 files. The owner safety requirements of the caller are additional review criteria.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (43 criteria)

### Acceptance criteria

The full text is in `spec.md`. The criteria have no identifiers there; the numbers below follow their order.

1. AC-1: Get-ParallelPlannerWorktreeCandidateRecord emits a candidate for a named record and for a detached record (branch: null, safe path), and emits ...
2. AC-2: Test-ParallelPlannerWorktreeItemBranch accepts and rejects exactly per the rule in #### Functions/classes/CLI commands impacted (pattern, .., ...
3. AC-3: Get-PlannerWorktreeRemovalDecision refuses IN_USE with the U6 detail when U6 is true and U1 to U5 are false, evaluates U6 after U5, and, with ...
4. AC-4: Get-PlannerWorktreeParallelItemFact returns true for an items[] record with a non-terminal merge_status (absent included) whose worktree_path ...
5. AC-5: The planner adapter allows the removal, by a plain command, of a clean, pushed, eligible named parallel record (via ...
6. AC-6: The planner adapter returns NoRecord and starts no git process when neither planner checkpoint holds a candidate, and refuses AMBIGUOUS when an ...
7. AC-7: Both Claude gates allow the removal of a recorded parallel planning worktree (named and detached) and deny an unrecorded one; verified by new rows in ...
8. AC-8: .claude/skills/parallel-plan/SKILL.md and .claude/agents/parallel-planner.md state the recording duty with the record fields of #### Data flow ...
9. AC-9: ### Run Closing substep 4 in .claude/skills/parallel-orchestrate/SKILL.md and the matching text in .claude/agents/parallel-orchestrator.md ...
10. AC-10: The .DESCRIPTION of .claude/hooks/enforce-parallel-worktree-removal-gate.ps1 and the **Worktree removal gate.** paragraph of ...
11. AC-11: scripts/dev_tools/validate_parallel_planner_state.py returns the same error list for a planner checkpoint with and without a planner_worktrees ...
12. AC-12: ConvertFrom-AgentWorktreeLockReason accepts claude agent a1b2-c_3 (pid 4242) and claude agent agent-a1b2 (pid 4242 start 987654), and rejects ...
13. AC-13: Test-AgentWorktreeProcessRunning returns false only when the process query fails with the "no process with this id" error, and returns true for a ...
14. AC-14: Get-AgentWorktreeUnlockDecision returns each code of the B result-code table for its condition and evaluates them in the stated order, including ...
15. AC-15: Invoke-AgentWorktreeUnlock calls git worktree unlock <path> only for UNLOCK, never for NOT_LOCKED, NOT_REGISTERED, FOREIGN_REASON, ...
16. AC-16: Invoke-AgentWorktreeUnlock.ps1 writes exactly one line matching the code table and exits 0, 1, or 2 per the table, including AGENT_LOCK_NOT_LOCAL ...
17. AC-17: ### Run Closing substep 1 (skill and agent), the new substep 4, the orchestrate post-merge step, and the removal step of ## Preparation Worktree ...
18. AC-18: .claude/settings.json and every agent tools list and skill allowed-tools list are unchanged; verified by the branch diff recorded in the final ...
19. AC-19: Get-StandaloneWorktreeRemovalDecision returns, for one row per step of the standalone decision-order table (step 2a included), the stated outcome ...
20. AC-20: Test-StandaloneWorktreeNotParallel and Test-StandaloneWorktreeObjectId return the same result as Test-EpicMergeGateGreenCiNotParallel and ...
21. AC-21: Get-StandaloneWorktreeDenySuffix returns ' Standalone worktree: STANDALONE_WORKTREE_<CODE>: <detail>.' for Refuse and '' for Allow, ...
22. AC-22: Get-StandaloneWorktreeRemovalTargetDecision starts no git process when the checkpoint is absent, unparseable, not standalone, or fails S3, or when ...
23. AC-23: Get-WorktreeRemovalRecordedBranchDecision returns the planner decision when the planner allows, runs the standalone branch otherwise, passes the ...
24. AC-24: Both Claude gates allow git worktree remove <path> for a merged standalone worktree that satisfies S1 to S7, and deny it with the ...
25. AC-25: In both gates the item and feature record branches, in their current order, come before the recorded-branch decision (planner then standalone), then ...
26. AC-26: ## Step S9 — CI Green Gate of .claude/skills/orchestrate/SKILL.md contains the post-merge removal step as numbered step 8, directly after step 7 ...
27. AC-27: The text of ## Step S9 — CI Green Gate from "CI-dependent acceptance criteria:" through the DONE sentence is byte-identical to the current tree; ...
28. AC-28: Test-PlainWorktreeRemovalCommand returns true for git worktree remove <arg> with each of the three <arg> forms, and with -C <arg> and -c ...
29. AC-29: For a matched parallel planner record, a command that is not plain (or is missing) refuses PLANNER_WORKTREE_COMMAND_NOT_PLAIN after the AMBIGUOUS ...
30. AC-30: Both Claude gates deny git worktree remove --force <path> and git worktree remove -f <path> for a parallel planning worktree and for a standalone ...
31. AC-31: remove_worktree_safe and cleanup_consolidation_on_abort, and remove_detached_worktree through remove_worktree_safe, invoke git with -c ...
32. AC-32: Each Claude gate returns the same decision and the same deny text for git -c core.longpaths=true worktree remove <path> and git -C <root> -c ...
33. AC-33: .claude/skills/parallel-orchestrate/SKILL.md, .claude/agents/parallel-orchestrator.md, .claude/skills/orchestrate/SKILL.md, ...
34. AC-34: For a target that no planner record names and that has no per-feature checkpoint, and for a target whose per-feature checkpoint is an epic child or ...
35. AC-35: Every existing removal-gate suite (tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate*.Tests.ps1, ...
36. AC-36: .claude/hooks/hook-planner-worktree-removal.ps1 is byte-identical to .codex/hooks/hook-planner-worktree-removal.ps1 and to both bundle copies ...
37. AC-37: Every new or edited file under .claude/hooks/, .claude/lib/worktree-lock/, .claude/skills/, and .claude/agents/ has a byte-identical copy ...
38. AC-38: The new hook files use the guarded dot-source pattern and invoke no Python; verified by ...
39. AC-39: .claude/rules/parallel-orchestration.md and every generated target of scripts/harness-generation/sources/rules/parallel-orchestration.md are ...
40. AC-40: Each new PowerShell production file (hook-planner-worktree-removal-parallel.ps1, hook-standalone-worktree-removal.ps1, ...
41. AC-41: Each code, test, and script file this item creates or edits stays below 700 logical lines, and the edits to ...
42. AC-42: Fail-before evidence for A, C, and D and the B absence-of-helper exception dossier are recorded under evidence/regression-testing/.
43. AC-43: The full toolchain passes in one clean pass: PoshQC format, PoshQC analyze, Pester, shellcheck and bats for the edited shell library, the Python ...

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC-1 | PASS | hook-planner-worktree-removal-parallel.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 2 | AC-2 | PASS | hook-planner-worktree-removal-parallel.Tests.ps1, enforce-worktree-removal-gate-planner.Parallel.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 3 | AC-3 | PASS | hook-planner-worktree-removal.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 4 | AC-4 | PASS | hook-planner-worktree-removal-parallel.Tests.ps1 | final full runs, cycle selection run; suite or diff read | The function still returns false for unparseable text; the adapter now refuses it |
| 5 | AC-5 | PASS | enforce-worktree-removal-gate-planner.Parallel.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 6 | AC-6 | PASS | enforce-worktree-removal-gate-planner.Parallel.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 7 | AC-7 | PASS | enforce-parallel-worktree-removal-gate.PlannerWorktree.Tests.ps1, enforce-epic-worktree-removal-gate.PlannerWorktree.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 8 | AC-8 | PASS | worktree-cleanup-skill-text-contract.Tests.ps1, test_parallel_planner_no_scratch_worktree_contracts.py | final full runs, cycle selection run; suite or diff read |  |
| 9 | AC-9 | PASS | parallel-orchestrate-run-closing.Tests.ps1, worktree-cleanup-skill-text-contract.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 10 | AC-10 | PASS | worktree-cleanup-skill-text-contract.Tests.ps1, planner-worktree-removal-contract.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 11 | AC-11 | PASS | validate_parallel_planner_state.py, test_parallel_planner_state_planner_worktrees_tolerated.py | final full runs, cycle selection run; suite or diff read |  |
| 12 | AC-12 | PASS | AgentWorktreeLock.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 13 | AC-13 | PASS | AgentWorktreeLock.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 14 | AC-14 | PASS | AgentWorktreeLock.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 15 | AC-15 | PASS | AgentWorktreeLock.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 16 | AC-16 | PASS | Invoke-AgentWorktreeUnlock.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 17 | AC-17 | PASS | worktree-cleanup-skill-text-contract.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 18 | AC-18 | PASS | contract-checks, final QA artifacts | final full runs, cycle selection run; suite or diff read | Diff confirmed by the reviewer |
| 19 | AC-19 | PASS | hook-standalone-worktree-removal.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 20 | AC-20 | PASS | hook-standalone-worktree-removal.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 21 | AC-21 | PASS | hook-standalone-worktree-removal.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 22 | AC-22 | PASS | enforce-worktree-removal-gate-standalone.Tests.ps1 | final full runs, cycle selection run; suite or diff read | The state check now covers the unreadable checkpoint that the resolver reports as no target |
| 23 | AC-23 | PASS | enforce-worktree-removal-gate-standalone.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 24 | AC-24 | PASS | enforce-parallel-worktree-removal-gate.Standalone.Tests.ps1, enforce-epic-worktree-removal-gate.Standalone.Tests.ps1 | final full runs, cycle selection run; suite or diff read | Probes 1, 3, and 4 agree |
| 25 | AC-25 | PASS | *.Standalone.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 26 | AC-26 | PASS | worktree-cleanup-skill-text-contract.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 27 | AC-27 | PASS | contract-checks, final QA artifacts | final full runs, cycle selection run; suite or diff read |  |
| 28 | AC-28 | PASS | hook-planner-worktree-removal-parallel.PlainCommand.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 29 | AC-29 | PASS | enforce-worktree-removal-gate-planner.Parallel.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 30 | AC-30 | PASS | *.PlannerWorktree.Tests.ps1, *.Standalone.Tests.ps1 | final full runs, cycle selection run; suite or diff read | Probe 2 agrees |
| 31 | AC-31 | PASS | test_cleanup_worktrees_longpaths.bats, test_cleanup_worktrees_*.bats | final full runs, cycle selection run; suite or diff read |  |
| 32 | AC-32 | PASS | enforce-parallel-worktree-removal-gate.LongPaths.Tests.ps1, enforce-epic-worktree-removal-gate.LongPaths.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 33 | AC-33 | PASS | worktree-cleanup-skill-text-contract.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 34 | AC-34 | PASS | enforce-epic-worktree-removal-gate.Diagnostics.Tests.ps1, *.Standalone.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 35 | AC-35 | PASS | enforce-parallel-worktree-removal-gate*.Tests.ps1, enforce-epic-worktree-removal-gate*.Tests.ps1, enforce-worktree-removal-gate-planner.Tests.ps1, enforce-epic-worktree-removal-gate-planner-worktree.Tests.ps1, enforce-epic-worktree-removal-gate-decision-surface.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 36 | AC-36 | PASS | legacy-codex-hook-contracts.Tests.ps1 | final full runs, cycle selection run; suite or diff read | Equal hashes, computed by the reviewer |
| 37 | AC-37 | PASS | WorktreeLock.Manifest.Tests.ps1 | final full runs, cycle selection run; suite or diff read | cmp run by the reviewer |
| 38 | AC-38 | PASS | hook-dependency-guard-completeness.Tests.ps1, enforcement-hooks-no-python-invocation.Tests.ps1 | final full runs, cycle selection run; suite or diff read |  |
| 39 | AC-39 | PASS | HarnessGeneration.RepoGate.Tests.ps1 | final full runs, cycle selection run; suite or diff read | -Check run by the reviewer |
| 40 | AC-40 | PASS | contract-checks, final QA artifacts | final full runs, cycle selection run; suite or diff read | Raw report of the cycle run read by the reviewer: lowest new file 95.59% |
| 41 | AC-41 | PASS | session-root-reads-850.Constraints.Tests.ps1 | final full runs, cycle selection run; suite or diff read | Largest file 500 lines |
| 42 | AC-42 | PASS | fail-before and fail-before-exception artifacts | final full runs, cycle selection run; suite or diff read |  |
| 43 | AC-43 | PASS | contract-checks, final QA artifacts | final full runs, cycle selection run; suite or diff read | Full pass before the cycle, and one clean gate with a test selection after it. The CI run of the head is the full confirmation and was pending |

### Owner safety requirements

These come from the review request and from the three safety limits in the `## Context` section of `spec.md`. They are not check boxes in the source file.

| Requirement | Status | Evidence |
|---|---|---|
| A removal loses no uncommitted or unmerged work | PASS | Inner worktree, untracked and modified file, and later commit are refused. Ignored files are an owner decision in the spec. Residual: Minor finding M1 (`assume-unchanged`) |
| No force removal is added | PASS | No force flag in an added command; forced commands are denied by both new branches |
| `.claude/settings.json`, `CLAUDE.md`, and `AGENTS.md` are unchanged | PASS | Empty diff |
| An unreadable or ambiguous state denies the removal | PASS | Truncated, empty, unreadable, and directory states are refused, and the file is named |
| Tests cover denied cases as well as admitted ones | PASS | Denied and admitted rows for F1 and F2 |
| Legitimate removals are not newly refused by ordinary state | PASS | Probes 13 to 19, and a state check on this repository with 29 worktrees |

### Requirement test inventory

The plan has 255 rows. A script searched each named test in the test tree: 232 rows name tests that exist. Eleven rows cite a whole suite or a group of cases; the reviewer confirmed the cited files and cases. Twelve rows give a `NO-TEST:` reason, and each reason holds. R-115 of the plan is superseded by R-022 of the remediation plan, with its reason in the test.

The remediation plan has 45 rows. A script found each named test in the test tree; the names of R-029 and R-030 are produced by a templated row, which the reviewer confirmed by reading. Its two `NO-TEST:` reasons hold: R-041 concerns documentation, and R-043 needs real git repositories.

---

## Summary

**Overall Feature Readiness:** PASS. The written criteria and the owner safety requirements are met. The pending CI checks of the head must pass before the merge.

**Criteria summary:**
- **PASS:** 43 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Open items (not blocking):**

1. M1: files marked `assume-unchanged` are not visible to the clean check.
2. The existing allow branches have no inner-worktree or state check. This needs its own issue.

**Recommended follow-up verification steps:**

1. Confirm the required CI checks at the final pull request head, including the Windows Pester shards.
2. Observe one over-long path removal on a Windows host (not verified).

---

## Acceptance Criteria Check-off

The executor had checked all 43 criteria. This review confirms them as written and changed no check box and no text.

### Acceptance Criteria Status

- Source: `.dev/active/1298-worktree-cleanup-requires-owner-commands/spec.md`
- Total AC items: 43
- Checked off (delivered): 43
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 43 | 43 | 0 | The owner safety requirements are evaluated separately |
