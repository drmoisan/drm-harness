# Code Review: parallel coordinator blocks on one child (#1287)

- Base: `main` at merge base `9aec8aca0c049a696bccdf256633b5d6cb268453`
- Head: `f139e7bb0471b45dbc7ca2b118d1aaf13c003eb6` (branch `bug/parallel-coordinator-blocks-on-one-child-1287`, pull request #1352)
- Reviewer: feature-review agent, 2027-01-01 (UTC)
- Sources: the full branch diff, the PR context artifacts at the head, issue.md, spec.md, the plan, and the evidence folder

## Executive Summary

The change addresses each of the six root causes in `spec.md`. The skill gains a loop with named events and a sweep of every open item, so a green pull request no longer depends on its own child reporting at that moment. Both inline waits (the turn-gap poll and the 30-second merge-confirmation poll) become per-event re-reads, and every re-delegation path names `run_in_background: true`. The text also handles a case the spec left implicit: an item whose merge was already issued is read through the step 3 confirmation and is not merged a second time.

The existing gates remain in force for an item whose child has not finished: step 2 still requires the child-reported head SHA, no pending CI-dependent criteria, and a `PASS` concurrent review before `ci_green` is recorded.

No blocking finding. Three non-blocking observations are recorded; CR-1 merits a follow-up issue.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/skills/parallel-orchestrate/SKILL.md` (and its bundle copy; same rule in `.claude/agents/parallel-orchestrator.md`) | Event loop rules R2 and R7; step 3 outcomes `awaiting_merge_queue` and `closed` | CR-1: R7 says the coordinator does not finish while any item is non-terminal and always keeps a wake source armed, but some items cannot become terminal without outside action. Cases: a 90-minute expiry leaves the item at `ci_green`; a `closed` pull request has no terminal status; a child that halts before opening a pull request leaves the item at `worktree_created`; an item held back by a blocked neighbour stays `not_started`. With no running child or watcher, R7 cannot be satisfied and no halt-and-report outcome is stated. | Open a follow-up issue that amends the spec: when no child is running and no remaining item can progress, record the state, report the stuck items, and end the turn without reporting completion. | The delivered text follows the approved R2 and R7 wording, and the fix is a spec change, so this is not a defect of the delivery. Before this change the outcome was also undefined, but no rule forbade ending the run. The effect is limited to runs that already have a failed or held item. | Skill step 3 text and R2 and R7 text in the diff; self-review observation 1 records the blocked-neighbour case |
| Info | `.claude/skills/parallel-orchestrate/SKILL.md` | Event loop rules R3 and R6 | CR-2: the text calls `gh pr checks <PR> --watch` and `gh run watch` bounded background waits but states no bound or means of bounding them; neither command in the prescribed form carries a time limit. | Consider stating the bound (for example the background command's time limit) in the CR-1 follow-up. | A watcher on a check that never concludes produces no wake event, so the 90-minute evaluation then depends on another event. | R3 and R6 text in the diff |
| Info | `evidence/baseline/test-cadence-tier.2026-12-31T00-35.md` | line 5 | CR-3: one trailing space, reported by `git diff --check`. | None. Generated evidence is not altered after the fact. | No effect on behavior. | `git diff --check` |

## Implementation Audit

### Python implementation audit (if applicable)

#### What changed well

No Python file changed.

#### Typing and API notes

Not applicable.

#### Error handling and logging

Not applicable.

### TypeScript implementation audit (if applicable)

#### What changed well

No TypeScript file changed.

#### Type safety and maintainability

Not applicable.

#### Error handling and logging

Not applicable.

### PowerShell implementation audit (if applicable)

#### What changed well

The new suite scopes its assertions to the section or paragraph that must carry each token (event loop, turn gap, step 3, conflict, slot, startup), so a token elsewhere in the long skill file cannot satisfy them.

#### API and safety notes

Helpers are read-only and are defined inside `BeforeAll`. No state outlives the suite.

#### Error handling and logging

An absent heading returns an empty string, which surfaces as a list of missing tokens naming the copy.

### C# implementation audit (if applicable)

#### What changed well

No C# file changed.

#### Type safety and API notes

Not applicable.

#### Error handling and logging

Not applicable.

## Test Quality Audit

### Reviewed test and QA artifacts

- evidence/regression-testing/fail-before.2026-12-31T23-26.md and pass-after.2027-01-01T00-01.md
- evidence/qa-gates/phase-gate.P3.2027-01-01T00-06.md, pester-final.2027-01-01T00-18.md, pytest-final.2027-01-01T00-18.md
- evidence/qa-gates/coverage-delta.2027-01-01T00-18.md and scope-and-mirror.2027-01-01T00-19.md

### Quality assessment prompts

- The fail-before run fails T1 to T13 for absent headings and tokens, and T14 passes because the copies were already identical. This is the expected pattern.
- The suite proves wording, not runtime behavior. `spec.md` records that limit under Risks & Mitigations.
- The suites that pin the surrounding text pass unmodified, so the rewording dropped no pinned fragment.

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets, host names, or absolute paths added | PASS | Reviewer read of the diff and search of the feature folder |
| No new tool grant | PASS | Agent frontmatter is not in the diff; watchers use the existing `Bash(gh *)` grant |
| Merge gates not weakened | PASS | R4 restates the head SHA match, review join, CI-dependent check-offs, and merge gate; step 2 conditions are unchanged |
| No duplicate merge command | PASS | R4 routes an item with an issued merge to the step 3 confirmation; step 3 keeps the rule against re-issuing in a loop |
| Backward compatibility | PASS | R9 and startup step 4 resume from a `next_step` value written before the change |
| Mirror parity | PASS | `cmp` of both pairs |
| File size advisory | PASS | No covered file at or above 700 lines |

## Research Log

1. Read the full diff of the skill and agent, and the complete merge and conflict sections at the head.
2. Compared both source and bundle pairs with `cmp`: identical.
3. Searched skills and agents for `await_item_`: no match.
4. Merged the head with the current `origin/main` tip in memory: no conflict.

## Verdict

No blocking finding. The review verdict is PASS. CR-1 is recommended as a follow-up issue.
