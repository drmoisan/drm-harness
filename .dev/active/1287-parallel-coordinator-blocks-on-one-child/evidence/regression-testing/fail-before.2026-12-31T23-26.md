# Fail-before run ([P1-T1])

Timestamp: 2026-12-31T23-26
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 14 test cases, 13 failed (T1 to T13, listed below), 1 passed (T14), read from artifacts/pester/parallel/shard-1/pester-junit.xml. The failures are absent headings and absent tokens in the four pre-change files.

- Static checks on the new file: Invoke-Formatter drift 0; PSScriptAnalyzer findings 0 (sh SCRATCH/issue-1287-static.sh, exit 0).
- Physical line count of the new file: 258 (wc -l), below 500.

Results:

- FAIL T1 skill event-loop subsection exists in both skill copies
- FAIL T2 agent event-loop subsection exists under Delegation Model in both agent copies
- FAIL T3 every item launch and re-delegation names run_in_background true
- FAIL T4 loop runs until every non-withdrawn item is terminal
- FAIL T5 loop names child completion, background gh pr checks --watch, merge-confirmation re-read, and incoming messages as events
- FAIL T6 every event re-reads CI of every open item and merges each green item
- FAIL T7 slot refill is triggered by the per-event sweep
- FAIL T8 queued messages are processed before the next wait is armed
- FAIL T9 no foreground wait on a single item
- FAIL T10 coordinator never finishes while an item is in flight and keeps a wake source armed
- FAIL T11 waiting next_step is event_loop and no copy contains await_item_
- FAIL T12 resume rebuilds from git and gh durable state and re-arms watchers
- FAIL T13 90-minute merge-confirmation bound is measured from recorded enqueue time
- PASS T14 skill copies are byte-identical and agent copies are byte-identical
