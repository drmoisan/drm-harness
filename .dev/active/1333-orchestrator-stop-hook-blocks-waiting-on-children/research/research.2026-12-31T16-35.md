# Research: orchestrator stop hook blocks waiting on children (Issue #1333)

Scope: design input for `.claude/hooks/validate-orchestrator-output.ps1`. Work mode: full-bug.

Labels: **[supplied]** is a fact established by the orchestrator and not re-derived here; **[verified]** was read in this worktree; **[inferred]** follows from verified code but was not executed; **[confirm]** needs a check by an agent with Bash.

## Owner-Approved Contract

1. A child agent launched by this orchestrator is still running: the stop is allowed as a pause.
2. No child is running: the completion check applies exactly as now.
3. A truthful, structurally valid recorded halt stops after at most one block and never counts as completion.
4. Child state comes from evidence the orchestrator cannot simply assert; undeterminable state falls through to the full check.

## Recommendation Summary

- Add one functions-only sibling, `.claude/hooks/subagentstop-running-child.ps1`. It returns the ids of running `subagent` entries that are attributed to the stopping agent.
- Attribute each candidate through its runtime-written metadata file (`parentAgentId` equals the payload `agent_id`), not by scanning the parent transcript. Reasons are in `## Pause Check`.
- Call it in `Invoke-OrchestratorOutputValidation` directly after the envelope validity check, before target resolution. Call it also in `validate-agent-memory-committed.ps1`.
- Add a halt predicate to `validate-orchestrator-output-routing.ps1`. On a valid halt, the routing block becomes non-repairable, so the existing `StopHookActive` rule releases the second stop.
- Write distinct stderr tokens: `ORCHESTRATOR_STOP_PAUSED:` and `ORCHESTRATOR_STOP_HALTED:`.

## Supplied Facts

All **[supplied]**; provenance is as given by the orchestrator on 2026-12-31.

- **A (official hooks documentation).** SubagentStop carries `stop_hook_active`, `agent_id`, `agent_type`, `agent_transcript_path`, `last_assistant_message`, `background_tasks`, and `session_crons`. The two arrays are scoped to the parent session. Entries carry `id`, `type`, `status`, `description`, and `agent_type` for subagents. Transcripts are written asynchronously and may lag. After 8 consecutive stop-hook continuations without a tool call, the platform ends the turn.
- **B (live probe, Claude Code 2.1.358).** A running background child appears as `type: "subagent"`, `status: "running"`, with `id` equal to its agent id. A background subagent also lists itself as running. Siblings and other orchestrators' children appear too, so attribution is required.
- **C (parentage evidence).** The parent transcript holds a `type: "user"` record whose top-level `toolUseResult` has `isAsync: true`, `status: "async_launched"`, and `agentId`. Beside the transcript, `agent-<child id>.meta.json` holds `parentAgentId`, `agentType`, `spawnDepth`, and, at the end, `finished`.
- **D (resumption).** In interactive sessions a running background subagent child resumes its parent on completion (64 recorded cases), and the grandparent gets no "completed" notification in between. In `claude -p` and Agent SDK sessions the parent is not resumed. A stop with only a background shell running did notify the grandparent as completed, so only `subagent` entries justify a pause.
- **E (halt cause).** Of 202 no-child refusals, 194 were `ROUTING_CONTRACT_BLOCKED:` whose first error was that `blocked_reason` is not `none`, on checkpoints with a real reason and no `human_interaction` halt entry. `issue.md` counts 203 such refusals; the one-count difference is not reconciled here.

## Current Behavior

All **[verified]**.

