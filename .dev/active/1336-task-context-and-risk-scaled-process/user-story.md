# task-context-and-risk-scaled-process — User Story

- Issue: #1336
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-12-31

Design detail, field names, and messages are in `spec.md`.

## Story Statements

- As an executor agent, I want each code task to name the symbols and tests it needs, so that I can start or take over at any task without searching for code that planning already found.
- As the repository owner, I want recorded risk to select the process, so that low-risk work finishes sooner and risky work keeps every control.
- As the repository owner, I want an item to move to the full process when execution shows more risk than assessed, so that a wrong first assessment does not weaken control.

## Problem / Why

In the #1294 run, about 22 of 75 working minutes went to finding and reading code that planning had already located. Separately, a bug outside the small file budget receives the full research, specification, planning, and review process whatever its risk.

## Scenarios

1. **Takeover.** A fresh executor resumes a plan at an unchecked code task. It opens the files and symbols in the context block and begins the edit.
2. **Low-risk change in many files.** The cause is known and no risk signal is true. The item gets a brief plan, one combined preflight and execution run, its tests, an independent review, and CI.
3. **Small change to a gate.** One hook file changes. The gate signal is true, so the item takes the full path.
4. **Escalation.** During a low-risk item, the executor finds that a stored format must change. It stops at a task boundary and names the signal. The orchestrator moves the item to the full path, and finished tasks stay finished.
5. **Existing work.** A plan or checkpoint written before this change validates as before.

## Acceptance Criteria

- [x] A new plan is rejected when a code task has no valid context block, and accepted when every code task has one.
- [x] Existing plans without the block and existing checkpoints without a route decision remain valid.
- [x] The same recorded risk signals always select the same path, and any true, missing, unknown, or non-boolean signal selects the full path.
- [x] A low-risk item of more than three production files can complete on the shorter path, which keeps task tests, the final QA loop, independent review, and CI.
- [x] An item can move from the shorter path to the full path during execution without losing finished tasks, and cannot complete on the shorter path afterwards.
- [x] The measured change in instruction text size is reported, and process-reduction ledger entry 0020 (or the next free number) records the reduction and how to revert it.
- [ ] CI is green on the PR head. (CI-dependent)

## Non-Goals

- Changing model selection, test cadence, or the plan size guideline.
- Changing Codex topology, Copilot orchestrator agents, or the preparation of parallel and epic items.
- Checking that a named symbol exists or that a recorded signal is correct.
