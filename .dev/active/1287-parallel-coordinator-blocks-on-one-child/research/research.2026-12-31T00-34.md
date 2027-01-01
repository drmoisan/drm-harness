# Research: parallel coordinator blocks on one child (Issue #1287)

- Issue: #1287
- Work mode: full-bug
- Feature folder: `.dev/active/1287-parallel-coordinator-blocks-on-one-child/`
- Inputs read: `issue.md`, `spec.md` (template, Draft), `.dev/potential/promoted/2026-12-10-parallel-coordinator-blocks-on-one-child.md`, `.dev/potential/promoted/2026-12-10-coordinator-cannot-adopt-external-child.md`, `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/agents/parallel-orchestrator.md`, `.claude/skills/parallel-run/SKILL.md`, `.claude/skills/epic-orchestrate/SKILL.md`, `config/harness-parity-matrix.json`, the pinning tests named below, and the Claude Code sub-agents documentation page.
- Environment facts (tool routes, command-text restrictions, contract tests, CI shape) are taken from the `execution-environment` skill and are cited, not restated.
- Facts this researcher could not confirm with its tools (no Bash, no `git`, no `gh`) are marked ORCHESTRATOR-CONFIRM.

## 1. Is the defect already fixed on the current tree?

**NO.**

The parallel surfaces specify how each item is launched (`run_in_background: true`) but do not specify what the coordinator does between launches and completions. No text on any parallel surface defines an event loop, names the events the coordinator reacts to, requires CI reads for open item pull requests other than on that item's own child completion, requires messages to be processed between events, forbids ending a turn or blocking on one item, or fixes the `next_step` value while items are in flight.

Evidence (searches over the whole tree, Markdown and code):

- Search for `event loop|event-driven|stay responsive|await_item|next_step.*await|while (a|the|one) child` matches only the #1287 and #1293 intake/feature records, the `mermaid-diagram` skill (unrelated), and unrelated feature audits. No match in any `.claude/skills/parallel-*/SKILL.md`, `.claude/agents/parallel-orchestrator.md`, or their bundle copies.
- The observed `next_step: await_item_11_done` string appears in no surface. The coordinator composed it; the surfaces give no vocabulary for the waiting state (`## Parallel-Level Checkpoint` lists `next_step` as a written field with no value set; `.claude/rules/parallel-orchestration.md` invariant 1 only requires its presence).
- Search for `run_in_background|completion notification|background` in `.claude/{skills,agents,rules}` finds only the spawn parameter (parallel, epic, epic-plan, parallel-plan) and the "never from an in-memory completion notification" durability clauses. None says what the coordinator does after the background launch returns.

## 2. Text that causes or permits a synchronous per-item wait

All citations are in `.claude/skills/parallel-orchestrate/SKILL.md` unless noted; the bundle copy carries the same text (ORCHESTRATOR-CONFIRM byte identity).