- `Invoke-OrchestratorOutputValidation` runs in this order: dependency failures, envelope validity, item-target resolution (transcript head and worktree list), `Get-OrchestratorOutputBlockDecision`, fallback note, re-entry policy.
- `Get-OrchestratorOutputBlockDecision` runs in this order: empty output, checkpoint resolution, file and JSON shape, four required fields, `objective`, `human_interaction`, routing dispatch, owner directives, owner pass-down, feature folder (`orchestrator-state` only), wave barrier (epic only).
- `StopHookActive` is read only when `Repairable` is `$false`. Both routing-failure returns set `Repairable = $true`, so a halted checkpoint is blocked on every stop. This explains the mismatch with the hook header that `issue.md` reports.
- A `human_interaction` requirement with response `halt` returns before the routing dispatch with `Repairable = $false`, so it already blocks once (test row O-11).
- `Test-OrchestratorStateCompletionReadiness` emits the unconditional errors, then step-status errors, then the `blocked_reason` error. **[inferred]** For the 194 refusals, `blocked_reason` was the first error, so those checkpoints had no unconditional error and would satisfy the structural half of the halt predicate below.
- No instruction tells an orchestrator to poll for child agents. A search of `.claude/agents`, `.claude/skills`, `.agents`, and `.codex` for poll, sleep, "wait for", background, notification, and "end its turn" found merge, CI, early-start-marker, and quota waits only. The `run_in_background: true` instructions do not say how to wait. This agrees with supplied fact F.

## Pause Check

### Position

After the dependency check and the `IsValid` check, before `Resolve-OrchestratorOutputItemTarget`.

- Dependency failures and invalid envelopes keep today's result. An invalid envelope is non-repairable and already blocks at most once.
- The check needs no checkpoint, so it also covers a waiting orchestrator whose checkpoint is not yet written or resolvable.
- It applies when `last_assistant_message` is an empty string. The empty-output rule asks for a completion summary, which a pause does not owe.
- It ignores `stop_hook_active`, because a pause is valid on any stop of a sequence.

### Predicate

Return an empty list at the first unmet condition:

1. `agent_id` is a string matching `\A[A-Za-z0-9_-]{1,128}\z`. This also prevents path traversal.
2. `background_tasks` exists and is an array.
3. Collect entries that are objects with string `id` (same pattern), `type` ordinally `subagent`, and `status` ordinally `running`, excluding `id` equal to `agent_id`. Skip malformed entries; de-duplicate ordinally.
4. No candidates: return, with no file read.
5. `agent_transcript_path` resolves through `Get-TranscriptPathFromEnvelope`, and its leaf is exactly `agent-<agent_id>.jsonl`. The archived #897 capture shows this `subagents/agent-<id>.jsonl` form **[verified]**.
6. For each candidate, read `agent-<candidate id>.meta.json` in the same directory through an injectable reader. Attribute the candidate when the parsed object has a string `parentAgentId` ordinally equal to `agent_id`.

The stop is a pause when at least one candidate is attributed. Any exception yields an empty list.

Implementation trap **[verified by reading]**: do not read `background_tasks` through `Get-JsonPropertyValue`. Its `return` unrolls a one-element array to its element and an empty array to `$null`. Read the property value directly.

### Metadata file or transcript scan

The preferred design (stream the transcript, collect `async_launched` ids) is workable but has two defects that the metadata file avoids:

| Point | Metadata file (recommended) | Transcript scan |
|---|---|---|
| Child first run in the foreground, then resumed with SendMessage | Attributed, because parentage does not depend on launch mode | Missed: no `async_launched` record is expected for it **[inferred]** |
| Background child later resumed with SendMessage | Attributed, same id | Attributed, same id |
| Cost | One small file per running candidate | Parses a transcript that can reach tens of MB |
| Write lag | Written for the child, separate from the parent's transcript stream | Launch record may lag; a model turn normally separates launch from stop |
| Text injected through Bash output | Not read at all | Needs strict structural parsing |

Both sources are undocumented runtime formats. If either changes, the result is no attribution and the full check, which is today's behavior.

**[confirm]** before planning: while a nested background child is running, its `.meta.json` already exists with `parentAgentId`. Supplied fact C implies this, because `finished` is added later. If the check fails, use the transcript scan with a cheap substring pre-filter on `async_launched`, then parse the line and require the top-level `toolUseResult.status` and `toolUseResult.agentId` pair.

### Residual limits

