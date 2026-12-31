# orchestrator-stop-hook-blocks-waiting-on-children (Spec)

- **Issue:** #1333
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31
- **Status:** Ready for planning
- **Version:** 1.0
- **Research:** `research/research.2026-12-31T16-35.md`

## Context
The orchestrator SubagentStop hook treats every stop as a claim of completion. It refuses two legitimate stops: an orchestrator that ends its turn to wait for a background child agent, and an orchestrator that has halted and recorded the halt truthfully. Each refusal forces another model turn.

Environment: Debian 13 (Linux 6.12); background `Agent(orchestrator)` runs launched by `/parallel-plan`, `/epic-plan`, and standalone orchestrations; 29 orchestrator transcripts from one session, 2026-12-30 to 2026-12-31.

Severity: High.

## Repro & Evidence
Steps to reproduce:
1. Launch an orchestrator that delegates to a background child agent, then ends its turn to wait. The hook blocks the stop because later steps are pending.
2. Let an orchestrator record a truthful `blocked_reason`, then end its turn. The hook blocks the stop on every attempt.

Expected:
- While a child agent launched by this orchestrator is running, the stop is allowed as a pause.
- A valid recorded halt is blocked at most once, then released, and is never reported or recorded as completion.
- Otherwise the full completion validation applies unchanged.

Actual (figures from `issue.md`): 388 refusals, of which 184 or more occurred while a child was running and 203 occurred on a checkpoint that recorded a halt. 1,203 of 1,887 orchestrator turns came after a refusal. Representative text: `ROUTING_CONTRACT_BLOCKED: Checkpoint completion validation failed: blocked_reason is not ...`

## Scope & Non-Goals
In scope:
- A pause check in `validate-orchestrator-output.ps1` for every artifact type the hook serves.
- A valid-halt rule for `orchestrator-state`.
- Closing one existing gap: for `orchestrator-state`, a `human_interaction` halt combined with a completion claim is released on the second stop today.
- One short bullet in the execution-environment brief, and the hook header text.

Out of scope (reported only):
- `validate-agent-memory-committed.ps1`: a separate hook that can block a pause at most once per stop sequence.
- `epic-planner` and `parallel-planner`: not registered with this hook.
- The parallel Layer 2 cohort-barrier observation in the research.
- Codex: it has no counterpart of this hook.
- Resuming a paused parent in headless (`claude -p`) and Agent SDK sessions; see Risks.
- The orchestrate skill and agent definitions: no instruction told orchestrators to poll for children, so no text is replaced or added there.
- Python and TypeScript checkpoint validators, hook registrations, and the checkpoint schema.

## Root Cause Analysis
- The hook has no notion of a running child. It evaluates completion on every valid envelope.
- Both routing-failure returns in `Get-OrchestratorOutputBlockDecision` set `Repairable = $true`. `StopHookActive` is read only for non-repairable decisions, so a halted checkpoint is blocked on every stop. This explains the mismatch with the hook header.
- For epic and parallel checkpoints the routing dispatch is structural only and never evaluates `blocked_reason`, so the halt defect does not occur there. The pause defect does.

## Proposed Fix

### Design summary
1. **Pause.** A new functions-only sibling, `.claude/hooks/subagentstop-running-child.ps1`, returns the ids of running child agents attributed to the stopping agent. `Invoke-OrchestratorOutputValidation` calls it after the dependency and envelope checks and before target resolution. One or more ids allow the stop.
2. **Halt.** A predicate in `validate-orchestrator-output-routing.ps1` recognizes a valid recorded halt. A routing block on a valid halt becomes non-repairable, so the existing re-entry policy releases the next stop.
3. **Gap.** For `orchestrator-state`, the `human_interaction` halt block becomes repairable when the checkpoint claims completion.

### Pause predicate
Evidence comes from the hook payload and runtime-written metadata, never from the checkpoint. Any unmet condition or exception yields no ids, and the full check runs.
1. `agent_id` is a string matching `\A[A-Za-z0-9_-]{1,128}\z`, which also prevents path traversal.
2. `background_tasks` exists and is an array. Read the property value directly; `Get-JsonPropertyValue` unrolls one-element arrays.
3. Candidates are object entries with an `id` of the same pattern, `type` exactly `subagent`, `status` exactly `running`, and `id` different from `agent_id`. Malformed entries are skipped and duplicates removed. Shell and monitor entries never count. With no candidates, no file is read.
4. `agent_transcript_path` resolves through `Get-TranscriptPathFromEnvelope`, and its leaf is exactly `agent-<agent_id>.jsonl`.
5. A candidate is attributed when `agent-<candidate id>.meta.json` in the same directory parses to an object whose string `parentAgentId` ordinally equals `agent_id`. A failure for one candidate does not discard another attributed candidate.