1. `## Per-Item Merge to Main (Merge-on-Green)`, "Procedure, per item", step 1 and step 2: the procedure is written as a sequence that starts "On child completion". Each item's merge is reachable only after that item's own child returns. Nothing directs the coordinator to read CI for an open item pull request whose child has not yet reported, and nothing places this procedure inside a loop over all in-flight items.
2. Same section, step 2, **Turn gap** paragraph: "poll `gh pr checks` through the parser above until the conclusion is terminal, then re-delegate the child once to resume at the CI green gate". This is an unbounded per-item poll with no instruction to service other items or messages during it.
3. Same section, step 3: "Confirm the merge before step 4. Every 30 seconds, for at most 90 minutes, read the pull-request state ...". This is a per-item synchronous wait of up to 90 minutes during which the procedure gives no instruction to service other items.
4. Same section, step 2, "the item waits until its child pushes the check-off and re-runs S9" and the **Concurrent review** paragraph "keep `merge_status: pr_open` and treat the item as not done": correct per-item states, but with no loop they leave the coordinator nothing defined to do other than wait.
5. `## Per-Item Merge-Conflict Handling`, steps 1, 2, and 4 and the turn-gap re-delegation: "re-delegates that item's child orchestration" without restating the spawn parameters, so a re-delegation can be issued in the foreground (a blocking `Agent` call). `## Per-Item Branch and Worktree Lifecycle` step 2 and the spawn-parameters paragraph of `## Parallel-Mode Kickoff Parameter` state `run_in_background: true` for the first spawn only.
6. `## Cohort Barrier and Max-Concurrency Slot Filling`, **`max_concurrency` slot filling**: "refill each freed slot" names no trigger. The slot is freed by an event the procedure never defines, so slot refill depends on the coordinator happening to act after a completion.
7. `.claude/agents/parallel-orchestrator.md`, `## Delegation Model`: "`run_in_background: true` — items within a cohort run concurrently up to `max_concurrency`" explains the flag as a concurrency device for children, not as a responsiveness requirement for the coordinator. `## Cohort Scheduling` rule 2 repeats the untriggered refill. `## Startup Protocol` step 4 says "resume from the recorded `next_step`" with no defined waiting value.
8. `.claude/skills/parallel-run/SKILL.md`, `## Procedure` step 3 and `## Scope`: delegates all behavior to `parallel-orchestrate`; it adds no wait wording and needs no change.

No per-cohort global barrier wording remains: `## Cohort Barrier and Max-Concurrency Slot Filling` already defines a per-edge barrier and the **Availability argument** explicitly rejects a global barrier.

## 3. Background agent behavior and what the repository already says

External source (Claude Code sub-agents documentation, `https://code.claude.com/docs/en/sub-agents`, fetched 2026-12-30), quoted:

- "Background subagents run concurrently while you continue working."
- "A background subagent's results reach Claude as a completion notification in a later turn."
- Nested subagents: "Interactive terminal session: only the top-level subagent's summary returns to you, because a subagent that launches background subagents waits for their results before it finishes." and "`claude -p` and the Agent SDK: the spawning subagent waits only for a foreground nested subagent. A background nested subagent reports to your main conversation if it outlasts the spawning subagent."
- "A background subagent can leave a background Bash or PowerShell command running past the end of its turn. When that command ends, Claude Code sends the subagent a notification."
- "A subagent treats messages from the agent that launched it as normal task direction, including mid-task course corrections". The page does not state when a queued message is read while an agent waits; the issue records that messages arrive only at the coordinator's next tool round.
- With fork mode on (default from v2.1.302), "Claude also can't wait for a subagent other than `web-fetch` in interactive terminal, VS Code, or desktop sessions on your machine."

Consequences for the coordinator (a depth-1 subagent, `## Nesting Depth` of the skill):

- The background `Agent` call returns at once; the child's result arrives later as a notification. Between notifications the coordinator sits in a runtime wait for its background children. A CI-green transition on GitHub is not a notification, so an item whose child is long-running (item 11) holds the coordinator in that wait while another item's green pull request (item 13) produces no event at all.
- In `claude -p` and SDK runs, a coordinator that finishes while children run loses their reports to the main conversation. The coordinator must therefore never finish while any item is non-terminal.
- A background Bash command is a supported wake source: its completion sends the coordinator a notification. This is the mechanism to bound every wait and to turn CI transitions into events.

What the repository already says: only the spawn flag (`run_in_background: true`) and the durability doctrine "never from an in-memory completion notification" (`## Cohort Barrier and Max-Concurrency Slot Filling`, `## Per-Item Merge to Main (Merge-on-Green)` step 2, `## Completion Requirements` item 1, agent `## Startup Protocol` step 4). No surface mentions the Monitor tool, a background Bash wake source, or notification semantics.

