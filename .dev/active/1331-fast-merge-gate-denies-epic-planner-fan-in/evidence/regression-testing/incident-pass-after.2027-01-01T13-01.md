# Incident regression row after the fix [P2-T7] (AC-1)

Timestamp: 2027-01-01T13-01
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <both gate suites>; repeated in the Phase 2 gate at commit b9e730d93
EXIT_CODE: 0
Output Summary: 9 tests, 0 failed, 0 skipped in the task run of [P2-T5]. The gate run exited 0 in every shard, and it includes both suites.

| Suite | Test | Before | After |
|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` | `INCIDENT-ADMIT admits the canonical fan-in merge of a prepared child (AC-1)` | deny, stage T | allow, passed |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1` | `INCIDENT-ADMIT admits the canonical fan-in merge of a prepared child (AC-1)` | deny, stage T | no decision (allow), passed |

The test text is unchanged since [P1-T1]; the before state is in `incident-fail-before.2027-01-01T11-50.md`.