The check does not read the transcript or checkpoint, ignores `stop_hook_active`, and applies when the assistant text is empty.

### Valid-halt predicate (`orchestrator-state` only)
All must hold; an exception means "not a halt":
1. `blocked_reason` is a string other than `none`.
2. `Get-OrchestratorStateUnconditionalError` reports no error. This covers required keys, the step-status and `blocked_reason` vocabularies, and the shape of optional records.
3. No completion claim: `next_step` is not `complete`, `completed_steps` lacks `S12_complete`, and none of `step8_status`, `step9_status`, or `step10_status` is `completed`. These are the terms of `Test-CompletionAsserted` in `enforce-completion-consistency.ps1`, restated in the routing sibling and pinned by a parity test, because that entry hook cannot be dot-sourced alone.

### Decision table

| Condition | First stop | Stop with `stop_hook_active` true |
|---|---|---|
| Attributed running child | Allowed, paused note | Allowed, paused note |
| Routing failure, valid halt | Blocked, report-and-halt line | Allowed, halted note |
| Routing failure, not a valid halt (includes false completion and malformed halt) | Blocked | Blocked |
| Valid halt with an owner-directive error | Blocked | Blocked |
| `human_interaction` halt, no completion claim | Blocked (as today) | Allowed (as today), halted note |
| `human_interaction` halt with a completion claim | Blocked | Blocked (changed) |

The last two rows describe `orchestrator-state`. They are evaluated before the owner-directive row, in the current code order, so a checkpoint that carries both a `human_interaction` halt and an owner-directive error follows the `human_interaction` row. On a valid halt, the owner-directive and relay checks run before the halt decision is returned, and the feature-folder probe is skipped because it verifies a completion requirement. Other non-repairable conditions keep their current behavior.

### Files to change
Bundle root for Claude files: `extensions/drm-harness/resources/claude-customizations/`.

| File | Change |
|---|---|
| `.claude/hooks/subagentstop-running-child.ps1` | New sibling with an injectable metadata reader |
| `.claude/hooks/validate-orchestrator-output.ps1` | Guarded load, pause call, halt flow, notes, header text |
| `.claude/hooks/validate-orchestrator-output-routing.ps1` | Valid-halt predicate and completion-claim helper |
| Bundle copies of these hooks | Byte-identical |
| Claude bundle `pack-manifests/core.json` | List the new sibling |
| `.agents/skills/execution-environment/SKILL.md` | Source of the brief: one bullet in `## Hook Execution Context` |
| `.claude/skills/execution-environment/SKILL.md` | Generated by `Invoke-HarnessGeneration.ps1` |
| Claude and Codex bundle copies of the brief | Byte-identical |

The bullet states the pause and halt rules, both tokens, the headless limitation, and the reduced relay backstop.

### Interfaces and notes
- Pause result: `Ok = $true` with a `Note` starting `ORCHESTRATOR_STOP_PAUSED:` and stating that completion was not evaluated.
- Halt release: `Ok = $true` with a `Note` starting `ORCHESTRATOR_STOP_HALTED:` and stating that the run is halted, not complete.
- `Write-OrchestratorOutputAllowNote` writes the note to stderr; the hook exits 0. The hook writes nothing to the checkpoint.
- A failed load of the new sibling is recorded with `Add-HookDependencyFailure` and blocks, as for the other siblings.
- No configuration key, feature flag, or schema change. Rollback is a revert of the change.
- Performance: no added file read without a candidate; otherwise at most one small metadata read per candidate.

## Assumptions, Constraints, Dependencies
- Confirmed on Claude Code 2.1.358 (see `## Orchestrator Confirmation` in the research record): a running nested background child already has its `.meta.json` with `parentAgentId`.
- `background_tasks` and the metadata file are runtime formats outside this repository. If either changes, the result is the full check, which is today's behavior.
- Hooks do not invoke Python. Tests use in-memory seams and no temporary files.
- Isolated subagents run the default branch's hooks, so branch behavior is proven by Pester suites.

## Data / API / Config Impact
- No user-facing API, data migration, or configuration change.
- Logging: the two stderr note tokens above.
- Destination repositories receive the change through a push-down refresh after release.

## Test Strategy
- New suite `subagentstop-running-child.Tests.ps1`: every predicate condition, malformed entries, one-element arrays, reader exceptions, and the default reader against a committed file.
- New suite `validate-orchestrator-output.PauseAndHalt.Tests.ps1`: every row of the decision table, the artifact types, and completion-claim parity.
- Both suites live in `tests/scripts/claude-hooks/`. Existing `validate-orchestrator-output*` suites pass without changed assertions.
- Contract suites: hook dependency guard and failure, push-down mirror and manifest, harness generation drift, brief contracts, and no-Python enforcement.
- Toolchain: Invoke-Formatter, PSScriptAnalyzer, Pester, `Invoke-HarnessGeneration.ps1 -Check`, and the Python contract tests.
- Post-merge measurement, not an acceptance condition: compare refusal counts and sleep-and-poll time for one run, and observe a waiting orchestrator being resumed by its child.

