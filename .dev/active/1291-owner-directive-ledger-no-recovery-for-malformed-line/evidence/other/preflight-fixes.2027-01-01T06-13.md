Timestamp: 2027-01-01T06-13
Plan: .dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/plan.2027-01-01T01-01.md

## Fixes made in place

1. `## Write Set` | literal formatting | Moved the section, entries unchanged, to directly before `## Pre-Mortem`. It preceded the level-3 heading `### Phase 0`, so the section ran to the next level-2 heading and `Get-PlanWriteSet` returned `well_formed: false`. It returns `true` after the move.
2. [P0-T2] | acceptance value without a source | The `baseline` command prints no duration. The task now takes the elapsed seconds of a CI baseline from the tier evidence file.
3. [P2-T2] | test disposition | Named the four existing suites that reference the hook or its symbols and stay unchanged, each with its reason, including `validate-orchestrator-output.PauseAndHalt.Tests.ps1`.
4. [P4-T5] | untracked spec statement | The self-review names the two follow-up items of the spec's `## Rollout & Follow-up` for the orchestrator to file.

## Returned, not fixed

- [P3-T4] | unsatisfiable acceptance and missing action | The generator does not write the two `.agents` bundle copies for Codex. This was confirmed by a generator run on a copy of the tree under SCRATCH with the three sources edited: six targets changed, `-Check` reported no drift, and both Codex bundle copies stayed stale.