Epic surface as a pattern source: `.claude/skills/epic-orchestrate/SKILL.md` (`## Epic Integration Branch Lifecycle` item 4; `## Wave Barrier (Two-Layer Design)` closing paragraph) and `.claude/agents/epic-orchestrator.md` (`## Delegation Model`, `## Wave Scheduling`) use the same `run_in_background: true` flag and the same durability clause, and the epic integration-tip CI wait (`## Integration-Tip Regeneration`) is a synchronous 30-second/90-minute poll. The epic surface offers no reusable event-loop pattern; it has the same latent shape. It is out of scope for #1287 and is hash-pinned (see section 5).

## 4. Mirror set and generation

| Production file | Copy | Generated? | Source to edit |
|---|---|---|---|
| `.claude/skills/parallel-orchestrate/SKILL.md` | `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md` | No | Edit both copies by hand, byte-identical |
| `.claude/agents/parallel-orchestrator.md` | `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md` | No | Edit both copies by hand, byte-identical |

- `config/harness-parity-matrix.json`: `claude:agent:parallel-orchestrator` has `disposition` `native` with no `target_paths` and no `generated_from`. `claude:skill:parallel-orchestrate` has `disposition` `shared` and `target_paths` `.agents/skills/parallel-orchestrate/SKILL.md`, with no `generated_from` and no generator. That target does not exist on disk: Glob `.agents/skills/parallel*/**` returns nothing, and no `.agents` or Codex-bundle copy exists. No source under `scripts/harness-generation/sources/` covers either file (Glob `scripts/harness-generation/sources/**/*parallel*` returns only `rules/parallel-orchestration.json` and `rules/parallel-orchestration.md`). `HarnessGeneration.RepoGate.Tests.ps1` therefore does not render these files; a hand edit is not drift. ORCHESTRATOR-CONFIRM: run `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` after the edit to verify that the `shared` entry with an absent target raises no finding.
- No `.codex/agents/parallel-orchestrator*` exists (Glob over `.codex` returns nothing), and no `.github` parallel orchestrator agent exists. Codex has no parallel surface.
- `.claude/rules/parallel-orchestration.md` is generated from `scripts/harness-generation/sources/rules/parallel-orchestration.json` / `.md`. The recommended fix does not edit it (no schema or enum change; `next_step` is a free string under invariant 1).
- `.claude/skills/parallel-run/SKILL.md` and its bundle copy need no change.
- The `execution-environment` brief states no fact about coordinator behavior, so the maintenance rule in its `## Purpose and Maintenance` does not require an update. Listing the new contract suite under `## Contract Tests That Pin Mirrored Files` is optional and would add four byte-identical brief copies to the change; the recommendation is to leave the brief unchanged.

## 5. Contract tests that pin these files

