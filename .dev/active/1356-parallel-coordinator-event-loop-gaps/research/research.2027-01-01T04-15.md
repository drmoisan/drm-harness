# Research: parallel coordinator event loop gaps (issue #1356)

- Canonical issue: 1356. Branch: `bug/parallel-coordinator-event-loop-gaps-1356`.
- Method: Read, Grep, Glob, and the public Claude Code documentation. No command, test, or validator was run.
- The filename stamp is not a clock reading. It was chosen later than the newest stamp in the folder (`2027-01-01T03-41`).
- Short names: **skill** = `.claude/skills/parallel-orchestrate/SKILL.md`; **agent** = `.claude/agents/parallel-orchestrator.md`; **loop** = the skill's `### Coordinator Event Loop (issue #1287)`; **merge section** = the skill's `## Per-Item Merge to Main (Merge-on-Green)`.
- `ORCHESTRATOR-CONFIRM` marks a fact that the available tools could not verify.

## Conclusion

Change text only, in the skill and the agent (plus their bundle copies), and update the contract test.

1. **One timer.** While any item is in flight, one background `sleep 600` runs for the whole run. It replaces the watcher per pull request.
2. **A wider sweep.** Each event looks up the newest pull request of every in-flight item by branch, so an opened, merged, or closed pull request is seen within about 10 minutes even if nothing reports it.
3. **Outside merge.** The item is `merged` only when its branch holds no work missing from `main`. Otherwise the child opens one follow-up pull request from the same branch.
4. **Stopped items.** One rule covers every item that cannot advance: keep its recorded state, log the reason, release its slot, continue the other lanes, and report it.
5. **Exit.** When nothing can advance, the coordinator records the reason, reports, and ends its turn without claiming completion.

## Event Table (proposed replacement for R2, R3, R4, R7)

| Event | How it is detected | The one reaction | Recorded values |
|---|---|---|---|
| Child opens a pull request | Sweep: `gh pr list --head <branch>` returns an open one | Record it; the normal CI path applies from this sweep on | `pr_number`, `pr_url`, `merge_status: pr_open` |
| Pull request merged by someone else, child running | Sweep: newest state is `MERGED` | Do not merge again. Wait for the child to return, then run the leftover check | `merge_status` stays `pr_open` or `ci_green`; `completed_steps` entry |
| Pull request merged, child returned, no leftover | Leftover check is empty | Confirm by ancestry (step 3), then record the merge | `state: merged`, `merge_status: merged`, `merge_commit_sha`, `merged_at` |
| Pull request merged, child returned, leftover exists | Leftover check lists commits or uncommitted files | Use the follow-up pull request if one is open; otherwise re-delegate the child once to open it | `pr_number` and `pr_url` of the follow-up, `merge_status: pr_open` |
| Pull request closed without merge | Sweep: newest state is `CLOSED` | Child running: wait for its return. Child returned: stopped item | `merge_status: pr_open` (also when it was `ci_green`) |
| Merge confirmation passes 90 minutes | Sweep compares with the recorded enqueue time | Stopped item, reported as `awaiting_merge_queue`; later sweeps and resumes still re-read it | `merge_status: ci_green` unchanged |
| Child returns before opening a pull request | Completion notification, and no pull request for the branch | Stopped item | `merge_status: worktree_created` unchanged |
| Child returns with failed or pending CI | Completion notification and the step 2 re-read | Existing turn gap: re-delegate once at the first conclusive result | `merge_status: pr_open` |
| Re-delegated child returns with no progress | Same pull request head and same gate result as before the re-delegation | Stopped item | `merge_status` unchanged |
| Remediation limit reached | Existing conflict and CI loop rule | Stopped item (terminal, as today) | `state: blocked`, `merge_status: blocked_ci_loop_limit` |
| Item waits for a stopped neighbour | Refill step: the per-edge barrier holds it | Held: not started, reported with the neighbour's number | `merge_status: not_started` unchanged |
| Child runs and never reports | Timer sweep | Its pull request is still handled. The running child keeps the run open; each sweep with no change is not an event | none |
| No item in flight, open run | Exit rule | Report and end the turn | `next_step: await_admission_or_close` |
| Only stopped or held items remain, either mode | Exit rule | Report each item, its reason, and the command that continues it; end the turn | `next_step: await_owner_decision` |
| Closed run, every item merged | Existing completion rule | Run Closing, as today | existing values |

