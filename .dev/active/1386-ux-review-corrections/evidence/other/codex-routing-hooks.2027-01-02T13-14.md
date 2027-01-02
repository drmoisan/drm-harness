# Codex hooks that read routing receipts, the attestation, or an orchestration state file (issue #1386, AC-1)

Timestamp: 2027-01-02T13-14
Command: `grep -lE "routing_receipt|attestation|orchestrator-state|epic-planner-state|epic-orchestrator-state|parallel-.*state|ux-state" -r .codex/hooks .codex/scripts`; then a reading of each listed file; then `validate_orchestration_artifacts ux-state` on a scratch fixture
EXIT_CODE: 0
Output Summary: 36 files were listed (35 hooks and 1 script). One file needed the change of [P1-T3]: `record-subagent-routing-attestation.ps1`. No other row needs a code change. The ux-state validator accepts a state with `codex_model_routing_receipts`.

"UX agent" means a generated profile of `ux-brief-facilitator`, `ux-designer`, or `ux-reviewer`, for example `ux-designer-c3`.

| File | Input | UX agent reaches it | Result |
| --- | --- | --- | --- |
| `.codex/hooks/record-subagent-routing-attestation.ps1` | receipts of the state files, at SubagentStart | yes | changed in [P1-T3] |
| `.codex/hooks/codex-agent-profile-attestation.ps1` | receipts passed by the recorder; the profile file | yes, as a helper | no change; the last matching receipt is used |
| `.codex/hooks/codex-epic-child-launch-attestation.ps1` | launch receipt and epic checkpoints, for a receipt with an epic child context | no; a UX receipt has no such context and passes | no change |
| `.codex/hooks/codex-authority-store.ps1` | paths of the attestation and the root receipt | yes, as a helper | no change; it reads no receipt content |
| `.codex/hooks/enforce-codex-model-routing.ps1` | attestation file and profile file, at PreToolUse | yes | no change; valid once the attestation is valid |
| `.codex/hooks/validate-codex-subagent-routing.ps1` | attestation file, at SubagentStop | yes | no change; same reason |
| `.codex/hooks/enforce-epic-root-invocation.ps1` | attestation file; acts only on `epic-planner` and `epic-orchestrator` | passes through | no change |
| `.codex/hooks/authorize-root-epic-invocation.ps1` | the owner prompt; writes the root receipt | no | no change |
| `.codex/hooks/discovery-start-attestation.ps1` | protected discovery invocation | no; discovery agents only | no change |
| `.codex/hooks/discovery-capability-probe.ps1` | discovery attestation | no | no change |
| `.codex/hooks/enforce-discovery-artifact-gate.ps1` | discovery attestation | no | no change |
| `.codex/hooks/enforce-epic-child-worktree-binding.ps1` | launch receipt named by the environment of an epic child | no | no change |
| `.codex/hooks/enforce-checkpoint-monotonic.ps1` | `orchestrator-state.json`, for a write to that file | only on a write to that file | no change; no routing receipt |
| `.codex/hooks/enforce-completion-consistency.ps1` | `orchestrator-state.json`, for a write to that file | only on a write to that file | no change; no routing receipt |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | epic, planner, and child checkpoints, for a merge command | by command | no change; no routing receipt |
| `.codex/hooks/enforce-epic-merge-gate-review.ps1` | review records of the merge gate | by command | no change |
| `.codex/hooks/enforce-epic-planning-only.ps1` | `orchestrator-state.json`, for the planning-only mode | by tool | no change; no routing receipt |
| `.codex/hooks/enforce-epic-wave-barrier.ps1` | epic and child checkpoints, for a wave start | by tool | no change; no routing receipt |
| `.codex/hooks/enforce-epic-worktree-removal-gate.ps1` | epic and planner checkpoints, for a worktree removal | by command | no change |
| `.codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1` | planner checkpoint, for a worktree removal | by command | no change |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | readiness state; `ux-state.json` is in its path exemption | yes, by tool | no change; no routing receipt |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-docs.ps1` | list of state file paths | yes, by tool | no change |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1` | epic checkpoint | yes, by tool | no change |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` | epic and single-feature checkpoints | yes, by tool | no change |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-modes.ps1` | checkpoints by mode | by delegation | no change |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | path test for UX records; reads no state file | yes, by tool | no change |
| `.codex/hooks/enforce-powershell-batch-budget.ps1` | route of `orchestrator-state.json` | by tool | no change |
| `.codex/hooks/enforce-python-batch-budget.ps1` | route of `orchestrator-state.json` | by tool | no change |
| `.codex/hooks/hook-records-only-context.ps1` | the three orchestrator checkpoints | by tool | no change |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | gate states of `ux-state.json` | yes, by tool | no change for AC-1; changed for AC-2 to AC-5 |
| `.codex/hooks/ux-write-boundary-policy.ps1` | gate state passed by the entry file | yes, by tool | no change for AC-1; changed for AC-2 |
| `.codex/hooks/ux-write-boundary-command.ps1` | command text only; it names the state file in help text | yes, by tool | no change |
| `.codex/hooks/ux-write-boundary-command-scan.ps1` | command text only; it names the state file in help text | yes, by tool | no change |
| `.codex/hooks/ux-write-boundary-command-structure.ps1` | command text only; it names the state file in help text | yes, by tool | no change |
| `.codex/hooks/record-ux-approval.ps1` | `ux-state.json`, at UserPromptSubmit | no; owner prompts only | no change; no routing receipt |
| `.codex/scripts/epic-child-launch-contract.ps1` | receipts of the epic checkpoints, at an epic child launch | no | no change |

Validator: `ux-state validation passed` for a synthetic fixture state (built from the fixture builder of the validator tests) with one receipt under `codex_model_routing_receipts`. The fixture is a scratch file and is not committed.

Residual: the recorder also reads `ux-state.json` at the start of an agent that is not a UX agent. A receipt in an old `ux-state.json` can therefore count when none of the three orchestrator files holds a receipt for the same agent. It is subject to the same comparison of model, effort, and profile.

Not verified: no live Codex session was started.