- An agent with Bash can write files in the transcript directory, so either source is a policy-level control. A forged record must still name an id that the runtime lists as running.
- Only `running` is accepted. Other status values are not verified and fall through to the full check.
- In headless and SDK sessions a paused parent is not resumed (fact D). The payload has no verified field that identifies such a session, so the hook cannot distinguish it. State this limitation in the brief.

## Effects of a Pause

- **Output.** Return `Ok = $true` with `Note = 'ORCHESTRATOR_STOP_PAUSED: <n> child agent(s) launched by this agent are still running; completion was not evaluated.'`. `Write-OrchestratorOutputAllowNote` already writes `Note` to stderr with exit 0. A completed stop writes no such token.
- **Downstream readers.** No hook records a stop as completion. In interactive sessions the grandparent is not notified during the pause (fact D). `parallel-orchestrate` (`**Turn gap.**`) reads the child checkpoint on each completion and treats `step9_status` other than `passed`, or `awaiting_ci`, as not done.

Other SubagentStop hooks on these agents:

| Hook | Blocks a pause? | Action |
|---|---|---|
| `validate-agent-memory-committed.ps1` | Yes, once per stop sequence when memory is uncommitted | Same treatment: convert the finding to `Warning` and allow. The final stop checks again. |
| `validate-discovery-artifact-gate.ps1` | No; agents that are not discovery specialists are skipped (`NOT_DISCOVERY_AGENT`) | None |

**Owner-directive relay.** `OWNER_DIRECTIVE_RELAY_MISSING` reports a running child that lacks a directive. A paused coordinator no longer reaches that check while a child runs. The PreToolUse pass-down hook still delivers directives to running workers, so delivery is kept and one backstop is reduced. Contract item 1 is unqualified, so the recommendation is to accept this and state it in the brief.

## Valid Halt

### Definition

`Test-OrchestratorOutputRecordedHalt` returns `$true` only for artifact type `orchestrator-state` when all of these hold:

1. `blocked_reason` is a string other than `none`.
2. `Get-OrchestratorStateUnconditionalError` returns no error. This covers the required keys, step-status vocabulary, `blocked_reason` vocabulary, and the shape of every optional record family.
3. Nothing claims completion, using the same terms as `Test-CompletionAsserted` in `enforce-completion-consistency.ps1`: `next_step` `complete`, `S12_complete` in `completed_steps`, or `step8_status`, `step9_status`, or `step10_status` equal to `completed`.

An exception in the predicate means "not a halt". `Test-CompletionAsserted` lives in an entry hook and cannot be dot-sourced alone, so restate it in the routing sibling and pin the two with a parity test.

### Decision flow

- Routing errors and not a valid halt: return today's repairable block, unchanged.
- Routing errors and a valid halt: hold a non-repairable halt decision, run the owner-directive and owner pass-down checks, then return the halt decision. An owner-directive error still blocks as repairable, because the orchestrator can fix its own records.
- Skip the feature-folder probe for a halt. It verifies a completion requirement.
- The re-entry policy releases the second stop. Add `Note = 'ORCHESTRATOR_STOP_HALTED: ...'` to that release, including the existing `human_interaction` release.

Model-routing errors on a halted checkpoint follow the same rule. A malformed receipt fails condition 2 and stays repairable. A missing receipt or assessment is reported in the single block and does not repeat.

"At most one block" applies to a halt whose records are valid. If an earlier stop in the same sequence was blocked for another reason, the halt can be released without its own block, which the contract permits.

### False completion stays blocked

- `blocked_reason` `none` with unmet requirements: not a halt, repairable, blocked on every stop including `stop_hook_active` true.
- A completion claim combined with a `blocked_reason`: fails condition 3, same result.
- **Existing gap [verified by reading]:** a checkpoint with a `human_interaction` halt and `next_step: "complete"` is released on the second stop today. Recommended: for `orchestrator-state`, make that block repairable when the completion terms hold. Row O-11 uses `next_step` `x`, so it is unaffected.
- The `human_interaction` path does not check structure. Requiring condition 2 there would make more stops repeat and would change rows O-11 and O-STR. Recommended: leave it unchanged.