| Test file and test | Pins | Fix impact |
|---|---|---|
| `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` `PINNED_FROZEN_SURFACE_HASHES` | Hashes of `.claude/agents/epic-orchestrator.md` and `.claude/skills/epic-orchestrate/SKILL.md` only | None, provided the epic files are not edited. The parallel files are not hash-pinned. |
| `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py::test_agent_body_contains_exactly_the_nine_required_headings` | Agent `##` headings equal `AGENT_HEADINGS` (nine) | Must not add a `##` heading to the agent. Use a `###` subsection (only `## ` lines count, `top_level_headings` in `parallel_orchestrator_surface_test_support.py`). No test update. |
| same file `::test_orchestrate_skill_first_thirteen_headings_match_required_layout` | Skill has exactly 17 `##` headings; first 13 equal `SKILL_HEADINGS` | Adding a `##` breaks the count. Use a `###` subsection inside an existing section. No test update. |
| same file `::test_orchestrate_skill_reserved_wave_four_sections_close_the_file` | Last three `##` headings are the F6/F7/F8 reserved sections | Unaffected by a `###` subsection placed earlier. |
| same file, `SECTION_OBLIGATION_CASES` (`merge-on-green-parent-executes-merge`, `merge-on-green-turn-gap-redelegation`, `cohort-barrier-and-slot-filling-order`, `completion-both-run-modes`, others) | Whitespace-collapsed fragments, e.g. "keep `merge_status: pr_open` and treat the item as not done", "re-delegate the child once to resume at the CI green gate", "durably confirm pull-request state and check conclusion with `gh pr view --json state,mergedAt,headRefOid`", "Execute `gh pr merge --merge <PR>`", "ascending item-key order" | Keep every pinned fragment verbatim when rewording the turn-gap and step 3 sentences. No test update needed if preserved. |
| `tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py` with `merge_queue_documentation_expectations.py` (`claude-parallel-orchestrate-merge`, `claude-parallel-orchestrate-conflict`, `claude-parallel-orchestrator-agent`) | Fragments in `## Per-Item Merge to Main (Merge-on-Green)` ("A zero exit status does not prove a merge", "report the item as `awaiting_merge_queue`, leave its `merge_status` at `ci_green`, and do not record `merged`", "Never re-issue `gh pr merge` in a loop after a `not_queued` outcome", "the queue replaces that `gh pr update-branch` cycle", "`merge_status: merged` only after the merge is confirmed by polling and ancestry check") and agent `## Completion Requirements` | The phrase "Every 30 seconds, for at most 90 minutes" is not pinned for the parallel skill and may be reworded. Keep the listed fragments. No test update. |
| `tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py::test_merge_on_green_always_rereads_every_check` | `MERGE_ON_GREEN_FRAGMENTS` present and `MERGE_ON_GREEN_SUPERSEDED` absent, in both skill copies | Keep the `gh pr checks <PR> --json bucket,name,state,link,workflow` / `Invoke-CiGateParser.ps1` re-read text. ORCHESTRATOR-CONFIRM the superseded list before rewording step 2. |
| `tests/scripts/dev_tools/test_parallel_orchestrator_permission_contracts.py::test_every_prescribed_parent_write_target_has_a_persona_write_grant` | A sentence with a write verb (`WRITE_VERBS`) or `to`/`into`/`under` before a path token must name a path the agent `tools:` can write | New loop text that records state must name only `artifacts/orchestration/parallel-orchestrator-state.json` or `.dev/parallel/<slug>/...`, both granted. |
| `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1` | `### Run Closing` tokens in both skill and agent copies | Unaffected if `### Run Closing` is not edited. |
| Other suites that read `parallel-orchestrate` text: `agent-memory-skill-contract`, `checkpoint-hygiene-skill-contract`, `child-worktree-resume-recovery-skill-contract`, `concurrent-review-skill-contract`, `fable-policy-authority-wording`, `NestingDepthContract`, `owner-directives-skill-contract`, `parallel-scheduling-rule-wording`, `planner-worktree-removal-contract`, `regeneration-path-skill-contract` (all `tests/scripts/claude-runtime/`); `test_parallel_complexity_routing_contracts.py`, `test_parallel_issue_adoption_skill_contracts.py`, `test_parallel_issue_combination_contracts.py`, `test_parallel_mutation_rejection_signal_contracts.py`, `test_bash_command_shape_surfaces.py`, `test_skill_bundle_contract_repo.py`, `test_epic_bounded_child_return_contract.py` (`tests/scripts/dev_tools/`) | Fragments in sections the fix does not edit | Additive text does not affect them. Preflight greps each for the sentences the plan rewrites (turn gap, step 3). |
| `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py` | Bundle text equals source; bundled file listed in a pack manifest | Both files are already bundled; edit both copies identically. No manifest change. |
| File size (`tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`, `.claude/hooks/enforce-file-size-limit.ps1`) | Covered extensions | Markdown is exempt: `$allowedExtension` in `.claude/lib/file-size-policy/FileSizePolicy.psm1` lists `.py`, `.ps1`, `.psm1`, `.ts`, `.tsx`, `.js`, `.cjs`, `.mjs`, `.cs`, `.sh`, `.bats` only, and `config/file-size-baseline.json` has no `.md` entry. A new Pester test file is covered and must stay under 500 lines. |

