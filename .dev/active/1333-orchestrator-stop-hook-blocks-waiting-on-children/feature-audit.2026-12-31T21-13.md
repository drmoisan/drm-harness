# Feature Audit: orchestrator stop hook pause and recorded halt (#1333)

---

**Audit Date:** 2026-12-31
**Feature Folder:** `.dev/active/1333-orchestrator-stop-hook-blocks-waiting-on-children`
**Base Branch:** `main`
**Head Branch:** `bug/orchestrator-stop-hook-blocks-waiting-on-children-1333`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (commit `9aec8aca0c049a696bccdf256633b5d6cb268453`)
- **Head branch/commit:** `bug/orchestrator-stop-hook-blocks-waiting-on-children-1333` (commit `799733f5c9fc3021d298b5c97d30661dfb0664f5`, pull request #1343)
- **Merge base:** `9aec8aca0c049a696bccdf256633b5d6cb268453`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` from the merge base
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: reviewer probes listed in section 6 of the policy audit
- **Feature folder used:** `.dev/active/1333-orchestrator-stop-hook-blocks-waiting-on-children`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` carries the explicit marker `- Work Mode: full-bug`.
- **Scope note:** Full branch diff. The review runs concurrently with CI.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md`: only source

### Acceptance criteria

1. AC1: With several children of the stopping agent, of which one is an attributed running `subagent` entry, the stop is allowed on both stops with a note starting `ORCHESTRATOR_STOP_PAUSED:`, including when the assistant text is empty, and no checkpoint is read.
2. AC2: When the child has completed and is absent from `background_tasks`, the full check applies.
3. AC3: When the child entry has a failed status or any status other than `running`, the full check applies.
4. AC4: When the only running `subagent` entry is the stopping agent itself, the full check applies and no metadata is read.
5. AC5: When the only other running `subagent` entries have a `parentAgentId` different from the payload `agent_id`, the full check applies.
6. AC6: When the only running entries are shells or monitors, the full check applies and no metadata is read.
7. AC7: When `agent_id`, `background_tasks`, `agent_transcript_path`, or the child metadata is missing, malformed, mismatched, or unreadable, including when the reader throws, the full check applies.
8. AC8: A checkpoint field that states a child is running, without matching payload and metadata evidence, never causes a pause.
9. AC9: An `orchestrator-state` checkpoint that claims completion with unmet requirements and no running child is blocked on both stops, with `blocked_reason` equal to `none` and with another valid value.
10. AC10: A valid halt is blocked on the first stop and allowed on the re-entered stop with a note starting `ORCHESTRATOR_STOP_HALTED:`. The release states that the run is not complete, and the hook does not modify the checkpoint.
11. AC11: A malformed halt (a missing required key, an unknown `blocked_reason`, or a malformed optional record) is blocked on both stops.
12. AC12: A `human_interaction` halt combined with a completion claim is blocked on both stops for `orchestrator-state`. Without a completion claim it is blocked on the first stop and allowed on the re-entered stop.
13. AC13: A valid halt with an owner-directive error is blocked on both stops with the owner-directive reason.
14. AC14: The completion-claim helper and `Test-CompletionAsserted` return the same result for each completion term and for a checkpoint with no completion term.
15. AC15: `epic-orchestrator-state` and `parallel-orchestrator-state` stops are allowed as a pause under the AC1 evidence. Without that evidence their results are unchanged, including for a checkpoint with a `blocked_reason`.
16. AC16: A failed load of `subagentstop-running-child.ps1` blocks the stop and names the file.
17. AC17: Each changed or added hook is byte-identical to its bundle copy, the Claude bundle `core.json` lists the new sibling, and the push-down contract tests pass.
18. AC18: The execution-environment brief source contains the new bullet, its generated and bundle copies match, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift.
19. AC19: The hook header describes the pause, the valid halt, and the re-entry behavior as implemented.
20. AC20: Line coverage is at least 85% for each changed or added PowerShell production file, with no regression on changed lines. No branch gate applies to PowerShell.
21. AC21: The full toolchain completes in one clean pass, and the existing `validate-orchestrator-output*` suites pass without changed assertions.
22. AC22 (CI-dependent): CI is green on the pull request head commit.

---

## Acceptance Criteria Evaluation

Test rows named RC and PH passed in `evidence/qa-gates/pester-full.2026-12-31T20-40.md`. Full criterion text is in the inventory above.

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC1: With several children of the stopping agent, of which one is an attributed running `subagent` entry, the stop is allowed on both stops with a note starting `ORCHESTRATOR_STOP_PAUSED:`, including when the assistant text is empty, and no checkpoint is read. | PASS | RC-1, RC-11, PH-1, PH-2, PH-16; reviewer entry-script probe gave exit 0 and the paused note | launcher `pester` suite | - |
| 2 | AC2: When the child has completed and is absent from `background_tasks`, the full check applies. | PASS | PH-3 (child absent) | launcher `pester` suite | - |
| 3 | AC3: When the child entry has a failed status or any status other than `running`, the full check applies. | PASS | RC-6, PH-3 (failed, completed) | launcher `pester` suite | - |
| 4 | AC4: When the only running `subagent` entry is the stopping agent itself, the full check applies and no metadata is read. | PASS | RC-6, PH-3 (self only) | launcher `pester` suite | - |
| 5 | AC5: When the only other running `subagent` entries have a `parentAgentId` different from the payload `agent_id`, the full check applies. | PASS | RC-9, RC-12, PH-3; reviewer probe with `child-2` gave exit 2 | launcher `pester` suite | - |
| 6 | AC6: When the only running entries are shells or monitors, the full check applies and no metadata is read. | PASS | RC-6, PH-3; reviewer probe with a shell entry gave exit 2 | launcher `pester` suite | - |
| 7 | AC7: When `agent_id`, `background_tasks`, `agent_transcript_path`, or the child metadata is missing, malformed, mismatched, or unreadable, including when the reader throws, the full check applies. | PASS | RC-2, RC-4 to RC-10, RC-13, PH-3 | launcher `pester` suite | The outer `catch` has no test (CR-1); the listed conditions are tested |
| 8 | AC8: A checkpoint field that states a child is running, without matching payload and metadata evidence, never causes a pause. | PASS | PH-4 | launcher `pester` suite | The pause check runs before the checkpoint is read |
| 9 | AC9: An `orchestrator-state` checkpoint that claims completion with unmet requirements and no running child is blocked on both stops, with `blocked_reason` equal to `none` and with another valid value. | PASS | PH-6, also through the default routing invoker | launcher `pester` suite | - |
| 10 | AC10: A valid halt is blocked on the first stop and allowed on the re-entered stop with a note starting `ORCHESTRATOR_STOP_HALTED:` | PASS | PH-7, PH-8, PH-9, PH-13 | launcher `pester` suite | - |
| 11 | AC11: A malformed halt (a missing required key, an unknown `blocked_reason`, or a malformed optional record) is blocked on both stops. | PASS | PH-10 | launcher `pester` suite | - |
| 12 | AC12: A `human_interaction` halt combined with a completion claim is blocked on both stops for `orchestrator-state` | PASS | PH-11, for all five completion terms | launcher `pester` suite | - |
| 13 | AC13: A valid halt with an owner-directive error is blocked on both stops with the owner-directive reason. | PASS | PH-12 | launcher `pester` suite | - |
| 14 | AC14: The completion-claim helper and `Test-CompletionAsserted` return the same result for each completion term and for a checkpoint with no completion term. | PASS | PH-15; both functions read | launcher `pester` suite | - |
| 15 | AC15: `epic-orchestrator-state` and `parallel-orchestrator-state` stops are allowed as a pause under the AC1 evidence | PASS | PH-1, PH-14 | launcher `pester` suite | - |
| 16 | AC16: A failed load of `subagentstop-running-child.ps1` blocks the stop and names the file. | PASS | `hook-dependency-failure.Claude.Tests.ps1`, row for the new sibling | launcher `pester` suite | - |
| 17 | AC17: Each changed or added hook is byte-identical to its bundle copy, the Claude bundle `core.json` lists the new sibling, and the push-down contract tests pass. | PASS | `cmp` in this review; `core.json` diff; pytest and Jest contract selections | `cmp <hook> <bundle copy>` | - |
| 18 | AC18: The execution-environment brief source contains the new bullet, its generated and bundle copies match, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift. | PASS | PH-18; `cmp` of the four copies; generator check with no drift | `Invoke-HarnessGeneration.ps1 -Check` | - |
| 19 | AC19: The hook header describes the pause, the valid halt, and the re-entry behavior as implemented. | PASS | PH-17; header compared with the code | launcher `pester` suite | - |
| 20 | AC20: Line coverage is at least 85% for each changed or added PowerShell production file, with no regression on changed lines | PASS | 99.39%, 97.73%, 94.44%; changed lines of existing files 37 of 37 | read `artifacts/pester/powershell-coverage.xml` | Recomputed from the coverage report |
| 21 | AC21: The full toolchain completes in one clean pass, and the existing `validate-orchestrator-output*` suites pass without changed assertions. | PASS | Static, Pester, and contract artifacts, one pass, no restart; no existing suite in the diff | `git diff --name-only 9aec8aca0..HEAD -- tests` | The full pytest and Jest suites run in CI, as the plan states |
| 22 | AC22: CI is green on the pull request head commit. | UNVERIFIED | CI is running on the reviewed head; no check has failed | `gh pr checks 1343` | Pending CI. S9 checks it off after the green gate |

---

## Summary

**Overall Feature Readiness:** PASS, with AC22 pending CI

**Criteria summary:**
- **PASS:** 21 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 1 criterion (AC22, CI-dependent)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None. AC22 cannot be verified until CI completes. It is listed as pending-CI, and the merge waits for it.

**Recommended follow-up verification steps:**

1. At S9, confirm CI is green on the pull request head, then check off AC22.
2. After merge, compare refusal counts and sleep-and-poll time for one run, as the spec's Test Strategy describes.

---

## Acceptance Criteria Check-off

AC1 to AC21 were already checked in `spec.md`, and this review confirms them. The review changed no checkbox. AC22 stays unchecked.

### Acceptance Criteria Status

- Source: `spec.md`
- Total AC items: 22
- Checked off (delivered): 21
- Remaining (unchecked): 1
- Items remaining: AC22 (CI-dependent): CI is green on the pull request head commit.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 22 | 21 | 1 | Checkbox-backed |