An orchestrator can record an untrue `blocked_reason` to stop. The hook cannot judge truth, but the run is recorded as halted, and every completion validator rejects it.

## Coordinators and Codex

| Surface | Pause | Halt |
|---|---|---|
| `epic-orchestrator` | Applies through the shared path | Routing dispatch is structural only, so `blocked_reason` is never evaluated and the halt defect does not occur. Wave-barrier blocks are already non-repairable. |
| `parallel-orchestrator` | Applies through the shared path | Same structural dispatch; no halt change. |
| `epic-planner`, `parallel-planner` | Not registered with this hook. Only the memory hook applies to both, so its pause treatment covers them. `epic-planner` is also in the discovery matcher. | Not applicable |
| Codex | No counterpart. `.codex/config.toml` registers routing, discovery, feature-review coverage, and pr-author stop hooks. The parity matrix records this hook as a deferred gap. | Not applicable |

Observation outside scope: `parallel-orchestrate` says the Layer 2 cohort-barrier check runs at stop time through this hook, but the hook's dispatch for that type is structural only.

## Files to Change

Production and mirrors (bundle root: `extensions/drm-harness/resources/claude-customizations/`):

| File | Change | Kind |
|---|---|---|
| `.claude/hooks/subagentstop-running-child.ps1` | New sibling; needs `Get-TranscriptPathFromEnvelope`, which both hooks already load | Hand-written, byte-identical bundle copy |
| `.claude/hooks/validate-orchestrator-output.ps1` | Guarded load, pause call, halt flow, notes, header text | Same |
| `.claude/hooks/validate-orchestrator-output-routing.ps1` | Halt predicate and completion-claim helper | Same |
| `.claude/hooks/validate-agent-memory-committed.ps1` | Guarded load and pause treatment | Same |
| Bundle `pack-manifests/core.json` | List the new sibling | Hand-edited |

Documentation:

| File | Change | Kind |
|---|---|---|
| `.agents/skills/execution-environment/SKILL.md` | One bullet in `## Hook Execution Context` (pause, halt, tokens, headless limit, relay effect) and a clause in the memory-hook bullet | Source |
| `.claude/skills/execution-environment/SKILL.md` | Same text | Generated from the `.agents` copy |
| The two bundle copies of that brief | Same text | Byte-identical mirrors |
| `.claude/skills/orchestrate/SKILL.md` and its bundle copy | One item near item 7: end the turn to wait for a background child; do not sleep or poll; background shells do not count | Native to Claude |

No change recommended:

- `orchestrator-state` rule: the search for this hook found no statement that becomes false. If the plan edits it, the source is `scripts/harness-generation/sources/rules/orchestrator-state.md`, and the generated outputs include the Claude rule and the `.agents` skill.
- Epic skill and epic agent: both are hash-pinned in `parallel_orchestrator_surface_expectations.py`, and neither needs new text.
- Settings, agent frontmatter, and the parity matrix: registrations do not change.
- Python and TypeScript validators: checkpoint validity does not change.
- `config/poshqc-shard-weights.json`: files without a measured weight fall back to size.

## Contract Tests That Apply

- `hook-dependency-guard-completeness.Tests.ps1`: single-statement guarded load in both hooks.
- `hook-dependency-failure.Claude.Tests.ps1`: discovers the new edge automatically (row B1).
- `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`: mirror text, manifest listing, and closure.
- `HarnessGeneration.RepoGate.Tests.ps1`, `test_execution_environment_brief_contracts.py`, and `agent-memory-skill-contract.Tests.ps1`: generated skill and brief text.
- `enforcement-hooks-no-python-invocation.Tests.ps1`: no Python in hooks.

## Testing Implications

Existing tests: a search of the `validate-orchestrator-output*` suites found no fixture that sets `blocked_reason` or `background_tasks`. **[inferred]** No existing assertion should change. Rows O-12 and O-13 stay block-always, because their checkpoint records no halt.