No existing test asserts wording that the recommended fix must remove. No existing test needs updating if the pinned fragments are preserved and only `###` headings are added.

## 6. Related separately filed issue

Yes: issue #1293, "coordinator-cannot-adopt-external-child", lifecycle record `.dev/potential/promoted/2026-12-10-coordinator-cannot-adopt-external-child.md`, status "Promoted -> .dev/active/1293-coordinator-cannot-adopt-external-child/". Its expected behavior offers an `adopt` operation or, "preferably, the coordinator never blocks (filed separately)". Glob of `.dev/active/129*/**` shows no #1293 active folder on this tree (only #1296); ORCHESTRATOR-CONFIRM whether the #1293 folder exists on another branch.

Scope boundary for #1287: the event loop covers items the coordinator launched and recorded in `items[]`. Adopting a child the main session launched (agent id and worktree registration, barrier accounting for external launches, merging without a `standalone_merge_authorizations` record) stays in #1293. The #1287 loop reduces the need for #1293 but does not implement adoption. The `## Nesting Depth` main-session fallback, in which no coordinator runs, is also unchanged.

Issue `.dev/potential/promoted/2026-12-10-parallel-default-maximum-concurrency.md` names #1287 as an overlap ("the coordinator must stay responsive to merge items as they finish"); no change there is required.

## 7. Recommended fix design

### Candidate approaches

- **A (selected): specified coordinator event loop in the skill and agent prose, using existing tools.** Add one `###` subsection that defines the loop, re-point the per-item procedure steps at it, and add a Pester contract suite pinning the wording in all four copies. Wake sources are child completion notifications plus background Bash commands that the agent's existing `Bash(gh *)` grant already covers. Advantages: no hook, script, schema, or enum change; matches the repository convention that orchestration procedure lives in skill prose and is pinned by content tests (`parallel-orchestrate-run-closing.Tests.ps1`, `concurrent-review-skill-contract.Tests.ps1`). Limitation: compliance is behavioral, so the contract test proves wording, not runtime behavior; this matches every other coordinator procedure.
- **B (rejected): a bundled tick script plus a hook that denies foreground `Agent(orchestrator)` calls from `parallel-orchestrator`.** It would add PowerShell production files, a registry entry, a bundle copy, and pack manifest entries (batch-budget and dependency-closure exposure), while the runtime already forces background launches under fork mode. Disproportionate for a procedural gap. A hook remains a possible follow-up if the prose loop proves insufficient.
- **C (rejected): a `Bash(sleep *)` timer grant.** Adds a tool grant and a generic wait primitive; `gh pr checks --watch` and `gh run watch` in the background already provide bounded, event-producing waits inside the existing grant.

### Production files

1. `.claude/skills/parallel-orchestrate/SKILL.md` and its bundle copy:
   - Add `### Coordinator Event Loop (issue #1287)` at the end of `## Per-Item Branch and Worktree Lifecycle` (before `### Resuming a Stopped Item (issue #1274)`), so the `##` count stays 17.
   - `## Per-Item Merge to Main (Merge-on-Green)`: state that the per-item procedure runs as a handler inside the loop for every in-flight item on each event, not only on that item's child completion; reword the turn-gap poll and the step 3 confirmation so each is a bounded per-event re-read (keep the 90-minute bound, measured from the recorded enqueue time; keep all pinned fragments).
   - `## Per-Item Merge-Conflict Handling` and the turn-gap re-delegation: state that every re-delegation uses the spawn parameters of `## Parallel-Mode Kickoff Parameter`, including `run_in_background: true`.
   - `## Cohort Barrier and Max-Concurrency Slot Filling`: name the loop as the trigger for slot refill.
2. `.claude/agents/parallel-orchestrator.md` and its bundle copy: add a `### Event Loop` subsection under `## Delegation Model` (keeps nine `##` headings) that summarizes the rules and cites the skill subsection by heading; amend `## Startup Protocol` step 4 so resume from the waiting `next_step` value re-enters the loop after re-deriving durable state.
3. No hook, script, rule, schema, enum, settings, or `tools:` change.

