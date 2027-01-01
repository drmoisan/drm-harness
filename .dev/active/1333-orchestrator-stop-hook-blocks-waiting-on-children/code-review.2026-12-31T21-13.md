# Code Review: orchestrator stop hook pause and recorded halt (#1333)

---

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1333-orchestrator-stop-hook-blocks-waiting-on-children`
**Base Branch:** `main` (merge base `9aec8aca0c049a696bccdf256633b5d6cb268453`)
**Head Branch:** `bug/orchestrator-stop-hook-blocks-waiting-on-children-1333` at `799733f5c9fc3021d298b5c97d30661dfb0664f5`
**Review Type:** Initial review

---

## Executive Summary

The orchestrator stop hook no longer treats every stop as a completion claim. The change is small and conservative: each new release path needs positive evidence, and any doubt leads to the full check.

**What changed:**
- `subagentstop-running-child.ps1` (new) returns the ids of running children. A child counts only when the payload lists it as a running `subagent` and its metadata file names the stopping agent as parent.
- `validate-orchestrator-output.ps1` allows the stop as a pause when such a child exists. Otherwise it applies the full check, and releases a valid halt after one block.
- `validate-orchestrator-output-routing.ps1` gains the valid-halt and completion-claim predicates.
- The execution-environment brief, bundle copies, and pack manifest are updated.

**Top 3 risks:**
1. The pause relies on two runtime formats outside this repository, `background_tasks` and the child metadata file. If either changes, the hook returns to its earlier behavior.
2. The hook checks the structure of a halt, not whether its reason is true. The spec accepts this, and the run stays recorded as halted.
3. In `claude -p` and Agent SDK sessions the runtime does not resume a paused parent. The brief documents this.

**PR readiness recommendation:** **Go**, subject to CI. No finding requires a change before merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/hooks/subagentstop-running-child.ps1` | lines 127-130 | CR-1: No test runs the outer `catch`, which gives the full check when anything outside the per-candidate block throws. | In a later change, add a case that mocks `Get-TranscriptPathFromEnvelope` to throw and expects no ids. | It is one of the paths that keep the hook restrictive on bad evidence. By reading, it returns no ids. | `artifacts/pester/powershell-coverage.xml`: lines 128 and 129 have 0 hits |
| Info | `.claude/hooks/validate-orchestrator-output-routing.ps1` | `Test-OrchestratorOutputCompletionClaim` | CR-2: `step8_status: completed` counts as a completion claim, so a run that records it and then halts is still blocked on every stop. | No change. Consider it if refusals recur after a merge-stage halt. | AC12 and AC14 require these terms. The orchestrate skill keeps `step8_status` at `in_progress` until the join, so normal concurrent runs are not affected. | Reviewer probe on the live checkpoint; orchestrate skill, `## Concurrent Review and CI`, item 10 |
| Info | `.claude/hooks/validate-orchestrator-output.ps1` | re-entry release | CR-3: `stop_hook_active` does not show why the earlier stop was blocked. A run blocked for another reason that then records a valid halt is released at its next stop, without a block that names the halt. | No change. | This meets "at most one block". The released note states only that an earlier stop was blocked. | Code reading; spec `### Decision table` |
| Nit | `.claude/hooks/validate-orchestrator-output.ps1` | `.NOTES` header | CR-4: One header line was extended without re-wrapping and is much longer than its neighbors. | Re-wrap it when the header is next edited. | Readability only. | Diff of the `.NOTES` block |

No Blocker or Major findings. No covered file is at or above 700 logical lines.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The pause check runs before any checkpoint is resolved or read, so a checkpoint field cannot influence it.
- String values are type-checked on the property itself. A one-element array cannot pass as a string.
- The id pattern uses `\A` and `\z` and admits no path separator, so an id cannot leave the transcript directory or carry a trailing newline.
- A halt decision is held until the owner-directive and relay checks have run, so a halt cannot hide those errors.
- The completion-claim terms match `Test-CompletionAsserted`, and a parity test pins them.

#### API and safety notes

- No existing function signature changed. The new decision key `Halted` is read with `ContainsKey`, so existing decisions without it are unaffected.
- `epic-orchestrator-state` and `parallel-orchestrator-state` gain only the pause. PH-14 pins their other results.
- The new sibling loads through the same guarded pattern as the others, and a failed load blocks.

#### Error handling and logging

- Broad catches write a debug record and return the restrictive result.
- Allowed stops write one note to stderr and exit 0. The hook writes no file.

---

## Test Quality Audit

The tests cover every row of the spec's decision table on both stops. Fail-before evidence exists for both suites and matches the plan's expected lists.

### Reviewed test and QA artifacts

- `tests/scripts/claude-hooks/subagentstop-running-child.Tests.ps1`: each attribution condition, including which files are read
- `tests/scripts/claude-hooks/validate-orchestrator-output.PauseAndHalt.Tests.ps1`: pause, halt, false completion, and parity
- `evidence/qa-gates/pester-full.2026-12-31T20-40.md`: 34599 passed, 0 failed
- `evidence/qa-gates/coverage-comparison.2026-12-31T21-02.md`: no coverage drop. The reviewer recomputed the per-file figures.

### Quality assessment

- **Determinism:** in-memory seams and two committed fixtures; no clock
- **Isolation:** one row per case
- **Speed:** no process start in either suite
- **Diagnostics:** `-Because` text carries the actual message or note

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Pattern scan of the added lines; fixture ids are synthetic |
| No unsafe subprocess or command construction | ✅ PASS | The change starts no process |
| Input validation at boundaries | ✅ PASS | Types, patterns, and ordinal comparisons in `Get-SubagentStopRunningChildId` |
| Error handling remains explicit | ✅ PASS | Unusable evidence gives the full check |
| Configuration / path handling is safe | ✅ PASS | Only the transcript's own directory is read |
| False completion stays blocked | ✅ PASS | PH-6 and PH-11, including the default routing invoker |
| Forged evidence | ✅ PASS (accepted limit) | A forged metadata file must still name an id that the runtime lists as running; stated in the spec and the file header |

---

## Research Log

No external research was required. The runtime behavior is confirmed in `research/research.2026-12-31T16-35.md`, `## Orchestrator Confirmation`.

---

## Verdict

The change does what the spec states, and no blocking or major finding was found. It is ready for the normal pull request flow once CI passes. CR-1 is worth a small follow-up test and does not hold the merge.