Seams to reuse: `-InputText`, `-RoutingInvoker`, `-ReadTranscriptHead`, and `-WorktreeListInvoker`; the `Get-CheckpointFileContent` mock; `Assert-ReentryRow` and `Set-ReentryCheckpoint` (Reentry suite); `Invoke-Case` (TargetWorktree suite); `Invoke-MemoryStopCase`; and the baseline helpers in `EpicStateIsolation.Baseline.Helpers.ps1`. Add one reader seam for the metadata text.

Suite for the sibling (`subagentstop-running-child.Tests.ps1`):

- One attributed running child; several children with one running; duplicate entries.
- Self entry only; sibling's child only; shell or monitor only; each makes no attribution.
- Child absent from the array (completed), and child present with a failed or other status.
- `background_tasks` missing, empty, null, or a single object; malformed entries.
- `agent_id` missing or containing path characters; transcript leaf mismatch.
- Metadata missing, unparseable, without `parentAgentId`, or reader throws.
- No candidates: the reader is never called.
- Forged launch text in Bash output within the transcript: no attribution. With metadata attribution, assert that the transcript is not read.

Suite for the hook (`validate-orchestrator-output.PauseAndHalt.Tests.ps1`):

- Pause allowed for each of the three artifact types, with the token and no checkpoint read; pause with empty output; pause with `stop_hook_active` true.
- Child state undeterminable: the full check result is unchanged.
- False completion blocked on both stops, with and without a `blocked_reason`, and with a `human_interaction` halt.
- Valid halt: blocked once, then released with the halted token.
- Malformed halt (missing key, unknown reason, malformed receipt): blocked on both stops.
- Valid halt with a missing model-routing receipt: blocked once. Valid halt with an owner-directive error: blocked on both stops.
- Epic and parallel checkpoints with a `blocked_reason`: unchanged.
- Parity of the completion-claim helper with `Test-CompletionAsserted`.

Memory hook: a pause with uncommitted memory warns and allows; no running child still blocks.

## Automation Feasibility

No human step is required. Unit tests use in-memory seams. The **[confirm]** item is a read of runtime metadata during a scripted probe, which an agent with Bash can run. A live check of the branch hook needs a non-isolated delegation from this worktree, because isolated subagents run the default branch's hooks. The before-and-after refusal count from `issue.md` is follow-up measurement after merge and should not be an acceptance condition of this change.

## Rejected Alternatives

- **Any running subagent entry allows the pause.** Rejected: self, siblings, and other orchestrators' children appear (fact B).
- **A checkpoint field that declares a waiting child.** Rejected: the orchestrator can assert it, contrary to contract item 4.
- **Making every routing block non-repairable.** Rejected: a false completion would be released on the second stop.

## Pre-Mortem

- Review checklists: a reviewer could read the halt release as a completion bypass. The plan states the three halt conditions and includes the false-completion tests on both stops.
- Coverage: the exception and early-return branches of the new sibling could fall below the line threshold. The sibling suite covers each unmet condition, and the default file reader needs a test that reads a committed file.
- Mirror parity: a hook edit without its bundle copy, a missing `core.json` entry, or a hand edit to a generated skill fails contract tests. Edit the `.agents` brief, run the generator, and copy all bundle files in one task.
- File size: the main hook is 440 lines, so new logic goes in the siblings, and new tests go in new files rather than the Reentry suite.
- Test isolation: the hook force-imports modules, which leaves stale bindings for later files in a shard. New suites reuse the baseline helpers and `Reset-EpicStateProbeModuleBinding`.
- CI-only behavior: the Linux hook job is case-sensitive, and CI has no transcript directory. Use synthetic forward-slash paths, `Join-Path`, and injected readers only.
- Evidence: probe output could carry session ids, absolute paths, or transcript text. Record redacted field names and outcomes only.

## Orchestrator Confirmation (2026-12-31)

The **[confirm]** item is settled. About five seconds after a nested background child was launched on Claude Code 2.1.358, its metadata file existed beside the parent transcript, carried `parentAgentId` equal to the parent's agent id, and had no `finished` key. A child that had completed carried `finished: true`. Metadata attribution is therefore usable while the child runs.