## Acceptance Criteria
"Both stops" means the first stop and a re-entered stop with `stop_hook_active` true. "Full check" means the result equals the result for the same input without `background_tasks`.

- [x] AC1: With several children of the stopping agent, of which one is an attributed running `subagent` entry, the stop is allowed on both stops with a note starting `ORCHESTRATOR_STOP_PAUSED:`, including when the assistant text is empty, and no checkpoint is read.
- [x] AC2: When the child has completed and is absent from `background_tasks`, the full check applies.
- [x] AC3: When the child entry has a failed status or any status other than `running`, the full check applies.
- [x] AC4: When the only running `subagent` entry is the stopping agent itself, the full check applies and no metadata is read.
- [x] AC5: When the only other running `subagent` entries have a `parentAgentId` different from the payload `agent_id`, the full check applies.
- [x] AC6: When the only running entries are shells or monitors, the full check applies and no metadata is read.
- [x] AC7: When `agent_id`, `background_tasks`, `agent_transcript_path`, or the child metadata is missing, malformed, mismatched, or unreadable, including when the reader throws, the full check applies.
- [x] AC8: A checkpoint field that states a child is running, without matching payload and metadata evidence, never causes a pause.
- [x] AC9: An `orchestrator-state` checkpoint that claims completion with unmet requirements and no running child is blocked on both stops, with `blocked_reason` equal to `none` and with another valid value.
- [x] AC10: A valid halt is blocked on the first stop and allowed on the re-entered stop with a note starting `ORCHESTRATOR_STOP_HALTED:`. The release states that the run is not complete, and the hook does not modify the checkpoint.
- [x] AC11: A malformed halt (a missing required key, an unknown `blocked_reason`, or a malformed optional record) is blocked on both stops.
- [x] AC12: A `human_interaction` halt combined with a completion claim is blocked on both stops for `orchestrator-state`. Without a completion claim it is blocked on the first stop and allowed on the re-entered stop.
- [x] AC13: A valid halt with an owner-directive error is blocked on both stops with the owner-directive reason.
- [x] AC14: The completion-claim helper and `Test-CompletionAsserted` return the same result for each completion term and for a checkpoint with no completion term.
- [x] AC15: `epic-orchestrator-state` and `parallel-orchestrator-state` stops are allowed as a pause under the AC1 evidence. Without that evidence their results are unchanged, including for a checkpoint with a `blocked_reason`.
- [x] AC16: A failed load of `subagentstop-running-child.ps1` blocks the stop and names the file.
- [x] AC17: Each changed or added hook is byte-identical to its bundle copy, the Claude bundle `core.json` lists the new sibling, and the push-down contract tests pass.
- [x] AC18: The execution-environment brief source contains the new bullet, its generated and bundle copies match, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift.
- [x] AC19: The hook header describes the pause, the valid halt, and the re-entry behavior as implemented.
- [x] AC20: Line coverage is at least 85% for each changed or added PowerShell production file, with no regression on changed lines. No branch gate applies to PowerShell.
- [x] AC21: The full toolchain completes in one clean pass, and the existing `validate-orchestrator-output*` suites pass without changed assertions.
- [x] AC22 (CI-dependent): CI is green on the pull request head commit.

## Risks & Mitigations
- **Headless sessions.** A paused parent is not resumed there, and no verified payload field identifies such a session. The brief documents the limitation.
- **Relay backstop.** `OWNER_DIRECTIVE_RELAY_MISSING` is not evaluated while a child runs. This is accepted: the PreToolUse pass-down hook still delivers directives, and the check runs at the next stop without a running child.
- **Forged evidence.** An agent with Bash could write a metadata file, so attribution is a policy-level control. The forged file must still name an id the runtime lists as running.
- **Untrue halt.** The hook cannot judge whether a `blocked_reason` is true. The run remains recorded as halted, and completion validation rejects it.
- **Halt release read as a completion bypass.** The predicate excludes completion claims, and AC9, AC11, and AC12 test both stops.

## Rollout & Follow-up
- Merge through the normal pull request flow; destinations receive the change at the next release and push-down.
- After merge, take the measurement in Test Strategy.
- Candidate follow-ups, not filed by this change: pause treatment in `validate-agent-memory-committed.ps1`, and the parallel Layer 2 observation.
- Links: https://github.com/drmoisan/drm-harness/issues/1333, `issue.md`, and the research record above.
