Timestamp: 2027-01-01T06-48
Command: SCRATCH/issue-1291-repo.sh; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Stage 1 format: `Invoke-PoshQCFormat` across the repository, exit 0, no file changed.
- Stage 2 lint: `Invoke-PoshQCAnalyze` across the repository, exit 0, 0 findings.
- Stage 3 type check: N/A for PowerShell; no Python or TypeScript file changed.
- Stage 4 architecture-boundary: `Invoke-PoshQCLeakScan`, exit 0, 0 failures; the repository defines no other PowerShell boundary check.
- Stage 5 unit, inline (the gate has expected failures): exit 1; 31 tests, 24 failed, 7 passed.
- Stage 6 contract: `Invoke-HarnessGeneration.ps1 -Check`, exit 0, no drift.
- Pester union: `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1`; rule: union of the test selections of the phase's tasks ([P1-T1] only). pytest: no selected tests.
- The only failures are the 24 expected failures of [P1-T1], listed below; 5 queue timeouts (exit 75) preceded the run and were re-run.

Expected failures:
- `invalid ledger lines are warned about and do not block (issue #1291).allows the issue repro item stop and warns about ledger lines #1 and #2` 
- `invalid ledger lines are warned about and do not block (issue #1291).blocks an item checkpoint lacking OD-1 with OWNER_DIRECTIVE_RELAY_MISSING after writing the warning` 
- `invalid ledger lines are warned about and do not block (issue #1291).allows the epic parent with an invalid ledger line when every running child holds the valid entry` 
- `invalid ledger lines are warned about and do not block (issue #1291).allows the parallel parent with an invalid ledger line when every running child holds the valid entry` 
- `invalid ledger lines are warned about and do not block (issue #1291).blocks the epic parent with an invalid ledger line when a running child lacks the valid entry` 
- `invalid ledger lines are warned about and do not block (issue #1291).blocks the parallel parent with an invalid ledger line when a running child lacks the valid entry` 
- `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that is not a JSON object and allows the stop` 
- `invalid ledger lines are warned about and do not block (issue #1291).warns about a corrected line that reuses an invalid line's id as a B4 duplicate` 
- `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B2 and allows the stop` 
- `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B3 and allows the stop` 
- `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B5 and allows the stop` 
- `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B6 and allows the stop` 
- `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B7 and allows the stop` 
- `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B8 and allows the stop` 
- `invalid ledger lines are warned about and do not block (issue #1291).warns and allows when every item-ledger line is invalid and no other source holds an entry` 
- `invalid ledger lines are warned about and do not block (issue #1291).warns and allows when every parent-ledger line is invalid and no other source holds an entry` 
- `invalid ledger lines are warned about and do not block (issue #1291).reports an invalid parent ledger line of a linked item through the item decision` 
- `invalid ledger lines are warned about and do not block (issue #1291).keeps the item-ledger and parent-ledger prefixes in one warning` 
- `invalid ledger lines are warned about and do not block (issue #1291).still blocks a conflict between sources when the ledger also holds an invalid line` 
- `invalid ledger lines are warned about and do not block (issue #1291).formats the warning as the pinned OWNER_DIRECTIVE_LEDGER_INVALID line` 
- `warning writer and hook help (issue #1291).writes the message as one line to a supplied StringWriter` 
- `warning writer and hook help (issue #1291).declares [Console]::Error as the default Writer` 
- `warning writer and hook help (issue #1291).describes an invalid ledger line as a non-blocking warning in the file help` 
- `warning writer and hook help (issue #1291).names only OWNER_DIRECTIVE_RELAY_MISSING in the Code parameter help` 