## Q1. Wake source

**Findings**

- No present wake source reports an opened pull request. Loop R3 lists a child notification, the end of a watcher on an *existing* pull request, a due confirmation, and a message.
- `gh pr checks <PR> --watch` and `gh run watch` have no stated bound (code review of #1287, CR-2). #1287 rejected a `Bash(sleep *)` grant because those commands "already provide bounded, event-producing waits". That premise is not correct, so the rejection no longer holds.
- A `(pattern)` suffix in an agent's `tools:` list does not restrict Bash: `## Tool Routes by Agent` of the `execution-environment` skill states that it "admits the bare tool".
- `.claude/settings.json` has no deny rule for `sleep` or `timeout`, and no such rule was found in `.claude/hooks/validate-bash.ps1`. Neither form is refused.
- `tests/scripts/dev_tools/parallel_orchestrator_permission_seam_support.py` treats every backticked command of two or more words in the skill as a prescribed command that needs a matching agent entry. Naming `sleep 600` therefore requires `"Bash(sleep *)"` in the agent's `tools:`. The entry satisfies the contract and adds no capability.
- Documented limits: no time limit on background commands in a local session; 30 minutes by default in `-p`, SDK, CI, and cloud sessions. 600 seconds fits both. A subagent is notified when its background command ends.

**Recommendation.** One `sleep 600` with `run_in_background: true` for the run. Arm it at the end of a sweep when none is running and an item is in flight. Every event, including the end of the timer, runs the same sweep. The bound is one timer and about 10 minutes of detection delay.

**Sweep lookup.** For each item whose `merge_status` is `worktree_created`, `pr_open`, or `ci_green`:
`gh pr list --head <branch> --state all --json number,state,url`. Use the entry with the highest number.

## Q2. Telling the child about an outside merge

- The agent has no `SendMessage`. The platform supports it for subagents, but an agent ID does not survive a coordinator restart, and the message would not change what the child must do.
- The instruction can be given at launch. The five-element kickoff is pinned by `test_parallel_orchestrate_kickoff_keeps_five_elements` and `test_kickoff_element_three_carries_the_combined_issues_line`. Both pin the count of elements; text inside an element is allowed (precedent: issues #1013 and #1047).
- **Recommendation.** Add to element 1, beside the base-branch instruction:

  > The prompt also instructs the child: if its pull request was merged before its work was finished, finish and push the work, open one further pull request from the same branch to `main` when the branch still holds work that is not on `main`, and run S9 on that pull request.

- No edit to `.claude/skills/orchestrate/SKILL.md` or `atomic-plan-contract` is needed, so PR #1344 is not affected.
- A re-delegation carries the same sentence, which covers children launched before this change.
- ORCHESTRATOR-CONFIRM: the child gates accept a second `gh pr create` from the same branch. `enforce-pr-author-skill.ps1` showed no check for an earlier pull request, but the `--require-pr-creation-ready` validation was not traced for a checkpoint that already holds a `pr_gate`.

## Q3. Work left after an outside merge

**Leftover check**, after the child returns:

1. `git fetch origin main`
2. `git log --no-merges --format=%h --name-status <merged headRefOid>..<branch> ^origin/main`
3. `git -C <worktree> status --porcelain`

Starting at the merged head makes the list correct for merge, squash, and rebase merges. `git log origin/main..<branch>` alone over-reports after a squash merge. ORCHESTRATOR-CONFIRM: GitHub keeps `headRefOid` at the merged head after later pushes to the branch.

**Why not the records-only route.** `.claude/hooks/hook-records-only-context.ps1` limits it in ways that lose work in the observed case:

| Content or condition | Route result |
|---|---|
| `.md`, `.txt`, `.log`, `.json`, `.xml` records, `issue.md`, review files | Admitted |
| New files under `evidence/` | Admitted |
| Changed or deleted evidence | Refused (`EVIDENCE_NOT_APPEND`) |
| `spec.md`, `plan.*.md`, `remediation-plan.*.md`, code | Refused (`PATH_NOT_RECORD`) |
| Folder still open | Refused (`FOLDER_OPEN`) |

A folder is finished when it is on `origin/main` and no live worktree holds an open checkpoint for it. The route is therefore closed while the child works, and remains closed if the child halts and its worktree stays. The coordinator would also need an additional worktree that its removal gate does not cover, and its `Agent(pr-author)` use is limited to Run Closing. The parallel records leg applies only to the plan branch of a closed, fully merged run.

**Recommendation.** One follow-up pull request from the item's own branch, authored by the child. It covers records, `spec.md` check-offs, plan files, evidence, and code through the gates that already exist. The cost is one more CI run, and conflicting neighbours wait for it.

## Q4. Checkpoint values

- `next_step` is a free string. Python (`scripts/dev_tools/validate_parallel_orchestrator_state.py`) and TypeScript (`extensions/drm-harness/src/lib/validate/parallel-orchestrator-state-core.ts`) require only that the key exists. `blocked_reason` is not read by either.
- No PowerShell validator of parallel item fields exists. The stop hook `validate-orchestrator-output.ps1` checks structure only for this type.
- `await_admission_or_close` is valid, and the live run already used it. Keep it for the idle open run. Use `await_owner_decision` when stopped or held items remain. Neither contains the forbidden token `await_item_`.
- The reason for a stopped item goes into `completed_steps`, which needs no new field or enum member.

**Do not write `state: blocked` for a stopped item**, except for the existing terminal statuses. The validators accept it with `worktree_created`, `pr_open`, or `ci_green`, but it has three harmful effects:

- `/parallel-remove` rejects a `blocked` item (`decide_removal`), so the item could not be withdrawn and a closed run could not finish.
- The mutation engine pins only `in_flight` items, so a newly admitted conflicting item would lose its protection.
- Drift detection compares only `in_flight` items.

With `state: in_flight` kept, `/parallel-remove` with `detach` or `abandon` remains available, and neighbours stay held because the barrier releases only on `merged` or `worktree_removed`. The slot rule must therefore say that a stopped item does not count toward `max_concurrency`.

A closed pull request must move from `ci_green` back to `pr_open`, because the merge gate authorizes `ci_green` with a matching number.

## Q5. Stop behaviour

- With a running child, the stop hook allows the pause. With none, it allows a valid checkpoint and a non-empty final message. Both end states in this design pass: the idle open run, and the run with only stopped items.
- A background command does not count as a running child, but its end still wakes the coordinator.
- `/parallel-add`, `/parallel-remove`, `/parallel-close`, and `/parallel-run` each start the coordinator again; `/parallel-run` resumes from the checkpoint. Ending the turn with a report is the correct exit, and no process needs to stay alive.
- Current R7 ("does not finish while any item is non-terminal") cannot be met by a stopped item. This is finding CR-1 of #1287 and is fixed by the exit rule.
- The conditions of the exit rule are: no child is running, no merge confirmation is inside its 90 minutes, and no item can start.

## Q6. Copies

- No Codex, `.agents`, or `.github` counterpart of the skill or agent exists. The issue text that mentions Codex counterparts does not match the tree. `config/harness-parity-matrix.json` marks the agent `native`.
- `.claude/rules/parallel-orchestration.md` is generated, and needs no change: no field or enum member is added.

## File List

| File | Change |
|---|---|
| `.claude/skills/parallel-orchestrate/SKILL.md` | Loop, kickoff element 1, merge steps 2 and 3, slot rule, one checkpoint sentence |
| `.claude/agents/parallel-orchestrator.md` | `"Bash(sleep *)"` entry, startup step 4, `### Event Loop` |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md` | Byte-identical copy |
| `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md` | Byte-identical copy |
| `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1` | Updated and new assertions |
| `tests/scripts/dev_tools/test_validate_parallel_orchestrator_state.py` | Accepts both `next_step` values |
| `extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-core.test.ts` | Same case |
| `tests/scripts/claude-hooks/validate-orchestrator-output.artifact-type-dispatch.Tests.ps1` | Same case for the stop hook |

No hook, script, validator, settings, rule, or enum change.

Tests that read the edited text and must stay green without edits:

- `test_parallel_orchestrator_surface_contracts.py` (headings; turn-gap, checkpoint, and completion fragments)
- `test_parallel_orchestrator_permission_contracts.py`
- `test_parallel_issue_adoption_skill_contracts.py`, `test_parallel_issue_combination_contracts.py`
- `test_completion_gate_documentation_contracts.py`, `test_ci_gate_all_checks_contracts.py`
- `test_push_down_claude_resource_contracts.py`, `test_bash_command_shape_surfaces.py`
- Pester: `parallel-orchestrate-run-closing`, `concurrent-review-skill-contract`, `owner-directives-skill-contract`, `NestingDepthContract`, `enforce-parallel-drift-gate`

## Text to Remove or Merge

- Loop: replace R2, R3, R4, and R7 with the event table plus the stopped-item and exit rules. Merge R6 into the timer rule and R10 into R4; step 3 already states the 90 minutes.
- Merge step 3: "On `closed`, stop and report a failure for the item" becomes a pointer to the table. Keep the pinned `awaiting_merge_queue` sentence.
- Checkpoint section: "when the child reports its pull request open" becomes "when the sweep finds its pull request".
- Agent `### Event Loop`: reduce the ten bullets to one paragraph that points to the skill and keeps the pinned phrases.
- Resume (R9 and agent step 4): "re-arm one watcher per open pull request" becomes "re-arm the run timer".

Pinned phrases that can stay true by extension:

- "every non-withdrawn item is terminal" + "or stopped"
- "does not finish while any item is non-terminal" + "and can still advance"

"At most one per open pull request" no longer describes the design, so its assertion should be replaced. The `gh pr checks <PR> --watch` and `gh run watch` assertions should be replaced with one for the timer.

## Rejected Alternatives

- `timeout <n> gh pr checks <PR> --watch` per pull request: bounded, but it cannot see a pull request that does not exist.
- Monitor tool: new tool grant and a 30-minute maximum, with no benefit over the timer.
- SendMessage to the child: new grant, lost on restart, and not needed.
- Coordinator-run records pull request: refuses part of the work and is closed while the child runs.
- `state: blocked` for stopped items: removes the withdrawal route and the pinning.
- New enum member or field: changes two validators, the rule, and its generated copies for no added behaviour.
- New hook or script: larger, and the defect is in the procedure text.

## Testing Implications

- Contract test (Pester, all copies): the table names each required event; the timer, its bound, and "one for the run"; the `gh pr list --head` lookup; the leftover check; the stopped-item and exit rules; both `next_step` values. Assert that the superseded per-pull-request watcher wording is absent.
- Python, TypeScript, and PowerShell: one case each that a checkpoint with each `next_step` value, and a stopped item at `state: in_flight`, is accepted.
- The reaction itself is agent behaviour. Contract tests verify the text, not the run.
- No numeric acceptance criterion is proposed, so no numeric derivation section is included.

## Automation Feasibility

Every step can be performed by agents: text edits, copy updates, tests, and `Invoke-HarnessGeneration.ps1 -Check`. No human step is expected. The three ORCHESTRATOR-CONFIRM items can be resolved with read-only commands or by reading code.

Third ORCHESTRATOR-CONFIRM: `abandon-parallel-item.sh` runs `gh pr close` before it removes the worktree; its result for an already closed pull request was not verified. If it fails, the report for a closed pull request should name `detach` instead.

## Pre-Mortem

- Review checklists: a reviewer could find an event with two reactions, because the loop, merge section, and agent overlap today. The plan must state each reaction once, in the table, and use pointers elsewhere.
- Coverage: not applicable to production code, because no executable file changes; the plan must still record the unchanged baseline.
- Mirror parity: a bundle copy could differ from its source. The plan must update both copies in the same task and run the push-down contract tests and the generator check.
- File size: the contract test could approach the file-size tiers as assertions are added. The plan must check its line count and replace superseded assertions instead of only adding. Markdown is exempt.
- Test isolation: new cases must build checkpoints in memory and mock the file seam, as the named suites do; no temporary files.
- CI-only behavior: other suites read the same sections, so a local run of only the event-loop test could pass while CI fails. The plan must run the listed pytest and Pester suites locally before the push.
- Evidence: evidence must go to `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/<kind>/`. Results in this record come from reading only and must not be cited as test results.
