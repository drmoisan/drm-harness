# Fail-before: pause-and-halt suite (P1-T2)

Timestamp: 2026-12-31T18-45
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/validate-orchestrator-output.PauseAndHalt.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 34 failed, 31 passed (65 cases). The failing and passing rows match the plan's expected lists.

## Failing cases (expected)

- PH-1: allows both stops for `orchestrator-state`, `epic-orchestrator-state`, `parallel-orchestrator-state` while one attributed child runs (3); counts two attributed running children (1)
- PH-2: allows both stops when the assistant text is empty (1)
- PH-3: applies the full check on both stops when the metadata reader throws (1)
- PH-7: blocks a valid halt once and then releases it (1); the same through the default routing invoker (1)
- PH-8: blocks a valid halt with a model-routing error once and then releases it (1)
- PH-9: calls no file-writing command in the three hook files (1)
- PH-11: blocks a human_interaction halt once and then releases it (1); blocks on both stops with `next_step` complete, `completed_steps` S12_complete, `step8_status`, `step9_status`, `step10_status` completed (5); decides the human_interaction halt before an owner-directive error (1)
- PH-12: blocks a valid halt with an owner-directive error on both stops (1); with a pass-down error on both stops (1)
- PH-13: never probes the feature folder for a valid halt (1)
- PH-15: equals Test-CompletionAsserted for each of five claim terms, a padded `next_step`, a differently cased status (7); for a checkpoint without a completion term and for null (1)
- PH-16: exits 0 and writes the paused note to stderr (1)
- PH-17: describes the pause, the valid halt, and the re-entry rules in the comment header (1)
- PH-18: states the pause and halt rules in one brief bullet of each of four copies (4)

Observed reasons: the full completion check runs while a child is running (PH-1, PH-2); a valid halt is still blocked on the second stop, or a halt with a completion claim is released on the second stop (PH-7, PH-8, PH-11, PH-13); the release carries no halted note (PH-11); the routing error is reported ahead of the owner-directive error (PH-12); the functions, file, header text, and brief bullet do not exist yet (PH-3, PH-9, PH-15, PH-17, PH-18).

## Passing cases (expected; they pin current behavior)

- PH-3: the other ten cases
- PH-4 (1), PH-5 (1), PH-6 (3), PH-10 (9), PH-14 (6)
- The isolation probe `baseline mock interception probe` (1), which is not a PH row

## Runs before this one

Two earlier runs of the draft suite (18-39: result superseded; 18-43: 63 failed of 65) did not match the lists. The cause was the draft test setup, not the hook: a filtered mock without a default does not fall back to the real function, a closure mock does not see a parameter it does not declare, and `$global:LASTEXITCODE` was read before it was set. The setup was corrected; no assertion and no expected row was changed.

Task check: formatter check and PSScriptAnalyzer on the new test file, exit 0, 0 findings.