### Rules the spec should state

1. **Background launch and re-delegation.** Every `Agent(orchestrator)` call, first spawn and every re-delegation (turn gap, merge conflict, merge-group CI failure), uses `run_in_background: true`. The coordinator never issues a foreground `Agent` call for an item.
2. **Event loop.** After the first launch batch the coordinator runs a loop until every non-withdrawn item is terminal (`merged`, `worktree_removed`, `blocked_ci_loop_limit`, `blocked_drift`, or withdrawn). Each iteration handles one event, then re-evaluates every in-flight item.
3. **Events.** (a) a child completion notification; (b) a CI transition on an open item pull request, observed through a background `gh pr checks <PR> --watch` whose completion notifies the coordinator; (c) a merge-confirmation re-read due (bounded background wait such as `gh run watch` on the merge-group run, or the next other event); (d) a message from the launching agent or the owner.
4. **Per-event sweep.** On every event, for every item with `merge_status` `pr_open` or `ci_green`, run the durable `gh pr view` and `gh pr checks` re-read of `## Per-Item Merge to Main (Merge-on-Green)` step 2 regardless of which item produced the event; merge each item that satisfies the `ci_green` conditions; then refill freed slots under the per-edge barrier and `max_concurrency`. All existing gates (head SHA match, concurrent review join, CI-dependent check-offs, merge gate) are unchanged.
5. **Messages between events.** Keep every foreground command short so a queued message is read at the next tool round; act on a message (scheduling, status request, owner directive recorded per the `owner-directives` skill) before arming the next wait.
6. **Never block on a single child.** No foreground command may wait on one item: `--watch`, `gh run watch`, and merge-confirmation waits run only as background Bash commands, bounded, at most one per open pull request. The turn-gap poll and the step 3 confirmation are per-event re-reads, not inline loops.
7. **Never finish early.** The coordinator does not end its run while any item is non-terminal and keeps at least one wake source armed (a running child or a background watcher). This covers the documented case that a background nested subagent that outlasts its parent reports to the main conversation.
8. **`next_step` while waiting.** Write one fixed value, for example `event_loop`, with the in-flight set derivable from `items[]`; never a per-item value such as `await_item_<n>_done`. Update `last_updated` and a `completed_steps` entry on each handled event. The value is a free string under invariant 1, so no rule or validator change is needed; the enqueue time used by the 90-minute bound is recorded in a `completed_steps` entry, not a new field.
9. **Resume from durable state.** On resume with `next_step: event_loop`, re-derive state from `git worktree list --porcelain`, `git branch`, and `gh pr view` (existing doctrine), re-arm one watcher per open pull request, and re-enter the loop. Notifications are wake signals only; no decision is taken from notification content without the durable re-read.
10. **Scope.** Items launched by the main session are out of scope (#1293). Run Closing is unchanged: it starts only after the loop ends, so its records pull request confirmation may use the step 3 bounded wait.

### Tests

- New Pester suite `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1`, modeled on `parallel-orchestrate-run-closing.Tests.ps1`: for the two skill copies and the two agent copies, extract the new `###` subsection and assert required tokens per rule (for example `run_in_background: true`, `event_loop`, `gh pr checks`, `--watch`, `never ... foreground`, resume wording); assert the forbidden token `await_item_` appears in no copy; assert each re-delegation sentence in `## Per-Item Merge-Conflict Handling` and the turn-gap paragraph names `run_in_background: true`; assert the two skill copies and the two agent copies are byte-identical. The suite reads committed files through `Get-Content`, creates no file, and starts no process.
- Fail-before: the suite fails on the current tree because the subsections and tokens are absent (fail-before evidence under `evidence/regression-testing/`).
- Existing suites listed in section 5 stay unchanged and must pass.

## Numeric Derivation Evidence

Numeric claim: the fix edits two production surfaces with two copies each (four files).

- Complete Family: every committed copy of the parallel-orchestrate skill and the parallel-orchestrator agent, across `.claude/`, `.agents/`, `.codex/`, `.github/`, and both bundle roots under `extensions/drm-harness/resources/`.
- Exhaustive Search Scope: the whole worktree.
- Inclusion Rules: a file whose path ends in `skills/parallel-orchestrate/SKILL.md` or whose name starts with `parallel-orchestrator` and is an agent definition (`.md` or `.toml`).
- Exclusion Rules: the rule `parallel-orchestration.md` and its sources (not edited); TypeScript validator files `parallel-orchestrator-state-*.ts`; test files; a parity-matrix `target_paths` entry with no file on disk (`.agents/skills/parallel-orchestrate/SKILL.md`).
- Primary Search Strategy or Query Expression: Glob `**/skills/parallel-orchestrate/SKILL.md` and Glob `**/parallel-orchestrat*`, plus Glob `**/parallel-orchestrat*` under `.codex` and `.github`, plus Glob `.agents/skills/parallel*/**`.
- Primary Member Set: `.claude/skills/parallel-orchestrate/SKILL.md`; `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md`; `.claude/agents/parallel-orchestrator.md`; `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md`.
- Primary Count: 4.
- Cross-check Search Strategy or Query Expression: the `$script:SkillCopies` and `$script:AgentCopies` lists in `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1`, together with `PARALLEL_ORCHESTRATE_COPIES` (`_with_mirror(CLAUDE_BUNDLE, PARALLEL_ORCHESTRATE)`) in `tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py`, and the `claude:agent:parallel-orchestrator` (native, no targets) and `claude:skill:parallel-orchestrate` entries of `config/harness-parity-matrix.json`.
- Cross-check Member Set: repository and bundle skill copy; repository and bundle agent copy.
- Cross-check Count: 4.
- Member-set Comparison: the normalized sets are identical. The matrix-declared `.agents/skills/parallel-orchestrate/SKILL.md` target is excluded by the exclusion rule because Glob `.agents/skills/parallel*/**` returns no file.

## Pre-Mortem

- Review checklists: a reviewer may flag rewording of pinned merge-on-green sentences or a new `##` heading. Mitigation: the plan adds only `###` subsections, preserves every fragment listed in section 5 verbatim, and records a preflight grep of each pinning test for each rewritten sentence.
- Coverage: not applicable to production code, because the fix changes Markdown only and adds no production PowerShell, Python, or TypeScript; the new Pester suite is a test file. The PowerShell coverage gate is unaffected.
- Mirror parity: the bundle copies can drift from the sources, failing `test_push_down_claude_resource_contracts.py`. Mitigation: one task edits each source and its bundle copy together, and the new suite asserts byte identity; the harness generator `-Check` is run to confirm the `shared` matrix entry with an absent `.agents` target raises no finding (ORCHESTRATOR-CONFIRM). The `execution-environment` brief is not edited, because it states no fact the fix changes.
- File size: Markdown is exempt (`$allowedExtension` in `FileSizePolicy.psm1`); the new `.Tests.ps1` file is covered and is kept under 500 lines.
- Test isolation: the new suite must read committed files only, create no temporary file, and leave no global or environment state, or `Invoke-PoshQCLeakScan` in `poshqc / PowerShell QC static` fails. Mitigation: `BeforeDiscovery`/`BeforeAll` script-scoped data only, as in `parallel-orchestrate-run-closing.Tests.ps1`.
- CI-only behavior: the suite lands in a scanned folder and is assigned to a shard automatically; it must use `Join-Path`, forward-slash relative paths, and exact file-name case for the Linux runner. It does not diff against `origin/main`.
- Evidence: fail-before and pass-after runs of the new suite go to `evidence/regression-testing/` with `Timestamp`, `Command`, `EXIT_CODE`, and `Output Summary`, and Pester counts are read from `artifacts/pester/pester-junit.xml`, not from the PoshQC MCP result, per the `execution-environment` brief.
