Timestamp: 2027-01-01T09-48
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ForeignRepository.Tests.ps1 tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-foreign-repository.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 70 tests, 12 failed, 58 passed, on the gates before [P3-T1] and [P3-T2].

Observed result of each failing row (the same on both surfaces):

| Row | Expected | Observed on Claude | Observed on Codex |
|---|---|---|---|
| G1 foreign `git -C` add, no ready session checkpoint | allow | deny | deny |
| G2 chained foreign add and commit | allow | deny | deny |
| G3 foreign add in an epic-scope session | allow | deny, `PREIMPLEMENTATION_GATE_BLOCKED: target-mixed: target /synthetic-repos/other is not in the epic scope that governs this operation.` | deny, same reason |
| G13 `git commit-tree` | allow | deny | deny |
| C1 `git commit-tree` classification | not classified (false) | classified (true) | classified (true) |
| C1 `git commit-graph write` classification | not classified (false) | classified (true) | classified (true) |
