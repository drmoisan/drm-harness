# Incident regression row before the fix [P1-T1] (AC-1)

Timestamp: 2027-01-01T11-50
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <both gate suites and the seven enforce-gate-suites.EpicStateIsolation.* suites>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 829 tests, 827 passed, 2 failed, 0 skipped. The two failures are the expected `INCIDENT-ADMIT` rows on the unchanged hooks. Every other test of both suites and all isolation suites passed.

| Suite | Test | Expected | Actual |
|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` | `INCIDENT-ADMIT admits the canonical fan-in merge of a prepared child (AC-1)` | `allow` | `deny` |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1` | `INCIDENT-ADMIT admits the canonical fan-in merge of a prepared child (AC-1)` | no decision (allow) | deny decision |

Actual reason in both suites:

`EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage T (target): the target worktree is on epic/demo-integration, which matches the integration branch pattern, but no epic checkpoint resolves for it.`

An earlier run at 2027-01-01T11-41 also reported one discovery-guard failure, because the Codex suite did not mock the three Codex checkpoint readers in its outermost BeforeAll. The three mocks were added in the form of the existing Codex leg suite, and the run above is the corrected one.

Static check of both files: Invoke-Formatter changed nothing and PSScriptAnalyzer reported 0 findings.
